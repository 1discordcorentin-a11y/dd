-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_classe.lua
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

local function getClasseList()
    local list = {}
    for k in SortedPairs(CLASS_SKILL_TREES or {}) do
        list[#list + 1] = k
    end
    return list
end

command.new_argument("ark_classe")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()
        if input == "" then
            result[n] = ""
            return
        end
        local found = false
        for k in pairs(CLASS_SKILL_TREES or {}) do
            if string.lower(k) == string.lower(input) then
                input = k
                found = true
                break
            end
        end
        if not found then
            if IsValid(ply) then ply:ChatPrint("[ARK] Classe inconnue: " .. input) else MsgN("[ARK] Classe inconnue: " .. input) end
            return false
        end
        result[n] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Classe")

        local list = getClasseList()
        for _, cls in ipairs(list) do
            local label = (CLASS_SKILL_TREES[cls] and CLASS_SKILL_TREES[cls].name) or cls
            combo:AddChoice(label)
        end

        if list[1] then
            local firstLabel = (CLASS_SKILL_TREES[list[1]] and CLASS_SKILL_TREES[list[1]].name) or list[1]
            combo:SetValue(firstLabel)
            setResult(list[1])
        end

        function combo:OnSelect(_, value)

            for k, data in pairs(CLASS_SKILL_TREES or {}) do
                local label = (data and data.name) or k
                if label == value then
                    setResult(k)
                    return
                end
            end
            setResult(value)
        end

        return combo
    end)
    :AutoComplete(function(arg, result, text)
        text = string.lower(tostring(text or ""):Trim())
        for k in SortedPairs(CLASS_SKILL_TREES or {}) do
            if text == "" or string.find(string.lower(k), text, 1, true) then
                table.insert(result, k)
            end
        end
    end)
:End()

