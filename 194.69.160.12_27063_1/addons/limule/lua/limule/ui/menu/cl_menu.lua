-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_menu.lua
--[[ Menu LimuleLib (limule menu, menu C, Q > Options) : fenêtre, rail d'icônes, pages.
       Limule.UI.OpenMenu("home")               Limule.UI.OpenAddon("limdiscord", "config")
     Pages déclarées dans UI.Pages[id] = { order, icon, label, staff, Build = function(page, root, arg) } ;
     elles se reconstruisent à l'arrivée d'un instantané si page.live. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
UI.Pages = UI.Pages or {}

local WIN_W, WIN_H, RAIL = 1180, 720, 68

local function isStaff()
    return Limule.Perm.Has(LocalPlayer(), "limule.admin")
end

-- Nombre de points à regarder : vérifications en alerte + un s'il y a des erreurs Lua.
function UI.IssueCount(data)
    local h = data and data.health
    if not h then return 0 end
    local n = 0
    for _, c in ipairs(h.checks or {}) do
        if c.level == "bad" or c.level == "warn" or c.level == "info" then n = n + 1 end  -- info compte comme warning
    end
    if #(h.errors or {}) > 0 then n = n + 1 end
    return n
end

function UI.UpdateCount(data)
    return data and data.updates and #(data.updates.list or {}) or 0
end

-- === En-tête et corps d'une page ==============================================

--[[ UI.PageTop(page, root, { title, sub, crumb = { label, onClick }, right = function(bar) end })
     Renvoie la barre ; un bouton Fermer est toujours ajouté à droite. ]]--
function UI.PageTop(page, root, opts)
    local top = vgui.Create("Panel", page)
    top:Dock(TOP)
    top:SetTall(S(84))
    top:DockPadding(S(32), 0, S(24), 0)
    top.opts = opts

    local close = vgui.Create("LimuleUIIconButton", top)
    close:SetIcon("x", 18)
    close:SetSize(S(32), S(32))
    close:SetTip(UI.T("close"))
    close:Dock(RIGHT)
    close:DockMargin(S(8), S(26), 0, S(26))
    close.DoClick = function() root:Close() end

    if opts.right then opts.right(top) end

    if opts.crumb then
        local c = UI.LinkButton(top, opts.crumb.label, opts.crumb.onClick)
        c.Paint = function(s, w, h)
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
            local col = UI.LerpColor(UI.PC(s, "c"), hov, UI.Colors.Text3, UI.Colors.Text)
            UI.DrawIcon("caret-left", S(6), h / 2, 12, col, "bold")
            draw.SimpleText(s.label, UI.Font(12, 600), S(16), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return true
        end
        c:SetWide(c:GetWide() + S(16))
        c:SetPos(S(32) - S(4), S(12))
        top.crumbBtn = c
    end

    function top:Paint(w, h)
        local C = UI.Colors
        local o = self.opts
        local titleFont = UI.Font(24, 700)
        local off = o.crumb and S(8) or 0
        local titleY = (o.sub and S(33) or math.Round(h / 2)) + off
        local cy = S(46) + off
        local tw = UI.TextW(o.title, titleFont)
        draw.SimpleText(o.title, titleFont, S(32), titleY, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if o.after then o.after(S(32) + tw + S(12), titleY) end
        if o.sub then
            draw.SimpleText(isfunction(o.sub) and o.sub() or o.sub, UI.Font(13, 500), S(32), cy + S(14), C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    return top
end

-- Corps qui défile, avec les marges de la maquette ; renvoie la zone où empiler les sections.
function UI.PageBody(page, topPad)
    local scroll = vgui.Create("LimuleUIScroll", page)
    scroll:Dock(FILL)
    scroll:DockMargin(0, 0, S(4), 0)
    local canvas = vgui.Create("Panel", scroll)
    canvas:Dock(TOP)
    canvas:DockMargin(S(32), topPad and S(topPad) or 0, S(24), 0)
    -- Marge du bas dans la hauteur même : la zone qui défile ignore la marge de son contenu (collé au bas avant).
    canvas.PerformLayout = function(c)
        local h = 0
        for _, k in ipairs(c:GetChildren()) do
            if k:IsVisible() then
                local _, y = k:GetPos()
                h = math.max(h, y + k:GetTall())
            end
        end
        h = h + S(32)
        if c:GetTall() ~= h then c:SetTall(h) end
    end
    return canvas, scroll
end

-- Section : titre au-dessus, puis ce qu'on y met. Renvoie la section et son en-tête.
function UI.Section(parent, title, count, gapAfter)
    local sec = vgui.Create("Panel", parent)
    sec:Dock(TOP)
    sec:DockMargin(0, 0, 0, S(gapAfter or 28))
    sec.PerformLayout = function(s)
        local h = UI.VisibleHeight(s) -- sans les enfants masqués (recherche)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    local hdr = UI.SectionHeader(sec, title, count)
    return sec, hdr
end

-- === Racine (plein écran, assombrit le jeu) ===================================

local ROOT = {}

function ROOT:Init()
    self.limuleRoot = true
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    UI.Play(self, "open", 0.24)

    local win = vgui.Create("Panel", self)
    self.win = win
    local w = math.min(S(WIN_W), ScrW() - S(32))
    local h = math.min(S(WIN_H), ScrH() - S(32))
    win:SetSize(w, h)
    win.Paint = function(_, pw, ph)
        local C = UI.Colors
        -- Ombre douce : quelques rectangles de plus en plus larges et transparents.
        DisableClipping(true)
        for i = 1, 6 do
            local g = S(i * 4)
            UI.RoundRect(-g, -g + S(8), pw + g * 2, ph + g * 2, UI.R() + g, UI.Alpha(color_black, 18 - i * 2))
        end
        DisableClipping(false)
        UI.Box(0, 0, pw, ph, C.Bg, C.Line)
    end

    self.rail = vgui.Create("Panel", win)
    self.rail:Dock(LEFT)
    self.rail:SetWide(S(RAIL))
    self.rail.Paint = function(_, rw, rh)
        local C = UI.Colors
        -- Bord de 1 px (celui de la fenêtre à gauche, en haut, en bas ; la séparation à droite), coins gauches
        -- arrondis comme la fenêtre : des traits droits les laissaient carrés.
        UI.RoundRectEx(0, 0, rw, rh, UI.R(), C.Line, true, false, true, false)
        UI.RoundRectEx(1, 1, rw - 2, rh - 2, math.max(UI.R() - 1, 0), C.Surface1, true, false, true, false)
    end

    self.main = vgui.Create("Panel", win)
    self.main:Dock(FILL)
    self.main.PerformLayout = function(m, mw, mh)
        for _, p in ipairs(m:GetChildren()) do
            local _, y = p:GetPos()
            p:SetSize(mw, mh)
            p:SetPos(0, y)
        end
    end

    self.data = Limule.Dash.Relocalize()
    self:BuildRail()

    hook.Add("Limule.DashData", self, function(me, data) me:OnData(data) end)
    hook.Add("Limule.PermsChanged", self, function(me) me:BuildRail() end)
    hook.Add("Limule.LanguageChanged", self, function(me) me:OnLanguage() end)
    Limule.Dash.Request(true)
end

function ROOT:PerformLayout(w, h)
    local win = self.win
    local t = UI.Progress(self, self.closing and "close" or "open")
    if self.closing then t = 1 - t end
    win:SetPos(math.Round((w - win:GetWide()) / 2), math.Round((h - win:GetTall()) / 2 + (1 - t) * S(16)))
end

function ROOT:Think()
    local key = self.closing and "close" or "open"
    if UI.Playing(self, key) or not self.settled then
        self:InvalidateLayout(true)
        local t = UI.Progress(self, key)
        if self.closing then t = 1 - t end
        self.win:SetAlpha(255 * t)
        if not UI.Playing(self, key) then self.settled = true end
    end
    if self.closing and not UI.Playing(self, "close") then self:Remove() end
end

function ROOT:Paint(w, h)
    local t = UI.Progress(self, self.closing and "close" or "open")
    if self.closing then t = 1 - t end
    surface.SetDrawColor(5, 7, 8, 150 * t)
    surface.DrawRect(0, 0, w, h)
end

function ROOT:OnKeyCodePressed(code)
    if code == KEY_ESCAPE then self:Close() end
    -- Ctrl+F : recherche dans tout le menu (cl_find).
    if code == KEY_F and input.IsControlDown() then UI.OpenFind(self) end
end

--[[ Changements de config non enregistrés dans la page : « Quitter sans enregistrer ? » avant go(). Renvoie true si
     la question est posée (go() suivra seulement si l'admin confirme). ]]--
function ROOT:AskLeave(go)
    if self.leaveOk or not UI.UnsavedIn then return false end
    local eds = IsValid(self.page) and UI.UnsavedIn(self.page) or {}
    if #eds == 0 then return false end
    local n, names = 0, {}
    for _, ed in ipairs(eds) do
        n = n + ed:ChangeCount()
        names[#names + 1] = Limule.Text(ed.def.name) .. " (" .. ed:ChangeNames() .. ")"
    end
    UI.Confirm({
        kind = "warn", title = UI.T("config.leave_title"),
        text = UI.Plural("config.leave_text", n, { fields = table.concat(names, ", ") }),
        confirm = UI.T("config.leave_go"), cancel = UI.T("config.leave_stay"),
        onConfirm = function()
            if not IsValid(self) then return end
            self.leaveOk = true
            go()
            self.leaveOk = nil
        end,
    })
    return true
end

function ROOT:Close(instant)
    if self.closing then return end
    if not instant and self:AskLeave(function() self:Close() end) then return end
    if not instant then UI.Sound("close") end
    if instant then return self:Remove() end
    self.closing = true
    self.settled = false
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    UI.Play(self, "close", 0.16)
end

function ROOT:OnRemove()
    if UI.Menu == self then UI.Menu = nil end
end

-- === Rail =====================================================================

local function railButton(root, id, def)
    local b = vgui.Create("DButton", root.rail)
    b:SetText("")
    b:SetSize(S(44), S(44))
    b.pageId = id
    b.LimuleTip = function() return UI.T("nav." .. id) end
    b.LimuleTipSide = "right"
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local on = root.current == id or (id == "home" and root.current == "addon")
        local act = UI.Anim(s, "on", on and 1 or 0, 16)
        local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 18)
        if hov > 0 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface2, 255 * hov)) end
        if act > 0 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface3, 255 * act)) end
        local col = UI.LerpColor(UI.PC(s, "fg"), act, UI.LerpColor(UI.PC(s, "fg0"), hov, C.Text3, C.Text), C.AccentText)
        UI.DrawIcon(def.icon, w / 2, h / 2 + (s:IsDown() and 1 or 0), 22, col, on and "fill" or "regular")

        local n = def.badge and def.badge(root.data) or 0
        if n ~= s.lastBadge then
            if n > (s.lastBadge or 0) then UI.Play(s, "pop", 0.35) end
            s.lastBadge = n
        end
        if n > 0 then
            local pop = UI.Progress(s, "pop", UI.Ease.back)
            local font = UI.Font(11, 700)
            local txt = n > 9 and "9+" or tostring(n)
            local bw = math.max(S(18), UI.TextW(txt, font) + S(10))
            local bh = S(18)
            local sc = 0.4 + 0.6 * pop
            local rw, rh = math.Round(bw * sc), math.Round(bh * sc)
            local cx, cy = w - S(2) - bw / 2, S(4) + bh / 2
            local tint = def.badgeColor == "info" and C.Info or C.Warn
            UI.Pill(cx - rw / 2, cy - rh / 2, rw, rh, UI.Mix(C.Surface1, tint, 0.18))
            if pop > 0.6 then UI.TextMid(txt, font, cx, cy, tint, TEXT_ALIGN_CENTER) end
        end
        return true
    end
    b.DoClick = function()
        if root.current ~= id then UI.Sound("page") end
        root:Go(id)
    end
    b.OnCursorEntered = function() UI.Sound("hover") end
    return b
end

function ROOT:BuildRail()
    for _, k in ipairs(self.rail:GetChildren()) do k:Remove() end
    local staff = self.data and self.data.admin
    if staff == nil then staff = isStaff() end
    self.staff = staff

    -- Le pingouin (G2 de maquettes/limule_spin1.html) : fixe, un tour avec élan quand la souris arrive dessus.
    local logo = vgui.Create("Panel", self.rail)
    logo:SetSize(S(36), S(36))
    logo:SetPos(S(16), S(17))
    logo.LimuleTip = "LimuleLib " .. Limule.Version
    logo.LimuleTipSide = "right"
    logo.Paint = function(s, w, h)
        local hov = s:IsHovered()
        if hov and not s.wasHov and not UI.Playing(s, "spin") then UI.Play(s, "spin", 1.1) end
        s.wasHov = hov
        UI.DrawLogo(w / 2, h / 2, w, h, 360 * UI.Progress(s, "spin", UI.Ease.inOut))
    end

    local ids = {}
    for id, def in pairs(UI.Pages) do
        if def.icon and (staff or not def.staff) then ids[#ids + 1] = id end
    end
    table.sort(ids, function(a, b) return UI.Pages[a].order < UI.Pages[b].order end)

    -- Recherche dans tout le menu (G1) : loupe avant les pages, séparée par un trait.
    local find = vgui.Create("DButton", self.rail)
    find:SetText("")
    find:SetSize(S(44), S(44))
    find:SetPos(S(12), S(73))
    find.LimuleTip = function() return UI.T("search.tip") end
    find.LimuleTipSide = "right"
    find.Paint = function(s, w, h)
        local C = UI.Colors
        local on = IsValid(UI.Dialog) and UI.Dialog.limuleFind and not UI.Dialog.closing
        local act = UI.Anim(s, "on", on and 1 or 0, 16)
        local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 18)
        if hov > 0 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface2, 255 * hov)) end
        if act > 0 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface3, 255 * act)) end
        local col = UI.LerpColor(UI.PC(s, "fg"), math.max(act, hov), C.Text2, C.Text)
        UI.DrawIcon("magnifying-glass", w / 2, h / 2 + (s:IsDown() and 1 or 0), 21, col, "bold")
        return true
    end
    find.DoClick = function() UI.OpenFind(self) end
    find.OnCursorEntered = function() UI.Sound("hover") end
    local sep = vgui.Create("Panel", self.rail)
    sep:SetSize(S(28), 1)
    sep:SetPos(S(20), S(73 + 44 + 8))
    sep.Paint = function(_, w, h) UI.Rect(0, 0, w, h, UI.Colors.Line) end

    local y = S(73 + 44 + 17)
    for _, id in ipairs(ids) do
        local b = railButton(self, id, UI.Pages[id])
        b:SetPos(S(12), y)
        y = y + S(44 + 6)
    end

    local me = vgui.Create("AvatarImage", self.rail)
    me:SetSize(S(36), S(36))
    me:SetPos(S(16), self.win:GetTall() - S(16 + 36))
    me:SetPlayer(LocalPlayer(), 64)
    local hit = vgui.Create("Panel", me)
    hit:Dock(FILL)
    hit:SetCursor("hand")
    local function tip()
        local ply = LocalPlayer()
        local lang = UI.T("lang.tip", { name = UI.LangName(Limule.I18n.Current()) })
        return IsValid(ply) and (ply:Nick() .. " · " .. ply:GetUserGroup() .. " · " .. lang) or lang
    end
    hit.LimuleTip = tip
    hit.LimuleTipSide = "right"

    -- Langue (R3) : pastille du code au coin de l'avatar ; cliquer l'un ou l'autre ouvre la liste.
    local function openLang()
        UI.LangHintDone()
        if IsValid(self.langPop) then return self.langPop:Close() end
        self.langPop = UI.OpenLangPopover(me, "right", function() self.langPop = nil end)
    end
    hit.OnMousePressed = function(_, code) if code == MOUSE_LEFT then openLang() end end
    local badge = vgui.Create("Panel", self.rail)
    local mx, my = me:GetPos()
    badge:SetSize(S(40), S(26))
    badge:SetPos(mx + me:GetWide() + S(9) - S(31), my + me:GetTall() + S(4) - S(21))
    badge:SetCursor("hand")
    badge.LimuleTip = tip
    badge.LimuleTipSide = "right"
    badge.OnMousePressed = function(_, code) if code == MOUSE_LEFT then openLang() end end
    badge.Paint = function(s, w, h)
        local state = IsValid(self.langPop) and not self.langPop.closing and "open"
            or ((s:IsHovered() or hit:IsHovered()) and "hover" or "rest")
        UI.DrawLangBadge(s, math.floor(w / 2), math.floor(h / 2), state)
    end
    self.langBadge = badge
    -- Coins arrondis : on repeint les coins avec le fond du rail.
    hit.Paint = function(_, w, h)
        local c = UI.Colors.Surface1
        local r = math.floor(w / 2)
        surface.SetDrawColor(c.r, c.g, c.b, 255)
        for i = 0, r - 1 do
            local cut = r - math.floor(math.sqrt(r * r - (r - i - 0.5) ^ 2))
            surface.DrawRect(0, i, cut, 1) surface.DrawRect(w - cut, i, cut, 1)
            surface.DrawRect(0, h - 1 - i, cut, 1) surface.DrawRect(w - cut, h - 1 - i, cut, 1)
        end
    end

    -- La page ouverte n'est plus accessible (perm perdue) : retour à l'accueil.
    local cur = self.current and UI.Pages[self.current]
    if cur and cur.staff and not staff then self:Go("home") end

    -- Première ouverture (F3) : une bulle montre où changer de langue, jusqu'au premier clic.
    if UI.LangHintWanted() and not IsValid(UI.LangHintPanel) then
        local rx, ry = self.rail:GetPos()
        UI.LangHint(self.win, rx + self.rail:GetWide(), ry + my + me:GetTall() - S(4))
    end
