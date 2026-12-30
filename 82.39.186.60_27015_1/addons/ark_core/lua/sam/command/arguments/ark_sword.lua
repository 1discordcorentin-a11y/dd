-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_sword.lua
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

local MAX_SWORDS_SHOWN = 80

-- Une arme dont le coup special se debloque. Les entrees `coupSpecialSeul`
-- (la Perceuse du Kenjutsu Expert) ne sont pas des armes : leur deblocage
-- est celui de l'arme qui les porte.
local function aUnCoupSpecial(cfg)
    return cfg ~= nil and cfg.ability ~= nil and not cfg.coupSpecialSeul
end

-- Resout une saisie (classe exacte, "ark_swep_"+nom court, ou nom/classe en
-- substring unique) vers une classe d'epee ayant un coup special.
local function resolveSword(input)
    input = string.lower(string.Trim(tostring(input or "")))
    if input == "" then return nil end
    local cfgs = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.Swords
    if not cfgs then return nil end
    if aUnCoupSpecial(cfgs[input]) then return input end
    if aUnCoupSpecial(cfgs["ark_swep_" .. input]) then return "ark_swep_" .. input end
    local match, count = nil, 0
    for class, cfg in pairs(cfgs) do
        if aUnCoupSpecial(cfg) then
            local cl, nm = string.lower(class), string.lower(tostring(cfg.name or ""))
            if cl == input or nm == input then return class end
            if string.find(cl, input, 1, true) or string.find(nm, input, 1, true) then
                match = class ; count = count + 1
            end
        end
    end
    if count == 1 then return match end
    return nil
end

-- Liste des epees a coup special, filtree par recherche (nom ou classe).
local function collectSwords(search)
    local out = {}
    local cfgs = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.Swords
    if not cfgs then return out end
    search = string.lower(string.Trim(search or ""))
    for class, cfg in pairs(cfgs) do
        if aUnCoupSpecial(cfg) then
            local name    = cfg.name or class
            local nameLow = string.lower(name)
            local clLow   = string.lower(class)
            if search == "" or string.find(nameLow, search, 1, true) or string.find(clLow, search, 1, true) then
                out[#out + 1] = { id = class, name = name }
            end
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

command.new_argument("ark_sword")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        local class = resolveSword(input)
        if not class then
            if IsValid(ply) then ply:ChatPrint("[ARK] Epee inconnue ou ambigue : " .. tostring(input))
            else MsgN("[ARK] Epee inconnue ou ambigue : " .. tostring(input)) end
            return false
        end
        result[n] = class
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local panel, combo = ARK_SAM_UI.BuildSearchCombo(buttons, {
            hint        = arg.hint or "Selectionner une epee",
            searchHint  = "Rechercher une epee (nom ou classe)...",
            timerPrefix = "ark_sword",
        })
        setResult(nil)

        combo._getChoices = function(search)
            local swords  = collectSwords(search or "")
            local choices = {}
            for i = 1, math.min(#swords, MAX_SWORDS_SHOWN) do
                choices[i] = { text = swords[i].name .. "  (" .. swords[i].id .. ")", value = swords[i].id }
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
        local cfgs = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.Swords
        if not cfgs then return end
        text = string.lower(string.Trim(text or ""))
        local n = 0
        for class, cfg in pairs(cfgs) do
            if aUnCoupSpecial(cfg) then
                local nm = string.lower(cfg.name or class)
                if text == "" or string.find(nm, text, 1, true) or string.find(string.lower(class), text, 1, true) then
                    table.insert(result, class)
                    n = n + 1
                    if n >= 25 then break end
                end
            end
        end
    end)
:End()

