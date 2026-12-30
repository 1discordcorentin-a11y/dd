-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_jutsu_key.lua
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

-- Construit la liste complète : sub-jutsus + taijutsus (portes incluses)
local function getAllJutsus(search)
    local list = {}
    search = search and string.lower(string.Trim(search)) or ""

    local function add(key, name, tag)
        local nameLow = name:lower()
        local keyLow  = key:lower()
        local tagLow  = tag:lower()
        if search == ""
            or string.find(nameLow, search, 1, true)
            or string.find(keyLow,  search, 1, true)
            or string.find(tagLow,  search, 1, true) then
            list[#list + 1] = {
                key     = key,
                display = "[" .. tag .. "] " .. name .. "  [" .. key .. "]",
            }
        end
    end

    -- Sub-jutsus
    for key, cfg in pairs(SUB_JUTSU_TREE or {}) do
        add(key, (cfg and cfg.name or key), "Sub")
    end

    -- Taijutsu (portes incluses) (TAIJUTSU_TREE — shared)
    for key, cfg in pairs(TAIJUTSU_TREE or {}) do
        add(key, (cfg and cfg.name or key), "Tai")
    end

    table.sort(list, function(a, b) return a.display < b.display end)
    return list
end

command.new_argument("ark_jutsu_key")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()
        if input == "" then
            if IsValid(ply) then ply:ChatPrint("[ARK] Clé jutsu invalide.") else MsgN("[ARK] Clé jutsu invalide.") end
            return false
        end
        result[n] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local panel, combo = ARK_SAM_UI.BuildSearchCombo(buttons, {
            hint        = arg.hint or "Jutsu",
            searchHint  = "Rechercher (nom, key, sub, tai...)...",
            timerPrefix = "ark_jutsu_key",
        })
        setResult(nil)

        combo._getChoices = function(search)
            local entries  = getAllJutsus(search)
            local choices  = {}
            for i, entry in ipairs(entries) do
                choices[i] = { text = entry.display, value = entry.key }
            end
            return choices
        end

        combo._onSearchSelect = function(value, text)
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
        local list = getAllJutsus(text)
        for i = 1, math.min(#list, 25) do
            table.insert(result, list[i].key)
        end
    end)
:End()