end

-- === Pages ====================================================================

function ROOT:Go(id, arg, instant)
    local def = UI.Pages[id]
    if not def then return end
    if def.staff and not self.staff then id, def = "home", UI.Pages.home end
    if id == self.current and arg == self.currentArg and IsValid(self.page) then return end
    if self:AskLeave(function() self:Go(id, arg, instant) end) then return end

    local old = self.page
    if IsValid(old) then
        old.leaving = true
        UI.Play(old, "out", 0.1)
        timer.Simple(0.1, function() if IsValid(old) then old:Remove() end end)
    end

    local page = vgui.Create("Panel", self.main)
    page:SetSize(self.main:GetSize())
    page.id, page.arg, page.root = id, arg, self
    if not instant then UI.Play(page, "in", 0.24, IsValid(old) and 0.06 or 0) end
    page.Think = function(p)
        local t = p.leaving and (1 - UI.Progress(p, "out")) or UI.Progress(p, "in")
        -- Changement de langue : fondu du contenu (sortie, reconstruction, retour).
        local lang = p.langOut and (1 - UI.Progress(p, "langout")) or UI.Progress(p, "langin")
        if t * lang ~= p.lastA then
            p.lastA = t * lang
            p:SetAlpha(255 * t * lang)
        end
        if t ~= p.lastT then
            p.lastT = t
            local _, y = p:GetPos()
            local want = p.leaving and 0 or math.Round((1 - t) * S(10))
            if y ~= want then p:SetPos(0, want) end
        end
    end
    page:SetAlpha(instant and 255 or 0)
    self.page, self.current, self.currentArg = page, id, arg
    self:BuildPage()
