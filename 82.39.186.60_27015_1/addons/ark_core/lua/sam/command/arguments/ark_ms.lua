-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_ms.lua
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

-- Types de Mangekyou Sharingan accordables par admin (attribut perso ark_ms).
-- "" = aucun. "madara" pilote en interne le module ex-Indra (flag conservé
-- Ark_IndraMSJ_Active) — voir project_uchiha_pupille_unification.
ARK_MS_TYPES = ARK_MS_TYPES or { "itachi", "shisui", "sasuke", "madara", "obito", "sarada" }

local function isValidMS(v)
    v = string.lower(tostring(v or ""):Trim())
    if v == "" or v == "none" or v == "aucun" then return true, "" end
    for _, t in ipairs(ARK_MS_TYPES) do
        if t == v then return true, t end
    end
    return false, nil
end
ARK_IsValidMSType = isValidMS

command.new_argument("ark_ms")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        local ok, val = isValidMS(input)
        if not ok then
            if IsValid(ply) then ply:ChatPrint("[ARK] Type de MS inconnu: " .. tostring(input)) end
            return false
        end
        result[n] = val
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Type MS")

        combo:AddChoice("Aucun")
        for _, t in ipairs(ARK_MS_TYPES) do
            combo:AddChoice(t)
        end

        combo:SetValue("Aucun")
        setResult("")

        function combo:OnSelect(_, value)
            setResult(value == "Aucun" and "" or value)
        end

        return combo
    end)
    :AutoComplete(function(arg, result, text)
        text = string.lower(tostring(text or ""):Trim())
        table.insert(result, "none")
        for _, t in ipairs(ARK_MS_TYPES) do
            if text == "" or string.find(t, text, 1, true) then
                table.insert(result, t)
            end
        end
    end)
:End()

