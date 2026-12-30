-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_item.lua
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

-- Le catalogue depasse 670 items. Le plafond etait a 80 sur une liste triee par
-- NOM : tout ce qui commence par une lettre tardive n'apparaissait jamais dans
-- le selecteur, et rien ne le disait. Les tenues « Tenue V3 … » etaient donc
-- impossibles a donner autrement qu'en tapant leur identifiant a la main.
local MAX_ITEMS_SHOWN = 200

local function collectItems(search)
    local items = {}
    if not ArkItemConfig then return items end

    search = string.lower(string.Trim(search or ""))

    for id, cfg in pairs(ArkItemConfig) do
        local name    = cfg.name or id
        local nameLow = string.lower(name)
        local idLow   = string.lower(id)

        local rang = nil
        if search == "" then
            rang = 3
        elseif string.sub(nameLow, 1, #search) == search or string.sub(idLow, 1, #search) == search then
            -- Ce qui COMMENCE par la recherche passe devant : sinon un mot
            -- frequent noyait la correspondance evidente sous 200 autres.
            rang = 1
        elseif string.find(nameLow, search, 1, true) or string.find(idLow, search, 1, true) then
            rang = 2
        end

        if rang then
            items[#items + 1] = { id = id, name = name, rang = rang }
        end
    end

    table.sort(items, function(a, b)
        if a.rang ~= b.rang then return a.rang < b.rang end
        return a.name < b.name
    end)
    return items
end

command.new_argument("ark_item")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()
        if input == "" or #input > 100 then
            ply:ChatPrint("[ARK] Item invalide.")
            return false
        end
        if not ArkItemConfig or not ArkItemConfig[input] then
            ply:ChatPrint("[ARK] Item inconnu: " .. input)
            return false
        end
        result[n] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local panel, combo = ARK_SAM_UI.BuildSearchCombo(buttons, {
            hint        = arg.hint or "Selectionner un item",
            searchHint  = "Rechercher un item (nom ou id)...",
            timerPrefix = "ark_item",
        })
        setResult(nil)

        combo._getChoices = function(search)
            local items   = collectItems(search or "")
            local choices = {}
            local shown   = math.min(#items, MAX_ITEMS_SHOWN)
            for i = 1, shown do
                choices[i] = { text = items[i].name .. "  (" .. items[i].id .. ")", value = items[i].id }
            end

            -- Une troncature MUETTE se lit comme « cet item n'existe pas ».
            -- On dit combien manquent, et quoi faire pour les atteindre.
            if #items > shown then
                choices[#choices + 1] = {
                    text  = string.format("… %d autres resultats — affine ta recherche", #items - shown),
                    value = nil,
                }
            end
            return choices
        end

        combo._onSearchSelect = function(value, text)
            -- La ligne « … N autres resultats » n'est pas un item : elle ne
            -- porte pas de valeur et ne doit rien selectionner.
            if not value then return end
            setResult(value)
        end

        local first = combo._getChoices("")
        if first[1] then
            combo:SetValue(first[1].text)
            setResult(first[1].value)
        end

        return panel
    end)
    :AutoComplete(function(arg, result, text)
        if not ArkItemConfig then return end
        text = string.lower(string.Trim(text or ""))
        if text == "" then return end

        -- Meme classement que le selecteur : ce qui commence par la recherche
        -- d'abord. L'ancienne version parcourait la config dans l'ordre de
        -- pairs() — donc au hasard — et coupait aux 25 premiers trouves : la
        -- correspondance evidente pouvait ne jamais sortir.
        local items = collectItems(text)
        for i = 1, math.min(#items, 50) do
            table.insert(result, items[i].id)
        end
    end)
:End()

