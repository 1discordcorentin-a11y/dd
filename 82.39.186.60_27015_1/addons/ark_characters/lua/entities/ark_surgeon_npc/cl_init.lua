-- oink.industries
-- lua source: addons/ark_characters/lua/entities/ark_surgeon_npc/cl_init.lua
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

include('shared.lua')

-- Fallback helper : si la valeur n'est pas dans la whitelist
-- (ex. ancien Vector string "0.81,0.62,0.47" pour skin, ou path hair
-- supprime), renvoie le defaut. Empeche la validation serveur de
-- rejeter "Invalid skin color" / "Invalid hair texture" au submit.
local function SafeWhitelisted(value, whitelist, default)
    if value and whitelist and whitelist[value] then return value end
    return default
end

net.Receive("Ark_OpenCharacterEditor", function()
    local charData = net.ReadTable()
    if not charData or not next(charData) then return end

    local draft = {}
    draft.name = charData.ark_firstname or ""
    draft.faction = string.lower(charData.ark_faction or "konoha")
    draft.gender = (charData.ark_sex == "Femme") and "girl" or "boy"
    draft.size = charData.ark_scale or 1
    draft.bodyModel = charData.ark_body_model
    draft.headModel = charData.ark_head_model

    local skinRaw = charData.ark_skin_color or "1,1,1"
    local skinVec = ARK_ToVector(skinRaw)

    -- Fallback aux defaults si les valeurs DB ne sont pas dans la
    -- whitelist (anciennes data avec Vector custom hoshi/etc.).
    local DEFAULT_SKIN = "models/ark_characters/ark_skincolor/ark_skincolor_peau2"
    local DEFAULT_HAIR = "models/ark_characters/hair_color/ark_haircolor_blanc1"
    local DEFAULT_EYES = "models/ark_characters/ark_eyecolor/ark_blanc1"

    local skin = SafeWhitelisted(skinRaw, ARK_CHAR_WHITELIST and ARK_CHAR_WHITELIST.SKIN_COLORS, DEFAULT_SKIN)
    local hair = ARK_EstCouleurLibre and (ARK_EstCouleurLibre(charData.ark_hair_submat)
            or (ARK_CHEVEUX2 and ARK_CHEVEUX2.Valide(charData.ark_hair_submat)))
        and charData.ark_hair_submat
        or SafeWhitelisted(charData.ark_hair_submat, ARK_CHAR_WHITELIST and ARK_CHAR_WHITELIST.HAIR_SUBMATS, DEFAULT_HAIR)
    local eyes = SafeWhitelisted(charData.ark_eye_submat_left, ARK_CHAR_WHITELIST and ARK_CHAR_WHITELIST.EYE_SUBMATS, DEFAULT_EYES)

    draft.submaterials = {
        hair = hair,
        eyes = eyes,
        face = "models/ark_characters/6",
        face_skin = skin,
        body_skin = skin
    }

    draft.colors = {
        face_skin = skinVec,
        body_skin = skinVec
    }

    draft.bodygroups = {
        hair = charData.ark_hair_bodygroup or 0
    }

    draft.flexs = util.JSONToTable(charData.ark_flex_data or "{}") or {}

    LocalPlayer().ActiveCreationDraft = draft
    _G.ARK_IS_EDITING_MODE = true

    local function openEditor()
        if _G.ARK_OpenSurgeonInWorld then
            _G.ARK_OpenSurgeonInWorld(draft)
        end

        -- Le nouvel ecran de creation sait rouvrir sur un personnage existant :
        -- meme visage, meme taille, et la taille y est reglable — ce que
        -- l'ancienne page ne proposait pas.
        if ArkCreator and ArkCreator.OuvrirEdition then
            ArkCreator.OuvrirEdition(charData)
            return
        end

        net.Start("Ark_OpenCharCreation")
        net.SendToServer()
    end
    if _G.ARK_PageTransitionFade then
        _G.ARK_PageTransitionFade(openEditor)
    else
        openEditor()
    end
end)

function ENT:Draw()
    self:DrawModel()
end

function ENT:IsTranslucent()
    return false
end

-- refresh

-- refresh

-- refresh

-- refresh

