-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_page_addon.lua
--[[ Page d'un addon : Aperçu, Configuration, Préférences, Diagnostic, Historique.
     Les onglets sont créés au premier affichage puis gardés : des changements non enregistrés
     dans la config survivent à un passage par un autre onglet. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
UI.Pages = UI.Pages or {}

-- === Onglets (soulignement qui glisse) =======================================

local TABS = {}

function TABS:Init()
    self:SetTall(S(40))
    self.buttons = {}
end

function TABS:SetTabs(list, current)
    for _, b in ipairs(self.buttons) do b:Remove() end
    self.buttons = {}
    local font = UI.Font(14, 600)
    for i, t in ipairs(list) do
        local b = vgui.Create("DButton", self)
        b:SetText("")
        b.tab = t
        b:SetSize(UI.TextW(t.label, font) + S(24), S(40))
        b.Paint = function(s, w, h)
            local on = self.current == t.id
            local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 18)
            local col = UI.LerpColor(UI.PC(s, "c"), on and 1 or hov, UI.Colors.Text2, UI.Colors.Text)
            UI.TextMid(t.label, font, w / 2, h / 2, col, TEXT_ALIGN_CENTER)
            return true
        end
        b.DoClick = function() self:Select(t.id) end
        self.buttons[i] = b
    end
    self.current = current
    self:InvalidateLayout(true)
end

function TABS:Select(id)
    if self.current == id then return end
    UI.Sound("tab")
    self.current = id
    if self.OnSelect then self:OnSelect(id) end
end

function TABS:PerformLayout()
    local x = S(32) - S(12)
    for _, b in ipairs(self.buttons) do
        b:SetPos(x, 0)
        x = x + b:GetWide() + S(4)
    end
end

function TABS:Paint(w, h)
    local C = UI.Colors
    UI.Rect(0, h - 1, w, 1, C.Line)
    for _, b in ipairs(self.buttons) do
        if b.tab.id == self.current then
            local bx = b:GetPos()
            local x = UI.Anim(self, "x", bx + S(8), 16)
            local bw = UI.Anim(self, "w", b:GetWide() - S(16), 16)
            UI.RoundRect(math.Round(x), h - 2, math.Round(bw), 2, 1, C.Accent)
        end
    end
end

vgui.Register("LimuleUITabs", TABS, "Panel")

-- === Contenu des onglets ======================================================

local function factRow(parent, label, value, mono)
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:SetTall(S(44))
    row.Paint = function(_, w, h)
        draw.SimpleText(label, UI.Font(13, 500), S(16), h / 2, UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local font = mono and UI.Font(13, 400, { mono = true }) or UI.Font(13, 600)
        UI.DrawFit(row, tostring(value), font, w - S(16), h / 2, w * 0.6, UI.Colors.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

local LEVEL_KEY = { user = "addon.everyone", admin = "perm.admins", superadmin = "perm.superadmins" }
local function levelText(min) return LEVEL_KEY[min] and UI.T(LEVEL_KEY[min]) or tostring(min) end

-- Changer un rang (éditeur sans admin mod) : le serveur vérifie tout, la page se refait à sa réponse.
local function sendPerm(name, min)
    Limule.Net.SendToServer("limule.perm.set", { name = name, min = min })
end

Limule.Net.Receive("limule.perm.result", function(data)
    if data.ok then
        Limule.Notify.Show(UI.T("perm.saved", { perm = data.name }), Limule.NOTIFY.SUCCESS, 3)
    else
        Limule.Notify.Show(UI.T("perm.err_" .. (data.msg ~= "" and data.msg or "no_right")), Limule.NOTIFY.ERROR, 5)
    end
    -- Nouvel instantané : la page de l'addon (pas « live ») se reconstruira à son arrivée.
    if IsValid(UI.Menu) then UI.Menu.rebuildOnData = true end
    Limule.Dash.Request(true)
end)

--[[ Permission : son nom, sa description dessous, le rang à droite. Éditeur ouvert (pas d'admin mod, superadmin,
     perm qui n'est pas de la lib) : une liste pour changer le rang, et un bouton pour revenir à celui de l'addon.
     Donner une perm à tout le monde passe par une bulle attention. ]]--
local function permRow(parent, p, lib)
    local desc = p.desc ~= p.name and p.desc or nil
    local editable = lib and lib.permEdit and not p.locked
    if not desc and not editable then
        return factRow(parent, p.name, levelText(p.min) .. (p.over and (" · " .. UI.T("perm.changed")) or ""))
    end
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:SetTall(S(56))

    local sel, reset
    if editable then
        sel = vgui.Create("LimuleUISelect", row)
        sel:SetOptions({ { value = "user", label = levelText("user") }, { value = "admin", label = levelText("admin") },
            { value = "superadmin", label = levelText("superadmin") } })
        sel:SetValue(p.min)
        sel:SetSize(S(150), S(34))
        sel.OnSelect = function(s, v)
            if v ~= "user" then return sendPerm(p.name, v) end
            UI.Confirm({
                kind = "warn", anchor = s,
                title = UI.T("perm.everyone_title", { perm = p.name }),
                text = (desc and (desc .. " ") or "") .. UI.T("perm.everyone_text"),
                note = UI.T("perm.everyone_note"), noteIcon = "users-three", confirm = UI.T("perm.everyone_go"),
                onConfirm = function() sendPerm(p.name, "user") end,
                onCancel = function() if IsValid(s) then s:SetValue(p.min) end end,
            })
        end
        if p.over then
            reset = vgui.Create("LimuleUIIconButton", row)
            reset:SetIcon("arrow-counter-clockwise", 16)
            reset:SetSize(S(30), S(30))
            reset:SetTip(UI.T("perm.reset", { level = levelText(p.default) }))
            reset.DoClick = function() sendPerm(p.name, "") end
        end
        row.PerformLayout = function(_, w, h)
            sel:SetPos(w - S(16) - sel:GetWide(), math.Round((h - sel:GetTall()) / 2))
            if reset then reset:SetPos(w - S(16) - sel:GetWide() - S(6) - reset:GetWide(), math.Round((h - reset:GetTall()) / 2)) end
        end
    end

    row.Paint = function(_, w, h)
        local C = UI.Colors
        local right = editable and (S(16) + S(150) + (reset and S(36) or 0) + S(12)) or S(16) + S(120)
        local maxW = math.min(w * 0.6, w - right - S(16))
        UI.DrawFit(row, p.name, UI.Font(13, 400, { mono = true }), S(16), h / 2 - (desc and S(9) or 0), maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if p.over then
            local nx = S(16) + math.min(UI.TextW(p.name, UI.Font(13, 400, { mono = true })), maxW) + S(8)
            draw.SimpleText(UI.T("perm.changed"), UI.Font(11, 600), nx, h / 2 - (desc and S(9) or 0), C.Warn, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        if desc then UI.DrawFit(row, desc, UI.Font(12, 500), S(16), h / 2 + S(10), maxW, C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        if not editable then
            draw.SimpleText(levelText(p.min), UI.Font(13, 600), w - S(16), h / 2, C.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

-- Où se règlent les perms : l'admin mod, ou ici sans admin mod (superadmins), ou seulement par un superadmin.
local function permHint(parent, lib)
    local key, vars, icon
    if lib.permSource then
        key, vars, icon = lib.permSource == "CAMI" and "perm.where_cami" or "perm.where_mod", { mod = lib.permSource }, "shield-check"
    elseif lib.permEdit then
        key, icon = "perm.where_here", "pencil-simple"
    else
        key, icon = "perm.where_super", "lock-simple"
    end
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row.noSeparator = true
    local text = UI.T(key, vars)
    -- Admin mod arrivé après des réglages faits ici : ils sont gardés de côté, on le dit.
    if lib.permSource and (lib.permShelved or 0) > 0 then
        text = text .. " " .. UI.Plural("perm.shelved", lib.permShelved, { mod = lib.permSource == "CAMI" and UI.T("perm.your_mod") or lib.permSource })
    end
    local font = UI.Font(12, 500)
    row.PerformLayout = function(s, w)
        s.lines = UI.Wrap(text, font, w - S(16) - S(38))
        local h = #s.lines * (UI.LineH(font) + S(2)) + S(22)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    row.Paint = function(s, w, h)
        local C = UI.Colors
        UI.DrawIcon(icon, S(24), S(11) + UI.LineH(font) / 2, 14, C.Text3)
        local y = S(11)
        for _, l in ipairs(s.lines or {}) do
            draw.SimpleText(l, font, S(38), y, C.Text3)
            y = y + UI.LineH(font) + S(2)
        end
    end
end

local function buildOverview(parent, root, e, addon)
    local data = root.data
    local body = UI.PageBody(parent, 24)
    local info = e and UI.AddonInfo(data, e) or {}

    if info.update then
        local hero = vgui.Create("LimuleUIHero", body)
        hero:Dock(TOP)
        hero:DockMargin(0, 0, 0, S(28))
        hero:SetItems({ {
            key = "update", kind = "addon", glyph = "arrow-circle-up", tag = UI.T("addon.update_tag"),
            title = UI.T("addon.update_title", { name = e.name, version = info.update }),
            text = "", action = UI.T("addon.see_notes"), onClick = function() root:Go("updates") end,
        } })
    end

    local grid = vgui.Create("LimuleUIGrid", body)
    grid:Dock(TOP)
    grid:SetColumns(2)

    local about = vgui.Create("Panel", grid)
    about.limuleStretch = false
    about.PerformLayout = function(s) s:SizeToChildren(false, true) end
    UI.SectionHeader(about, UI.T("addon.about"))
    local surf = vgui.Create("LimuleUISurface", about)
    surf:Dock(TOP)
    local desc = (e and e.desc) or (addon and Limule.Text(addon.desc))
    if desc then
        local d = vgui.Create("Panel", surf)
        d:Dock(TOP)
        local txt = vgui.Create("LimuleUIText", d)
        txt:Dock(TOP)
        txt:DockMargin(S(16), S(14), S(16), S(14))
        txt:SetText(desc)
        -- Marges du texte comprises (SizeToChildren oublie celle du bas : le texte touchait le trait).
        d.PerformLayout = function(s)
            local h = UI.VisibleHeight(s)
            if s:GetTall() ~= h then s:SetTall(h) end
        end
    end
    factRow(surf, UI.T("addon.id"), e and e.id or addon.id, true)
    local requires = (e and e.requires) or (addon and addon.requires)
    if requires then factRow(surf, UI.T("addon.requires"), UI.T("addon.requires_v", { v = requires }), true) end
    if e and e.loadMs then factRow(surf, UI.T("addon.load_time"), e.loadMs .. " ms", true) end
    local author = (e and e.author) or (addon and addon.author)
    if author then factRow(surf, UI.T("addon.author"), author) end
    if info.checksTotal and info.checksTotal > 0 then
        factRow(surf, UI.T("addon.diag"), info.checksOk .. " / " .. info.checksTotal, true)
    end

    local perms = e and e.perms or {}
    if #perms > 0 then
        local box = vgui.Create("Panel", grid)
        box.limuleStretch = false
        box.PerformLayout = function(s) s:SizeToChildren(false, true) end
        UI.SectionHeader(box, UI.T("addon.perms"), #perms)
        local ps = vgui.Create("LimuleUISurface", box)
        ps:Dock(TOP)
        local lib = data and data.lib or {}
        for _, p in ipairs(perms) do
            permRow(ps, p, lib)
        end
        permHint(ps, lib)
    end
end

local function buildDiag(parent, root, e)
    local data = root.data
    local body = UI.PageBody(parent, 24)
    local list = {}
    for _, c in ipairs(data and data.health and data.health.checks or {}) do
        if c.addon == e.id then list[#list + 1] = c end
    end
    if #list == 0 then return UI.Empty(body, UI.T("addon.no_diag"), "stethoscope") end
    local surf = vgui.Create("LimuleUISurface", body)
    surf:Dock(TOP)
    for _, c in ipairs(list) do
        local row = vgui.Create("Panel", surf)
        row:Dock(TOP)
        row:SetTall(S(c.detail and 58 or 44))
        local icon = (c.level == "ok" and "check-circle") or (c.level == "info" and "info") or "warning-circle"
        local col = (c.level == "ok" and UI.Colors.Ok) or (c.level == "info" and UI.Colors.Info) or (c.level == "warn" and UI.Colors.Warn) or UI.Colors.Bad
        row.Paint = function(_, w, h)
            UI.DrawIcon(icon, S(26), S(22), 16, col, "fill")
            UI.DrawFit(row, c.title, UI.Font(13, 600), S(46), S(22), w - S(62), UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if c.detail then
                UI.DrawFit(row, c.detail, UI.Font(12, 500), S(46), S(42), w - S(62), UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end
end

local function buildHistory(parent, id)
    local body = UI.PageBody(parent, 24)
    local wait = UI.Loading(body)
    local def = Limule.Config.List[id]
    Limule.Dash.History(id, function(rows)
        if not IsValid(body) then return end
        wait:Remove()
        if #rows == 0 then return UI.Empty(body, UI.T("addon.no_history"), "clock-counter-clockwise") end
        local surf = vgui.Create("LimuleUISurface", body)
        surf:Dock(TOP)
        local head = vgui.Create("Panel", surf)
        head:Dock(TOP)
        head:SetTall(S(38))
        local cols = { UI.T("addon.when"), UI.T("addon.who"), UI.T("addon.field"), UI.T("addon.change") }
        local colX = { 0, 120, 250, 440 }
        head.Paint = function(_, _, h)
            for i, c in ipairs(cols) do
                draw.SimpleText(c, UI.Font(12, 600), S(16) + S(colX[i]), h / 2, UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        for _, r in ipairs(rows) do
            local f = def and def.byKey[r.k]
            local row = vgui.Create("Panel", surf)
            row:Dock(TOP)
            row:SetTall(S(42))
            local old, new = UI.HistoryValue(r.old or ""), UI.HistoryValue(r.new or "")
            local secret = r.old == "***"
            row.Paint = function(_, w, h)
                local Cc = UI.Colors
                local mono = UI.Font(12, 400, { mono = true })
                draw.SimpleText(UI.When(r.at), mono, S(16), h / 2, Cc.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                UI.DrawFit(row, r.who or "?", UI.Font(13, 600), S(16) + S(120), h / 2, S(120), Cc.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                UI.DrawFit(row, f and Limule.Text(f.name) or r.k, UI.Font(13, 500), S(16) + S(250), h / 2, S(180), Cc.Text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local x = S(16) + S(440)
                local maxW = w - x - S(16)
                if secret then
                    draw.SimpleText(new, mono, x, h / 2, Cc.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                else
                    local o = UI.Ellipsis(old, mono, maxW * 0.45)
                    local ow = UI.TextW(o .. " → ", mono)
                    draw.SimpleText(o .. " → ", mono, x, h / 2, Cc.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    if o ~= old then UI.TipZone(row, x, 0, UI.TextW(o, mono), h, old) end
                    UI.DrawFit(row, new, mono, x + ow, h / 2, maxW - ow, Cc.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end
    end)
end

-- === Page =====================================================================

UI.Pages.addon = {
    order = 99, live = false,
    Build = function(page, root, arg)
        arg = arg or {}
        local id = arg.id
        local data = root.data
        local e
        for _, a in ipairs(data and data.addons or {}) do if a.id == id then e = a end end
        local addon = Limule.Addons[id]
        -- LimuleLib elle-même : sa config (commandes, mises à jour, nouveautés) et ses vérifications.
        if not e and id == "limule" then
            e = { id = "limule", name = "LimuleLib", version = Limule.Version, state = "loaded", desc = UI.T("addon.lib_desc"),
                  author = "Limule" }
        end
        if not e and not addon then return root:Go("home") end
        local name = e and e.name or Limule.Text(addon.label)
        local version = e and e.version or addon.version
        local state = e and e.state or (addon and addon.state) or "loaded"

        UI.PageTop(page, root, {
            title = name,
            crumb = { label = root.staff and UI.T("addon.back") or UI.T("nav.home"), onClick = function() root:Go("home") end },
            after = function(x, y)
                local mono = UI.Font(14, 400, { mono = true })
                draw.SimpleText(version, mono, x, y + S(2), UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if root.staff then
                    local level = (state == "failed" and "bad") or (state == "incompatible" and "warn") or "ok"
                    UI.DrawState(UI.T(state == "loaded" and "state.ok" or ("state." .. state)), x + UI.TextW(version, mono) + S(14), y + S(2), level)
                end
            end,
        })

        local def = Limule.Config.List[id]
        local canConfig = def and Limule.Perm.Has(LocalPlayer(), def.perm)
        local tabs = { { id = "overview", label = UI.T("addon.overview") } }
        if canConfig then tabs[#tabs + 1] = { id = "config", label = UI.T("addon.config") } end
        local settings = Limule.Settings.List[id]
        if settings and #settings > 0 then tabs[#tabs + 1] = { id = "prefs", label = UI.T("addon.prefs") } end
        if root.staff and e then tabs[#tabs + 1] = { id = "diag", label = UI.T("addon.diag") } end
        if canConfig then tabs[#tabs + 1] = { id = "history", label = UI.T("addon.history") } end

        local current = arg.sub
        local valid = false
        for _, t in ipairs(tabs) do if t.id == current then valid = true end end
        if not valid then current = (not root.staff and canConfig) and "config" or "overview" end

        local bar = vgui.Create("LimuleUITabs", page)
        bar:Dock(TOP)
        bar:SetTabs(tabs, current)

        local holder = vgui.Create("Panel", page)
        holder:Dock(FILL)
        local panels = {}
        local function show(tabId)
            for tid, p in pairs(panels) do
                if tid ~= tabId and p:IsVisible() then p:SetVisible(false) end
            end
            local p = panels[tabId]
            -- L'historique se recharge à chaque passage (un enregistrement a pu avoir lieu).
            if p and tabId == "history" then p:Remove() p = nil end
            if not p then
                p = vgui.Create("Panel", holder)
                p:Dock(FILL)
                panels[tabId] = p
                if tabId == "overview" then buildOverview(p, root, e, addon)
                elseif tabId == "config" then
                    local ed = vgui.Create("LimuleUIConfigEditor", p)
                    ed:Dock(FILL)
                    -- Venu de la recherche du menu : l'éditeur s'ouvre filtré sur ce réglage (appliqué au chargement).
                    if arg.search then ed.searchBox:SetValue(arg.search) arg.search = nil end
                    ed:Load(id)
                elseif tabId == "prefs" then
                    local body = UI.PageBody(p, 24)
                    UI.AddonSettings(body, id)
                elseif tabId == "diag" then buildDiag(p, root, e)
                elseif tabId == "history" then buildHistory(p, id) end
            end
            p:SetVisible(true)
            UI.Play(p, "in", 0.2)
            p.Think = function(s) s:SetAlpha(255 * UI.Progress(s, "in")) end
            page.arg.sub = tabId
        end
        page.arg = arg
        bar.OnSelect = function(_, tabId) show(tabId) end
        show(current)
    end,
}

