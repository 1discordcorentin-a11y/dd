-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_metier.lua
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

-- LE METIER D'ARTISANAT, EN LISTE DEROULANTE.
--
--  Trois postes seulement — atelier, forge, alchimie — plus « Aucun », qui est
--  la remise a zero. On lit la liste dans `ARK_CRAFT.POSTES` plutot que de la
--  recopier : le jour ou un quatrieme metier arrive, il apparait ici tout seul.
--
--  La casse et les accents ne comptent pas a la saisie : le gerant tape
--  « Forge » ou « forge », on retrouve la cle interne dans les deux cas.

local sam, command = sam, sam.command

local function Postes()
    local liste = {}
    for cle in SortedPairs(ARK_CRAFT and ARK_CRAFT.POSTES or {}) do
        liste[#liste + 1] = cle
    end
    return liste
end

local function Nom(cle)
    local p = ARK_CRAFT and ARK_CRAFT.POSTES and ARK_CRAFT.POSTES[cle]
    return (p and p.nom) or cle
end

command.new_argument("ark_metier")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()

        -- VIDE = RETRAIT DU METIER. C'est le cas d'usage principal de cette
        -- commande, il ne doit surtout pas etre traite comme une erreur.
        if input == "" or string.lower(input) == "aucun" or string.lower(input) == "vide" then
            result[n] = ""
            return
        end

        for cle in pairs(ARK_CRAFT and ARK_CRAFT.POSTES or {}) do
            if string.lower(cle) == string.lower(input)
               or string.lower(Nom(cle)) == string.lower(input) then
                result[n] = cle
                return
            end
        end

        if IsValid(ply) then ply:ChatPrint("[ARK] Metier inconnu: " .. input) end
        return false
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Metier")

        -- « Aucun » EN PREMIER, et selectionne par defaut : ouvrir la commande
        -- et valider tout de suite doit remettre a zero, pas donner un metier
        -- au hasard.
        combo:AddChoice("Aucun")
        for _, cle in ipairs(Postes()) do
            combo:AddChoice(Nom(cle))
        end

        combo:SetValue("Aucun")
        setResult("")

        -- On renvoie le LIBELLE, comme le fait l'argument de clan. `OnExecute`
        -- accepte le libelle autant que la cle interne : pas de second canal a
        -- maintenir, et la saisie au clavier suit exactement le meme chemin que
        -- le menu.
        function combo:OnSelect(_, value)
            setResult(value == "Aucun" and "" or value)
        end

        return combo
    end)
    :AutoComplete(function(arg, result, text)
        text = string.lower(tostring(text or ""):Trim())
        for _, cle in ipairs({ "vide" }) do
            if text == "" or string.find(cle, text, 1, true) then
                table.insert(result, cle)
            end
        end
        for _, cle in ipairs(Postes()) do
            if text == "" or string.find(string.lower(cle), text, 1, true) then
                table.insert(result, cle)
            end
        end
    end)
:End()

