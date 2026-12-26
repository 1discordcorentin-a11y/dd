-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_config_editor.lua
--[[ LimuleLib v2 — éditeur de config serveur (fenêtre secondaire). CLIENT.
     Ouvert via LimuleLib.UI.OpenConfigEditor(id). Rend les champs d'une config
     LimuleLib.ServerConfig et envoie les valeurs au serveur (qui valide). Superadmin.

     Types de champ rendus : bool · int/float (slider si min+max, sinon champ) ·
     choice · string · text (multi-ligne) · list (inline, ou master-detail si
     field.detail = true, avec field.display = clé affichée à gauche) · strlist ·
     map (clé -> liste de classes ; itemLabel, preview = "model" et searchHint
     règlent la fenêtre de sélection multiple) · levelmap (clé -> { classe = niveau }) ·
     pickmap (clé -> nombre : sélecteur recherchable options() + valeur numérique) ·
     custom (render(parent, store, field) ; side = true -> colonne à droite).
     Un curseur int/float avec meters = true affiche l'équivalent en mètres. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

local function SW(v) return LimuleLib.UI.ScaleW(v) end
local function SH(v) return LimuleLib.UI.ScaleH(v) end

local function blend(a, b, t)
    return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b))
end

-- Ligne "label .......... contrôle" (contrôle docké à droite ensuite).
-- Icône Font Awesome (fa-arrows-rotate) pour l'indicateur "pas en direct".
local REBOOT_ICON = utf8.char(0xf021)

-- Texte du tooltip "pas en direct" (reboot = true -> texte générique ; ou string custom).
local function rebootText(reboot)
    return isstring(reboot) and reboot
        or "Ce réglage n'est pas appliqué en direct : effet au prochain redémarrage du serveur."
end

