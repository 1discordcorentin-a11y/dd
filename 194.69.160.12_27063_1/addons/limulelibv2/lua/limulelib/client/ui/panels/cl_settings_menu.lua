-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_settings_menu.lua
--[[ LimuleLib v2 — menu de réglages in-game (limule_menu / LimuleLib.UI.OpenSettings).
     Navigation par onglets (gauche) : un onglet "LimuleLib" (système) + un onglet
     par module. Chaque onglet module affiche ses infos, ses réglages (catégorie
     LimuleLib.Settings de même id) et son activation (admin). CLIENT. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

local SYSTEM_ID = "__system__"
local serverData -- dernier payload "Modules" reçu du serveur

local function SW(v) return LimuleLib.UI.ScaleW(v) end
local function SH(v) return LimuleLib.UI.ScaleH(v) end

local function blend(a, b, t)
    return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255))
end

net.Receive("LimuleLib.Modules.Sync", function()
    serverData = LimuleLib.JSON.Decode(net.ReadString(), {})
    local f = LimuleLib.UI._SettingsFrame
    if IsValid(f) and f.OnServerData then f.OnServerData() end
end)

local function requestModules()
    net.Start("LimuleLib.Modules.Sync")
    net.SendToServer()
end

local function serverInfo(id)
    if not serverData then return nil end
    for _, m in ipairs(serverData.modules or {}) do
        if m.id == id then return m end
    end
end

local LOCK_ICON = utf8.char(0xf023)
surface.CreateFont("LimuleLib_Settings_Lock", {
    font = "Font Awesome 6 Free Solid",
    size = LimuleLib.UI.ScaleH(15),
    weight = 900,
    extended = true,
})

-- Cases à cocher (lecture seule) pour la liste des addons compatibles détectés.
local CHECK_ON  = utf8.char(0xf14a) -- square-check (coché)
local CHECK_OFF = utf8.char(0xf0c8) -- square (non coché)
surface.CreateFont("LimuleLib_Integration_Check", {
    font = "Font Awesome 6 Free Solid",
    size = LimuleLib.UI.ScaleH(18),
    weight = 900,
    extended = true,
})

-- Badge d'état d'un module : texte + couleur (lu en live).
local function statusOf(info, mod)
    if info and info.disabled then return "DESACTIVE", LimuleLib.UI.Colors.Danger end
    if (info and info.loaded) or (not info and mod and mod.Loaded) then return "CHARGE", LimuleLib.UI.Colors.Success end
    return "NON CHARGE", LimuleLib.UI.Colors.Warning
end

