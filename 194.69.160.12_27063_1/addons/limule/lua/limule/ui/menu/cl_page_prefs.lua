-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_page_prefs.lua
--[[ Préférences du joueur : celles de LimuleLib (langue, taille, notifications), puis celles de chaque addon
     (Limule.Settings). Tout passe par Limule.Prefs : gardé sur le PC du joueur, appliqué tout de suite. ]]--

local UI = Limule.UI
UI.Pages = UI.Pages or {}

-- Outils de dev (Tous les sons…) : cachés aux joueurs ; Préférences > Développeur.
local Prefs = Limule.Prefs
Prefs.Migrate("devtools", "limule_devtools", "bool")
function UI.DevTools() return Prefs.Get("devtools", false) == true end

--[[ Tous les sons (Préférences) : groupés comme le catalogue (Limule.UI.SoundList), ▶ pour écouter (même si
     le joueur a coupé les sons), et le nom à copier pour Limule.UI.Sound. ]]--
function UI.OpenSoundList()
    local S = UI.S
    UI.OpenDialog({ title = UI.T("prefs.sounds_list"), desc = UI.T("prefs.sounds_list_desc"), width = 720, build = function(body)
        -- Recherche (A0) : par libellé, phrase ou nom ; les groupes sans résultat disparaissent.
        local field = UI.SearchField(body, UI.T("search.sounds"))
        field:Dock(TOP)
        field:DockMargin(0, 0, S(12), S(16))
        local rows, headers = {}, {}

        local group, hdr
        for _, s in ipairs(UI.SoundList()) do
            if s.group ~= group then
                -- Un groupe qui suit un autre groupe : de l'air au-dessus de son titre.
                hdr = UI.SectionHeader(body, s.groupLabel)
                hdr:DockMargin(0, group and S(24) or 0, 0, S(6))
                headers[#headers + 1] = hdr
                group = s.group
            end
            local row = vgui.Create("Panel", body)
            row.hdr, row.hay = hdr, s.label .. "\n" .. (s.desc or "") .. "\n" .. s.name
            rows[#rows + 1] = row
            row:Dock(TOP)
            row:DockMargin(0, 0, S(12), 0) -- écart avec la barre de défilement
            row:SetTall(S(50))
            local play = vgui.Create("LimuleUIIconButton", row)
            play:SetIcon("play", 16, "fill")
            play:SetSize(S(32), S(32))
            play:SetPos(S(6), S(9))
            play.noClickSound = true
            play.DoClick = function() UI.Sound(s.name, nil, true) end
            local copy = vgui.Create("LimuleUIIconButton", row)
            copy:SetIcon("copy", 15)
            copy:SetSize(S(28), S(28))
            copy.DoClick = function()
                SetClipboardText(s.name)
                Limule.Notify.Show(UI.T("prefs.sounds_copied", { name = s.name }), Limule.NOTIFY.SUCCESS, 3)
            end
            row.PerformLayout = function(_, w, h) copy:SetPos(w - S(8) - copy:GetWide(), math.Round((h - copy:GetTall()) / 2)) end
            row.Paint = function(_, w, h)
                local C = UI.Colors
                local mono = UI.Font(12, 500, { mono = true })
                local nameW = UI.TextW(s.name, mono)
                local x, right = S(50), w - S(44) - nameW - S(16)
                local titleFont, descFont = UI.Font(14, 600), UI.Font(12, 500)
                local top = math.Round((h - UI.LineH(titleFont) - (s.desc and UI.LineH(descFont) + S(2) or 0)) / 2)
                if row.query then
                    UI.DrawMatch(s.label, titleFont, x, top, C.Text, row.query)
                    if s.desc then UI.DrawMatch(s.desc, descFont, x, top + UI.LineH(titleFont) + S(2), C.Text3, row.query) end
                else
                    UI.DrawFit(row, s.label, titleFont, x, top, right - x, C.Text)
                    if s.desc then UI.DrawFit(row, s.desc, descFont, x, top + UI.LineH(titleFont) + S(2), right - x, C.Text3) end
                end
                UI.CodeMid(s.name, mono, w - S(44) - nameW, h / 2, C.Text2)
                UI.Rect(0, h - 1, w, 1, C.Line)
            end
        end

        field.OnChange = function(_, q)
            q = Limule.String.Lower(string.Trim(q or ""))
            local shown, n = {}, 0
            for _, row in ipairs(rows) do
                local show = q == "" or Limule.String.FindPlain(row.hay, q) ~= nil
                row:SetVisible(show)
                row.query = q ~= "" and q or nil
                if show then shown[row.hdr] = true n = n + 1 end
            end
            -- Le premier groupe visible colle au champ, les suivants gardent leur air au-dessus.
            local first = true
            for _, h in ipairs(headers) do
                h:SetVisible(shown[h] == true)
                if shown[h] then
                    h:DockMargin(0, first and 0 or S(24), 0, S(6))
                    first = false
                end
            end
            field.count = n
            body:GetCanvas():InvalidateLayout()
        end
    end })
end

-- Contrôle d'une préférence d'addon selon son type ; renvoie le panneau.
function UI.SettingControl(addonId, def)
    local St = Limule.Settings
    local value = St.Get(addonId, def.key)
    local t = def.type
    if t == "bool" then
        local tg = vgui.Create("LimuleUIToggle")
        tg:SetValue(value == true, true)
        tg.OnChange = function(_, v) St.Set(addonId, def.key, v) end
        return tg
    elseif t == "choice" then
        local opts = St.Choices(def)
        if #opts <= 3 then
            local seg = vgui.Create("LimuleUISeg")
            seg:SetOptions(opts)
            seg:SetValue(value)
            seg.OnSelect = function(_, v) St.Set(addonId, def.key, v) end
            return seg
        end
        local sel = vgui.Create("LimuleUISelect")
        sel:SetOptions(opts)
        sel:SetValue(value)
        sel.OnSelect = function(_, v) St.Set(addonId, def.key, v) end
        return sel
    elseif (t == "int" or t == "float") and def.min and def.max then
        local sl = vgui.Create("LimuleUISlider")
        sl:SetMinMax(def.min, def.max)
        sl:SetDecimals(t == "int" and 0 or 2)
        sl:SetValue(value)
        sl.OnRelease = function(_, v) St.Set(addonId, def.key, v) end
        return sl
    elseif t == "int" or t == "float" then
        local num = vgui.Create("LimuleUINumber")
        num:SetDecimals(t == "int" and 0 or 2)
        num:SetValue(value)
        num.OnChange = function(_, v) St.Set(addonId, def.key, v) end
        return num
    end
    local e = vgui.Create("LimuleUIEntry")
    e:SetValue(value)
    e.OnBlur = function(_, v) St.Set(addonId, def.key, v) end
    e.OnEnter = function(_, v) St.Set(addonId, def.key, v) end
    return e
end

-- Préférences d'un addon, dans une surface ; renvoie la surface (nil s'il n'en a pas).
function UI.AddonSettings(parent, addonId)
    local list = Limule.Settings.List[addonId]
    if not list or #list == 0 then return nil end
    local surf = vgui.Create("LimuleUISurface", parent)
    surf:Dock(TOP)
    for _, def in ipairs(list) do
        UI.Row(surf, Limule.Text(def.name) or def.key, Limule.Text(def.desc), UI.SettingControl(addonId, def), { ctlWidth = 280 })
    end
    return surf
end

local function libSettings(parent)
    local surf = vgui.Create("LimuleUISurface", parent)
    surf:Dock(TOP)

    -- Même bulle que la pastille de l'avatar (cl_lang).
    local lang = vgui.Create("LimuleUILangButton")
    UI.Row(surf, UI.T("prefs.lang"), UI.T("prefs.lang_desc"), lang, { ctlWidth = 200 })

    local scale = vgui.Create("LimuleUISlider")
    scale:SetMinMax(75, 150)
    scale:SetDecimals(0)
    scale:SetFormat(function(v) return v .. " %" end)
    scale:SetValue(math.Round((tonumber(Prefs.Get("ui.scale", 1)) or 1) * 100))
    -- Appliqué au relâchement : le menu se reconstruit à la nouvelle taille.
    scale.OnRelease = function(_, v) Prefs.Set("ui.scale", v / 100) end
    UI.Row(surf, UI.T("prefs.scale"), UI.T("prefs.scale_desc"), scale, { ctlWidth = 280 })

    -- Sons de l'interface (cl_sound) : activés, au survol, volume. Le volume s'entend au relâchement.
    local sounds = vgui.Create("LimuleUIToggle")
    sounds:SetValue(Prefs.Get("ui.sounds", true) ~= false, true)
    sounds.OnChange = function(_, v) Prefs.Set("ui.sounds", v and true or false) end
    UI.Row(surf, UI.T("prefs.sounds"), UI.T("prefs.sounds_desc"), sounds)

    local hoverSnd = vgui.Create("LimuleUIToggle")
    hoverSnd:SetValue(Prefs.Get("ui.sounds_hover", false) == true, true)
    hoverSnd.OnChange = function(_, v) Prefs.Set("ui.sounds_hover", v and true or false) end
    UI.Row(surf, UI.T("prefs.sounds_hover"), UI.T("prefs.sounds_hover_desc"), hoverSnd)

    local volume = vgui.Create("LimuleUISlider")
    volume:SetMinMax(0, 100)
    volume:SetDecimals(0)
    volume:SetFormat(function(v) return v .. " %" end)
    volume:SetValue(math.Round((tonumber(Prefs.Get("ui.sounds_volume", 0.6)) or 0.6) * 100))
    -- Le son du curseur, joué après, s'entend au nouveau volume.
    volume.OnRelease = function(_, v) Prefs.Set("ui.sounds_volume", v / 100) end
    UI.Row(surf, UI.T("prefs.sounds_volume"), nil, volume, { ctlWidth = 280 })

    local legacy = vgui.Create("LimuleUIToggle")
    legacy:SetValue(Prefs.Get("notify.legacy", false) == true, true)
    legacy.OnChange = function(_, v) Prefs.Set("notify.legacy", v and true or false) end
    UI.Row(surf, UI.T("prefs.legacy"), UI.T("prefs.legacy_desc"), legacy)
end

-- Mode dev du serveur (admins) : une bulle attention avant de l'allumer, effet au prochain changement de map.
local function serverDev(surf, rebuild)
    local wanted = GetConVar("limule_dev"):GetBool()
    local desc = UI.T("prefs.svdev_desc")
    if wanted ~= (Limule.DevActive == true) then desc = desc .. " " .. UI.T(wanted and "prefs.svdev_pending_on" or "prefs.svdev_pending_off") end
    local send = function(on)
        Limule.Net.SendToServer("limule.dev.set", { on = on })
        Limule.Notify.Show(UI.T(on and "prefs.svdev_set_on" or "prefs.svdev_set_off"), Limule.NOTIFY.INFO, 5)
        timer.Simple(0.6, rebuild) -- la convar revient du serveur
    end
    local sv = vgui.Create("LimuleUIToggle")
    sv:SetValue(wanted, true)
    sv.OnChange = function(tg, v)
        if not v then return send(false) end
        UI.Confirm({
            kind = "warn", title = UI.T("prefs.svdev_title"), text = UI.T("prefs.svdev_text"),
            note = UI.T("prefs.svdev_note"), noteIcon = "arrows-clockwise", confirm = UI.T("prefs.svdev_go"),
            anchor = tg,
            onConfirm = function() send(true) end,
            onCancel = function() if IsValid(tg) then tg:SetValue(false, true) end end,
        })
    end
    UI.Row(surf, UI.T("prefs.svdev"), desc, sv)
end

--[[ Fonctions expérimentales : une bulle attention avant de les allumer. Allumées, leurs options apparaissent
     dessous, marquées d'une fiole (pour l'instant le thème clair). Les couper ramène le thème sombre. ]]--
local function experimental(surf, rebuild)
    local tg = vgui.Create("LimuleUIToggle")
    tg:SetValue(UI.Experimental(), true)
    tg.OnChange = function(t, v)
        if not v then
            Prefs.Set("experimental", false) -- le thème revient au sombre : le menu se rouvre tout seul s'il était clair
            return rebuild()
        end
        UI.Confirm({
            kind = "warn", title = UI.T("prefs.experimental_title"), text = UI.T("prefs.experimental_text"),
            note = UI.T("prefs.experimental_note"), noteIcon = "flask", confirm = UI.T("prefs.experimental_go"),
            anchor = t,
            onConfirm = function() Prefs.Set("experimental", true) rebuild() end,
            onCancel = function() if IsValid(t) then t:SetValue(false, true) end end,
        })
    end
    UI.Row(surf, UI.T("prefs.experimental"), UI.T("prefs.experimental_desc"), tg, { experimental = true })
    if not UI.Experimental() then return end

    -- Thème clair (L3 de maquettes/limule_clair1.html) : une bulle avant de l'essayer, Annuler revient au sombre.
    local theme = vgui.Create("LimuleUISeg")
    theme:SetOptions({ { value = "dark", label = UI.T("prefs.theme_dark") }, { value = "light", label = UI.T("prefs.theme_light") } })
    theme:SetValue(UI.Theme)
    theme.OnSelect = function(seg, v)
        if v ~= "light" then return Prefs.Set("ui.theme", v) end
        UI.Confirm({
            kind = "warn", title = UI.T("prefs.theme_title"), text = UI.T("prefs.theme_text"),
            note = UI.T("prefs.theme_note"), noteIcon = "flask", confirm = UI.T("prefs.theme_go"),
            anchor = seg.buttons[2] or seg,
            onConfirm = function() Prefs.Set("ui.theme", "light") end,
            onCancel = function() if IsValid(seg) then seg:SetValue(UI.Theme) end end,
        })
    end
    UI.Row(surf, UI.T("prefs.theme"), UI.T("prefs.theme_desc"), theme, { experimental = true })
end

--[[ Développeur (dernière section) : outils de dev, mode dev du serveur (admins), fonctions expérimentales. Chacun
     s'allume derrière une bulle qui dit à quoi il sert ; Annuler remet l'interrupteur. ]]--
local function devSettings(parent, root)
    local surf = vgui.Create("LimuleUISurface", parent)
    surf:Dock(TOP)
    local rebuild = function() if IsValid(root) and root.current == "prefs" then root:BuildPage(true) end end

    local tools = vgui.Create("LimuleUIToggle")
    tools:SetValue(UI.DevTools(), true)
    tools.OnChange = function(tg, v)
        if not v then
            Prefs.Set("devtools", false)
            return rebuild()
        end
        UI.Confirm({
            kind = "info", title = UI.T("prefs.devtools_title"), text = UI.T("prefs.devtools_text"),
            note = UI.T("prefs.devtools_note"), noteIcon = "toggle-left", confirm = UI.T("prefs.devtools_go"),
            anchor = tg,
            onConfirm = function() Prefs.Set("devtools", true) rebuild() end,
            onCancel = function() if IsValid(tg) then tg:SetValue(false, true) end end,
        })
    end
    UI.Row(surf, UI.T("prefs.devtools"), UI.T("prefs.devtools_desc"), tools)

    if UI.DevTools() then
        local listen = vgui.Create("LimuleUIButton")
        listen:SetVariant("ghost")
        listen:SetLabel(UI.T("prefs.sounds_list_btn"))
        listen:SetIcon("speaker-high")
        listen.DoClick = function() UI.OpenSoundList() end
        UI.Row(surf, UI.T("prefs.sounds_list"), UI.T("prefs.sounds_list_desc"), listen)
    end

    -- Mode dev du serveur : convar serveur, envoyée par Limule.Net (perm limule.admin), lue au chargement.
    if Limule.Perm.Has(LocalPlayer(), "limule.admin") then serverDev(surf, rebuild) end

    experimental(surf, rebuild)
end

-- Pour la recherche du menu : chaque préférence que ce joueur voit, avec sa section ({ section, title, desc }).
function UI.PrefsIndex()
    local out = {}
    local function lib(section, key, desc)
        out[#out + 1] = { section = section, title = UI.T("prefs." .. key), desc = desc ~= false and UI.T("prefs." .. key .. "_desc") or nil }
    end
    for _, k in ipairs({ "lang", "scale", "sounds", "sounds_hover", "legacy" }) do lib("LimuleLib", k) end
    lib("LimuleLib", "sounds_volume", false)
    for id, list in pairs(Limule.Settings.List) do
        local addon = Limule.Addons[id]
        for _, def in ipairs(list) do
            out[#out + 1] = { section = addon and Limule.Text(addon.label) or id, title = Limule.Text(def.name) or def.key, desc = Limule.Text(def.desc) }
        end
    end
    local dev = UI.T("prefs.dev")
    lib(dev, "devtools")
    if UI.DevTools() then lib(dev, "sounds_list") end
    if Limule.Perm.Has(LocalPlayer(), "limule.admin") then lib(dev, "svdev") end
    lib(dev, "experimental")
    if UI.Experimental() then lib(dev, "theme") end
    return out
end

UI.Pages.prefs = {
    order = 5, icon = "sliders-horizontal",
    Build = function(page, root, arg)
        page.arg = arg or page.arg or {}
        UI.PageTop(page, root, { title = UI.T("nav.prefs"), sub = UI.T("prefs.sub") })
        local _, field = UI.SearchBar(page, UI.T("search.prefs"))
        local body = UI.PageBody(page)

        local sections = {}
        local sec = UI.Section(body, "LimuleLib")
        sections[1] = sec
        libSettings(sec)

        local ids = table.GetKeys(Limule.Settings.List)
        table.sort(ids, function(a, b)
            local na, nb = Limule.Addons[a] and Limule.Text(Limule.Addons[a].label) or a, Limule.Addons[b] and Limule.Text(Limule.Addons[b].label) or b
            return string.lower(na) < string.lower(nb)
        end)
        for _, id in ipairs(ids) do
            if #Limule.Settings.List[id] > 0 then
                local addon = Limule.Addons[id]
                local s = UI.Section(body, addon and Limule.Text(addon.label) or id)
                sections[#sections + 1] = s
                UI.AddonSettings(s, id)
            end
        end

        -- Développeur et fonctions expérimentales : toujours en dernier.
        local dev = UI.Section(body, UI.T("prefs.dev"))
        sections[#sections + 1] = dev
        devSettings(dev, root)

        -- Crédits : tout en bas, hors des sections ; une recherche les cache.
        local credits = UI.CreditsButton(body)

        -- Recherche (A0) : gardée d'une reconstruction à l'autre, ou venue de la recherche du menu.
        local function apply(q)
            page.arg.search = q
            field.count = UI.FilterSections(sections, q)
            credits:SetVisible(q == nil or string.Trim(q) == "")
            body:InvalidateLayout()
        end
        field.OnChange = function(_, q) apply(q) end
        if page.arg.search and page.arg.search ~= "" then
            field:SetValue(page.arg.search)
            apply(page.arg.search)
        end
    end,
}

--[[ Contrôles GMod (DForm) liés à une préférence : get() lit la valeur, set(v) l'enregistre. Le curseur
     n'enregistre qu'une fois lâché depuis 0,15 s (la taille de l'interface reconstruit tout à chaque valeur). ]]--
local function formCheck(panel, label, get, set)
    local box = panel:CheckBox(label)
    box:SetChecked(get() == true)
    box.OnChange = function(_, v) set(v and true or false) end
    return box
end

local function formSlider(panel, label, min, max, decimals, get, set)
    local slider = panel:NumSlider(label, nil, min, max, decimals)
    slider:SetValue(tonumber(get()) or min)
    slider.OnValueChanged = function(_, v)
        timer.Create("Limule.UI.PrefsSlider", 0.15, 1, function() set(math.Round(v, decimals)) end)
    end
    return slider
end

local function spawnmenuControl(panel, def)
    local label = Limule.Text(def.name) or def.key
    local S = Limule.Settings
    local get = function() return S.Get(def.addon, def.key) end
    local set = function(v) S.Set(def.addon, def.key, v) end
    if def.type == "bool" then
        formCheck(panel, label, get, set)
    elseif (def.type == "int" or def.type == "float") and def.min and def.max then
        formSlider(panel, label, def.min, def.max, def.type == "int" and 0 or 2, get, set)
    elseif def.type == "choice" then
        -- Libellés affichés, valeur du choix enregistrée (Limule.Settings.Choices : même lecture que Get).
        local combo = panel:ComboBox(label)
        local cur = tostring(get())
        for _, c in ipairs(S.Choices(def)) do combo:AddChoice(c.label, c.value, tostring(c.value) == cur) end
        combo.OnSelect = function(_, _, _, data) set(data) end
    else
        local entry = panel:TextEntry(label)
        entry:SetValue(tostring(get() or ""))
        entry.OnValueChange = function(_, v) set(v) end
    end
end

-- Q > Options > LimuleLib : les mêmes réglages, en contrôles GMod, plus un bouton vers le menu.
hook.Add("PopulateToolMenu", "Limule.UI.Prefs", function()
    spawnmenu.AddToolMenuOption("Utilities", "LimuleLib", "limule_prefs", UI.T("nav.prefs"), "", "", function(panel)
        panel:ClearControls()
        panel:Button(UI.T("prefs.open_menu"), "limule", "menu", "prefs")
        formSlider(panel, UI.T("prefs.scale"), 0.75, 1.5, 2,
            function() return Prefs.Get("ui.scale", 1) end, function(v) Prefs.Set("ui.scale", v) end)
        formCheck(panel, UI.T("prefs.legacy"),
            function() return Prefs.Get("notify.legacy", false) end, function(v) Prefs.Set("notify.legacy", v) end)
        for id, list in SortedPairs(Limule.Settings.List) do
            if #list > 0 then
                local addon = Limule.Addons[id]
                panel:Help(addon and Limule.Text(addon.label) or id)
                for _, def in ipairs(list) do spawnmenuControl(panel, def) end
            end
        end
    end)
end)

