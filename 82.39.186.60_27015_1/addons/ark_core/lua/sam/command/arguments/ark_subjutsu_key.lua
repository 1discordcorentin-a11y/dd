-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_subjutsu_key.lua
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

local function getJutsuList(search)
    local list = {}
    if not SUB_JUTSU_TREE and not TAIJUTSU_TREE then return list end
    search = search and string.lower(string.Trim(search)) or ""
    if SUB_JUTSU_TREE then
        for key, cfg in pairs(SUB_JUTSU_TREE) do
            local name = (cfg and cfg.name or key)
            -- modules de Mangekyou : listés pour régler leur NIVEAU (08/12/2026) ; le MS lui-même se pose avec /setms
            if cfg and cfg.setms then name = name .. " (niveau du MS)" end
            -- techniques retirées du jeu (13/11/2026) : ni données ni en parchemin
            if cfg and cfg.hide_from_inventory then continue end
            if search == "" or string.find(name:lower(), search, 1, true) or string.find(key:lower(), search, 1, true) then
                list[#list + 1] = { key = key, name = name }
            end
        end
    end
    if TAIJUTSU_TREE then
        for key, cfg in pairs(TAIJUTSU_TREE) do
            local name = "[Taijutsu] " .. (cfg and cfg.name or key)
            if search == "" or string.find(name:lower(), search, 1, true) or string.find(key:lower(), search, 1, true) then
                list[#list + 1] = { key = key, name = name }
            end
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

command.new_argument("ark_subjutsu_key")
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
            hint        = arg.hint or "SubJutsu",
            searchHint  = "Rechercher un subjutsu...",
            timerPrefix = "ark_jutsu",
        })
        setResult(nil)

        combo._getChoices = function(search)
            local list    = getJutsuList(search)
            local choices = {}
            for i, entry in ipairs(list) do
                choices[i] = { text = entry.name .. "  [" .. entry.key .. "]", value = entry.key }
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
        if not SUB_JUTSU_TREE and not TAIJUTSU_TREE then return end
        text = string.lower(string.Trim(text or ""))
        if SUB_JUTSU_TREE then
            for key, cfg in pairs(SUB_JUTSU_TREE) do
                local name = string.lower((cfg and cfg.name) or key)
                if cfg and cfg.hide_from_inventory then continue end   -- modules de MS gardés : niveau du MS (08/12)
                if text == "" or string.find(name, text, 1, true) or string.find(key:lower(), text, 1, true) then
                    table.insert(result, key)
                    if #result >= 20 then break end
                end
            end
        end
        if TAIJUTSU_TREE and #result < 20 then
            for key, cfg in pairs(TAIJUTSU_TREE) do
                local name = string.lower("[taijutsu] " .. ((cfg and cfg.name) or key))
                if text == "" or string.find(name, text, 1, true) or string.find(key:lower(), text, 1, true) then
                    table.insert(result, key)
                    if #result >= 20 then break end
                end
            end
        end
    end)
:End()

