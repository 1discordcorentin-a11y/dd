-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_faction.lua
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

local function getFactionList()
    local list = {}
    if ARK_CHAR_WHITELIST and ARK_CHAR_WHITELIST.FACTIONS then
        for fac, ok in pairs(ARK_CHAR_WHITELIST.FACTIONS) do
            if ok then list[#list + 1] = fac end
        end
    end
    table.sort(list)
    return list
end

command.new_argument("ark_faction")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()
        if input == "" then
            if IsValid(ply) then ply:ChatPrint("[ARK] Faction invalide.") else MsgN("[ARK] Faction invalide.") end
            return false
        end
        local found = false
        for _, fac in ipairs(getFactionList()) do
            if string.lower(fac) == string.lower(input) then
                input = fac
                found = true
                break
            end
        end
        if not found then
            if IsValid(ply) then ply:ChatPrint("[ARK] Faction inconnue: " .. input) else MsgN("[ARK] Faction inconnue: " .. input) end
            return false
        end
        result[n] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Faction")

        local list = getFactionList()
        for _, fac in ipairs(list) do
            combo:AddChoice(fac)
        end

        if list[1] then
            combo:SetValue(list[1])
            setResult(list[1])
        end

        function combo:OnSelect(_, value)
            setResult(value)
        end

        return combo
    end)
    :AutoComplete(function(arg, result, text)
        text = string.lower(tostring(text or ""):Trim())
        for _, fac in ipairs(getFactionList()) do
            if text == "" or string.find(string.lower(fac), text, 1, true) then
                table.insert(result, fac)
            end
        end
    end)
:End()

