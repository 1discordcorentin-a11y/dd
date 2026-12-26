-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_find.lua
--[[ Recherche dans tout le menu (G1 de maquettes/limule_search1.html) : la loupe en haut du rail, ou Ctrl+F,
     ouvre une palette au milieu du menu. Résultats groupés (pages, addons, préférences, config) ; flèches pour
     choisir, Entrée ou un clic pour y aller : la page s'ouvre déjà filtrée sur le résultat. Échap ferme.
       UI.OpenFind(root) ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
local Str = Limule.String

local GROUPS = { "pages", "addons", "prefs", "config" }
local PER_GROUP = 6

-- Tout ce qu'on peut trouver, refait à chaque ouverture (langue, perms, addons et options à jour).
local function buildIndex(root)
    local items = {}
    local function add(group, icon, title, path, go, extra)
        items[#items + 1] = { group = group, icon = icon, title = title, path = path, go = go,
            low = (Str.Fold(title)), hay = (Str.Fold(title .. "\n" .. (path or "") .. "\n" .. (extra or ""))) }
    end
    for id, def in pairs(UI.Pages) do
        if def.icon and (root.staff or not def.staff) then
            add("pages", def.icon, UI.T("nav." .. id), UI.T("search.page"), function() root:Go(id) end)
        end
    end
    for id, a in pairs(Limule.Addons) do
        add("addons", a.icon or "puzzle-piece", Limule.Text(a.label) or id, UI.T("search.addon", { version = a.version }),
            function() root:Go("addon", { id = id }) end, id .. " " .. (Limule.Text(a.desc) or ""))
    end
    local prefs = UI.T("nav.prefs")
    for _, p in ipairs(UI.PrefsIndex and UI.PrefsIndex() or {}) do
        add("prefs", "sliders-horizontal", p.title, prefs .. " › " .. p.section,
            function() root:Go("prefs", { search = p.title }) end, p.desc)
    end
    for id, def in pairs(Limule.Config.List) do
        if Limule.Perm.Has(LocalPlayer(), def.perm) then
            local addon = Limule.Addons[id]
            local where = UI.T("addon.config") .. " › " .. (addon and Limule.Text(addon.label) or Limule.Text(def.name) or id)
            for _, f in ipairs(def.fields or {}) do
                local title = Limule.Text(f.name) or f.key
                add("config", f.secret and "lock-simple" or "faders", title, where .. (f.category and (" › " .. Limule.Text(f.category)) or ""),
                    function() root:Go("addon", { id = id, sub = "config", search = title }) end, f.key .. " " .. (Limule.Text(f.desc) or ""))
            end
        end
    end
    return items
end

-- Résultats pour q, dans l'ordre des groupes ; dans un groupe : début du titre, début d'un mot, ailleurs.
local function search(index, q)
    local byGroup = {}
    for _, it in ipairs(index) do
        local score
        if q == "" then
            score = it.group == "pages" and 0 or nil -- champ vide : les pages, pour aller vite
        elseif string.sub(it.low, 1, #q) == q then score = 0
        elseif string.find(it.low, " " .. q, 1, true) then score = 1
        elseif string.find(it.low, q, 1, true) then score = 2
        elseif string.find(it.hay, q, 1, true) then score = 3 end
        if score then
            byGroup[it.group] = byGroup[it.group] or {}
            table.insert(byGroup[it.group], { it = it, score = score })
        end
    end
    local out, total = {}, 0
    for _, g in ipairs(GROUPS) do
        local list = byGroup[g]
        if list then
            table.sort(list, function(a, b)
                if a.score ~= b.score then return a.score < b.score end
                return a.it.low < b.it.low
            end)
            out[#out + 1] = { group = g, items = {}, n = #list }
            for i = 1, math.min(#list, PER_GROUP) do table.insert(out[#out].items, list[i].it) end
            total = total + #list
        end
    end
    return out, total
end

local FIND = {}

function FIND:Setup(root)
    self.opts = {}
    self.root = root
    self.limuleFind = true
    self.index = buildIndex(root)
    self:SetMouseInputEnabled(true)
    UI.Play(self, "open", 0.14)

    local box = vgui.Create("EditablePanel", self)
    self.box = box
    box.Paint = function(_, w, h) self:PaintBox(w, h) end

    local e = vgui.Create("DTextEntry", box)
    self.entry = e
    e:SetFont(UI.Font(15, 600))
    e:SetUpdateOnType(true)
    e:SetDrawLanguageID(false)
    e.Paint = function(ent)
        local C = UI.Colors
        if ent:GetValue() == "" then
            ent:SetText(UI.T("search.menu"))
            ent:DrawTextEntryText(C.Text3, UI.Alpha(C.Accent, 90), C.Text3)
            ent:SetText("")
            return
        end
        ent:DrawTextEntryText(C.Text, UI.Alpha(C.Accent, 90), C.Text)
    end
    e.OnValueChange = function(_, v) self:Refresh(v) end
    e.OnEnter = function() self:Open(self.sel) end
    local base = e.OnKeyCodeTyped
    e.OnKeyCodeTyped = function(ent, code)
        if code == KEY_DOWN then self:Move(1) return true end
        if code == KEY_UP then self:Move(-1) return true end
        return base(ent, code)
    end

    self.list = vgui.Create("LimuleUIScroll", box)
    self:Refresh("")
    e:RequestFocus()
end

-- Pas le voile noir des fenêtres : plus léger, le menu reste lisible derrière.
function FIND:Paint(w, h)
    local v = UI.Colors.Veil
    surface.SetDrawColor(v.r, v.g, v.b, math.Round(v.a * 0.8))
    surface.DrawRect(0, 0, w, h)
end

function FIND:Think()
    local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
    if t ~= self.lastT then self.lastT = t self:SetAlpha(255 * t) end
end

-- Reconstruit la liste pour q ; le premier résultat est choisi.
function FIND:Refresh(q)
    q = Str.Lower(string.Trim(q or ""))
    self.query = q ~= "" and q or nil
    local groups, total = search(self.index, (Str.Fold(q))) -- à plat : « theme » trouve « Thème »
    self.total = q ~= "" and total or nil
    for _, k in ipairs(self.list:GetCanvas():GetChildren()) do k:Remove() end
    self.items, self.buttons = {}, {}
    local h = 0
    for gi, g in ipairs(groups) do
        h = h + S(30) + (gi > 1 and S(4) or 0) + #g.items * S(46)
        local hdr = vgui.Create("Panel", self.list)
        hdr:Dock(TOP)
        hdr:SetTall(S(30))
        hdr:DockMargin(0, gi > 1 and S(4) or 0, 0, 0)
        local label = UI.T("search.group_" .. g.group)
        hdr.Paint = function(_, w, h)
            local f = UI.Font(11, 700)
            local txt = Str.Upper(label)
            draw.SimpleText(txt, f, S(10), h - S(6), UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            if self.query then
                draw.SimpleText(tostring(g.n), UI.Font(11, 600), S(10) + UI.TextW(txt, f) + S(8), h - S(6), UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
        end
        for _, it in ipairs(g.items) do self:AddItem(it) end
    end
    self.contentH = h -- la zone qui défile ne connaît sa hauteur qu'après sa mise en page
    self.sel = #self.items > 0 and 1 or nil
    self:InvalidateLayout()
end

function FIND:AddItem(it)
    local i = #self.items + 1
    self.items[i] = it
    local b = vgui.Create("DButton", self.list)
    self.buttons[i] = b
    b:SetText("")
    b:Dock(TOP)
    b:SetTall(S(46))
    b.OnCursorEntered = function() self.sel = i end
    b.DoClick = function() self:Open(i) end
    b.Paint = function(_, w, h)
        local C = UI.Colors
        local on = self.sel == i
        if on then UI.Box(0, 0, w, h, C.Surface3, nil, S(3)) end
        local is = S(30)
        local ix, iy = S(10), math.Round((h - is) / 2)
        UI.Box(ix, iy, is, is, on and UI.Mix(C.Surface2, C.Accent, 0.18) or C.Surface2)
        UI.DrawIcon(it.icon, ix + is / 2, iy + is / 2, 16, on and C.AccentText or C.Text2)
        local x = ix + is + S(12)
        local tf, pf = UI.Font(13, 600), UI.Font(11, 500)
        local th = UI.LineH(tf) + S(2) + UI.LineH(pf)
        local y = math.Round((h - th) / 2)
        UI.DrawMatch(it.title, tf, x, y, C.Text, self.query)
        draw.SimpleText(it.path or "", pf, x, y + UI.LineH(tf) + S(2), C.Text3)
        return true
    end
end

function FIND:Move(d)
    if not self.sel then return end
    self.sel = (self.sel - 1 + d) % #self.items + 1
    UI.Sound("step_" .. (d > 0 and "down" or "up"))
    local b = self.buttons[self.sel]
    if IsValid(b) then self.list:ScrollToChild(b) end
end

-- Va au résultat i : la palette se ferme, puis la page s'ouvre (filtrée sur le résultat).
function FIND:Open(i)
    local it = i and self.items[i]
    if not it then return end
    UI.Sound("page")
    self:Close()
    Limule.Try("find " .. it.title, it.go)
end

function FIND:PerformLayout(w, h)
    if not self.root then return end
    local win = self.root.win
    local wx, wy = win:GetPos()
    local bw = math.min(S(600), win:GetWide() - S(48))
    local head = S(52)
    local listH = math.min(self.contentH or 0, S(400))
    local empty = self.query and #self.items == 0
    local bh = head + 1 + (empty and S(64) or (listH + S(12)))
    self.box:SetSize(bw, bh)
    self.box:SetPos(wx + math.Round((win:GetWide() - bw) / 2), wy + S(56))
    self.entry:SetPos(S(46), 0)
    self.entry:SetSize(bw - S(46) - S(110), head)
    self.list:SetPos(S(6), head + 1 + S(6))
    self.list:SetSize(bw - S(12), listH)
    self.list:SetVisible(not empty)
end

function FIND:PaintBox(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, C.Surface1, C.Line2)
    local head = S(52)
    UI.DrawIcon("magnifying-glass", S(24), head / 2, 18, C.Text3, "bold")
    if self.total then
        draw.SimpleText(UI.Plural("search.results", self.total), UI.Font(12, 600), w - S(16), head / 2, C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    UI.Rect(1, head, w - 2, 1, C.Line)
    if self.query and #self.items == 0 then
        draw.SimpleText(UI.T("search.none", { q = self.entry:GetValue() }), UI.Font(13, 500), w / 2, head + S(32), C.Text3, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LimuleUIFind", FIND, "LimuleUIDialog")

function UI.OpenFind(root)
    if not IsValid(root) or root.closing then return end
    if IsValid(UI.Dialog) then
        if UI.Dialog.limuleFind then return UI.Dialog:Close() end
        UI._ReplaceDialog()
    end
    local f = vgui.Create("LimuleUIFind", root)
    f:SetSize(root:GetSize())
    UI.Dialog = f
    UI.Sound("open")
    f:Setup(root)
    return f
end