end

-- (Re)construit la page courante ; fresh = animations d'entrée des cartes.
function ROOT:BuildPage(keepScroll)
    local page = self.page
    if not IsValid(page) then return end
    -- Les changements de config non enregistrés reviennent dans la page refaite (ED:Load les reprend).
    local keep = UI.KeepEdits and UI.KeepEdits(page)
    if keep then self.keepEdits = keep end
    for _, k in ipairs(page:GetChildren()) do k:Remove() end
    local def = UI.Pages[page.id]
    local ok = Limule.Try("menu page " .. page.id, def.Build, page, self, page.arg, keepScroll)
    if not ok then UI.Empty(page, "Error: see the console", "warning") end
    page:InvalidateLayout(true)
end

function ROOT:OnData(data)
    local first = self.data == nil
    local wasStaff = self.staff
    self.data = data
    if data.admin ~= wasStaff then self:BuildRail() end
    local page = self.page
    if IsValid(page) and not page.leaving then
        local def = UI.Pages[page.id]
        -- rebuildOnData : une page qui n'est pas « live » a demandé à se refaire (perm changée).
        if def.live or (first and def.needsData) or self.rebuildOnData then
            self.rebuildOnData = nil
            page.refreshing = not first
            self:BuildPage(true)
        end
    end
end

