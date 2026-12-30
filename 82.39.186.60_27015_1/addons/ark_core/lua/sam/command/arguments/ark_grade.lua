-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_grade.lua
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

local function getGradeList()
    return ARK_GRADES_ORDERED or {
        "genin", "genin_confirme", "chunin", "kakunin",
        "tokubetsu_jonin", "jonin", "commandant_jonin", "kage", "sannin"
    }
end

local function getGradeLabel(key)
    if ARK_GRADES and ARK_GRADES[key] then
        return ARK_GRADES[key].label or key
    end
    return key
end

command.new_argument("ark_grade")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()
        if input == "" then
            if IsValid(ply) then ply:ChatPrint("[ARK] Grade invalide.") else MsgN("[ARK] Grade invalide.") end
            return false
        end
        local found = false
        for _, k in ipairs(getGradeList()) do
            if string.lower(k) == string.lower(input) or string.lower(getGradeLabel(k)) == string.lower(input) then
                input = k
                found = true
                break
            end
        end
        if not found then
            if IsValid(ply) then ply:ChatPrint("[ARK] Grade inconnu: " .. input) else MsgN("[ARK] Grade inconnu: " .. input) end
            return false
        end
        result[n] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Grade")

        local list = getGradeList()
        for _, k in ipairs(list) do
            combo:AddChoice(getGradeLabel(k))
        end

        if list[1] then
            combo:SetValue(getGradeLabel(list[1]))
            setResult(list[1])
        end

        function combo:OnSelect(_, value)
            for _, k in ipairs(getGradeList()) do
                if getGradeLabel(k) == value then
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
        for _, k in ipairs(getGradeList()) do
            if text == "" or string.find(string.lower(k), text, 1, true) or string.find(string.lower(getGradeLabel(k)), text, 1, true) then
                table.insert(result, k)
            end
        end
    end)
:End()

