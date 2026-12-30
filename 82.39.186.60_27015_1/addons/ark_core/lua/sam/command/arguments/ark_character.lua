-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_character.lua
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
    ARK_SAM_CharComboActive = ARK_SAM_CharComboActive or {}

    net.Receive("ARK_SAM_SendCharacterList", function()
        -- Ignore les reponses perimees/desordonnees (meme fix que ark_id_character).
        local token = net.ReadUInt(16)
        local activeId = net.ReadUInt(32)   -- perso actuellement joue par la cible (0 = aucun)
        if token ~= (ARK_SAM_CharComboActive.token or 0) then return end

        local combo = ARK_SAM_CharComboActive.panel
        local setResult = ARK_SAM_CharComboActive.set_result
        local body = ARK_SAM_CharComboActive.body
        if not IsValid(combo) or not setResult then return end

        combo:Clear()
        combo._charIds = {}
        combo:SetValue(ARK_SAM_CharComboActive.hint or "Personnage")

        local count = net.ReadUInt(8)
        if count == 0 then
            combo:AddChoice("Aucun personnage")
            setResult(nil)
            if body and body._charSelectedCallbacks then
                for _, cb in ipairs(body._charSelectedCallbacks) do cb(nil) end
            end
            return
        end

        for i = 1, count do
            local charId = net.ReadUInt(32)
            local label = net.ReadString()
            combo:AddChoice(label)
            combo._charIds[#combo._charIds + 1] = charId
        end

        if combo._charIds[1] then
            -- Pre-selection : le perso EN LIGNE de la cible si present, sinon le 1er.
            local selIdx = 1
            if activeId and activeId > 0 then
                for i, id in ipairs(combo._charIds) do
                    if id == activeId then selIdx = i break end
                end
            end
            combo._selectedCharId = combo._charIds[selIdx]   -- fallback OnSelect (anti clic fantome)
            combo:SetValue(combo:GetOptionText(selIdx))
            setResult(combo._charIds[selIdx])
            if body and body._charSelectedCallbacks then
                for _, cb in ipairs(body._charSelectedCallbacks) do cb(combo._charIds[selIdx]) end
            end
        end
    end)
end

if SERVER then
    util.AddNetworkString("ARK_SAM_RequestCharacterList")
    util.AddNetworkString("ARK_SAM_SendCharacterList")

    local function canRequestCharList(ply)
        if not IsValid(ply) then return false end
        if ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(ply) then return true end
        if ply:IsAdmin() then return true end
        if ply.HasPermission and (ply:HasPermission("ark_char_rpk") or ply:HasPermission("ark_char_revive")) then
            return true
        end
        return false
    end

    -- CADENCE PAR STAFF : une lecture en base toutes les 0,2 s au plus, comme
    -- l'annuaire. Une demande arrivee trop tot n'est pas perdue : elle remplace
    -- celle qui attend et part a la fin de la fenetre (le client n'ecoute que
    -- la reponse a sa derniere demande).
    local CADENCE = 0.2
    local function Cadencer(ply, servir)
        local now = CurTime()
        local libre = ply._ark_charlist_libre or 0
        if libre <= now then
            ply._ark_charlist_libre = now + CADENCE
            return servir()
        end
        local dejaPrevue = ply._ark_charlist_attente ~= nil
        ply._ark_charlist_attente = servir
        if dejaPrevue then return end
        timer.Simple(libre - now, function()
            if not IsValid(ply) then return end
            local suite = ply._ark_charlist_attente
            ply._ark_charlist_attente = nil
            if not suite then return end
            ply._ark_charlist_libre = CurTime() + CADENCE
            suite()
        end)
    end

    net.Receive("ARK_SAM_RequestCharacterList", function(_, ply)
        if not canRequestCharList(ply) then return end

        local token = net.ReadUInt(16)
        local steamID64 = net.ReadString() or ""
        if #steamID64 < 17 then return end
        if not ArkaiaDB or not ArkaiaDB.ArkaiaRunQuery or not ArkaiaDB.connection then return end

        Cadencer(ply, function()
            local q = string.format([[
                SELECT c.ark_char_id, c.ark_firstname, c.ark_faction, c.ark_is_dead
                FROM ark_characters c
                INNER JOIN ark_players p ON c.ark_player_id = p.ark_id
                WHERE p.ark_steamid = '%s'
                ORDER BY c.ark_char_id ASC;
            ]], ARK_SQLEscape(steamID64))

            -- Perso actuellement joue par la cible (pre-selection cote client).
            local activeCharId = 0
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:SteamID64() == steamID64 then
                    activeCharId = tonumber(p.ark_char_id) or p:GetNWInt("CharacterId", 0) or 0
                    break
                end
            end

            ArkaiaDB:ArkaiaRunQuery(q, function(rows)
                net.Start("ARK_SAM_SendCharacterList")
                    net.WriteUInt(token, 16)  -- echo pour ignorer les reponses perimees
                    net.WriteUInt(activeCharId, 32)
                    local list = rows or {}
                    net.WriteUInt(#list, 8)
                    for _, row in ipairs(list) do
                        local firstname = row.ark_firstname or "?"
                        local faction = row.ark_faction or "?"
                        local dead = tonumber(row.ark_is_dead) == 1
                        local status = dead and "MORT" or "Vivant"
                        local label = string.format("#%s - %s (%s) [%s]",
                            tostring(row.ark_char_id), firstname, faction, status)
                        net.WriteUInt(tonumber(row.ark_char_id) or 0, 32)
                        net.WriteString(label)
                    end
                net.Send(ply)
            end)
        end)
    end)
end

command.new_argument("ark_character")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        local charId = tonumber(input)
        if not charId or charId <= 0 then
            ply:ChatPrint("[ARK] ID de personnage invalide.")
            return false
        end
        result[n] = charId
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Personnage")
        combo._charIds = {}

        ARK_SAM_CharComboActive.panel = combo
        ARK_SAM_CharComboActive.set_result = setResult
        ARK_SAM_CharComboActive.hint = arg.hint or "Personnage"
        ARK_SAM_CharComboActive.body = body

        local function clearCombo()
            if not IsValid(combo) then return end
            combo:Clear()
            combo._charIds = {}
            combo._selectedCharId = nil
            combo:SetValue(arg.hint or "Personnage")
            setResult(nil)
        end

        function combo:OnSelect()
            local idx = self:GetSelectedID()
            -- Retombe sur le dernier charId valide plutot que nil (un SetValue peut
            -- re-declencher OnSelect avec un GetSelectedID invalide -> clic fantome).
            local charId = (idx and self._charIds[idx]) or self._selectedCharId
            if not charId then
                setResult(nil)
                if body._charSelectedCallbacks then
                    for _, cb in ipairs(body._charSelectedCallbacks) do cb(nil) end
                end
                return
            end
            self._selectedCharId = charId
            setResult(charId)
            if body._charSelectedCallbacks then
                for _, cb in ipairs(body._charSelectedCallbacks) do cb(charId) end
            end
        end

        local function loadForPlayer(targetPly)
            clearCombo()
            if not IsValid(targetPly) then return end

            ARK_SAM_CharComboActive.token = ((ARK_SAM_CharComboActive.token or 0) % 65535) + 1
            if IsValid(combo) then combo:SetValue("Chargement...") end
            net.Start("ARK_SAM_RequestCharacterList")
                net.WriteUInt(ARK_SAM_CharComboActive.token, 16)
                net.WriteString(targetPly:SteamID64())
            net.SendToServer()
        end

        function combo:OnRemove()
            if ARK_SAM_CharComboActive.panel == self then
                ARK_SAM_CharComboActive.panel = nil
                ARK_SAM_CharComboActive.set_result = nil
            end
        end

        local function hookPlayerList()
            if not body.ply_list then return end
            local plyList = body.ply_list
            if plyList._arkCharHooked then return end
            plyList._arkCharHooked = true

            local prev = plyList.OnRowSelected
            plyList.OnRowSelected = function(...)
                if prev then prev(...) end
                local line = plyList:GetSelectedLine()
                if line and IsValid(line.ply) then
                    loadForPlayer(line.ply)
                else
                    clearCombo()
                end
            end

            local line = plyList:GetSelectedLine()
            if line and IsValid(line.ply) then
                loadForPlayer(line.ply)
            end
        end

        timer.Simple(0, hookPlayerList)
        timer.Simple(0.15, hookPlayerList)

        return combo
    end)
    :AutoComplete(function(arg, result, text)
        text = tonumber(text)
        if text and text > 0 then
            table.insert(result, tostring(text))
        end
    end)
:End()

