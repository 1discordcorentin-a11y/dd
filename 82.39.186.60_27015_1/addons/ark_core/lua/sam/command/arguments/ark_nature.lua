-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_nature.lua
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

local function getNatureList()
    local list = {}
    for k in SortedPairs(JUTSU_SKILL_TREES or {}) do
        list[#list + 1] = k
    end
    return list
end

command.new_argument("ark_nature")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()
        if input == "" then
            result[n] = ""
            return
        end
        local found = false
        for k in pairs(JUTSU_SKILL_TREES or {}) do
            if string.lower(k) == string.lower(input) then
                input = k
                found = true
                break
            end
        end
        if not found then
            if IsValid(ply) then ply:ChatPrint("[ARK] Nature inconnue: " .. input) else MsgN("[ARK] Nature inconnue: " .. input) end
            return false
        end
        result[n] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Nature")

        combo:AddChoice("Aucune")
        local list = getNatureList()
        for _, nat in ipairs(list) do
            combo:AddChoice(nat)
        end

        combo:SetValue("Aucune")
        setResult("")

        function combo:OnSelect(_, value)
            setResult(value == "Aucune" and "" or value)
        end

        return combo
    end)
    :AutoComplete(function(arg, result, text)
        text = string.lower(tostring(text or ""):Trim())
        for k in SortedPairs(JUTSU_SKILL_TREES or {}) do
            if text == "" or string.find(string.lower(k), text, 1, true) then
                table.insert(result, k)
            end
        end
    end)
:End()