-- Liste triée des modules découverts (client).
local function moduleList()
    local out = {}
    for id, mod in pairs((LimuleLib.Module and LimuleLib.Module.Discovered) or {}) do
        out[#out + 1] = { id = id, mod = mod }
    end
    table.sort(out, function(a, b) return (a.mod.Name or a.id) < (b.mod.Name or b.id) end)
    return out
end

-- Interrupteur on/off animé : fourni par le toolkit (cl_widgets).
local makeToggle = LimuleLib.UI.CreateToggle

-- Ligne "label .......... contrôle" (contrôle docké à droite), avec survol.
local function addRow(parent, labelText, control)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:SetTall(SH(52))
    row:DockMargin(0, 0, 0, SH(8))
    row.Hover = 0
    row.Paint = function(s, w, h)
        s.Hover = LimuleLib.UI.Lerp(s.Hover, s:IsHovered() and 1 or 0, 12)
        draw.RoundedBox(SH(4), 0, 0, w, h, blend(LimuleLib.UI.Colors.Panel, LimuleLib.UI.Colors.Button, s.Hover * 0.6))
        draw.SimpleText(labelText, "LimuleLib_Font_Subtitle", SW(14), h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    if IsValid(control) then
        control:SetParent(row)
        control:Dock(RIGHT)
        control:DockMargin(0, SH(9), SW(12), SH(9))
    end
    return row
end

-- Ligne info "label .......... valeur".
local function addInfoRow(parent, label, value)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:SetTall(SH(46))
    row:DockMargin(0, 0, 0, SH(8))
    row.Paint = function(s, w, h)
        draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel)
        draw.SimpleText(label, "LimuleLib_Font_Subtitle", SW(14), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local v = isfunction(value) and value() or value
        draw.SimpleText(tostring(v), "LimuleLib_Font_Subtitle", w - SW(14), h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return row
end

local function clearScroll(scroll)
    for _, c in ipairs(scroll:GetCanvas():GetChildren()) do c:Remove() end
end

-- Rend les options d'une catégorie de réglages dans le parent p.
local function buildOptions(p, cat)
    if not cat or #cat.options == 0 then
        local lbl = LimuleLib.UI.CreateLabel(p, "Aucun réglage pour ce module.", "LimuleLib_Font_Subtitle", LimuleLib.UI.Colors.TextDim)
        lbl:Dock(TOP)
        lbl:DockMargin(SW(4), SH(6), 0, 0)
        return
    end
    for _, opt in ipairs(cat.options) do
        local ty = opt.type
        if ty == "bool" then
            local tog = makeToggle(p,
                function() return LimuleLib.Settings.Get(cat.id, opt.key) end,
                function(v) LimuleLib.Settings.Set(cat.id, opt.key, v) end)
            addRow(p, opt.name or opt.key, tog)
        elseif ty == "choice" then
            local combo = LimuleLib.UI.CreateChoiceBox(p, opt,
                LimuleLib.Settings.Get(cat.id, opt.key),
                function(value) LimuleLib.Settings.Set(cat.id, opt.key, value) end)
            combo:SetWide(SW(180))
            addRow(p, opt.name or opt.key, combo)
        else -- int / float
            local sl = LimuleLib.UI.CreateSlider(p, opt.min or 0, opt.max or 100, opt.name or opt.key)
            sl:Dock(TOP)
            sl:DockMargin(SW(2), 0, SW(2), SH(10))
            sl:SetDecimals(opt.decimals or (ty == "float" and 2 or 0))
            sl:SetValue(LimuleLib.Settings.Get(cat.id, opt.key) or opt.default or 0)
            sl.OnValueChanged = function(_, v) LimuleLib.Settings.Set(cat.id, opt.key, v) end
        end
    end
end

-- Onglet "LimuleLib" (système) : état de la lib + gestion (activation) des modules.
local function buildSystem(p)
    addInfoRow(p, "Version", function() return "v" .. ((serverData and serverData.version) or LimuleLib.Version or "?") end)
    addInfoRow(p, "Base de données", function() return serverData and string.upper(serverData.backend or "?") or "?" end)
    addInfoRow(p, "Modules", function()
        if serverData and serverData.modules then
            local total, on = #serverData.modules, 0
            for _, m in ipairs(serverData.modules) do if not m.disabled then on = on + 1 end end
            return total .. " (" .. on .. " activé" .. (on > 1 and "s" or "") .. ")"
        end
        return tostring(table.Count(LimuleLib.Module.Discovered or {}))
    end)

    local hdr = LimuleLib.UI.CreateLabel(p, "MODULES", "LimuleLib_Font_Subtitle_Small", LimuleLib.UI.Colors.TextMuted)
    hdr:Dock(TOP)
    hdr:DockMargin(SW(4), SH(16), 0, SH(6))

    local canManage = LocalPlayer():IsAdmin()
    for _, e in ipairs(moduleList()) do
        local id, mod = e.id, e.mod
        local row = vgui.Create("DPanel", p)
        row:Dock(TOP)
        row:SetTall(SH(52))
        row:DockMargin(0, 0, 0, SH(8))
        row.Paint = function(s, w, h)
            local info = serverInfo(id)
            draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel)
            local nameMax = w - SW(14) - (canManage and SW(170) or SW(96))
            LimuleLib.UI.DrawTruncated(s, LimuleLib.UI.Upper(mod.Name or id), "LimuleLib_Font_Subtitle", SW(14), h / 2, nameMax, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, s:IsHovered())
            local badge, bcol = statusOf(info, mod)
            draw.SimpleText(badge, "LimuleLib_Font_Tiny", w - (canManage and SW(80) or SW(14)), h / 2, bcol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        if canManage then
            local tog = makeToggle(row,
                function() local i = serverInfo(id); return not (i and i.disabled) end,
                function(enabled)
                    net.Start("LimuleLib.Modules.Toggle")
                        net.WriteString(id)
                        net.WriteBool(not enabled)
                    net.SendToServer()
                end)
            tog:Dock(RIGHT)
            tog:DockMargin(0, SH(9), SW(12), SH(9))
        end

        -- "?" d'aide à gauche du badge quand le réglage n'est PAS appliqué en direct
        -- (réglage ≠ runtime) → effectif au prochain redémarrage. Texte adapté au sens.
        local nudge = LimuleLib.UI.CreateHelp(row, "", "Au prochain redémarrage", SH(18))
        nudge:SetVisible(false)
        -- Piloté par le Think de la LIGNE (toujours visible) : un panel caché ne reçoit
        -- pas Think, donc si on le pilotait depuis le "?" il resterait masqué à jamais.
        row.Think = function()
            local info = serverInfo(id)
            local willLoad   = info and (not info.disabled) and info.loaded ~= true -- activé mais pas monté
            local willUnload = info and info.disabled and info.loaded == true        -- désactivé mais tourne encore
            if not (willLoad or willUnload) then nudge:SetVisible(false) return end
            nudge:SetVisible(true)
            if willLoad then
                nudge.HelpTitle = "Pas encore chargé"
                nudge.HelpText  = "Module activé mais pas encore monté. Il sera chargé au prochain redémarrage du serveur."
            else
                nudge.HelpTitle = "Désactivation en attente"
                nudge.HelpText  = "Module désactivé mais encore en cours d'exécution. Il sera réellement déchargé au prochain redémarrage du serveur."
            end
            local badge = statusOf(info, mod)
            surface.SetFont("LimuleLib_Font_Tiny")
            local bw = surface.GetTextSize(badge)
            local anchorX = row:GetWide() - (canManage and SW(80) or SW(14))
            nudge:SetPos(anchorX - bw - SW(8) - nudge:GetWide(), (row:GetTall() - nudge:GetTall()) / 2)
        end
    end

    -- Addons tiers compatibles (détection auto, lecture seule).
    if LimuleLib.Integrations and #LimuleLib.Integrations > 0 then
        local ih = LimuleLib.UI.CreateLabel(p, "ADDONS COMPATIBLES", "LimuleLib_Font_Subtitle_Small", LimuleLib.UI.Colors.TextMuted)
        ih:Dock(TOP)
        ih:DockMargin(SW(4), SH(16), 0, SH(6))
        for _, it in ipairs(LimuleLib.Integrations) do
            local success, res = pcall(it.detect)
            local ok = success and res == true
            local row = vgui.Create("DPanel", p)
            row:Dock(TOP)
            row:SetTall(SH(40))
            row:DockMargin(0, 0, 0, SH(6))
            row.Paint = function(s, w, h)
                draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel)
                draw.SimpleText(it.name, "LimuleLib_Font_Subtitle", SW(14), h / 2,
                    ok and LimuleLib.UI.Colors.Text or LimuleLib.UI.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(ok and CHECK_ON or CHECK_OFF, "LimuleLib_Integration_Check", w - SW(14), h / 2,
                    ok and LimuleLib.UI.Colors.Success or LimuleLib.UI.Colors.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end
end

-- En-tête d'un onglet module (infos + badge ; l'activation est dans l'onglet LimuleLib).
local function buildModuleHeader(p, mod, id)
    local head = vgui.Create("DPanel", p)
    head:Dock(TOP)
    head:SetTall(SH(96))
    head:DockMargin(0, 0, 0, SH(10))
    head.Paint = function(s, w, h)
        local info = serverInfo(id) -- lu en live (pas de rebuild → le toggle anime)
        draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark)
        LimuleLib.UI.DrawTruncated(s, LimuleLib.UI.Upper(mod.Name or id), "LimuleLib_Font_Title_Small", SW(16), SH(12), w - SW(16) - SW(120), LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, s:IsHovered())
        local meta = "v" .. (mod.Version or "") .. ((mod.Author and mod.Author ~= "") and ("   -   " .. mod.Author) or "")
        draw.SimpleText(meta, "LimuleLib_Font_Tiny", SW(16), SH(46), LimuleLib.UI.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if mod.Description and mod.Description ~= "" then
            LimuleLib.UI.DrawTruncated(s, mod.Description, "LimuleLib_Font_Subtitle_Small", SW(16), h - SH(12), w - SW(32), LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, s:IsHovered())
        end

        local badge, bcol = statusOf(info, mod)
        draw.SimpleText(badge, "LimuleLib_Font_Tiny", w - SW(14), SH(14), bcol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end
end

-- Bouton "Configurer" (admin) si une config serveur LimuleLib.ServerConfig existe
-- pour cet id. Retourne true si ajouté.
local function maybeConfigButton(p, id)
    local configs = LimuleLib.ServerConfig and LimuleLib.ServerConfig.GetAll() or {}
    local cdef = configs[id]
    if not id or not cdef or not LocalPlayer():IsSuperAdmin() then return false end

    local row = vgui.Create("DPanel", p)
    row:Dock(TOP)
    row:SetTall(SH(52))
    row:DockMargin(0, SH(8), 0, SH(2))
    row.Paint = function(s, w, h)
        draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel)
        draw.SimpleText(LimuleLib.UI.Upper(cdef.name or id), "LimuleLib_Font_Subtitle", SW(14), h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local btn = LimuleLib.UI.CreateButton(row, "CONFIGURER", function() LimuleLib.UI.OpenConfigEditor(id) end)
    btn:Dock(RIGHT)
    btn:DockMargin(0, SH(9), SW(12), SH(9))
    btn:SetWide(SW(160))
    return true
end

-- En-tête simple (nom + sous-titre), jamais de bouton. Base des en-têtes des onglets
-- qui ne sont pas des modules (config serveur, réglages client).
local function plainHeader(p, name, subtitle)
    local head = vgui.Create("DPanel", p)
    head:Dock(TOP)
    head:SetTall(SH(72))
    head:DockMargin(0, 0, 0, SH(10))
    head.Paint = function(s, w, h)
        draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark)
        LimuleLib.UI.DrawTruncated(s, LimuleLib.UI.Upper(name or ""), "LimuleLib_Font_Title_Small", SW(16), SH(12), w - SW(32), LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, s:IsHovered())
        LimuleLib.UI.DrawTruncated(s, subtitle or "", "LimuleLib_Font_Tiny", SW(16), h - SH(14), w - SW(32), LimuleLib.UI.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, s:IsHovered())
    end
    return head
end

-- En-tête d'un onglet de config serveur. Le(s) bouton(s) Configurer sont des lignes en dessous.
local function buildConfigHeader(p, tab)
    local cdef = (not tab.configs) and LimuleLib.ServerConfig and LimuleLib.ServerConfig.GetAll()[tab.id]
    local desc = cdef and cdef.desc
    plainHeader(p, tab.name, (desc and desc ~= "") and desc or "Configuration serveur")
end

-- Construit le panneau de droite selon l'onglet, avec apparition animée.
local function buildRight(scroll, tab)
    clearScroll(scroll)
    if not tab then return end
    local p = scroll:GetCanvas()

    if tab.kind == "system" then
        buildSystem(p)
    elseif tab.kind == "module" then
        buildModuleHeader(p, tab.mod, tab.id)
        local hasOpts = tab.cat and #tab.cat.options > 0
        if hasOpts then buildOptions(p, tab.cat) end
        local cfg = maybeConfigButton(p, tab.id)
        if not hasOpts and not cfg then
            local lbl = LimuleLib.UI.CreateLabel(p, "Aucun réglage pour ce module.", "LimuleLib_Font_Subtitle", LimuleLib.UI.Colors.TextDim)
            lbl:Dock(TOP)
            lbl:DockMargin(SW(4), SH(6), 0, 0)
        end
    elseif tab.kind == "serverconfig" then
        buildConfigHeader(p, tab)
        -- Une ligne Configurer sous l'en-tête (jamais dans l'en-tête). Groupe = une par config.
        if tab.configs then
            for _, cid in ipairs(tab.configs) do maybeConfigButton(p, cid) end
        else
            maybeConfigButton(p, tab.id)
        end
    else -- settings (addon)
        plainHeader(p, tab.cat.name, tab.cat.desc or "Réglages client")
        buildOptions(p, tab.cat)
        maybeConfigButton(p, tab.cat.id)
    end

    LimuleLib.UI.AnimateChildren(p, 0.22)
end

-- Libellés des sections de la barre latérale (tab.section ; nil = groupe cœur en haut).
local SECTION_ADDONS = "Configuration serveur"

-- Liste des onglets : cœur (système + réglages lib) · modules · addons (réglages + configs).
local function buildTabList()
    local tabs = { { id = SYSTEM_ID, name = "LimuleLib", kind = "system" } }
    local seen = {}

    -- Réglages du cœur de la lib (cat.core, ex. Interface) : juste après le système, pas dans les addons.
    for _, cat in ipairs(LimuleLib.Settings.Categories) do
        if cat.core and not seen[cat.id] then
            seen[cat.id] = true
            tabs[#tabs + 1] = { id = cat.id, name = cat.name, kind = "settings", cat = cat }
        end
    end

    local discovered = (LimuleLib.Module and LimuleLib.Module.Discovered) or {}
    local sorted = {}
    for id, mod in pairs(discovered) do sorted[#sorted + 1] = { id = id, mod = mod } end
    table.sort(sorted, function(a, b) return (a.mod.Name or a.id) < (b.mod.Name or b.id) end)

    for _, e in ipairs(sorted) do
        seen[e.id] = true
        tabs[#tabs + 1] = { id = e.id, name = e.mod.Name or e.id, kind = "module", mod = e.mod, cat = LimuleLib.Settings.GetCategory(e.id), section = "Modules" }
    end

    -- catégories enregistrées par des addons (pas core, pas un module) -> onglet aussi
    for _, cat in ipairs(LimuleLib.Settings.Categories) do
        if not seen[cat.id] then
            seen[cat.id] = true
            tabs[#tabs + 1] = { id = cat.id, name = cat.name, kind = "settings", cat = cat, section = SECTION_ADDONS }
        end
    end

    -- configs serveur (groupées par def.group) -> onglet(s) admin.
    local configs = LimuleLib.ServerConfig and LimuleLib.ServerConfig.GetAll() or {}
    if LocalPlayer():IsSuperAdmin() then
        local groups = {}
        for cid, cdef in pairs(configs) do
            if not seen[cid] then
                seen[cid] = true
                if cdef.group then
                    local g = groups[cdef.group]
                    if not g then
                        g = { configs = {} }
                        groups[cdef.group] = g
                        tabs[#tabs + 1] = { id = "group:" .. cdef.group, name = cdef.groupName or cdef.group, kind = "serverconfig", configs = g.configs, section = SECTION_ADDONS }
                    end
                    g.configs[#g.configs + 1] = cid
                else
                    tabs[#tabs + 1] = { id = cid, name = cdef.name or cid, kind = "serverconfig", section = SECTION_ADDONS }
                end
            end
        end
        for _, g in pairs(groups) do
            table.sort(g.configs, function(a, b)
                local da, db = configs[a], configs[b]
                if (da.order or 0) ~= (db.order or 0) then return (da.order or 0) < (db.order or 0) end
                return (da.name or a) < (db.name or b)
            end)
        end
    end

    return tabs
end

-- Intitulé de section dans la barre latérale (en-tête de groupe d'onglets). Pas cliquable.
local function sidebarSection(parent, text)
    local hd = vgui.Create("DPanel", parent)
    hd:Dock(TOP)
    hd:SetTall(SH(22))
    hd:DockMargin(SW(4), SH(10), SW(4), SH(4))
    hd.Paint = function(s, w, h)
        LimuleLib.UI.DrawTruncated(s, LimuleLib.UI.Upper(text), "LimuleLib_Font_Tiny", 0, h / 2, w, LimuleLib.UI.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, false)
    end
    return hd
end

-- Bouton d'onglet (barre latérale) : survol + sélection animés ; verrou si module désactivé.
local function makeTabButton(parent, frame, tab, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:Dock(TOP)
    b:SetTall(SH(46))
    b:DockMargin(0, 0, 0, SH(6))
    b.Hover = 0
    b.Sel = 0

    local function locked()
        if tab.kind ~= "module" then return false end
        local info = serverInfo(tab.id)
        return (info and info.disabled) or false
    end

    b.Paint = function(s, w, h)
        local lock = locked()
        s.Hover = LimuleLib.UI.Lerp(s.Hover, (s:IsHovered() and not lock) and 1 or 0, 12)
        s.Sel = LimuleLib.UI.Lerp(s.Sel, (frame.SelectedId == tab.id and not lock) and 1 or 0, 12)

        -- fond : survol = léger gris (la sélection se fait par la barre de gauche)
        draw.RoundedBox(SH(4), 0, 0, w, h, blend(LimuleLib.UI.Colors.Panel, LimuleLib.UI.Colors.Button, s.Hover * 0.6))

        -- sélection : barre d'accent à gauche qui grandit depuis le centre (au lieu de fondre)
        if s.Sel > 0.01 then
            local ac = LimuleLib.UI.Colors.Accent
            surface.SetDrawColor(ac.r, ac.g, ac.b, 255)
            local barH = h * 0.6 * s.Sel
            surface.DrawRect(0, (h - barH) / 2, SW(4), barH)
        end

        local tcol
        if lock then
            tcol = LimuleLib.UI.Colors.TextMuted
        else
            tcol = blend(LimuleLib.UI.Colors.TextDim, LimuleLib.UI.Colors.Text, s.Hover)
            tcol = blend(tcol, LimuleLib.UI.Colors.Accent, s.Sel)
        end
        LimuleLib.UI.DrawTruncated(s, LimuleLib.UI.Upper(tab.name), "LimuleLib_Font_Subtitle", SW(18), h / 2, w - SW(18) - SW(30), tcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, s:IsHovered())

        if lock then
            draw.SimpleText(LOCK_ICON, "LimuleLib_Settings_Lock", w - SW(16), h / 2, LimuleLib.UI.Colors.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    b.DoClick = function()
        if locked() then
            surface.PlaySound(LimuleLib.UI.Sounds.Error or LimuleLib.UI.Sounds.Click)
            return
        end
        surface.PlaySound(LimuleLib.UI.Sounds.Click)
        onClick()
    end
    return b
end

function LimuleLib.UI.OpenSettings()
    if IsValid(LimuleLib.UI._SettingsFrame) then LimuleLib.UI._SettingsFrame:Remove() end

    local frame = LimuleLib.UI.CreateFrame(SW(1000), SH(640), "REGLAGES - LIMULELIB")
    LimuleLib.UI._SettingsFrame = frame

    -- ferme les sous-fenêtres (éditeurs de config) à la fermeture du menu.
    frame.OnRemove = function(s)
        for _, sub in ipairs(s._subFrames or {}) do
            if IsValid(sub) then sub:Remove() end
        end
    end

    -- Barre latérale : fond distinct + trait de séparation à droite (sépare onglets / contenu).
    local sidebar = vgui.Create("DPanel", frame)
    sidebar:Dock(LEFT)
    sidebar:SetWide(SW(250))
    sidebar.Paint = function(s, w, h)
        surface.SetDrawColor(LimuleLib.UI.Colors.Dark)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(LimuleLib.UI.Colors.Border)
        surface.DrawRect(w - SW(2), 0, SW(2), h)
    end

    local left = LimuleLib.UI.CreateScrollPanel(sidebar)
    left:Dock(FILL)
    left:DockMargin(SW(10), SH(10), SW(8), SH(10))

    local right = LimuleLib.UI.CreateScrollPanel(frame)
    right:Dock(FILL)
    right:DockMargin(SW(16), SH(10), SW(12), SH(12))

    local tabs = buildTabList()

    local function select(tab)
        -- pas d'accès à un module verrouillé (désactivé)
        if tab.kind == "module" then
            local info = serverInfo(tab.id)
            if info and info.disabled then return end
        end
        frame.SelectedId = tab.id
        frame.SelectedTab = tab
        if tab.kind ~= "settings" then requestModules() end
        buildRight(right, tab)
    end

    -- Tout se lit en live (infos, badges, toggles), donc pas de rebuild sur sync.
    -- Seul cas géré : si l'onglet module ouvert vient d'être désactivé → retour au système.
    frame.OnServerData = function()
        local t = frame.SelectedTab
        if t and t.kind == "module" then
            local info = serverInfo(t.id)
            if info and info.disabled then select(tabs[1]) end
        end
    end

    local leftCanvas = left:GetCanvas()
    local lastSection
    for _, tab in ipairs(tabs) do
        if tab.section and tab.section ~= lastSection then
            sidebarSection(leftCanvas, tab.section)
        end
        lastSection = tab.section
        makeTabButton(leftCanvas, frame, tab, function() select(tab) end)
    end

    requestModules()
    select(tabs[1])
end

concommand.Add("limule_menu", function()
    if not LocalPlayer():IsSuperAdmin() then
        if LimuleLib.Notify then LimuleLib.Notify(LocalPlayer(), "Réservé aux superadmins.", LIMULE_NOTIFY_ERROR, 4) end
        return
    end
    LimuleLib.UI.OpenSettings()
end)