local function fieldRow(parent, labelText, help, reboot)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:SetTall(SH(64))
    row:DockMargin(0, 0, 0, SH(14))
    row.Paint = function(s, w, h)
        draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel)
        draw.SimpleText(labelText, "LimuleLib_Font_Subtitle", SW(14), h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    -- Badges après le libellé : aide (?) puis indicateur "pas en direct" (↻ orange).
    if (help and help ~= "") or reboot then
        surface.SetFont("LimuleLib_Font_Subtitle")
        local x = SW(14) + surface.GetTextSize(labelText) + SW(8)
        local cy = (SH(64) - SH(20)) / 2
        if help and help ~= "" then
            LimuleLib.UI.CreateHelp(row, help, labelText, SH(20)):SetPos(x, cy)
            x = x + SH(20) + SW(5)
        end
        if reboot then
            LimuleLib.UI.CreateHelp(row, rebootText(reboot), "Pas en direct", SH(20), REBOOT_ICON, LimuleLib.UI.Colors.Warning, "LimuleLib_Font_Icons_Small", true):SetPos(x, cy)
        end
    end
    return row
end

-- Largeur d'une colonne d'entrée. Partagée par l'en-tête et les lignes, sinon
-- les deux se désalignent dès qu'on touche à l'un des deux.
local function entryColWidth(sf)
    if sf.type == "bool" then return SW(sf.width or 60) end
    if sf.type == "choice" then return SW(sf.width or 160) end
    local numeric = (sf.type == "int" or sf.type == "float")
    return SW(sf.width or (numeric and 120 or 260))
end

--[[ En-tête de colonnes d'une liste inline.

     Les intitulés ne vivaient que dans le placeholder des champs : ils
     disparaissaient dès qu'une valeur était saisie, et une colonne de nombres
     sans titre ne veut plus rien dire. Chaque colonne porte son (?) quand le
     sous-champ déclare un `help`. ]]
local function makeEntryHeader(parent, f)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:SetTall(SH(26))
    row:DockMargin(0, 0, 0, SH(4))
    row.Paint = function() end

    -- Réserve la place du bouton "X" des lignes (largeur + ses deux marges).
    local pad = vgui.Create("DPanel", row)
    pad:Dock(RIGHT)
    pad:SetWide(SH(46) + SW(14))
    pad.Paint = function() end

    for _, sf in ipairs(f.entry or {}) do
        local label = LimuleLib.UI.Upper(sf.name or sf.key)

        local col = vgui.Create("DPanel", row)
        col:Dock(LEFT)
        col:DockMargin(SW(8), 0, 0, 0)
        col:SetWide(entryColWidth(sf))
        col.Paint = function(s, w, h)
            draw.SimpleText(label, "LimuleLib_Font_Subtitle_Small", 0, h / 2,
                LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        if sf.help and sf.help ~= "" then
            surface.SetFont("LimuleLib_Font_Subtitle_Small")
            local tw = surface.GetTextSize(label)
            LimuleLib.UI.CreateHelp(col, sf.help, sf.name or sf.key, SH(18))
                :SetPos(tw + SW(6), (SH(26) - SH(18)) / 2)
        end
    end

    return row
end

-- Ligne d'une entrée de liste INLINE (sous-champs en ligne + bouton supprimer).
local function makeEntryRow(parent, f, entry, onRemove)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:SetTall(SH(46))
    row:DockMargin(0, 0, 0, SH(6))
    row.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel) end

    local rm = LimuleLib.UI.CreateButton(row, "X", onRemove)
    rm:Dock(RIGHT)
    rm:SetWide(SH(46))
    rm:DockMargin(SW(6), SH(7), SW(8), SH(7))
    rm:SetBackgroundColor(LimuleLib.UI.Colors.Dark)

    for _, sf in ipairs(f.entry or {}) do
        local skey = sf.key
        if sf.type == "bool" then
            local tog = LimuleLib.UI.CreateToggle(row, function() return entry[skey] end, function(v) entry[skey] = v end)
            tog:Dock(LEFT)
            tog:DockMargin(SW(8), SH(9), 0, SH(9))
        elseif sf.type == "choice" then
            local combo = LimuleLib.UI.CreateChoiceBox(row, sf, entry[skey],
                function(value) entry[skey] = value end)
            combo:Dock(LEFT)
            combo:DockMargin(SW(8), SH(8), 0, SH(8))
            combo:SetWide(entryColWidth(sf))
        else
            local numeric = (sf.type == "int" or sf.type == "float")
            local te = LimuleLib.UI.CreateTextEntry(row)
            te:Dock(LEFT)
            te:DockMargin(SW(8), SH(8), 0, SH(8))
            te:SetWide(entryColWidth(sf))
            te:SetPlaceholderText(sf.name or skey)
            te:SetNumeric(numeric)
            te:SetText(tostring(entry[skey] == nil and "" or entry[skey]))
            te.OnValueChange = function(_, val) entry[skey] = numeric and (tonumber(val) or 0) or val end
        end
    end
    return row
end

-- ===== Types map / strlist / levelmap (attribution clé -> armes) =============

-- Label d'une valeur depuis les options { {value=, label=}, ... }.
local function optLabel(options, value)
    for _, o in ipairs(options or {}) do
        if o.value == value then return o.label end
    end
    return tostring(value)
end

-- Bouton d'ajout qui deplie la liste avec recherche (CreateSearchComboBox) au lieu d'ouvrir une popup ; getOptions() est relu a chaque ouverture pour exclure ce qui est deja pris.
local function addDropdown(parent, label, getOptions, onPick)
    local combo = LimuleLib.UI.CreateSearchComboBox(parent, label)
    local open = combo.DoClick

    combo.DoClick = function(s)
        if not IsValid(s.Drop) then
            s:Clear()

            for _, o in ipairs(getOptions()) do
                s:AddChoice(o.label, o.value)
            end
        end

        open(s)
    end

    combo.OnSelect = function(s, _, _, value)
        s:SetValue(nil)
        onPick(value)
    end

    return combo
end

-- Rend une liste de classes (chacune via optLabel) dans `canvas` (qui lui est dédié) :
-- bouton Ajouter + lignes supprimables. Gère son propre rebuild.
-- `pick` (facultatif) : { title =, preview =, searchHint = } pour la fenêtre de sélection.
local function renderStrList(canvas, arr, options, itemLabel, pick)
    itemLabel = itemLabel or "arme"
    pick = pick or {}
    local rebuild
    rebuild = function()
        for _, c in ipairs(canvas:GetChildren()) do c:Remove() end

        local hdr = vgui.Create("DPanel", canvas)
        hdr:Dock(TOP)
        hdr:SetTall(SH(40))
        hdr:DockMargin(0, 0, 0, SH(8))
        hdr.Paint = function(s, w, h)
            draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark)
            draw.SimpleText(#arr .. " " .. itemLabel .. "(s)", "LimuleLib_Font_Subtitle_Small", SW(12), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- Grande fenêtre à cases à cocher : plusieurs entrées d'un coup, là où le
        -- déroulant n'en prenait qu'une et n'affichait que huit lignes. Repli sur
        -- le déroulant si la lib n'a pas encore le sélecteur (fichier neuf, avant
        -- changement de map) ou s'il n'y a rien à proposer.
        local addBtn
        if LimuleLib.UI.OpenMultiPicker and #options > 0 then
            addBtn = LimuleLib.UI.CreateButton(hdr, "+ AJOUTER", function()
                local taken = {}
                for _, v in ipairs(arr) do taken[v] = true end

                LimuleLib.UI.OpenMultiPicker({
                    title = pick.title or ("Ajouter : " .. itemLabel .. "s"),
                    options = options,
                    taken = taken,
                    preview = pick.preview,
                    searchHint = pick.searchHint,
                    itemLabel = itemLabel,
                    owner = hdr,
                    onConfirm = function(values)
                        local added = 0
                        for _, v in ipairs(values) do
                            if not table.HasValue(arr, v) then
                                arr[#arr + 1] = v
                                added = added + 1
                            end
                        end
                        if IsValid(canvas) then rebuild() end

                        if added > 0 and LimuleLib.Notify then
                            LimuleLib.Notify(LocalPlayer(), "Ajout : " .. added .. " " .. itemLabel .. (added > 1 and "s" or "") ..
                                ". Clique ENREGISTRER pour les appliquer.", LIMULE_NOTIFY_INFO, 6)
                        end
                    end,
                })
            end)
            addBtn:SetFont("LimuleLib_Font_Subtitle_Small")
        else
            addBtn = addDropdown(hdr, "+ AJOUTER", function()
                local opts = {}
                for _, o in ipairs(options) do
                    if not table.HasValue(arr, o.value) then opts[#opts + 1] = o end
                end
                return opts
            end, function(value)
                if not table.HasValue(arr, value) then table.insert(arr, value) end
                rebuild()
            end)
        end
        addBtn:Dock(RIGHT)
        addBtn:DockMargin(0, SH(6), SW(8), SH(6))
        addBtn:SetWide(SW(220))

        for i, value in ipairs(arr) do
            local row = vgui.Create("DPanel", canvas)
            row:Dock(TOP)
            row:SetTall(SH(40))
            row:DockMargin(0, 0, 0, SH(5))
            row.Paint = function(s, w, h)
                draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel)
                draw.SimpleText(optLabel(options, value), "LimuleLib_Font_Subtitle_Small", SW(12), h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local rm = LimuleLib.UI.CreateButton(row, "X", function() table.remove(arr, i) rebuild() end)
            rm:Dock(RIGHT)
            rm:SetWide(SH(40))
            rm:DockMargin(SW(4), SH(6), SW(6), SH(6))
            rm:SetBackgroundColor(LimuleLib.UI.Colors.Dark)
        end
    end
    rebuild()
end

-- Comme renderStrList, mais chaque classe a un niveau requis (map = { [classe] = niveau }).
-- Chaque ligne : libellé arme + champ "Niv." + supprimer. Ajout via déroulant (pickTitle ne sert plus, gardé pour les appels existants).
local function renderLevelList(canvas, map, options, lvMin, lvMax, numLabel, addVal, itemLabel, pickTitle)
    lvMin, lvMax = lvMin or 0, lvMax or 999
    numLabel = numLabel or "Niv."
    itemLabel = itemLabel or "arme"
    if addVal == nil then addVal = lvMin end
    local rebuild
    rebuild = function()
        for _, c in ipairs(canvas:GetChildren()) do c:Remove() end

        local classes = {}
        for class in pairs(map) do classes[#classes + 1] = class end
        table.sort(classes, function(a, b) return optLabel(options, a) < optLabel(options, b) end)

        local hdr = vgui.Create("DPanel", canvas)
        hdr:Dock(TOP)
        hdr:SetTall(SH(40))
        hdr:DockMargin(0, 0, 0, SH(8))
        hdr.Paint = function(s, w, h)
            draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark)
            draw.SimpleText(#classes .. " " .. itemLabel .. "(s)", "LimuleLib_Font_Subtitle_Small", SW(12), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local addBtn = addDropdown(hdr, "+ AJOUTER", function()
            local opts = {}
            for _, o in ipairs(options) do
                if map[o.value] == nil then opts[#opts + 1] = o end
            end
            return opts
        end, function(value)
            if map[value] == nil then map[value] = addVal end
            rebuild()
        end)
        addBtn:Dock(RIGHT)
        addBtn:DockMargin(0, SH(6), SW(8), SH(6))
        addBtn:SetWide(SW(220))

        for _, class in ipairs(classes) do
            local row = vgui.Create("DPanel", canvas)
            row:Dock(TOP)
            row:SetTall(SH(40))
            row:DockMargin(0, 0, 0, SH(5))
            row.Paint = function(s, w, h)
                draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Panel)
                LimuleLib.UI.DrawTruncated(s, optLabel(options, class), "LimuleLib_Font_Subtitle_Small", SW(12), h / 2, w - SW(200), LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, s:IsHovered())
            end

            local rm = LimuleLib.UI.CreateButton(row, "X", function() map[class] = nil rebuild() end)
            rm:Dock(RIGHT)
            rm:SetWide(SH(40))
            rm:DockMargin(SW(4), SH(6), SW(6), SH(6))
            rm:SetBackgroundColor(LimuleLib.UI.Colors.Dark)

            local lvl = LimuleLib.UI.CreateTextEntry(row)
            lvl:Dock(RIGHT)
            lvl:SetWide(SW(80))
            lvl:DockMargin(SW(4), SH(6), SW(4), SH(6))
            lvl:SetNumeric(true)
            lvl:SetText(tostring(map[class] or lvMin))
            lvl.OnValueChange = function(_, val)
                map[class] = math.Clamp(math.Round(tonumber(val) or lvMin), lvMin, lvMax)
            end

            local tag = vgui.Create("DPanel", row)
            tag:Dock(RIGHT)
            tag:SetWide(SW(46))
            tag.Paint = function(s, w, h)
                draw.SimpleText(numLabel, "LimuleLib_Font_Tiny", w - SW(2), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end
    rebuild()
end

-- Master-detail clé -> panneau droit. f.keys() = clés ; makeRight(canvas, clé, map)
-- rend le panneau droit pour la clé sélectionnée ; countFor(valeur) = badge à gauche.
local function keyedDetail(parent, f, store, makeRight, countFor)
    store[f.key] = store[f.key] or {}
    local map = store[f.key]
    local keys = (f.keys and f.keys()) or {}
    -- inclure aussi les clés déjà dans les données (ex. jobs ajoutés non sauvegardés).
    local seen = {}
    for _, k in ipairs(keys) do seen[k] = true end
    for k in pairs(map) do
        if isstring(k) and not seen[k] then keys[#keys + 1] = k seen[k] = true end
    end
    table.sort(keys)
    local selected = keys[1]

    local block = vgui.Create("DPanel", parent)
    block:Dock(TOP)
    block:SetTall(SH(780))
    block:DockMargin(0, SH(12), 0, SH(6))
    block.Paint = function() end

    local header = vgui.Create("DPanel", block)
    header:Dock(TOP)
    header:SetTall(SH(40))
    header:DockMargin(0, 0, 0, SH(6))
    header.Paint = function(s, w, h)
        draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark)
        draw.SimpleText(LimuleLib.UI.Upper(f.name or f.key), "LimuleLib_Font_Subtitle_Small", SW(14), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local body = vgui.Create("DPanel", block)
    body:Dock(FILL)
    body.Paint = function() end

    local left = vgui.Create("DPanel", body)
    left:Dock(LEFT)
    left:SetWide(SW(400))
    left:DockMargin(0, 0, SW(10), 0)
    left.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark) end

    local search, rebuildLeft, rebuildRight = "", nil, nil

    local sb = LimuleLib.UI.CreateTextEntry(left)
    sb:Dock(TOP)
    sb:SetTall(SH(34))
    sb:DockMargin(SW(6), SH(6), SW(6), SH(4))
    sb:SetPlaceholderText("Rechercher un job...")
    sb.OnValueChange = function(_, val) search = string.lower(val or "") rebuildLeft() end

    local leftScroll = LimuleLib.UI.CreateScrollPanel(left)
    leftScroll:Dock(FILL)
    leftScroll:DockMargin(SW(6), 0, SW(4), SH(6))

    local rightBox = vgui.Create("DPanel", body)
    rightBox:Dock(FILL)
    rightBox.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark) end
    local right = LimuleLib.UI.CreateScrollPanel(rightBox)
    right:Dock(FILL)
    right:DockMargin(SW(12), SH(10), SW(8), SH(10))

    rebuildRight = function()
        local rc = right:GetCanvas()
        for _, c in ipairs(rc:GetChildren()) do c:Remove() end
        if not selected then return end
        map[selected] = map[selected] or {}
        makeRight(rc, selected, map)
    end

    rebuildLeft = function()
        for _, c in ipairs(leftScroll:GetCanvas():GetChildren()) do c:Remove() end
        local lc = leftScroll:GetCanvas()
        for _, key in ipairs(keys) do
            if search == "" or string.find(string.lower(key), search, 1, true) then
                local b = vgui.Create("DButton", lc)
                b:SetText("")
                b:Dock(TOP)
                b:SetTall(SH(40))
                b:DockMargin(0, 0, 0, SH(6))
                b.Hover = 0
                b.Sel = 0
                b.Paint = function(s, w, h)
                    s.Hover = LimuleLib.UI.Lerp(s.Hover, s:IsHovered() and 1 or 0, 12)
                    s.Sel = LimuleLib.UI.Lerp(s.Sel, (selected == key) and 1 or 0, 12)
                    draw.RoundedBox(SH(4), 0, 0, w, h, blend(LimuleLib.UI.Colors.Panel, LimuleLib.UI.Colors.Button, s.Hover * 0.6))
                    if s.Sel > 0.01 then
                        local a = LimuleLib.UI.Colors.Accent
                        surface.SetDrawColor(a.r, a.g, a.b)
                        local barH = h * 0.6 * s.Sel
                        surface.DrawRect(0, (h - barH) / 2, SW(4), barH)
                    end
                    local tcol = blend(LimuleLib.UI.Colors.TextDim, LimuleLib.UI.Colors.Text, s.Hover)
                    tcol = blend(tcol, LimuleLib.UI.Colors.Accent, s.Sel)
                    LimuleLib.UI.DrawTruncated(s, key, "LimuleLib_Font_Subtitle_Small", SW(12), h / 2, w - SW(48), tcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, s:IsHovered())
                    local n = countFor(map[key])
                    if n > 0 then
                        draw.SimpleText(n, "LimuleLib_Font_Tiny", w - SW(14), h / 2, LimuleLib.UI.Colors.Accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end
                b.DoClick = function() selected = key rebuildRight() end
            end
        end
    end

    -- Ajout d'une clé (ex. job) choisie hors config, via f.allKeys() = options.
    if f.allKeys then
        local addKeyBtn = addDropdown(header, "+ JOB", function()
            local taken = {}
            for _, k in ipairs(keys) do taken[k] = true end
            local opts = {}
            for _, o in ipairs(f.allKeys()) do
                if not taken[o.value] then opts[#opts + 1] = o end
            end
            return opts
        end, function(value)
            if not table.HasValue(keys, value) then
                keys[#keys + 1] = value
                table.sort(keys)
            end
            map[value] = map[value] or {}
            selected = value
            rebuildLeft()
            rebuildRight()
        end)
        addKeyBtn:Dock(RIGHT)
        addKeyBtn:DockMargin(0, SH(6), SW(8), SH(6))
        addKeyBtn:SetWide(SW(220))
    end

    rebuildLeft()
    rebuildRight()
end

-- map : clé -> liste de classes (strlist par clé).
local function mapDetail(parent, f, store)
    local options = (f.options and f.options()) or {}
    keyedDetail(parent, f, store,
        function(rc, key, map)
            renderStrList(rc, map[key], options, f.itemLabel, {
                title = (f.itemLabel and ("Ajouter des " .. f.itemLabel .. "s") or "Ajouter") .. "  ·  " .. key,
                preview = f.preview,
                searchHint = f.searchHint,
            })
        end,
        function(list) return #(list or {}) end)
end

-- levelmap : clé -> { classe = niveau } (renderLevelList par clé).
local function levelmapDetail(parent, f, store)
    local options = (f.options and f.options()) or {}
    local lvMin, lvMax = f.levelMin or 0, f.levelMax or 999
    keyedDetail(parent, f, store,
        function(rc, key, map) renderLevelList(rc, map[key], options, lvMin, lvMax) end,
        function(tbl) return table.Count(tbl or {}) end)
end

function LimuleLib.UI.OpenConfigEditor(id)
    local def = LimuleLib.ServerConfig and LimuleLib.ServerConfig.GetAll()[id]
    if not def then return end
    if not LocalPlayer():IsSuperAdmin() then
        if LimuleLib.Notify then LimuleLib.Notify(LocalPlayer(), "Réservé aux superadmins.", LIMULE_NOTIFY_ERROR, 4) end
        return
    end

    local working = table.Copy(LimuleLib.ServerConfig.Get(id) or def._defaults or {})

    -- fenêtre plus grande si la config contient une section (liste detail / map / ...).
    local big = false
    for _, f in ipairs(def.fields) do
        if (f.type == "list" and f.detail) or f.type == "map" or f.type == "levelmap" or f.type == "strlist" or f.type == "pickmap" or (f.type == "custom" and f.side) then big = true break end
    end
    local frame = LimuleLib.UI.CreateFrame(big and SW(1240) or SW(840), big and SH(1040) or SH(660),
        "CONFIG - " .. LimuleLib.UI.Upper(def.name or id))

    -- se ferme avec le menu parent (si ouvert depuis lui).
    local parentMenu = LimuleLib.UI._SettingsFrame
    if IsValid(parentMenu) then
        parentMenu._subFrames = parentMenu._subFrames or {}
        table.insert(parentMenu._subFrames, frame)
    end

    local buildFields, renderField, masterDetail, showTab
    local currentTab

    -- barre du bas (dockée AVANT le scroll pour qu'il remplisse au-dessus).
    local bar = vgui.Create("DPanel", frame)
    bar:Dock(BOTTOM)
    bar:SetTall(SH(54))
    bar:DockMargin(SW(14), SH(4), SW(14), SH(12))
    bar.Paint = function() end

    local saveBtn = LimuleLib.UI.CreateButton(bar, "ENREGISTRER", function()
        -- Une config peut fournir son propre canal d'enregistrement (def.onSave) ;
        -- un retour false garde la fenêtre ouverte (envoi impossible).
        if def.onSave then
            if def.onSave(working) == false then return end
        else
            ChrononLabsStreamNet.Send("LimuleLib.ServerConfig.Save", id, working)
        end
        frame:Close()
    end)
    saveBtn:Dock(RIGHT)
    saveBtn:SetWide(SW(180))

    local resetBtn = LimuleLib.UI.CreateButton(bar, "DEFAUTS", function()
        working = table.Copy(def._defaults or {})
        buildFields()
    end)
    resetBtn:Dock(RIGHT)
    resetBtn:SetWide(SW(150))
    resetBtn:DockMargin(0, 0, SW(10), 0)
    resetBtn:SetBackgroundColor(LimuleLib.UI.Colors.Dark)

    -- Sépare les champs : simples (scalaires) vs sections (list/map/levelmap/strlist).
    local simple, sections, sideFields = {}, {}, {}
    for _, f in ipairs(def.fields) do
        if f.type == "custom" and f.side then
            sideFields[#sideFields + 1] = f
        elseif f.type == "list" or f.type == "map" or f.type == "levelmap" or f.type == "strlist" or f.type == "pickmap" then
            sections[#sections + 1] = f
        else
            simple[#simple + 1] = f
        end
    end
    local sectionTabs = {}
    if #simple > 0 then sectionTabs[#sectionTabs + 1] = { name = "Général", fields = simple } end
    for _, f in ipairs(sections) do sectionTabs[#sectionTabs + 1] = { name = f.name or f.key, field = f } end

    --[[ Barre d'onglets posee a la main, avec passage a la ligne : une config
         peut avoir beaucoup de sections, et en Dock(LEFT) les derniers onglets
         sortaient du cadre. ]]--
    local TAB_W, TAB_H, TAB_GAP = SW(230), SH(46), SW(8)
    local tabBar
    if #sectionTabs > 1 then
        tabBar = vgui.Create("DPanel", frame)
        tabBar:Dock(TOP)
        tabBar:SetTall(TAB_H)
        tabBar:DockMargin(SW(16), SH(8), SW(16), SH(2))
        tabBar.Paint = function() end
        tabBar.PerformLayout = function(s, w)
            local kids = s:GetChildren()
            if #kids == 0 then return end

            local perRow = math.max(1, math.floor((w + TAB_GAP) / (TAB_W + TAB_GAP)))
            for i, b in ipairs(kids) do
                local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
                b:SetSize(TAB_W, TAB_H)
                b:SetPos(col * (TAB_W + TAB_GAP), row * (TAB_H + SH(6)))
            end

            local rows = math.ceil(#kids / perRow)
            local tall = rows * TAB_H + (rows - 1) * SH(6)

            -- SetTall relance un layout : n'agir que si la hauteur change, et
            -- prevenir le parent pour qu'il re-dock le scroll en dessous.
            if s:GetTall() ~= tall then
                s:SetTall(tall)
                s:InvalidateParent()
            end
        end
    end

    -- Colonne fixe a droite pour les panneaux custom side = true (ex. apercu 3D) : elle reste visible quand on fait defiler les champs.
    local side
    if #sideFields > 0 then
        side = vgui.Create("DPanel", frame)
        side:Dock(RIGHT)
        side:SetWide(SW(sideFields[1].width or 460))
        side:DockMargin(0, SH(8), SW(20), SH(8))
        side.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark) end
    end

    local scroll = LimuleLib.UI.CreateScrollPanel(frame)
    scroll:Dock(FILL)
    scroll:DockMargin(SW(20), SH(8), SW(20), SH(8))
    local p = scroll:GetCanvas()

    -- Master-detail : liste d'objets riches (gauche = liste, droite = fiche).
    masterDetail = function(parent, f, store)
        store[f.key] = store[f.key] or {}
        local arr = store[f.key]
        local selected = arr[1] and 1 or nil

        local block = vgui.Create("DPanel", parent)
        block:Dock(TOP)
        block:SetTall(SH(780))
        block:DockMargin(0, SH(12), 0, SH(6))
        block.Paint = function() end

        local header = vgui.Create("DPanel", block)
        header:Dock(TOP)
        header:SetTall(SH(40))
        header:DockMargin(0, 0, 0, SH(6))
        header.Paint = function(s, w, h)
            draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark)
            draw.SimpleText(LimuleLib.UI.Upper(f.name or f.key), "LimuleLib_Font_Subtitle_Small", SW(14), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local body = vgui.Create("DPanel", block)
        body:Dock(FILL)
        body.Paint = function() end

        local left = vgui.Create("DPanel", body)
        left:Dock(LEFT)
        left:SetWide(SW(380))
        left:DockMargin(0, 0, SW(8), 0)
        left.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark) end

        local search = ""
        local rebuildLeft, rebuildRight

        local searchBox = LimuleLib.UI.CreateTextEntry(left)
        searchBox:Dock(TOP)
        searchBox:SetTall(SH(34))
        searchBox:DockMargin(SW(6), SH(6), SW(6), SH(4))
        searchBox:SetPlaceholderText("Rechercher...")
        searchBox.OnValueChange = function(_, val)
            search = string.lower(val or "")
            rebuildLeft()
        end

        local leftScroll = LimuleLib.UI.CreateScrollPanel(left)
        leftScroll:Dock(FILL)
        leftScroll:DockMargin(SW(6), 0, SW(4), SH(6))

        local rightBox = vgui.Create("DPanel", body)
        rightBox:Dock(FILL)
        rightBox:DockMargin(SW(10), 0, 0, 0)
        rightBox.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark) end

        local right = LimuleLib.UI.CreateScrollPanel(rightBox)
        right:Dock(FILL)
        right:DockMargin(SW(12), SH(10), SW(8), SH(10))

        rebuildRight = function()
            for _, c in ipairs(right:GetCanvas():GetChildren()) do c:Remove() end
            local rc = right:GetCanvas()
            local entry = selected and arr[selected]
            if not entry then
                local lbl = LimuleLib.UI.CreateLabel(rc, "Sélectionne une entrée à gauche, ou ajoute-en une.", "LimuleLib_Font_Subtitle", LimuleLib.UI.Colors.TextDim)
                lbl:Dock(TOP)
                lbl:DockMargin(SW(6), SH(8), 0, 0)
                return
            end
            for _, subf in ipairs(f.entry or {}) do
                renderField(rc, subf, entry)
            end
            local del = LimuleLib.UI.CreateButton(rc, "SUPPRIMER CETTE ENTREE", function()
                table.remove(arr, selected)
                selected = arr[1] and 1 or nil
                rebuildLeft()
                rebuildRight()
            end)
            del:Dock(TOP)
            del:SetTall(SH(42))
            del:DockMargin(0, SH(12), 0, 0)
            del:SetBackgroundColor(LimuleLib.UI.Colors.Dark)
            del.PaintOver = function(s, w, h)
                local d = LimuleLib.UI.Colors.Danger
                surface.SetDrawColor(d.r, d.g, d.b, 150)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            -- animation d'ouverture de la fiche
            LimuleLib.UI.AnimateChildren(rc, 0.18)
        end

        rebuildLeft = function()
            for _, c in ipairs(leftScroll:GetCanvas():GetChildren()) do c:Remove() end
            local lc = leftScroll:GetCanvas()
            for i, entry in ipairs(arr) do
                local show = true
                if search ~= "" then
                    local hay = string.lower(tostring(entry[f.display] or entry.name or entry.class or ""))
                    for _, subf in ipairs(f.entry or {}) do
                        if (subf.type == "string" or subf.type == "text") and isstring(entry[subf.key]) then
                            hay = hay .. " " .. string.lower(entry[subf.key])
                        end
                    end
                    show = string.find(hay, search, 1, true) ~= nil
                end

                if show then
                    local b = vgui.Create("DButton", lc)
                    b:SetText("")
                    b:Dock(TOP)
                    b:SetTall(SH(44))
                    b:DockMargin(0, 0, 0, SH(6))
                    b.Hover = 0
                    b.Sel = 0
                    b.Paint = function(s, w, h)
                        s.Hover = LimuleLib.UI.Lerp(s.Hover, s:IsHovered() and 1 or 0, 12)
                        s.Sel = LimuleLib.UI.Lerp(s.Sel, (selected == i) and 1 or 0, 12)
                        draw.RoundedBox(SH(4), 0, 0, w, h, blend(LimuleLib.UI.Colors.Panel, LimuleLib.UI.Colors.Button, s.Hover * 0.6))
                        if s.Sel > 0.01 then
                            local a = LimuleLib.UI.Colors.Accent
                            surface.SetDrawColor(a.r, a.g, a.b)
                            local barH = h * 0.6 * s.Sel
                            surface.DrawRect(0, (h - barH) / 2, SW(4), barH)
                        end
                        local tcol = blend(LimuleLib.UI.Colors.TextDim, LimuleLib.UI.Colors.Text, s.Hover)
                        tcol = blend(tcol, LimuleLib.UI.Colors.Accent, s.Sel)
                        local label = tostring(entry[f.display] or entry.name or entry.class or ("#" .. i))
                        LimuleLib.UI.DrawTruncated(s, label, "LimuleLib_Font_Subtitle_Small", SW(12), h / 2, w - SW(20),
                            tcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, s:IsHovered())
                    end
                    b.DoClick = function() selected = i rebuildRight() end
                end
            end
        end

        local addBtn = LimuleLib.UI.CreateButton(header, "+ AJOUTER", function()
            local e = {}
            for _, subf in ipairs(f.entry or {}) do e[subf.key] = subf.default end
            table.insert(arr, e)
            selected = #arr
            rebuildLeft()
            rebuildRight()
        end)
        addBtn:Dock(RIGHT)
        addBtn:DockMargin(0, SH(6), SW(8), SH(6))
        addBtn:SetWide(SW(150))

        rebuildLeft()
        rebuildRight()
    end

    -- Liste inline (peu de sous-champs étroits). add/remove reconstruit l'éditeur.
    local function inlineList(parent, f, store)
        store[f.key] = store[f.key] or {}
        local arr = store[f.key]

        local hdr = vgui.Create("DPanel", parent)
        hdr:Dock(TOP)
        hdr:SetTall(SH(46))
        hdr:DockMargin(0, SH(8), 0, SH(6))
        hdr.Paint = function(s, w, h)
            draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark)
            draw.SimpleText(LimuleLib.UI.Upper(f.name or f.key), "LimuleLib_Font_Subtitle_Small", SW(14), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        -- (?) du bandeau : ce que fait le système dans son ensemble, par
        -- opposition aux (?) de colonnes qui expliquent une valeur.
        if f.help and f.help ~= "" then
            surface.SetFont("LimuleLib_Font_Subtitle_Small")
            local tw = surface.GetTextSize(LimuleLib.UI.Upper(f.name or f.key))
            LimuleLib.UI.CreateHelp(hdr, f.help, f.name or f.key, SH(20))
                :SetPos(SW(14) + tw + SW(8), (SH(46) - SH(20)) / 2)
        end

        local addBtn = LimuleLib.UI.CreateButton(hdr, "+ AJOUTER", function()
            local e = {}
            for _, subf in ipairs(f.entry or {}) do e[subf.key] = subf.default end
            table.insert(arr, e)
            buildFields()
        end)
        addBtn:Dock(RIGHT)
        addBtn:DockMargin(0, SH(8), SW(10), SH(8))
        addBtn:SetWide(SW(150))

        -- Intitulés de colonnes, seulement s'il y a quelque chose en dessous.
        if #arr > 0 then makeEntryHeader(parent, f) end

        for i, entry in ipairs(arr) do
            makeEntryRow(parent, f, entry, function()
                table.remove(arr, i)
                buildFields()
            end)
        end
    end

    -- Rend un champ unique lié à store[f.key].
    renderField = function(parent, f, store)
        -- field.requires = fonction optionnelle (ex. présence d'un addon tiers) ; false -> champ masqué.
        if f.requires and not f.requires() then return end

        -- En-tête de section optionnel au-dessus du champ (field.header = "Titre").
        if f.header and f.header ~= "" then
            local hd = vgui.Create("DPanel", parent)
            hd:Dock(TOP)
            hd:SetTall(SH(32))
            hd:DockMargin(0, SH(16), 0, SH(2))
            hd.Paint = function(s, w, h)
                local txt = LimuleLib.UI.Upper(f.header)
                surface.SetFont("LimuleLib_Font_Subtitle_Small")
                local tw = surface.GetTextSize(txt)
                draw.SimpleText(txt, "LimuleLib_Font_Subtitle_Small", SW(2), h / 2, LimuleLib.UI.Colors.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                surface.SetDrawColor(LimuleLib.UI.Colors.Border)
                surface.DrawRect(SW(2) + tw + SW(12), h / 2, w - SW(2) - tw - SW(12), 1)
            end
        end

        local key = f.key
        local t = f.type

        if t == "bool" then
            local row = fieldRow(parent, f.name or key, f.help, f.reboot)
            local tog = LimuleLib.UI.CreateToggle(row, function() return store[key] end, function(v) store[key] = v end)
            tog:Dock(RIGHT)
            tog:DockMargin(0, SH(15), SW(12), SH(15)) -- → hauteur SH34, comme les toggles du menu
        elseif t == "choice" then
            local row = fieldRow(parent, f.name or key, f.help, f.reboot)
            local combo = LimuleLib.UI.CreateChoiceBox(row, f, store[key],
                function(value) store[key] = value end)
            combo:Dock(RIGHT)
            combo:DockMargin(0, SH(9), SW(12), SH(9))
            combo:SetWide(SW(f.width or 220))
        elseif t == "text" then
            local lbl = LimuleLib.UI.CreateLabel(parent, f.name or key, "LimuleLib_Font_Subtitle_Small", LimuleLib.UI.Colors.TextDim)
            lbl:Dock(TOP)
            lbl:DockMargin(SW(2), SH(12), 0, SH(5))
            local te = LimuleLib.UI.CreateTextEntry(parent)
            te:Dock(TOP)
            te:SetTall(SH(160))
            te:DockMargin(0, 0, 0, SH(14))
            te:SetMultiline(true)
            te:SetText(tostring(store[key] == nil and "" or store[key]))
            te.OnValueChange = function(_, val) store[key] = val end
        elseif (t == "int" or t == "float") and f.min and f.max and f.slider ~= false then
            local sl = LimuleLib.UI.CreateSlider(parent, f.min, f.max, f.name or key)
            sl:Dock(TOP)
            sl:DockMargin(SW(2), 0, SW(2), SH(14))
            sl:SetDecimals(f.decimals or (t == "float" and 2 or 0))
            sl:SetValue(tonumber(store[key]) or f.default or f.min)
            sl.OnValueChanged = function(_, v) store[key] = v end
            -- unites Source = pouces : 1 u = 2,54 cm
            if f.meters then
                sl:SetHint(function(v) return "(" .. string.gsub(string.format("%.2f", v * 0.0254), "%.", ",") .. " m)" end)
            end
            if (f.help and f.help ~= "") or f.reboot then
                surface.SetFont("LimuleLib_Font_Subtitle_Small")
                local x = surface.GetTextSize(f.name or key) + SW(8)
                if f.help and f.help ~= "" then
                    LimuleLib.UI.CreateHelp(sl, f.help, f.name, SH(18)):SetPos(x, 0)
                    x = x + SH(18) + SW(5)
                end
                if f.reboot then
                    LimuleLib.UI.CreateHelp(sl, rebootText(f.reboot), "Pas en direct", SH(18), REBOOT_ICON, LimuleLib.UI.Colors.Warning, "LimuleLib_Font_Icons_Small", true):SetPos(x, 0)
                end
            end
        elseif t == "list" then
            if f.detail then masterDetail(parent, f, store) else inlineList(parent, f, store) end
        elseif t == "map" then
            mapDetail(parent, f, store)
        elseif t == "levelmap" then
            levelmapDetail(parent, f, store)
        elseif t == "strlist" then
            store[key] = store[key] or {}
            local blk = vgui.Create("DPanel", parent)
            blk:Dock(TOP)
            blk:SetTall(SH(640))
            blk:DockMargin(0, SH(8), 0, SH(4))
            blk.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark) end
            local sc = LimuleLib.UI.CreateScrollPanel(blk)
            sc:Dock(FILL)
            sc:DockMargin(SW(10), SH(8), SW(6), SH(8))
            renderStrList(sc:GetCanvas(), store[key], (f.options and f.options()) or {}, f.itemLabel)
        elseif t == "custom" then
            if f.render then f.render(parent, store, f) end
        elseif t == "pickmap" then
            -- Selecteur recherchable (options()) -> valeur numerique par entree.
            store[key] = store[key] or {}

            -- L'aide s'affiche en clair : la section occupe tout l'onglet, il n'y
            -- a pas de ligne de champ ou accrocher un rond "?".
            if f.help and f.help ~= "" then
                local hint = vgui.Create("DLabel", parent)
                hint:Dock(TOP)
                hint:DockMargin(SW(2), SH(8), SW(8), 0)
                hint:SetFont("LimuleLib_Font_Subtitle_Small")
                hint:SetTextColor(LimuleLib.UI.Colors.TextDim)
                hint:SetWrap(true)
                hint:SetAutoStretchVertical(true)
                hint:SetText(f.help)
            end

            local blk = vgui.Create("DPanel", parent)
            blk:Dock(TOP)
            blk:SetTall(SH(640))
            blk:DockMargin(0, SH(8), 0, SH(4))
            blk.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, LimuleLib.UI.Colors.Dark) end

            local sc = LimuleLib.UI.CreateScrollPanel(blk)
            sc:Dock(FILL)
            sc:DockMargin(SW(10), SH(8), SW(6), SH(8))
            renderLevelList(sc:GetCanvas(), store[key], (f.options and f.options()) or {},
                f.min or 0, f.max or 999, f.numLabel, f.addDefault, f.itemLabel, f.pickTitle)

        else -- string, ou nombre sans bornes -> champ texte
            local numeric = (t == "int" or t == "float")
            local row = fieldRow(parent, f.name or key, f.help, f.reboot)
            local te = LimuleLib.UI.CreateTextEntry(row)
            te:Dock(RIGHT)
            te:DockMargin(0, SH(9), SW(12), SH(9))
            te:SetWide(SW(f.width or 220))
            te:SetNumeric(numeric)
            te:SetText(tostring(store[key] == nil and "" or store[key]))
            te.OnValueChange = function(_, val) store[key] = numeric and (tonumber(val) or 0) or val end
        end
    end

    -- Rend une section (un onglet) dans le scroll.
    showTab = function(tab)
        currentTab = tab
        for _, c in ipairs(p:GetChildren()) do c:Remove() end

        -- rendue a chaque fois : DEFAUTS remplace `working`, le panneau doit lire la nouvelle table
        if side then
            for _, c in ipairs(side:GetChildren()) do c:Remove() end
            for _, f in ipairs(sideFields) do
                if f.render then f.render(side, working, f) end
            end
        end

        if tab.fields then
            for _, f in ipairs(tab.fields) do renderField(p, f, working) end
        elseif tab.field then
            renderField(p, tab.field, working)
        end
        LimuleLib.UI.AnimateChildren(p)
    end

    -- buildFields (réinit/reset, add/remove liste inline) = re-rend l'onglet courant.
    buildFields = function() if currentTab then showTab(currentTab) end end

    if tabBar then
        for _, tab in ipairs(sectionTabs) do
            local b = vgui.Create("DButton", tabBar)
            b:SetText("")
            b.Hover = 0
            b.Sel = 0
            b.Paint = function(s, w, h)
                s.Hover = LimuleLib.UI.Lerp(s.Hover, s:IsHovered() and 1 or 0, 12)
                s.Sel = LimuleLib.UI.Lerp(s.Sel, (currentTab == tab) and 1 or 0, 12)
                draw.RoundedBox(SH(4), 0, 0, w, h, blend(LimuleLib.UI.Colors.Panel, LimuleLib.UI.Colors.Button, math.max(s.Hover * 0.5, s.Sel)))
                if s.Sel > 0.01 then
                    local a = LimuleLib.UI.Colors.Accent
                    surface.SetDrawColor(a.r, a.g, a.b, 255 * s.Sel)
                    surface.DrawRect(0, h - SH(3), w, SH(3))
                end
                local tcol = blend(LimuleLib.UI.Colors.TextDim, LimuleLib.UI.Colors.Text, math.max(s.Hover, s.Sel))
                LimuleLib.UI.DrawTruncated(s, LimuleLib.UI.Upper(tab.name), "LimuleLib_Font_Subtitle_Small", w / 2, h / 2, w - SW(16), tcol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, s:IsHovered())
            end
            b.DoClick = function() showTab(tab) end
        end
    end

    showTab(sectionTabs[1])
end

