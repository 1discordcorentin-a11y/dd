-- oink.industries
-- lua source: addons/ark_jutsu_editor/lua/autorun/client/cl_jutsu_editor.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local jutsuData = nil

net.Receive("JutsuEditor_SendData", function()
    local count = net.ReadUInt(16)
    jutsuData = {}

    for i = 1, count do
        local entry = {}
        entry.key       = net.ReadString()
        entry.displayId = net.ReadString()
        entry.source    = net.ReadString()
        entry.group     = net.ReadString()
        entry.name      = net.ReadString()
        entry.rank      = net.ReadString()
        entry.max_level = net.ReadUInt(8)

        entry.levels = {}

        local maxL = net.ReadUInt(8)
        for lvl = 1, maxL do
            local lvlInfo = { base = {}, override = {} }

            local baseCount = net.ReadUInt(16)
            for j = 1, baseCount do
                local field = net.ReadString()
                local typeId = net.ReadUInt(3)
                if typeId == 1 then
                    lvlInfo.base[field] = net.ReadFloat()
                elseif typeId == 2 then
                    lvlInfo.base[field] = net.ReadBool()
                elseif typeId == 3 then
                    lvlInfo.base[field] = net.ReadString()
                end
            end

            local oCount = net.ReadUInt(16)
            for j = 1, oCount do
                local field = net.ReadString()
                local typeId = net.ReadUInt(3)
                if typeId == 1 then
                    lvlInfo.override[field] = net.ReadFloat()
                elseif typeId == 2 then
                    lvlInfo.override[field] = net.ReadBool()
                elseif typeId == 3 then
                    lvlInfo.override[field] = net.ReadString()
                end
            end

            entry.levels[lvl] = lvlInfo
        end

        table.insert(jutsuData, entry)
    end

    OpenJutsuEditor()
end)

local function RequestJutsuData()
    net.Start("JutsuEditor_RequestData")
    net.SendToServer()
end

function OpenJutsuEditor()
    if not jutsuData then return end

    local frame = vgui.Create("DFrame")
    frame:SetSize(1000, 600)
    frame:Center()
    frame:SetTitle("Éditeur Jutsus (Overrides)")
    frame:MakePopup()

    local left = vgui.Create("DPanel", frame)
    left:Dock(LEFT)
    left:SetWide(280)
    left:DockMargin(5, 5, 5, 5)

    local right = vgui.Create("DPanel", frame)
    right:Dock(FILL)
    right:DockMargin(5, 5, 5, 5)

    local searchBox = vgui.Create("DTextEntry", left)
    searchBox:Dock(TOP)
    searchBox:SetPlaceholderText("Rechercher...")

    local jutsuListPanel = vgui.Create("DListView", left)
    jutsuListPanel:Dock(FILL)
    jutsuListPanel:AddColumn("Nom")
    jutsuListPanel:AddColumn("Nature/Clan")
    jutsuListPanel:AddColumn("Rang")

    local selectedEntry = nil
    local selectedLevel = 1
    local fieldsPanel

    local function RefreshJutsuList()
        jutsuListPanel:Clear()

        local query = string.lower(searchBox:GetValue() or "")
        for _, e in ipairs(jutsuData) do
            local txt = (e.name or "") .. " " .. (e.displayId or "") .. " " .. (e.group or "")
            if query == "" or string.find(string.lower(txt), query, 1, true) then
                local line = jutsuListPanel:AddLine(e.name or e.displayId, e.group or e.source, e.rank or "?")
                line._entry = e
            end
        end
    end

    searchBox.OnChange = RefreshJutsuList
    RefreshJutsuList()

    local levelCombo = vgui.Create("DComboBox", right)
    levelCombo:Dock(TOP)
    levelCombo:SetTall(25)
    levelCombo:SetValue("Niveau 1")

    local scroll = vgui.Create("DScrollPanel", right)
    scroll:Dock(FILL)

    local saveButton = vgui.Create("DButton", right)
    saveButton:Dock(BOTTOM)
    saveButton:SetTall(30)
    saveButton:SetText("Enregistrer les overrides")

    local currentEditors = {}

    local function BuildFields()
        if not selectedEntry then return end

        scroll:Clear()
        currentEditors = {}

        local lvlData = selectedEntry.levels[selectedLevel]
        if not lvlData then return end

        local base   = lvlData.base or {}
        local override = lvlData.override or {}

        for field, baseVal in pairs(base) do
            local row = scroll:Add("DPanel")
            row:Dock(TOP)
            row:SetTall(28)
            row:DockMargin(0, 0, 0, 4)

            local lbl = vgui.Create("DLabel", row)
            lbl:Dock(LEFT)
            lbl:SetWide(180)
            lbl:SetText(field .. " (base: " .. tostring(baseVal) .. ")")
            lbl:SetDark(true)

            local ed = vgui.Create("DTextEntry", row)
            ed:Dock(FILL)

            if override[field] ~= nil then
                ed:SetText(tostring(override[field]))
            else
                ed:SetText("")
            end

            currentEditors[field] = ed
        end
    end

    jutsuListPanel.OnRowSelected = function(lst, index, line)
        selectedEntry = line._entry
        selectedLevel = 1

        levelCombo:Clear()
        for i = 1, (selectedEntry.max_level or 1) do
            levelCombo:AddChoice("Niveau " .. i, i)
        end
        levelCombo:ChooseOptionID(1)
        BuildFields()
    end

    levelCombo.OnSelect = function(_, _, _, data)
        selectedLevel = data or 1
        BuildFields()
    end

    saveButton.DoClick = function()
        if not selectedEntry then return end

        local toSend = {}
        for field, ed in pairs(currentEditors) do
            local txt = ed:GetValue()
            if txt ~= "" then

                local num = tonumber(txt)
                if num ~= nil then
                    toSend[field] = num
                else
                    toSend[field] = txt
                end
            end
        end

        net.Start("JutsuEditor_SaveOverride")
        net.WriteString(selectedEntry.key)
        net.WriteUInt(selectedLevel, 8)

        net.WriteUInt(table.Count(toSend), 16)
        for k, v in pairs(toSend) do
            net.WriteString(k)
            local t = type(v)
            if t == "number" then
                net.WriteUInt(1, 3)
                net.WriteFloat(v)
            elseif t == "boolean" then
                net.WriteUInt(2, 3)
                net.WriteBool(v)
            else
                net.WriteUInt(3, 3)
                net.WriteString(tostring(v))
            end
        end
        net.SendToServer()
    end
end

