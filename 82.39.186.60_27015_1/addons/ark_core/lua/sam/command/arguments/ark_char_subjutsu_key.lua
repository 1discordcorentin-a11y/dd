-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_char_subjutsu_key.lua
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

if SAM_LOADED then return end

local sam, command = sam, sam.command

if CLIENT then
    net.Receive("ARK_SAM_SendCharSubJutsus", function()
        local reqId = net.ReadUInt(16)
        local count = net.ReadUInt(8)
        local list  = {}
        for i = 1, count do
            local key   = net.ReadString()
            local level = net.ReadUInt(8)
            list[i] = { key = key, level = level }
        end

        local handler = ARK_SAM_CharSubJutsuHandlers and ARK_SAM_CharSubJutsuHandlers[reqId]
        if handler then
            ARK_SAM_CharSubJutsuHandlers[reqId] = nil
            handler(list)
        end
    end)

    ARK_SAM_CharSubJutsuHandlers = ARK_SAM_CharSubJutsuHandlers or {}
end

if SERVER then
    util.AddNetworkString("ARK_SAM_RequestCharSubJutsus")
    util.AddNetworkString("ARK_SAM_SendCharSubJutsus")

    local function canRequest(ply)
        if not IsValid(ply) then return false end
        if ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(ply) then return true end
        return ply:IsAdmin()
    end

    -- CADENCE PAR STAFF : une lecture en base toutes les 0,2 s au plus, comme
    -- l'annuaire. Une demande arrivee trop tot n'est pas perdue : elle remplace
    -- celle qui attend et part a la fin de la fenetre (le client n'ecoute que
    -- la reponse a sa derniere demande).
    local CADENCE = 0.2
    local function Cadencer(ply, servir)
        local now = CurTime()
        local libre = ply._ark_charsub_libre or 0
        if libre <= now then
            ply._ark_charsub_libre = now + CADENCE
            return servir()
        end
        local dejaPrevue = ply._ark_charsub_attente ~= nil
        ply._ark_charsub_attente = servir
        if dejaPrevue then return end
        timer.Simple(libre - now, function()
            if not IsValid(ply) then return end
            local suite = ply._ark_charsub_attente
            ply._ark_charsub_attente = nil
            if not suite then return end
            ply._ark_charsub_libre = CurTime() + CADENCE
            suite()
        end)
    end

    net.Receive("ARK_SAM_RequestCharSubJutsus", function(_, ply)
        if not canRequest(ply) then return end
        local reqId  = net.ReadUInt(16)
        local charId = net.ReadUInt(32)
        if charId == 0 then return end
        if not SUBJUTSU_TABLE then return end
        if not ArkaiaDB or not ArkaiaDB.ArkaiaRunQuery then return end

        Cadencer(ply, function()
            local q = string.format(
                "SELECT jutsu_key, jutsu_level FROM %s WHERE ark_char_id = %d ORDER BY jutsu_key ASC;",
                SUBJUTSU_TABLE, charId
            )
            ArkaiaDB:ArkaiaRunQuery(q, function(rows)
                if not IsValid(ply) then return end
                local list = rows or {}

                local function sendList(merged)
                    if not IsValid(ply) then return end
                    net.Start("ARK_SAM_SendCharSubJutsus")
                        net.WriteUInt(reqId, 16)
                        net.WriteUInt(math.min(#merged, 255), 8)
                        for i = 1, math.min(#merged, 255) do
                            net.WriteString(merged[i].jutsu_key or "")
                            net.WriteUInt(tonumber(merged[i].jutsu_level) or 1, 8)
                        end
                    net.Send(ply)
                end

                -- Ajoute aussi les taijutsu (portes incluses) du personnage
                if TAIJUTSU_TABLE then
                    local tq = string.format(
                        "SELECT jutsu_key, jutsu_level FROM %s WHERE ark_char_id = %d ORDER BY jutsu_key ASC;",
                        TAIJUTSU_TABLE, charId
                    )
                    ArkaiaDB:ArkaiaRunQuery(tq, function(taiRows)
                        if not IsValid(ply) then return end
                        local merged = {}
                        for _, r in ipairs(list) do merged[#merged + 1] = r end
                        for _, r in ipairs(taiRows or {}) do merged[#merged + 1] = r end
                        sendList(merged)
                    end)
                else
                    sendList(list)
                end
            end)
        end)
    end)
end

command.new_argument("ark_char_subjutsu_key")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()
        if input == "" then
            ply:ChatPrint("[ARK] Clé subjutsu invalide.")
            return false
        end
        result[n] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local panel, combo = ARK_SAM_UI.BuildSearchCombo(buttons, {
            hint        = arg.hint or "SubJutsu du personnage",
            searchHint  = "Rechercher un subjutsu...",
            timerPrefix = "ark_charjutsu",
        })
        setResult(nil)

        local currentList    = {}
        local currentReqId   = 0

        combo._getChoices = function(search)
            search = search and string.lower(string.Trim(search)) or ""
            local choices = {}
            for _, entry in ipairs(currentList) do
                if search == "" or string.find(entry.name:lower(), search, 1, true) or string.find(entry.key:lower(), search, 1, true) then
                    choices[#choices + 1] = {
                        text  = entry.name .. "  [" .. entry.key .. "]  (niv." .. entry.level .. ")",
                        value = entry.key,
                    }
                end
            end
            return choices
        end

        combo._onSearchSelect = function(value, text)
            setResult(value)
        end

        local function onListReceived(list)
            if not IsValid(combo) then return end
            currentList = {}
            for _, row in ipairs(list) do
                local cfg = SUB_JUTSU_TREE and SUB_JUTSU_TREE[row.key]
                local name
                if cfg then
                    name = cfg.name or row.key
                elseif TAIJUTSU_TREE and TAIJUTSU_TREE[row.key] then
                    name = "[Taijutsu] " .. ((TAIJUTSU_TREE[row.key] and TAIJUTSU_TREE[row.key].name) or row.key)
                else
                    name = row.key
                end
                currentList[#currentList + 1] = {
                    key   = row.key,
                    level = row.level,
                    name  = name,
                }
            end
            table.sort(currentList, function(a, b) return a.name < b.name end)

            local first = combo._getChoices("")
            if first[1] then
                combo:SetValue(first[1].text)
                setResult(first[1].value)
            else
                combo:SetValue(arg.hint or "Aucun subjutsu")
                setResult(nil)
            end
        end

        local function requestJutsus(charId)
            if not charId or charId == 0 then
                currentList = {}
                combo:SetValue(arg.hint or "SubJutsu du personnage")
                setResult(nil)
                return
            end
            currentReqId = (currentReqId % 65535) + 1
            local reqId  = currentReqId

            ARK_SAM_CharSubJutsuHandlers = ARK_SAM_CharSubJutsuHandlers or {}
            ARK_SAM_CharSubJutsuHandlers[reqId] = onListReceived

            net.Start("ARK_SAM_RequestCharSubJutsus")
                net.WriteUInt(reqId, 16)
                net.WriteUInt(charId, 32)
            net.SendToServer()
        end

        body._charSelectedCallbacks = body._charSelectedCallbacks or {}
        table.insert(body._charSelectedCallbacks, requestJutsus)

        return panel
    end)
    :AutoComplete(function(arg, result, text)
        text = string.lower(string.Trim(text or ""))
        local function tryAdd(key, name)
            if #result >= 20 then return end
            name = string.lower(name or key)
            if text == "" or string.find(name, text, 1, true) or string.find(key:lower(), text, 1, true) then
                table.insert(result, key)
            end
        end
        if SUB_JUTSU_TREE then
            for key, cfg in pairs(SUB_JUTSU_TREE) do tryAdd(key, cfg and cfg.name) end
        end
        if TAIJUTSU_TREE then
            for key, cfg in pairs(TAIJUTSU_TREE) do tryAdd(key, cfg and cfg.name) end
        end
    end)
:End()