--[[ Langue changée (Préférences ou limule_lang) : tout se traduit chez le joueur, données du serveur comprises
     (Limule.Dash.Relocalize) ; la page s'efface et se refait aussitôt, sans attendre le serveur. ]]--
function ROOT:OnLanguage()
    if self.data then self.data = Limule.Dash.Relocalize() end
    self:BuildRail()
    local page = self.page
    if not IsValid(page) or page.leaving then return end
    page.langOut = true
    UI.Play(page, "langout", 0.12)
    timer.Simple(0.12, function()
        if not IsValid(page) or page.leaving or self.page ~= page then return end
        page.langOut = nil
        page.refreshing = true
        self:BuildPage(true)
        UI.Play(page, "langin", 0.14)
        UI.Sound("lang")
    end)
end

vgui.Register("LimuleUIMenuRoot", ROOT, "EditablePanel")

-- === Ouverture ================================================================

function UI.OpenMenu(pageId, arg)
    if IsValid(UI.Menu) and not UI.Menu.closing then
        UI.Menu:Go(pageId or "home", arg)
        return UI.Menu
    end
    local root = vgui.Create("LimuleUIMenuRoot")
    UI.Menu = root
    UI.Sound("open")
    root:MakePopup()
    root:SetKeyboardInputEnabled(true)
    root:Go(pageId or "home", arg, true)
    return root
end

function UI.OpenAddon(id, sub)
    return UI.OpenMenu("addon", { id = id, sub = sub })
end

function UI.CloseMenu(instant)
    if IsValid(UI.Menu) then UI.Menu:Close(instant) end
end

-- Échap ferme le menu au lieu d'ouvrir le menu de GMod.
hook.Add("OnPauseMenuShow", "Limule.UI.Menu", function()
    -- Une fenêtre ouverte par-dessus (UI.OpenDialog) se ferme d'abord.
    if IsValid(UI.Dialog) and not UI.Dialog.closing then
        UI.Dialog:Close()
        return false
    end
    if IsValid(UI.Menu) and not UI.Menu.closing then
        UI.Menu:Close()
        return false
    end
end)

-- Échelle ou thème changé : on rouvre à la même page, sans animation.
local function reopen()
    local m = UI.Menu
    if not IsValid(m) or m.closing then return end
    local id, arg = m.current, m.currentArg
    local keep = UI.KeepEdits and UI.KeepEdits(m) -- changements non enregistrés : repris par le menu rouvert
    m:Remove()
    local root = UI.OpenMenu(id, arg)
    root.keepEdits = keep
    UI.AnimSet(root, "t:open", nil)
end
hook.Add("Limule.UI.ScaleChanged", "Limule.UI.Menu", reopen)
hook.Add("Limule.UI.ThemeChanged", "Limule.UI.Menu", reopen)

-- Menu C (bureau de Sandbox) : une icône LimuleLib.
list.Set("DesktopWindows", "LimuleLib", {
    title = "LimuleLib",
    icon = "icon64/tool.png",
    width = 1, height = 1, onewindow = true,
    init = function(_, window)
        window:Remove()
        UI.OpenMenu()
    end,
})

