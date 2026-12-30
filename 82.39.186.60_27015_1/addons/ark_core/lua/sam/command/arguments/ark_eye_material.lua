-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_eye_material.lua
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

local SPECIAL_EYES = {
    { name = "Normal (aucun)",          mat = "" },
    { name = "Sharingan 1",             mat = "models/ark_characters/ark_uchiha/ark_sharingan_1" },
    { name = "Sharingan 2",             mat = "models/ark_characters/ark_uchiha/ark_sharingan_2" },
    { name = "Sharingan 3",             mat = "models/ark_characters/ark_uchiha/ark_sharingan_3" },
    { name = "Mangekyo (Shisui)",       mat = "models/ark_characters/ark_eyecolor/ark_uchiha/ark_sharingan_cosmetique3" },
    { name = "Mangekyo (Sasuke)",       mat = "models/ark_characters/ark_eyecolor/ark_uchiha/ark_sharingan_cosmetique5" },
    { name = "Mangekyo (Itachi)",       mat = "models/ark_characters/ark_eyecolor/ark_uchiha/ark_sharingan_cosmetique7-1" },
    { name = "Mangekyo (Madara)",       mat = "models/ark_characters/ark_eyecolor/ark_uchiha/ark_sharingan_cosmetique4" },
    { name = "Byakugan",                mat = "models/ark_characters/ark_hyuga/ark_hyuga" },
    { name = "Ketsuryugan (Chinoike)",  mat = "models/ark_characters/ark_chinoike/ark_chinoike" },
    { name = "Soryugan (Mugen)",        mat = "models/ark_characters/ark_mugen/ark_mugen" },
    { name = "Senju",                   mat = "models/ark_characters/ark_senju/ark_senju" },
    { name = "Kibutsuji (Tomoe)",       mat = "ark_tomoe/ark_tomoe" },
    { name = "Izuno (Manekineko)",      mat = "models/ark_characters/ark_eyecolor/ark_toshi/ark_manekineko" },
}

local _cachedList
local function getEyeList()
    if _cachedList then return _cachedList end
    local list = {}
    for _, e in ipairs(SPECIAL_EYES) do list[#list + 1] = e end
    if ARK_REROLL_PUPILS and ARK_REROLL_PUPILS.Config and ARK_REROLL_PUPILS.Config.Palettes then
        for pid, pal in pairs(ARK_REROLL_PUPILS.Config.Palettes) do
            local mats = pal.materials
            if mats then
                for i = 1, (pal.count or #mats) do
                    if mats[i] then
                        list[#list + 1] = {
                            name = (pal.name or ("Palette " .. pid)) .. " #" .. i,
                            mat  = mats[i],
                        }
                    end
                end
            end
        end
    end
    _cachedList = list
    return list
end

command.new_argument("ark_eye_material")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        local mat = tostring(input or ""):Trim()
        -- UN CHEMIN DE MATERIAU, RIEN D'AUTRE.
        -- La valeur est stockee sur le personnage puis posee comme sous-materiau
        -- chez tous les clients qui le voient. On n'y admet que des caracteres de
        -- chemin, sans remontee de dossier (« .. ») : le menu propose une liste,
        -- la commande tapee a la main ne doit pas ouvrir davantage.
        if #mat > 200 or not string.match(mat, "^[%w_/%-%.]*$") or string.find(mat, "..", 1, true) then
            local m = "[ARK] Materiau d'oeil invalide."
            if IsValid(ply) then ply:ChatPrint(m) else MsgN(m) end
            return false
        end
        result[n] = mat
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local panel, combo = ARK_SAM_UI.BuildSearchCombo(buttons, {
            hint        = arg.hint or "Matériau oeil",
            searchHint  = "Rechercher un matériau...",
            timerPrefix = "ark_eye",
        })
        setResult(nil)

        local allEyes = getEyeList()

        combo._getChoices = function(search)
            search = string.lower(string.Trim(search or ""))
            local choices = {}
            for _, entry in ipairs(allEyes) do
                if search == "" or string.find(entry.name:lower(), search, 1, true) then
                    choices[#choices + 1] = { text = entry.name, value = entry.mat }
                end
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
:End()

