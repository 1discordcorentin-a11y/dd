-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_select.lua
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

if not CLIENT then return end

-- 09/12/2026 (FPS) : materiau d'un bouton resolu une fois par chemin au lieu de Material() a chaque
-- image. Un materiau en erreur est redemande a chaque image, comme avant.
local ARK_MATS_UI = {}
local cvMatUI   -- coupe-circuit serveur ark_hud_menus_materiaux (sh_ark_hud_reglages.lua) : 0 = Material() a chaque image
local function MatUI(path, flags)
    cvMatUI = cvMatUI or GetConVar("ark_hud_menus_materiaux")
    if cvMatUI and not cvMatUI:GetBool() then return Material(path, flags) end
    local parFlags = ARK_MATS_UI[flags]
    if not parFlags then parFlags = {} ARK_MATS_UI[flags] = parFlags end
    local m = parFlags[path]
    if m then return m end
    m = Material(path, flags)
    if m and not m:IsError() then parFlags[path] = m end
    return m
end

surface.CreateFont("Ark_SelectName", {
    font = "Chinese Rocks Rg",
    size = 40,
    weight = 500,
    antialias = true,
})

surface.CreateFont("Ark_SelectName_Big", {
    font = "Chinese Rocks Rg",
    size = 56,
    weight = 700,
    antialias = true,
})

local SLOT_1_POS       = Vector(-10212.599609, -13291.400391, 11975.099609)
local SLOT_1_ANG       = Angle(0, -105.220001, 0)
local SLOT_1_SEQ       = "arkaia_custom_sit_02"
local SLOT_1_END_SEQ   = nil
local SLOT_1_END_DELAY = 0
local SLOT_1_FORWARD   = 145.0000
local SLOT_1_SCALE     = 2.2200

local SLOT_1_CCAM_POS  = Vector(-10254.799805, -13576.799805, 12040.099609)
local SLOT_1_CCAM_ANG  = Angle(10.885521, 74.780212, 0)

local SLOT_2_POS       = Vector(-10471.500000, -13225.900391, 11957.500000)
local SLOT_2_ANG       = Angle(0, -117.252998, 0)
local SLOT_2_SEQ       = "arkaia_custom_sit_04"
local SLOT_2_END_SEQ   = nil
local SLOT_2_END_DELAY = 0
local SLOT_2_FORWARD   = -10.0000
local SLOT_2_SCALE     = 2.8000
local SLOT_2_CCAM_POS  = Vector(-10486.500000, -13352.599609, 12092.500000)
local SLOT_2_CCAM_ANG  = Angle(10.885524, 62.747189, 0)

local SLOT_3_POS       = Vector(-10524.299805, -13166.700195, 12291.299805)
local SLOT_3_ANG       = Angle(0, -83.300056, 0)
local SLOT_3_SEQ       = "arkaia_custom_sit_05"
local SLOT_3_END_SEQ   = nil
local SLOT_3_END_DELAY = 0
local SLOT_3_FORWARD   = -2.0000
local SLOT_3_SCALE     = 2.1000
local SLOT_3_CCAM_POS  = Vector(-10469.400391, -13313.799805, 12377.299805)
local SLOT_3_CCAM_ANG  = Angle(10.885519, 96.699905, 0)

local CAM_BASE_POS = Vector(-10393.900391, -14060.000000, 12107.799805)
local CAM_BASE_ANG = Angle(-5.114640, 93.168198, 0)
local CAM_FOV      = 65

local CHAR_SLOTS = {
    [1] = { pos = SLOT_1_POS, ang = SLOT_1_ANG, sequence = SLOT_1_SEQ, endSequence = SLOT_1_END_SEQ, endDelay = SLOT_1_END_DELAY, forward = SLOT_1_FORWARD, scale = SLOT_1_SCALE, ccamPos = SLOT_1_CCAM_POS, ccamAng = SLOT_1_CCAM_ANG },
    [2] = { pos = SLOT_2_POS, ang = SLOT_2_ANG, sequence = SLOT_2_SEQ, endSequence = SLOT_2_END_SEQ, endDelay = SLOT_2_END_DELAY, forward = SLOT_2_FORWARD, scale = SLOT_2_SCALE, ccamPos = SLOT_2_CCAM_POS, ccamAng = SLOT_2_CCAM_ANG },
    [3] = { pos = SLOT_3_POS, ang = SLOT_3_ANG, sequence = SLOT_3_SEQ, endSequence = SLOT_3_END_SEQ, endDelay = SLOT_3_END_DELAY, forward = SLOT_3_FORWARD, scale = SLOT_3_SCALE, ccamPos = SLOT_3_CCAM_POS, ccamAng = SLOT_3_CCAM_ANG }
}

local HOVER_TRANSLATE_AMOUNT = 35
local HOVER_ROT_BLEND        = 0.18
local CAM_LERP_SPEED         = 6

local HOVER_RADIUS_ENTER = 180
local HOVER_RADIUS_EXIT  = 230
local HOVER_SOUND_COOLDOWN = 0.3

local SLOT_LABELS = { [1] = "SLOT_LEFT", [2] = "SLOT_MIDDLE", [3] = "SLOT_RIGHT" }

local BLINK_DURATION = 1.2

local LOBBY_MUSIC_PATH   = "slayn/arkaia/arkaia_x/lobby.mp3"
local LOBBY_MUSIC_VOLUME = 0.6

local Active = {
    menu        = nil,
    slots       = nil,
    hoveredSlot = nil,
    camPos      = nil,
    camAng      = nil,
    fadeMode    = nil,
    fadeStart   = 0,
    maxSlots    = 3
}

local function ClearActiveState()
    Active.menu             = nil
    Active.slots            = nil
    Active.hoveredSlot      = nil
    Active.camPos           = nil
    Active.camAng           = nil
    Active.fadeMode         = nil
    Active.fadeStart        = 0
    Active.endAnimPlaying   = false
    Active.endAnimSlot      = nil
    Active.endAnimCallback  = nil
    Active.creationMode     = nil
    Active.creationDraft    = nil
    Active.creationCancelBtn = nil
    Active.creationPanel    = nil
    Active.charactersList   = nil
    Active.maxSlots         = 3
    Active.lastCamRefresh   = 0
end

local SpawnSlotModel
local CleanupSlotModels
local ShowCharSelectBlackout

local CREATION_CAM_DIST = 130
local CREATION_CAM_UP   = 25

-- ───────────────────────────────────────────────────────────────
--  MISE AU POINT DE LA CAMERA DE CREATION — implementation unique.
--
--  L'ecran de selection et l'ecran ANIMATEUR ont chacun leur scene, leurs
--  slots et leur camera : deux copies du meme fichier. Le cadrage du createur,
--  lui, doit etre le meme des deux cotes — sinon les reglages tombent juste ici
--  et faux la-bas, et personne ne s'en apercoit avant la prochaine capture.
--
--  camPos/camAng : le cadrage de base du slot.
--  body          : le mannequin, pour lire son os de tete (peut etre nil).
--  cibleRepli    : ou viser si l'os n'est pas lisible.
--  pied          : le point d'ancrage au sol du mannequin — c'est autour de
--                  LUI que le modele grandit, donc autour de lui qu'on
--                  compense (voir le bloc « RECUL »).
-- ───────────────────────────────────────────────────────────────
function ARK_CreatorCamAppliquer(camPos, camAng, body, cibleRepli, pied)
    local f = _G.ARK_CreatorCamFocus
    if not f then return camPos, camAng end

    -- ON VISE L'OS DE TETE, PAS UNE HAUTEUR DEVINEE.
    --
    -- Deux raisons. Le mannequin est mis en scene a plus du double de sa taille
    -- (def.scale ~ 2,2) : une constante en unites monde tombe au niveau du
    -- ventre. Et il est ASSIS — sa tete n'est pas au-dessus de ses pieds.
    --
    -- L'os suit l'echelle ET l'animation. Le Think de ces ecrans appelle
    -- SetupBones a chaque image, la position est donc a jour.
    if not IsValid(body) then
        local iw = _G.ARK_CharCreator_InWorld
        body = iw and iw.body
    end

    local cible
    if IsValid(body) then
        -- `os` : l'os que la page regarde (les cicatrices du corps) ; la tete sinon.
        local os = f.os and body:LookupBone(f.os) or body:LookupBone("ValveBiped.Bip01_Head1")
        if os then
            local bp = body:GetBonePosition(os)
            if bp and bp:LengthSqr() > 1 then
                -- Le decalage vertical est en unites de MODELE : les sourcils
                -- sont plus haut que la machoire de quelques centimetres, pas
                -- de quelques metres.
                local ech = body:GetModelScale()
                if not ech or ech <= 0 then ech = 1 end
                cible = bp + Vector(0, 0, (f.hauteur or 0) * ech)
            end
        end
    end

    if not cible then
        cible = (cibleRepli or camPos) + Vector(0, 0, f.hauteur or 0)
    end

    -- RECUL SELON LA TAILLE, AVANT TOUT LE RESTE.
    --
    -- LE PIVOT, CE SONT LES PIEDS. Un modele est mis a l'echelle autour de son
    -- ORIGINE, c'est-a-dire de son point au sol : quand il grandit, ses pieds
    -- ne bougent pas et sa tete monte. Appliquer la MEME homothetie a la camera
    -- — meme centre, meme facteur — redonne donc exactement la meme image.
    --
    -- Les deux essais precedents pivotaient au mauvais endroit :
    --   · le long de l'axe de visee : ne compense que la profondeur, il
    --     manquait toute la montee de la tete ;
    --   · autour de la TETE : le point vise montait lui aussi, la camera
    --     descendait avec, et le personnage sortait par le haut.
    --
    -- Compensation VOLONTAIREMENT PARTIELLE : a compensation exacte l'image ne
    -- bouge plus du tout, et le joueur ne voit plus sa taille changer. On laisse
    -- passer mul^(1-FORCE) de croissance apparente — environ 8 % du plus petit
    -- au plus grand cran. Assez pour le voir, pas assez pour deborder.
    -- L'ANGLE NE CHANGE PAS. Une homothetie conserve les directions : le
    -- vecteur camera-sujet garde son orientation, seule sa longueur bouge. Le
    -- personnage reste donc a la meme place dans le cadre.
    local RECUL_FORCE = 0.55   -- 1 = compensation exacte, 0 = aucune
    local RECUL_AIR   = 1.05   -- un pouce de recul constant, pour l'air

    local mul = tonumber(_G.ARK_CreatorScaleMul)
    if pied and mul and mul > 0 then
        camPos = pied + (camPos - pied) * (math.pow(mul, RECUL_FORCE) * RECUL_AIR)
    end

    -- Negative = RECUL (etape « Corps » du createur : il faut le personnage en
    -- entier pour juger ventre, hanches et jambes). LerpVector extrapole : la
    -- camera s'eloigne de la cible sur le meme axe.
    local approche = math.Clamp(f.approche or 0, -0.8, 0.72)
    if math.abs(approche) > 0.001 then
        camPos = LerpVector(approche, camPos, cible)
        camAng = (cible - camPos):Angle()
    end

    local dist = camPos:Distance(cible)


    -- DECALAGE LATERAL. Le menu occupe le tiers droit de l'ecran : un
    -- personnage centre se colle au panneau et laisse un vide a gauche. On
    -- pousse la camera vers SA droite SANS re-viser — le sujet glisse donc vers
    -- la gauche du cadre, et le vide passe du bon cote.
    --
    -- Le vecteur droite se calcule a la main (forward x up) : le signe de
    -- Angle:Right() n'est pas le meme partout, celui d'un produit vectoriel ne
    -- bouge pas.
    local lat = tonumber(f.lateral) or 0
    if math.abs(lat) > 0.001 and dist > 1 then
        camPos = camPos + camAng:Forward():Cross(Vector(0, 0, 1)) * (dist * lat)
    end

    return camPos, camAng
end

-- ZONE DE MISE AU POINT. Le createur de personnage pose ici la partie du
-- visage qu'on est en train de regler ; la camera s'en rapproche, et la
-- lerp de CharSelectCalcView fait le fondu toute seule.
--
--   approche : 0 = plan d'ensemble, 1 = collee au point vise. Bornee a 0,75,
--              sinon on entre dans le modele.
--   hauteur  : ou viser sur la tete — les sourcils sont plus haut que la bouche.
--
-- Une table absente ou vide vaut « plan d'ensemble » : l'ecran de selection et
-- le chirurgien ne changent pas de comportement.
-- OU SE POSENT LES PIEDS DU MANNEQUIN DE CREATION.
--
-- Le modele grossit autour de son origine, qui est aux pieds : tout ce qui est
-- derriere elle recule d'autant, et un personnage assis contre un tronc finit
-- dedans des qu'on monte la taille. On l'avance donc de ce que son dos a
-- recule — mesure prise sur l'encombrement du modele, pas choisie a l'oeil.
--
-- La camera pivote sur ce meme point pour compenser l'echelle : les deux
-- doivent lire la MEME position, sinon le cadrage derive a mesure qu'on grandit.
local function PiedCreation(slotId)
    local def = CHAR_SLOTS[slotId]
    if not def then return nil end

    local avance = 0
    local slot = Active.slots and Active.slots[slotId]
    if slot and IsValid(slot.body) then
        local base = (slot.naturalScale or 1) * (def.scale or 1)
        local mul  = tonumber(_G.ARK_CreatorScaleMul) or 1
        avance = math.abs(slot.body:OBBMins().x) * base * (mul - 1)
    end
    return def.pos + def.ang:Forward() * ((def.forward or 0) + avance)
end

local function GetCreationCamTarget(slotId)
    local def = CHAR_SLOTS[slotId]
    if not def then return CAM_BASE_POS, CAM_BASE_ANG end

    local camPos, camAng
    if def.ccamPos and def.ccamPos:LengthSqr() > 1 then
        camPos, camAng = Vector(def.ccamPos), Angle(def.ccamAng or angle_zero)
    else
        local foot = def.pos + def.ang:Forward() * (def.forward or 0)
        local headPos = foot + Vector(0, 0, 60)
        camPos = headPos + def.ang:Forward() * CREATION_CAM_DIST + Vector(0, 0, CREATION_CAM_UP)
        camAng = (headPos - camPos):Angle()
    end

    local pied = PiedCreation(slotId) or def.pos
    return ARK_CreatorCamAppliquer(camPos, camAng,
        Active.slots and Active.slots[slotId] and Active.slots[slotId].body,
        pied + Vector(0, 0, 60), pied)
end

local CREATION_FACTIONS = { "Konoha", "Kiri", "Suna", "Nukenin" }
local CREATION_GENDERS  = { "Homme", "Femme" }
local CREATION_HAIRS = {
    { label = "Noir",   path = "models/ark_characters/hair_color/ark_haircolor_noire1" },
    { label = "Blanc",  path = "models/ark_characters/hair_color/ark_haircolor_blanc1" },
    { label = "Marron", path = "models/ark_characters/hair_color/ark_haircolor_marron1" },
    { label = "Bleu",   path = "models/ark_characters/hair_color/ark_haircolor_bleu1" },
    { label = "Rouge",  path = "models/ark_characters/hair_color/ark_haircolor_rouge1" },
    { label = "Rose",   path = "models/ark_characters/hair_color/ark_haircolor_rose" },
    { label = "Orange", path = "models/ark_characters/hair_color/ark_haircolor_orange" },
}
local CREATION_EYES = {
    { label = "Marron", path = "models/ark_characters/ark_eyecolor/ark_marron1" },
    { label = "Bleu",   path = "models/ark_characters/ark_eyecolor/ark_bleu1" },
    { label = "Vert",   path = "models/ark_characters/ark_eyecolor/ark_vert1" },
    { label = "Noir",   path = "models/ark_characters/ark_eyecolor/ark_noir1" },
}
local CREATION_SKINS = {
    { label = "Clair", path = "models/ark_characters/ark_skincolor/ark_skincolor_peau1" },
    { label = "Moyen", path = "models/ark_characters/ark_skincolor/ark_skincolor_peau5" },
    { label = "Foncé", path = "models/ark_characters/ark_skincolor/ark_skincolor_peau10" },
}
local CREATION_DEFAULT_HEAD = "models/arkaia/slayn/2/naruto_head/head_01.mdl"

local function ResolveFactionBodyModel(faction)
    if ARK_CHAR_FACTION_MODELS and ARK_CHAR_FACTION_MODELS[faction] then
        return ARK_CHAR_FACTION_MODELS[faction]
    end
    return ARK_CHAR_DEFAULT_MODEL or "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"
end

function _G.ARK_RespawnInWorldSlot(slotId, draft)
    local slot = Active.slots and Active.slots[slotId]
    local def  = CHAR_SLOTS[slotId]
    if not slot or not def or not draft then return nil, nil end

    if IsValid(slot.body) then SafeRemoveEntity(slot.body) end
    if IsValid(slot.head) then SafeRemoveEntity(slot.head) end
    slot.body, slot.head = nil, nil

    local f = draft.faction or "konoha"
    local capFaction = (f:sub(1,1):upper() .. f:sub(2):lower())
    local bodyMdl = (ARK_CHAR_FACTION_MODELS and ARK_CHAR_FACTION_MODELS[capFaction])
        or ARK_CHAR_DEFAULT_MODEL
        or "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"

    local fakeData = {
        ark_body_model       = draft.bodyModel or bodyMdl,
        ark_head_model       = draft.headModel or "models/arkaia/slayn/2/naruto_head/head_01.mdl",
        ark_hair_submat      = draft.submaterials and draft.submaterials.hair,
        ark_eye_submat_left  = draft.submaterials and draft.submaterials.eyes,
        ark_skin_color       = draft.submaterials and draft.submaterials.body_skin,
        ark_bandeau_submat   = draft.submaterials and draft.submaterials.bandeau_base,
        ark_hair_bodygroup   = (draft.bodygroups and draft.bodygroups.hair) or 0,
        ark_flex_data        = "",
        ark_scale            = "1",
        ark_faction          = string.lower(f),
        ark_is_dead          = "0",
    }

    local fallbackDef = {
        pos      = def.pos,
        ang      = def.ang,
        sequence = def.sequence,
        forward  = def.forward,
        scale    = def.scale,
    }
    local models = SpawnSlotModel(fakeData, fallbackDef)
    if models then
        slot.body         = models.body
        slot.head         = models.head
        slot.naturalScale = models.naturalScale
        return slot.body, slot.head
    end
    return nil, nil
end

local function ApplyCreationDraftToSlot(slotId)
    local slot  = Active.slots and Active.slots[slotId]
    local def   = CHAR_SLOTS[slotId]
    local draft = Active.creationDraft
    if not slot or not def or not draft then return end

    if IsValid(slot.body) then SafeRemoveEntity(slot.body) end
    if IsValid(slot.head) then SafeRemoveEntity(slot.head) end
    slot.body, slot.head = nil, nil

    local fakeData = {
        ark_body_model       = ResolveFactionBodyModel(draft.faction),
        ark_head_model       = CREATION_DEFAULT_HEAD,
        ark_hair_submat      = draft.hairSubmat,
        ark_eye_submat_left  = draft.eyeSubmat,
        ark_skin_color       = draft.skinColor,
        ark_bandeau_submat   = "",
        ark_hair_bodygroup   = 0,
        ark_flex_data        = "",
        ark_scale            = "1",
        ark_faction          = string.lower(draft.faction or "konoha"),
        ark_is_dead          = "0",
    }
    local fallbackDef = {
        pos      = def.pos,
        ang      = def.ang,
        sequence = "idle_all_01",
        forward  = def.forward,
        scale    = def.scale,
    }
    local models = SpawnSlotModel(fakeData, fallbackDef)
    if models then
        slot.body         = models.body
        slot.head         = models.head
        slot.naturalScale = models.naturalScale
    end
end

local function RespawnPlaceholderSlot(slotId)
    local slot = Active.slots and Active.slots[slotId]
    local def  = CHAR_SLOTS[slotId]
    if not slot or not def then return end
    if IsValid(slot.body) then SafeRemoveEntity(slot.body) end
    if IsValid(slot.head) then SafeRemoveEntity(slot.head) end
    slot.body, slot.head = nil, nil

    local templateData = Active.charactersList and Active.charactersList[1]
    if not templateData then return end
    local fallbackDef = {
        pos      = def.pos,
        ang      = def.ang,
        sequence = def.sequence,
        forward  = def.forward,
        scale    = def.scale,
    }
    local models = SpawnSlotModel(templateData, fallbackDef)
    if models then
        slot.body         = models.body
        slot.head         = models.head
        slot.naturalScale = models.naturalScale
    end
end

local function EnterCreationMode(slotId)
    if not Active.slots or not Active.slots[slotId] then return end
    Active.creationMode = slotId
    Active.hoveredSlot  = nil

end

local function ExitCreationMode()
    local slotId = Active.creationMode
    Active.creationMode  = nil
    Active.creationDraft = nil
    if IsValid(Active.creationCancelBtn) then Active.creationCancelBtn:SetVisible(false) end
    if IsValid(Active.creationPanel)     then Active.creationPanel:SetVisible(false)     end
    if slotId then RespawnPlaceholderSlot(slotId) end
end

function _G.ARK_CharSelect_ExitCreation()
    ExitCreationMode()
end

local SURGEON_SLOT_ID = 1

function _G.ARK_OpenSurgeonInWorld(draft)
    if not draft then return end
    local def = CHAR_SLOTS[SURGEON_SLOT_ID]
    if not def then return end

    _G.ARK_CINEMA_ACTIVE  = true
    _G.ARK_SurgeonInWorld = true
    if IsValid(LocalPlayer()) then
        LocalPlayer():SetNoDraw(true)
        if IsValid(LocalPlayer().ARKHead) then LocalPlayer().ARKHead:SetNoDraw(true) end
    end

    _G.ARK_EnsureLobbyMusic()

    local fakeData = {
        ark_body_model       = draft.bodyModel or "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl",
        ark_head_model       = draft.headModel or "models/arkaia/slayn/2/naruto_head/head_01.mdl",
        ark_hair_submat      = draft.submaterials and draft.submaterials.hair,
        ark_eye_submat_left  = draft.submaterials and draft.submaterials.eyes,
        ark_skin_color       = (draft.submaterials and (draft.submaterials.body_skin or draft.submaterials.face_skin)),
        ark_bandeau_submat   = draft.submaterials and draft.submaterials.bandeau_base,
        ark_hair_bodygroup   = (draft.bodygroups and draft.bodygroups.hair) or 0,
        ark_flex_data        = util.TableToJSON(draft.flexs or {}),
        ark_scale            = "1",
        ark_faction          = string.lower(draft.faction or "konoha"),
        ark_is_dead          = "0",
    }
    local fallbackDef = {
        pos      = def.pos,
        ang      = def.ang,
        sequence = def.sequence,
        forward  = def.forward,
        scale    = def.scale,
    }
    local models = SpawnSlotModel(fakeData, fallbackDef)
    if not models then return end

    _G.ARK_CharCreator_InWorld = {
        slotId      = SURGEON_SLOT_ID,
        body        = models.body,
        head        = models.head,
        slotScale   = def.scale or 1,
        surgeonMode = true,
    }

    -- LA CAMERA SE FOND, ELLE NE SAUTE PAS.
    --
    -- L'ecran de selection lerpe la sienne a CAM_LERP_SPEED — position, angle
    -- ET champ de vision : c'est ce qui fait qu'on GLISSE vers le detail quand
    -- le createur change d'etape, au lieu d'y etre teleporte.
    --
    -- Le chirurgien, lui, rendait la cible brute a chaque image. Meme cadrage
    -- au final, mais atteint d'un coup — et le zoom du createur ne l'atteignait
    -- meme pas, puisque son champ de vision restait cloue a CAM_FOV. D'ou deux
    -- ressentis differents pour le meme ecran.
    local vue = { pos = nil, ang = nil, fov = CAM_FOV }
    hook.Add("CalcView", "ArkSurgeon_Cam", function(ply, origin, angles, fov)
        if not _G.ARK_SurgeonInWorld then return end
        local camPos, camAng = GetCreationCamTarget(SURGEON_SLOT_ID)

        local f = _G.ARK_CreatorCamFocus
        local fovCible = CAM_FOV - math.Clamp((f and f.zoom) or 0, 0, 25)

        if not vue.pos then
            -- Premiere image : on se POSE sur la cible. Partir de rien ferait
            -- traverser la map a la camera avant d'arriver.
            vue.pos, vue.ang, vue.fov = Vector(camPos), Angle(camAng), fovCible
        else
            local dt = math.Clamp(FrameTime() * CAM_LERP_SPEED, 0, 1)
            vue.pos = LerpVector(dt, vue.pos, camPos)
            vue.ang = LerpAngle(dt, vue.ang, camAng)
            vue.fov = Lerp(dt, vue.fov, fovCible)
        end

        return {
            origin     = vue.pos,
            angles     = vue.ang,
            fov        = vue.fov,
            drawviewer = false,
        }
    end)

    hook.Add("Think", "ArkSurgeon_Anim", function()
        local iw = _G.ARK_CharCreator_InWorld
        if not iw or not iw.surgeonMode then
            hook.Remove("Think", "ArkSurgeon_Anim")
            return
        end
        if IsValid(iw.body) then
            iw.body:SetupBones()
            iw.body:FrameAdvance(FrameTime())

            local target = iw.slotScale or 1
            if target > 0 and math.abs((iw.body:GetModelScale() or 0) - target) > 0.01 then
                iw.body:SetModelScale(target, 0)
            end
        end
        if IsValid(iw.head) then
            iw.head:SetupBones()
        end
    end)
end

-- Le drapeau d'édition ne retombait que sur les chemins de SUCCÈS : un joueur
-- qui quittait le chirurgien le laissait à true pour le reste de sa session.
-- C'était sans conséquence tant que personne ne le lisait ; il décide
-- maintenant de quel créateur s'ouvre, alors on le rend ici.
function _G.ARK_CloseSurgeonInWorld()
    _G.ARK_IS_EDITING_MODE = false
    hook.Remove("CalcView", "ArkSurgeon_Cam")
    hook.Remove("Think",    "ArkSurgeon_Anim")

    local iw = _G.ARK_CharCreator_InWorld
    if iw and iw.surgeonMode then
        if IsValid(iw.body) then SafeRemoveEntity(iw.body) end
        if IsValid(iw.head) then SafeRemoveEntity(iw.head) end
    end
    _G.ARK_CharCreator_InWorld = nil
    _G.ARK_SurgeonInWorld      = nil

    _G.ARK_CINEMA_ACTIVE = false
    if IsValid(LocalPlayer()) then
        LocalPlayer():SetNoDraw(false)
        if IsValid(LocalPlayer().ARKHead) and not LocalPlayer():GetNWBool("Ark_HideHead", false) then LocalPlayer().ARKHead:SetNoDraw(false) end
    end

    if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end
end

function _G.ARK_RespawnSurgeonModel(draft)
    local iw = _G.ARK_CharCreator_InWorld
    if not iw or not iw.surgeonMode then return nil, nil end
    local def = CHAR_SLOTS[SURGEON_SLOT_ID]
    if not def or not draft then return nil, nil end

    if IsValid(iw.body) then SafeRemoveEntity(iw.body) end
    if IsValid(iw.head) then SafeRemoveEntity(iw.head) end

    local f = draft.faction or "konoha"
    local capFaction = (f:sub(1,1):upper() .. f:sub(2):lower())
    local bodyMdl = (ARK_CHAR_FACTION_MODELS and ARK_CHAR_FACTION_MODELS[capFaction])
        or ARK_CHAR_DEFAULT_MODEL
        or "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"

    local fakeData = {
        ark_body_model       = draft.bodyModel or bodyMdl,
        ark_head_model       = draft.headModel or "models/arkaia/slayn/2/naruto_head/head_01.mdl",
        ark_hair_submat      = draft.submaterials and draft.submaterials.hair,
        ark_eye_submat_left  = draft.submaterials and draft.submaterials.eyes,
        ark_skin_color       = (draft.submaterials and (draft.submaterials.body_skin or draft.submaterials.face_skin)),
        ark_bandeau_submat   = draft.submaterials and draft.submaterials.bandeau_base,
        ark_hair_bodygroup   = (draft.bodygroups and draft.bodygroups.hair) or 0,
        ark_flex_data        = "",
        ark_scale            = "1",
        ark_faction          = string.lower(f),
        ark_is_dead          = "0",
    }
    local fallbackDef = {
        pos      = def.pos,
        ang      = def.ang,
        sequence = def.sequence,
        forward  = def.forward,
        scale    = def.scale,
    }
    local models = SpawnSlotModel(fakeData, fallbackDef)
    if models then
        iw.body = models.body
        iw.head = models.head
        return models.body, models.head
    end
    return nil, nil
end

function _G.ARK_CharSelect_StartCreationFade(callback)
    if not IsValid(Active.menu) then
        if callback then callback() end
        return
    end

    Active.fadeMode  = "out"
    Active.fadeStart = CurTime()

    timer.Simple(BLINK_DURATION / 2, function()
        if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end
        ShowCharSelectBlackout()

        if IsValid(_G.ARK_CharacterCreator) then
            _G.ARK_CharacterCreator:Remove()
            _G.ARK_CharacterCreator = nil
        end
        if IsValid(_G.ARK_CharacterSelectMenu) then
            _G.ARK_CharacterSelectMenu:Remove()
            _G.ARK_CharacterSelectMenu = nil
        end

        if callback then callback() end
    end)
end

local LOBBY_MUSIC_SKIP_SECONDS = 3

function _G.ARK_EnsureLobbyMusic()
    if IsValid(_G.ARK_LobbyMusic)
        and _G.ARK_LobbyMusic.GetState
        and _G.ARK_LobbyMusic:GetState() == GMOD_CHANNEL_PLAYING then
        return
    end
    sound.PlayFile("sound/" .. LOBBY_MUSIC_PATH, "noplay noblock", function(channel, errId, errName)
        if not IsValid(channel) then
            print("[ARK] Erreur lobby music:", errId, errName)
            return
        end
        _G.ARK_LobbyMusic = channel
        channel:EnableLooping(true)
        channel:SetVolume(LOBBY_MUSIC_VOLUME)

        if channel.SetTime then channel:SetTime(LOBBY_MUSIC_SKIP_SECONDS) end
        channel:Play()
    end)
end

function _G.ARK_StopLobbyMusic()
    if IsValid(_G.ARK_LobbyMusic) then
        _G.ARK_LobbyMusic:Stop()
        _G.ARK_LobbyMusic = nil
    end
end

timer.Create("ARK_LobbyMusic_SafetyStop", 1.0, 0, function()
    if not IsValid(_G.ARK_LobbyMusic) then return end
    local menuOpen = IsValid(_G.ARK_CharacterSelectMenu)
                  or IsValid(_G.ARK_CharacterCreatorMenu)
                  or _G.ARK_IsManualCharacterOpen
                  or _G.ARK_CINEMA_ACTIVE
    if not menuOpen then
        _G.ARK_StopLobbyMusic()
    end
end)

hook.Add("OnEntityCreated", "ARK_LobbyMusic_StopOnLocalSpawn", function(ent)
    if ent ~= LocalPlayer() then return end
    if IsValid(_G.ARK_LobbyMusic) then
        _G.ARK_StopLobbyMusic()
    end
end)

local BLACKOUT_FADE_OUT_NORMAL  = 0.6
local BLACKOUT_FADE_OUT_WARNING = 9.0

surface.CreateFont("ArkEpilepsy_Title", {
    font = "Chinese Rocks Rg",
    size = 56,
    weight = 800,
    antialias = true,
})
surface.CreateFont("ArkEpilepsy_Body", {
    font = "Poppins",
    size = 22,
    weight = 500,
    antialias = true,
    extended = true,
})

local EPILEPSY_TITLE = "AVERTISSEMENT — ÉPILEPSIE"
local EPILEPSY_LINES = {
    "Certaines de nos techniques peuvent contenir des effets visuels intenses,",
    "des flashs lumineux ou des séquences clignotantes rapides.",
    "",
    "Si vous êtes sensible à ces effets, soyez prudent.",
}

function ShowCharSelectBlackout()
    if IsValid(_G.ARK_CharSelectBlackout) then return end
    if Ark_HidePersistentBackground then Ark_HidePersistentBackground() end

    local p = vgui.Create("DPanel")
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:SetZPos(32767)
    p.Think = function(self) self:MoveToFront() end
    p.fadeOutStart  = nil
    p.fadeOutLength = BLACKOUT_FADE_OUT_NORMAL
    p.showWarning   = false
    p.Paint = function(self, w, h)
        local a = 255
        if self.fadeOutStart then
            local fadeT = math.Clamp((CurTime() - self.fadeOutStart) / self.fadeOutLength, 0, 1)
            a = math.floor((1 - fadeT) * 255)
            if fadeT >= 1 then
                self:Remove()
                _G.ARK_CharSelectBlackout = nil
                return
            end
        end

        surface.SetDrawColor(0, 0, 0, a)
        surface.DrawRect(0, 0, w, h)

        if self.fadeOutStart and self.showWarning then
            local textAlpha = a
            local cx, cy = w / 2, h / 2

            draw.SimpleText(EPILEPSY_TITLE, "ArkEpilepsy_Title",
                cx + 2, cy - 60 + 2,
                Color(0, 0, 0, math.floor(textAlpha * 0.9)),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(EPILEPSY_TITLE, "ArkEpilepsy_Title",
                cx, cy - 60,
                Color(255, 215, 90, textAlpha),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            for i, line in ipairs(EPILEPSY_LINES) do
                local ly = cy + (i * 28)
                draw.SimpleText(line, "ArkEpilepsy_Body",
                    cx, ly,
                    Color(230, 230, 230, textAlpha),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
    _G.ARK_CharSelectBlackout = p
end

local function HideCharSelectBlackout()
    if IsValid(_G.ARK_CharSelectBlackout) then
        _G.ARK_CharSelectBlackout:Remove()
        _G.ARK_CharSelectBlackout = nil
    end
end

function _G.ARK_FadeOutCharSelectBlackout(withWarning)
    if IsValid(_G.ARK_CharSelectBlackout) then
        local p = _G.ARK_CharSelectBlackout
        if withWarning then
            p.fadeOutLength = BLACKOUT_FADE_OUT_WARNING
            p.showWarning   = true
        else
            p.fadeOutLength = BLACKOUT_FADE_OUT_NORMAL
            p.showWarning   = false
        end
        p.fadeOutStart = CurTime()
    end
end

--- L'avertissement d'epilepsie de l'arrivee, UNE fois par session : l'ecran
--- noir et son texte, qui s'effacent en 9 s. Le journal du serveur le fait
--- passer apres lui (cl_journal.lua) ; deja montre, l'ecran noir eventuel
--- s'efface simplement.
function _G.ARK_MontrerAvertissementEpilepsie()
    if _G.ARK_EpilepsyWarningShown then
        _G.ARK_FadeOutCharSelectBlackout(false)
        return
    end
    _G.ARK_EpilepsyWarningShown = true
    ShowCharSelectBlackout()
    _G.ARK_FadeOutCharSelectBlackout(true)
end

local scale, offsetX, offsetY = 1, 0, 0
local function RS(v) return v * scale end
local function CalcPos(pos)
    return offsetX + (pos.x * scale), offsetY + (pos.y * scale)
end

local function RecomputeScale()
    local wRatio = ScrW() / 1920
    local hRatio = ScrH() / 1080
    scale = math.min(wRatio, hRatio)
    offsetX = (ScrW() - (1920 * scale)) / 2
    offsetY = (ScrH() - (1080 * scale)) / 2
end

function SpawnSlotModel(charData, slotDef)
    if not charData or not charData.ark_body_model or not charData.ark_head_model then return nil end

    local body = ClientsideModel(charData.ark_body_model, RENDERGROUP_OPAQUE)
    if not IsValid(body) then return nil end
    body:SetNoDraw(false)
    local finalPos = slotDef.pos + slotDef.ang:Forward() * (slotDef.forward or 0)
    body:SetPos(finalPos)
    body:SetAngles(slotDef.ang)
    body:SetRenderBounds(Vector(-100, -100, 0), Vector(100, 100, 220))

    local isDead = tonumber(charData.ark_is_dead) == 1
    local seqName = isDead and "arkaia_lobby_etc_emotion_cry_type01_loop" or slotDef.sequence
    local seq = body:LookupSequence(seqName)
    if not seq or seq < 0 then seq = body:LookupSequence("idle_all_01") end
    if not seq or seq < 0 then seq = body:LookupSequence("idle_unarmed") end
    if not seq or seq < 0 then seq = body:LookupSequence("idle") end
    if seq and seq >= 0 then
        body:ResetSequence(seq)
        body:SetCycle(0)
        body:SetPlaybackRate(1)
    end

    local head = ClientsideModel(charData.ark_head_model, RENDERGROUP_OPAQUE)
    if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
    if not IsValid(head) then
        SafeRemoveEntity(body)
        return nil
    end
    head:SetNoDraw(false)
    head:SetParent(body)
    head:AddEffects(EF_BONEMERGE)
    head:SetRenderBounds(Vector(-40, -40, -40), Vector(40, 40, 40))

    head.RenderOverride = function(self)
        if self.ARK_Flexes then
            for flexName, weight in pairs(self.ARK_Flexes) do
                local flexID = self:GetFlexIDByName(flexName)
                if flexID and flexID >= 0 then
                    self:SetFlexWeight(flexID, weight or 0)
                end
            end
        end
        self:DrawModel()
        if ARK_PILOSITE and ARK_PILOSITE.Dessiner then ARK_PILOSITE.Dessiner(self) end
    end

    local flexDecoded = {}
    if charData.ark_flex_data and charData.ark_flex_data ~= "" then
        flexDecoded = util.JSONToTable(charData.ark_flex_data) or {}
    end

    local draft = {
        submaterials = {
            hair         = charData.ark_hair_submat,
            eyes         = charData.ark_eye_submat_left,
            face         = "models/ark_characters/6",
            face_skin    = charData.ark_skin_color,
            body_skin    = charData.ark_skin_color,
            bandeau_base = charData.ark_bandeau_submat
        },
        bodygroups = {
            hair = charData.ark_hair_bodygroup
        },
        -- Les cicatrices du personnage, telles qu'elles sont en base. Sans
        -- cette ligne le mannequin du lobby serait le seul endroit du jeu ou
        -- le visage repart vierge.
        marques = ARK_MARQUES and ARK_MARQUES.Decoder(charData.ark_marques) or nil,
        marques_corps = charData.ark_marques_corps,
        flexs   = flexDecoded,
        size    = (tonumber(charData.ark_scale) or 1) * (slotDef.scale or 1),
        sexe = charData.ark_sex or "Homme",
        silhouette = charData.ark_silhouette,
        faction = charData.ark_faction or "konoha"
    }

    -- Override peau Hoshigaki (bleu-gris) dans le selector : pas de player entity ici
    -- (pre-spawn) donc on branche sur le clan sauve (charData.ark_clan). Meme valeur que
    -- ARK_ResolveEffectiveSkin. La variante blanche est un toggle runtime -> non pertinent ici.
    if string.lower(charData.ark_clan or "") == "hoshigaki" then
        draft.submaterials.body_skin = Vector(0.55, 0.62, 0.68)
        draft.submaterials.face_skin = Vector(0.55, 0.62, 0.68)
    end

    if ApplyDraftToEntities then
        ApplyDraftToEntities(nil, body, head, draft)
    end

    local naturalScale = tonumber(charData.ark_scale) or 1
    return { body = body, head = head, naturalScale = naturalScale }
end

function CleanupSlotModels()
    if not Active.slots then return end
    for _, slot in pairs(Active.slots) do
        if slot.body and IsValid(slot.body) then SafeRemoveEntity(slot.body) end
        if slot.head and IsValid(slot.head) then SafeRemoveEntity(slot.head) end
        slot.body, slot.head = nil, nil
    end
end

local function GetSlotFootAnchor(slotId)
    local def = CHAR_SLOTS[slotId]
    if not def then return nil end
    return def.pos + def.ang:Forward() * (def.forward or 0)
end

local function GetSlotHeadAnchor(slotId)
    local slot = Active.slots and Active.slots[slotId]
    if not slot then return nil end
    if slot.body and IsValid(slot.body) then
        local headBone = slot.body:LookupBone("ValveBiped.Bip01_Head1")
        if headBone then
            local m = slot.body:GetBoneMatrix(headBone)
            if m then return m:GetTranslation() end
        end
        return slot.body:GetPos() + Vector(0, 0, 65)
    end

    local foot = GetSlotFootAnchor(slotId)
    return foot and (foot + Vector(0, 0, 65)) or nil
end

local function GetHoveredSlotByCursor(currentHover)
    if not Active.slots then return nil end
    local mx, my  = gui.MousePos()
    local closest = nil
    local closestDist = math.huge
    local scaleFactor = ScrH() / 1080

    for slotId = 1, 3 do
        local slot = Active.slots[slotId]
        -- Un personnage verrouille se survole : on doit pouvoir lire pourquoi
        -- il l'est. Seul un emplacement VIDE verrouille reste inerte. Le clic,
        -- lui, est refuse dans HandleSlotClick.
        if slot and not slot.dead and (not slot.locked or slot.data) then
            local anchor = GetSlotHeadAnchor(slotId)
            if anchor then
                local screen = anchor:ToScreen()
                if screen.visible then
                    local dx, dy = mx - screen.x, my - screen.y
                    local d = math.sqrt(dx * dx + dy * dy)

                    local maxRadius = (currentHover == slotId)
                        and HOVER_RADIUS_EXIT or HOVER_RADIUS_ENTER
                    maxRadius = maxRadius * scaleFactor
                    if d < maxRadius and d < closestDist then
                        closest = slotId
                        closestDist = d
                    end
                end
            end
        end
    end
    return closest
end

local function CharSelectCalcView(ply, origin, angles, fov)
    if not IsValid(Active.menu) then return end

    local targetPos = Vector(CAM_BASE_POS)
    local targetAng = Angle(CAM_BASE_ANG)

    if Active.creationMode then
        targetPos, targetAng = GetCreationCamTarget(Active.creationMode)
    else
        local hoveredId = Active.hoveredSlot
        if hoveredId and CHAR_SLOTS[hoveredId] then
            local foot   = GetSlotFootAnchor(hoveredId)
            local center = foot + Vector(0, 0, 50)
            local toChar = center - CAM_BASE_POS
            local distH  = toChar:Length()
            if distH > 1 then
                local dir = toChar:GetNormalized()
                targetPos = CAM_BASE_POS + dir * HOVER_TRANSLATE_AMOUNT
                local lookAng = (center - targetPos):Angle()
                targetAng = LerpAngle(HOVER_ROT_BLEND, CAM_BASE_ANG, lookAng)
            end
        end
    end

    local dt = math.Clamp(FrameTime() * CAM_LERP_SPEED, 0, 1)
    Active.camPos = LerpVector(dt, Active.camPos, targetPos)
    Active.camAng = LerpAngle(dt, Active.camAng, targetAng)

    -- Le champ de vision se resserre avec l'approche, et il se lerpe comme le
    -- reste : c'est ce qui fait le fondu vers le detail plutot qu'un saut.
    local fovCible = CAM_FOV
    if Active.creationMode then
        local f = _G.ARK_CreatorCamFocus
        fovCible = CAM_FOV - math.Clamp((f and f.zoom) or 0, 0, 25)
    end
    Active.camFov = Lerp(dt, Active.camFov or CAM_FOV, fovCible)

    return {
        origin     = Active.camPos,
        angles     = Active.camAng,
        fov        = Active.camFov,
        drawviewer = false
    }
end

local function InstallCameraHook()
    Active.camPos = Vector(CAM_BASE_POS)
    Active.camAng = Angle(CAM_BASE_ANG)
    Active.camFov = CAM_FOV
    hook.Add("CalcView", "Ark_CharSelect3D_Cam", CharSelectCalcView)
end

local function RefreshCameraHook()
    hook.Remove("CalcView", "Ark_CharSelect3D_Cam")
    hook.Add("CalcView", "Ark_CharSelect3D_Cam", CharSelectCalcView)
end

local function InstallThinkHook()
    hook.Add("Think", "Ark_CharSelect3D_Think", function()
        if not IsValid(Active.menu) then return end

        if not _G.ARK_CINEMA_ACTIVE then _G.ARK_CINEMA_ACTIVE = true end
        if IsValid(LocalPlayer()) then
            if not LocalPlayer():GetNoDraw() then LocalPlayer():SetNoDraw(true) end
            local h = LocalPlayer().ARKHead
            if IsValid(h) and not h:GetNoDraw() then h:SetNoDraw(true) end
        end

        if (Active.lastCamRefresh or 0) + 0.5 < CurTime() then
            Active.lastCamRefresh = CurTime()
            RefreshCameraHook()
        end

        local dt = FrameTime()
        if Active.slots then
            for _, slot in pairs(Active.slots) do
                if slot.body and IsValid(slot.body) then
                    slot.body:SetupBones()
                    slot.body:FrameAdvance(dt)
                end
                if slot.head and IsValid(slot.head) then
                    slot.head:SetupBones()
                    if slot.head.ARK_Flexes then
                        for i = 0, slot.head:GetFlexNum() - 1 do
                            local fname  = slot.head:GetFlexName(i)
                            local weight = slot.head.ARK_Flexes[fname] or 0
                            slot.head:SetFlexWeight(i, weight)
                        end
                    end
                end
            end
        end

        if Active.creationMode and Active.slots then
            local slot = Active.slots[Active.creationMode]
            local def  = CHAR_SLOTS[Active.creationMode]
            if slot and def and slot.body and IsValid(slot.body) then
                -- L'echelle de mise en scene du lobby, multipliee par la taille
                -- que le joueur est en train de choisir dans le createur. Ce
                -- Think re-impose la taille a chaque frame : un ecran qui la
                -- poserait lui-meme se la ferait ecraser dans la foulee, d'ou
                -- ce multiplicateur plutot qu'une valeur absolue.
                local target = (slot.naturalScale or 1) * (def.scale or 1)
                    * (tonumber(_G.ARK_CreatorScaleMul) or 1)
                if math.abs((slot.body:GetModelScale() or 0) - target) > 0.01 then
                    slot.body:SetModelScale(target, 0)
                end

                -- Et on l'avance de ce que son dos a recule : voir PiedCreation.
                local voulu = PiedCreation(Active.creationMode)
                if voulu and slot.body:GetPos():DistToSqr(voulu) > 0.25 then
                    slot.body:SetPos(voulu)
                end
            end
        end

        if Active.fadeMode == "out" then return end
        if Active.creationMode then return end

        local newHover = GetHoveredSlotByCursor(Active.hoveredSlot)
        if newHover ~= Active.hoveredSlot then
            Active.hoveredSlot = newHover
            if newHover and IsValid(LocalPlayer()) then
                local now = CurTime()
                if (Active.lastHoverSound or 0) + HOVER_SOUND_COOLDOWN < now then
                    Active.lastHoverSound = now
                    LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 80, 100)
                end
            end
        end
    end)
end

local function DrawSlotName(slotId, text)
    local anchor = GetSlotHeadAnchor(slotId)
    if not anchor then return end
    local screen = (anchor + Vector(0, 0, 90)):ToScreen()
    if not screen.visible then return end

    local hovered = (Active.hoveredSlot == slotId)
    local col = hovered and Color(255, 215, 90) or Color(255, 255, 255)
    local font = hovered and "Ark_SelectName_Big" or "Ark_SelectName"

    draw.SimpleText(string.upper(text), font, screen.x + 2, screen.y + 2,
        Color(0, 0, 0, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(string.upper(text), font, screen.x, screen.y,
        col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawLockBadge(slotId)
    local foot = GetSlotFootAnchor(slotId)
    if not foot then return end

    local anchor = foot + Vector(0, 0, 8)
    local screen = anchor:ToScreen()
    if not screen.visible then return end

    local lockMat = SELECT_UI_PATHS and SELECT_UI_PATHS.LOCK
    local lockDim = SELECT_UI_DIMENSIONS and SELECT_UI_DIMENSIONS.LOCK
    if lockMat and lockDim then
        local lw, lh = lockDim.w * scale * 0.35, lockDim.h * scale * 0.35
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(Material(lockMat, "smooth noclamp"))
        surface.DrawTexturedRect(screen.x - lw / 2, screen.y - lh / 2, lw, lh)
    end

    local vipKey = (slotId == 2) and "VIP" or (slotId == 3) and "VIP_PLUS" or nil
    if vipKey and SELECT_UI_PATHS and SELECT_UI_DIMENSIONS then
        local vipMat = SELECT_UI_PATHS[vipKey]
        local vipDim = SELECT_UI_DIMENSIONS[vipKey]
        if vipMat and vipDim then
            local vw, vh = vipDim.w * scale * 0.6, vipDim.h * scale * 0.6
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(Material(vipMat, "smooth noclamp"))
            surface.DrawTexturedRect(screen.x - vw / 2, screen.y + RS(40), vw, vh)
        end
    end
end

-- PERSONNAGE VERROUILLE (VIP expire) : il reste a sa place, grise, avec ce
-- qu'il faut faire pour le rejouer. Couleurs, decalage et textes figes ici :
-- ce code tourne a chaque image.
local COL_VERROU       = Color(225, 85, 85)
local COL_VERROU_AIDE  = Color(235, 235, 235)
local COL_VERROU_OMBRE = Color(0, 0, 0, 200)
local VEC_VERROU       = Vector(0, 0, 135)
local TXT_VERROU       = "VIP EXPIRÉ"
local TXT_VERROU_AIDE1 = "Renouvelle ton VIP pour le rejouer,"
local TXT_VERROU_AIDE2 = "ou transfère son Kekkei Genkai."

local function DrawVerrouPerso(slotId)
    local anchor = GetSlotHeadAnchor(slotId)
    if not anchor then return end
    -- GetSlotHeadAnchor rend un vecteur neuf : on le decale sur place.
    anchor:Add(VEC_VERROU)
    local s = anchor:ToScreen()
    if not s.visible then return end

    draw.SimpleText(TXT_VERROU, "Ark_SelectName", s.x + 2, s.y + 2,
        COL_VERROU_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(TXT_VERROU, "Ark_SelectName", s.x, s.y,
        COL_VERROU, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if Active.hoveredSlot ~= slotId then return end
    local y1, y2 = s.y - RS(66), s.y - RS(40)
    draw.SimpleText(TXT_VERROU_AIDE1, "ArkUI_Body", s.x + 1, y1 + 1,
        COL_VERROU_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(TXT_VERROU_AIDE1, "ArkUI_Body", s.x, y1,
        COL_VERROU_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(TXT_VERROU_AIDE2, "ArkUI_Body", s.x + 1, y2 + 1,
        COL_VERROU_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(TXT_VERROU_AIDE2, "ArkUI_Body", s.x, y2,
        COL_VERROU_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Grise un mannequin verrouille : modulation de couleur autour de son dessin.
-- Le RenderOverride deja pose (flexs de la tete) est conserve.
local GRIS_VERROU = 0.35
local function GriserModele(ent)
    if not IsValid(ent) then return end
    local dessin = ent.RenderOverride
    ent.RenderOverride = function(self, flags)
        render.SetColorModulation(GRIS_VERROU, GRIS_VERROU, GRIS_VERROU)
        if dessin then dessin(self, flags) else self:DrawModel(flags) end
        render.SetColorModulation(1, 1, 1)
    end
end

local function DrawEmptyPlus(slotId)
    local foot = GetSlotFootAnchor(slotId)
    if not foot then return end

    local anchor = foot + Vector(0, 0, 8)
    local screen = anchor:ToScreen()
    if not screen.visible then return end

    local hovered = (Active.hoveredSlot == slotId)
    local pulse = 1 + (hovered and (math.sin(CurTime() * 4) * 0.05) or 0)

    local plusMat = SELECT_UI_PATHS and SELECT_UI_PATHS.PLUS
    local plusDim = SELECT_UI_DIMENSIONS and SELECT_UI_DIMENSIONS.PLUS
    if plusMat and plusDim then
        local pw, ph = plusDim.w * scale * 0.4 * pulse, plusDim.h * scale * 0.4 * pulse
        surface.SetDrawColor(255, 255, 255, hovered and 255 or 220)
        surface.SetMaterial(Material(plusMat, "smooth noclamp"))
        surface.DrawTexturedRect(screen.x - pw / 2, screen.y - ph / 2, pw, ph)
    else
        draw.SimpleText("+", "Ark_SelectName", screen.x, screen.y,
            Color(255, 255, 255, hovered and 255 or 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if hovered then
        draw.SimpleText("CRÉER UN PERSONNAGE", "Ark_SelectName",
            screen.x + 2, screen.y + RS(40) + 2,
            Color(0, 0, 0, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("CRÉER UN PERSONNAGE", "Ark_SelectName",
            screen.x, screen.y + RS(40),
            Color(255, 215, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end

local function InstallHUDHook()
    hook.Add("HUDPaint", "Ark_CharSelect3D_HUD", function()
        if not IsValid(Active.menu) then return end
        if not Active.slots then return end

        for slotId = 1, 3 do
            local slot = Active.slots[slotId]

            if slot and not Active.creationMode then
                if slot.locked then
                    if slot.data then
                        DrawSlotName(slotId, slot.data.ark_firstname or "Sans Nom")
                        DrawVerrouPerso(slotId)
                    end
                    DrawLockBadge(slotId)
                elseif slot.isEmpty then
                    DrawEmptyPlus(slotId)
                elseif slot.data then
                    DrawSlotName(slotId, slot.data.ark_firstname or "Sans Nom")
                    if slot.dead then
                        local anchor = GetSlotHeadAnchor(slotId)
                        if anchor then
                            local s = (anchor + Vector(0, 0, 110)):ToScreen()
                            if s.visible then
                                draw.SimpleText("DÉCÉDÉ", "Ark_SelectName",
                                    s.x, s.y, Color(220, 60, 60),
                                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                            end
                        end
                    end
                end
            end
        end

        if Active.fadeMode then
            local elapsed = CurTime() - Active.fadeStart
            local t = math.Clamp(elapsed / BLINK_DURATION, 0, 1)
            local alpha
            if Active.fadeMode == "out" then

                local t2 = math.Clamp(t * 2, 0, 1)
                alpha = math.floor(t2 * 255)
                if IsValid(_G.ARK_LobbyMusic) and _G.ARK_LobbyMusic.SetVolume then
                    _G.ARK_LobbyMusic:SetVolume(LOBBY_MUSIC_VOLUME * (1 - t2))
                end
            else
                alpha = math.floor((1 - t) * 255)
                if t >= 1 then Active.fadeMode = nil end
            end
            surface.SetDrawColor(0, 0, 0, alpha)
            surface.DrawRect(0, 0, ScrW(), ScrH())
        end
    end)
end

local function HandleSlotClick(slotId)
    if Active.fadeMode == "out" then return end
    if Active.endAnimPlaying then return end
    if Active.creationMode then return end
    if not Active.slots then return end
    local slot = Active.slots[slotId]
    if not slot then return end

    if slot.locked then
        surface.PlaySound("buttons/button10.wav")
        return
    end
    if slot.dead then return end

    if not IsValid(LocalPlayer()) then return end
    LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)

    if slot.isEmpty then
        LocalPlayer().ActiveCreationDraft = {
            name         = "",
            faction      = "konoha",
            gender       = "boy",
            submaterials = {},
            colors       = {},
            bodygroups   = {},
            flexs        = {},
            size         = 1
        }

        EnterCreationMode(slotId)

        local newBody, newHead = _G.ARK_RespawnInWorldSlot(slotId, LocalPlayer().ActiveCreationDraft)

        _G.ARK_CharCreator_InWorld = {
            slotId    = slotId,
            body      = newBody or Active.slots[slotId].body,
            head      = newHead or Active.slots[slotId].head,
            slotScale = CHAR_SLOTS[slotId].scale or 1,
        }

        if OpenCharacterCreatorPage1 then
            OpenCharacterCreatorPage1()
        end
        return
    end

    if slot.data then
        local charId = slot.data.ark_char_id or 0
        local def    = CHAR_SLOTS[slotId]

        local function StartFadeAndFinalize()
            Active.fadeMode  = "out"
            Active.fadeStart = CurTime()

            timer.Simple(BLINK_DURATION / 2, function()
                if not IsValid(Active.menu) then return end
                _G.ARK_CharacterSelectionCompleted = true

                if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end

                ShowCharSelectBlackout()

                net.Start("Ark_SelectCharacter")
                net.WriteUInt(charId, 32)
                net.SendToServer()

                timer.Create("Ark_SafetyCleanupBG", 10, 1, function()
                    if Ark_ForceCleanupMenuOverlays then Ark_ForceCleanupMenuOverlays() end
                end)
            end)
        end

        local endSeq = def and def.endSequence
        if endSeq and slot.body and IsValid(slot.body) then
            local seq = slot.body:LookupSequence(endSeq)
            if seq and seq >= 0 then
                slot.body:ResetSequence(seq)
                slot.body:SetCycle(0)
                slot.body:SetPlaybackRate(1)
                Active.endAnimPlaying = true

                local delay = def.endDelay or 1.0
                timer.Simple(delay, function()
                    if not IsValid(Active.menu) then return end
                    Active.endAnimPlaying = false
                    if IsValid(slot.body) then
                        slot.body:SetPlaybackRate(0)
                    end
                    StartFadeAndFinalize()
                end)
                return
            end
        end

        StartFadeAndFinalize()
    end
end

-- NAISSANCE DE CLAN (cl_characters_naissance.lua). Cet ecran-la se pose
-- par-dessus la selection : il doit savoir s'il reste une place, et lancer la
-- creation dans cette place exactement comme un clic sur le « + ».
function _G.ARK_CharSelect_PlaceLibre()
    if not Active.slots then return nil end
    for slotId = 1, 3 do
        local s = Active.slots[slotId]
        if s and s.isEmpty and not s.locked then return slotId end
    end
    return nil
end

function _G.ARK_CharSelect_CreerDans(slotId)
    HandleSlotClick(slotId)
end

-- PERSONNAGE D'EQUILIBRAGE (ark_equilibreur, 10/11/2026) : il n'a pas de slot. Son bouton
-- lance la MEME fin de selection qu'un slot (fondu, musique coupee, ecran noir, envoi au
-- serveur), avec l'identifiant que le serveur lui a donne. Le serveur rejuge tout a la reception.
function _G.ARK_CharSelect_SelectionnerId(charId)
    charId = tonumber(charId) or 0
    if charId <= 0 or not IsValid(Active.menu) then return false end
    if Active.fadeMode == "out" or Active.endAnimPlaying or Active.creationMode then return false end
    Active.fadeMode  = "out"
    Active.fadeStart = CurTime()
    timer.Simple(BLINK_DURATION / 2, function()
        if not IsValid(Active.menu) then return end
        _G.ARK_CharacterSelectionCompleted = true
        if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end
        ShowCharSelectBlackout()
        net.Start("Ark_SelectCharacter")
        net.WriteUInt(charId, 32)
        net.SendToServer()
        timer.Create("Ark_SafetyCleanupBG", 10, 1, function()
            if Ark_ForceCleanupMenuOverlays then Ark_ForceCleanupMenuOverlays() end
        end)
    end)
    return true
end

function _G.ARK_CharSelect_Persos()
    return Active.charactersList or {}
end

local function CreateCharacterSelectionUI(characters, maxSlots)
    -- Les materiaux du createur se chargent MAINTENANT, pas au clic sur « + ».
    -- Ils pesent une quarantaine de mega-octets une fois decodes ; les tirer au
    -- moment de l'ouverture donnait l'a-coup qu'on sentait. Ici le joueur
    -- regarde ses personnages, la file a tout le temps de passer.
    if ArkCreator and ArkCreator.Precharger then ArkCreator.Precharger() end

    if IsValid(_G.ARK_CharacterSelectMenu) then _G.ARK_CharacterSelectMenu:Remove() end

    if IsValid(ARK_LoadingScreen) then
        ARK_LoadingScreen:Remove()
        ARK_LoadingScreen = nil
    end
    if Ark_HidePersistentBackground then Ark_HidePersistentBackground() end

    _G.ARK_CINEMA_ACTIVE = true

    if IsValid(LocalPlayer()) then
        LocalPlayer():SetNoDraw(true)
        if IsValid(LocalPlayer().ARKHead) then LocalPlayer().ARKHead:SetNoDraw(true) end
    end

    _G.ARK_EnsureLobbyMusic()

    HideCharSelectBlackout()

    Active.fadeMode  = "in"
    Active.fadeStart = CurTime()

    RecomputeScale()

    local CharacterMenu = vgui.Create("DFrame")
    CharacterMenu:SetSize(ScrW(), ScrH())
    CharacterMenu:SetPos(0, 0)
    CharacterMenu:SetTitle("")
    CharacterMenu:ShowCloseButton(false)
    CharacterMenu:SetDraggable(false)
    CharacterMenu:SetSizable(false)
    CharacterMenu:SetDeleteOnClose(true)
    CharacterMenu:MakePopup()
    CharacterMenu:SetKeyboardInputEnabled(false)
    CharacterMenu.Paint = function() end
    _G.ARK_CharacterSelectMenu = CharacterMenu

    if ARK_MENU and ARK_MENU.Set then
        ARK_MENU:Set(CharacterMenu, true)
    end

    CharacterMenu.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local slotId = Active.hoveredSlot
        if slotId then HandleSlotClick(slotId) end
    end

    Active.menu            = CharacterMenu
    Active.maxSlots        = maxSlots or 3
    Active.slots           = {}
    Active.charactersList  = characters

    for slotId = 1, 3 do
        local data    = characters[slotId]
        local def     = CHAR_SLOTS[slotId]
        -- Un emplacement OCCUPE n'est verrouille que si le serveur l'a dit
        -- (ark_verrouille, calcule a l'envoi de la liste). Un emplacement
        -- VIDE l'est au-dela des places du compte, comme avant.
        local locked
        if data then
            locked = data.ark_verrouille == true
        else
            locked = slotId > (maxSlots or 3)
        end
        local dead    = data and tonumber(data.ark_is_dead) == 1 or false
        local isEmpty = (not data) and not locked

        local slot = {
            data    = data,
            locked  = locked,
            dead    = dead,
            isEmpty = isEmpty,
            body    = nil,
            head    = nil
        }

        -- Le verrouille garde son mannequin, grise : le joueur doit voir QUI
        -- est bloque, pas un cadenas sur une place vide.
        if data and def then
            local models = SpawnSlotModel(data, def)
            if models then
                slot.body         = models.body
                slot.head         = models.head
                slot.naturalScale = models.naturalScale
                if locked then
                    GriserModele(slot.body)
                    GriserModele(slot.head)
                end
            end
        elseif def and characters[1] then

            local fallbackDef = {
                pos      = def.pos,
                ang      = def.ang,
                sequence = def.sequence,
                forward  = def.forward,
                scale    = def.scale
            }
            local models = SpawnSlotModel(characters[1], fallbackDef)
            if models then
                slot.body         = models.body
                slot.head         = models.head
                slot.naturalScale = models.naturalScale
                slot.isPlaceholder = true
            end
        end

        Active.slots[slotId] = slot
    end

    InstallCameraHook()
    InstallThinkHook()
    InstallHUDHook()

    if _G.ARK_IsManualCharacterOpen
        and SELECT_UI_DIMENSIONS and SELECT_UI_DIMENSIONS.BTN_BACK
        and SELECT_UI_POSITIONS and SELECT_UI_POSITIONS.BTN_BACK
        and SELECT_UI_PATHS and SELECT_UI_PATHS.BTN_BACK
    then
        local dimBack = SELECT_UI_DIMENSIONS.BTN_BACK
        local posBack = SELECT_UI_POSITIONS.BTN_BACK
        local bw, bh = dimBack.w * scale, dimBack.h * scale
        local bx, by = posBack.x * scale, offsetY + (posBack.y * scale)

        local btnBack = vgui.Create("DButton", CharacterMenu)
        btnBack:SetPos(math.Round(bx), math.Round(by))
        btnBack:SetSize(math.Round(bw), math.Round(bh))
        btnBack:SetText("")
        btnBack.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(MatUI(SELECT_UI_PATHS.BTN_BACK, "smooth noclamp"))
            surface.DrawTexturedRect(0, 0, w, h)
        end
        btnBack.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
            if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end
            CharacterMenu:Remove()
            _G.ARK_IsManualCharacterOpen = false
            _G.ARK_CharacterMenu_ManualAttempt = false
        end
    end

    -- LE BOUTON EXISTE TOUJOURS, C'EST SA VISIBILITE QUI DECIDE.
    --
    -- Sa condition lisait `ARK_IsAnimator` UNE FOIS, au moment de batir le
    -- menu. Or ce drapeau arrive avec la liste des personnages : au tout
    -- premier join il peut ne pas encore etre la, et le bouton n'etait alors
    -- jamais cree — d'ou un bouton qu'on ne voyait qu'en rouvrant le menu.
    --
    -- On le cree donc systematiquement et c'est son Think qui tranche, image
    -- par image : statut arrive en retard, il apparait ; joueur non animateur,
    -- il reste invisible.
    --
    -- Rien a voir avec `ARK_IsManualCharacterOpen`, qui ne garde QUE la fleche
    -- de retour ci-dessus — et c'est correct : au premier join il n'y a pas
    -- d'ecran precedent ou revenir.
    if SELECT_UI_DIMENSIONS and SELECT_UI_DIMENSIONS.BTN_ANIM
        and SELECT_UI_POSITIONS and SELECT_UI_POSITIONS.BTN_ANIM
        and SELECT_UI_PATHS and SELECT_UI_PATHS.BTN_ANIM
    then
        local dimAnim = SELECT_UI_DIMENSIONS.BTN_ANIM
        local posAnim = SELECT_UI_POSITIONS.BTN_ANIM
        local aw, ah = dimAnim.w * scale, dimAnim.h * scale
        local ax, ay = (ScrW() - ((1920 - posAnim.x) * scale)), offsetY + (posAnim.y * scale)

        local btnAnim = vgui.Create("DButton", CharacterMenu)
        btnAnim:SetPos(math.Round(ax), math.Round(ay))
        btnAnim:SetSize(math.Round(aw), math.Round(ah))
        btnAnim:SetText("")
        btnAnim.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(MatUI(SELECT_UI_PATHS.BTN_ANIM, "smooth noclamp"))
            surface.DrawTexturedRect(0, 0, w, h)
        end
        -- Pendant une création, ce bouton n'a plus de sens : il appartient à
        -- l'écran de SÉLECTION, et le créateur se pose par-dessus. On le laisse
        -- revenir tout seul quand l'écran se referme.
        -- On teste la FENETRE du createur, pas un drapeau. Un drapeau reste
        -- pose si l'ecran est retire par un autre chemin que son demontage, et
        -- le bouton ne revient alors jamais ; un panneau detruit, lui, cesse
        -- d'etre valide tout seul.
        btnAnim:SetVisible(ARK_IsAnimator and true or false)
        btnAnim.Think = function(self)
            -- Deux raisons de se cacher : ne pas etre animateur, ou avoir le
            -- createur ouvert par-dessus. On teste la FENETRE du createur et
            -- pas un drapeau : un drapeau reste pose si l'ecran est retire par
            -- un autre chemin que son demontage, un panneau detruit cesse
            -- d'etre valide tout seul.
            local montrer = (ARK_IsAnimator and true or false)
                and not (ArkCreator and IsValid(ArkCreator._frame))
            if self.ArkVisible ~= montrer then
                self.ArkVisible = montrer
                self:SetVisible(montrer)
            end
        end

        btnAnim.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)

            hook.Remove("CalcView", "Ark_CharSelect3D_Cam")
            hook.Remove("Think",    "Ark_CharSelect3D_Think")
            hook.Remove("HUDPaint", "Ark_CharSelect3D_HUD")
            CleanupSlotModels()
            ClearActiveState()

            if IsValid(CharacterMenu) then CharacterMenu:Remove() end
            _G.ARK_CharacterSelectMenu = nil
            if ARK_OpenAnimatorCharacterSelect then ARK_OpenAnimatorCharacterSelect() end
        end
    end

    local btnCancel = vgui.Create("DButton", CharacterMenu)
    btnCancel:SetSize(160, 44)
    btnCancel:SetPos(40, ScrH() - 80)
    btnCancel:SetText("← ANNULER")
    btnCancel:SetTextColor(Color(255, 255, 255))
    btnCancel:SetFont("DermaDefaultBold")
    btnCancel:SetVisible(false)
    btnCancel.Paint = function(self, w, h)
        surface.SetDrawColor(20, 20, 20, self:IsHovered() and 240 or 180)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(255, 100, 100, 220)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
    end
    btnCancel.DoClick = function()
        LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
        ExitCreationMode()
    end
    Active.creationCancelBtn = btnCancel

    local cp = vgui.Create("DPanel", CharacterMenu)
    cp:SetSize(360, 540)
    cp:SetPos(ScrW() - 380, math.floor(ScrH() / 2 - 270))
    cp:SetVisible(false)
    cp.Paint = function(self, w, h)
        surface.SetDrawColor(20, 20, 30, 230)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(255, 215, 90, 220)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        draw.SimpleText("CRÉATION DE PERSONNAGE", "DermaDefaultBold", w / 2, 14,
            Color(255, 215, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local function CPLabel(text, y)
        local l = vgui.Create("DLabel", cp)
        l:SetText(text)
        l:SetPos(20, y)
        l:SetTextColor(Color(255, 255, 255))
        l:SetFont("DermaDefaultBold")
        l:SizeToContents()
    end

    CPLabel("Prénom", 50)
    local entryName = vgui.Create("DTextEntry", cp)
    entryName:SetPos(20, 70)
    entryName:SetSize(320, 26)
    entryName.OnValueChange = function(_, value)
        if Active.creationDraft then
            Active.creationDraft.firstName = string.sub(value or "", 1, 24)
        end
    end

    CPLabel("Faction", 110)
    local cbFaction = vgui.Create("DComboBox", cp)
    cbFaction:SetPos(20, 130)
    cbFaction:SetSize(320, 26)
    cbFaction:SetValue("Konoha")
    for _, f in ipairs(CREATION_FACTIONS) do cbFaction:AddChoice(f) end
    cbFaction.OnSelect = function(_, _, value)
        if Active.creationDraft then
            Active.creationDraft.faction = value
            ApplyCreationDraftToSlot(Active.creationMode)
        end
    end

    CPLabel("Genre", 170)
    local cbGender = vgui.Create("DComboBox", cp)
    cbGender:SetPos(20, 190)
    cbGender:SetSize(320, 26)
    cbGender:SetValue("Homme")
    for _, g in ipairs(CREATION_GENDERS) do cbGender:AddChoice(g) end
    cbGender.OnSelect = function(_, _, value)
        if Active.creationDraft then Active.creationDraft.sex = value end
    end

    CPLabel("Couleur cheveux", 230)
    local cbHair = vgui.Create("DComboBox", cp)
    cbHair:SetPos(20, 250)
    cbHair:SetSize(320, 26)
    cbHair:SetValue(CREATION_HAIRS[1].label)
    for _, h in ipairs(CREATION_HAIRS) do cbHair:AddChoice(h.label, h.path) end
    cbHair.OnSelect = function(_, _, _, data)
        if Active.creationDraft then
            Active.creationDraft.hairSubmat = data
            ApplyCreationDraftToSlot(Active.creationMode)
        end
    end

    CPLabel("Couleur yeux", 290)
    local cbEye = vgui.Create("DComboBox", cp)
    cbEye:SetPos(20, 310)
    cbEye:SetSize(320, 26)
    cbEye:SetValue(CREATION_EYES[1].label)
    for _, e in ipairs(CREATION_EYES) do cbEye:AddChoice(e.label, e.path) end
    cbEye.OnSelect = function(_, _, _, data)
        if Active.creationDraft then
            Active.creationDraft.eyeSubmat = data
            ApplyCreationDraftToSlot(Active.creationMode)
        end
    end

    CPLabel("Teinte de peau", 350)
    local cbSkin = vgui.Create("DComboBox", cp)
    cbSkin:SetPos(20, 370)
    cbSkin:SetSize(320, 26)
    cbSkin:SetValue(CREATION_SKINS[2].label)
    for _, s in ipairs(CREATION_SKINS) do cbSkin:AddChoice(s.label, s.path) end
    cbSkin.OnSelect = function(_, _, _, data)
        if Active.creationDraft then
            Active.creationDraft.skinColor = data
            ApplyCreationDraftToSlot(Active.creationMode)
        end
    end

    local btnValid = vgui.Create("DButton", cp)
    btnValid:SetText("VALIDER")
    btnValid:SetTextColor(Color(0, 0, 0))
    btnValid:SetFont("DermaDefaultBold")
    btnValid:SetPos(20, cp:GetTall() - 60)
    btnValid:SetSize(320, 44)
    btnValid.Paint = function(self, w, h)
        surface.SetDrawColor(255, 215, 90, self:IsHovered() and 255 or 220)
        surface.DrawRect(0, 0, w, h)
    end
    btnValid.DoClick = function()
        local draft = Active.creationDraft
        if not draft or string.Trim(draft.firstName or "") == "" then
            chat.AddText(Color(255, 100, 100), "[ARK] Tu dois entrer un prénom.")
            return
        end
        if Active.fadeMode == "out" then return end

        Active.fadeMode  = "out"
        Active.fadeStart = CurTime()

        timer.Simple(BLINK_DURATION / 2, function()
            if not IsValid(Active.menu) then return end
            _G.ARK_CharacterSelectionCompleted = true
            if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end
            ShowCharSelectBlackout()

            net.Start("ark_create_character")
            net.WriteTable({
                firstName       = draft.firstName,
                lastName        = "",
                faction         = draft.faction,
                sex             = draft.sex,
                hairSubmat      = draft.hairSubmat,
                eyeSubmatLeft   = draft.eyeSubmat,
                eyeSubmatRight  = draft.eyeSubmat,
                bandeauSubmat   = "",
                skinColor       = draft.skinColor,
                bodyModel       = ResolveFactionBodyModel(draft.faction),
                headModel       = CREATION_DEFAULT_HEAD,
                scale           = 1,
                hairBodygroup   = 0,
                flex            = {},
            })
            net.SendToServer()

            timer.Create("Ark_SafetyCleanupBG", 10, 1, function()
                if Ark_ForceCleanupMenuOverlays then Ark_ForceCleanupMenuOverlays() end
            end)
        end)
    end

    Active.creationPanel = cp

    CharacterMenu.OnRemove = function()
        if Active.menu ~= CharacterMenu then
            if _G.ARK_CharacterSelectMenu == CharacterMenu then
                _G.ARK_CharacterSelectMenu = nil
            end
            return
        end

        hook.Remove("CalcView", "Ark_CharSelect3D_Cam")
        hook.Remove("Think",    "Ark_CharSelect3D_Think")
        hook.Remove("HUDPaint", "Ark_CharSelect3D_HUD")
        CleanupSlotModels()
        ClearActiveState()
        _G.ARK_CINEMA_ACTIVE = false
        if IsValid(LocalPlayer()) then
            LocalPlayer():SetNoDraw(false)
            if IsValid(LocalPlayer().ARKHead) and not LocalPlayer():GetNWBool("Ark_HideHead", false) then LocalPlayer().ARKHead:SetNoDraw(false) end
        end
        if _G.ARK_CharacterSelectMenu == CharacterMenu then
            _G.ARK_CharacterSelectMenu = nil
        end
    end

    return CharacterMenu
end

local function OuvrirSelectionPersos()
    if IsValid(_G.ARK_CharacterSelectMenu) or IsValid(_G.ARK_CharacterCreator) or IsValid(_G.ARK_FactionMenu) then return end
    ShowCharSelectBlackout()

    if _G.ARK_COMBAT_MODE_ACTIVE then
        _G.ARK_COMBAT_MODE_ACTIVE = false
        if ARK_COMBAT then
            ARK_COMBAT.SelectedSlot = 0
            ARK_COMBAT.JutsuMode    = false
        end
        net.Start("ArkCombat_CleanupWeapon")
        net.SendToServer()
        net.Start("ARK_ToggleCombatMode")
            net.WriteBool(false)
        net.SendToServer()
    end

    local manualAtStart = _G.ARK_IsManualCharacterOpen
    _G.ARK_CharacterSelectionCompleted = false

    local tries = 0
    local function request()
        tries = tries + 1
        print("[ARK] Requesting characters (attempt " .. tries .. ")")
        net.Start("Ark_RequestCharacters")
        net.SendToServer()

        if tries < 3 then
            timer.Simple(4, function()
                if _G.ARK_CharacterSelectionCompleted then return end
                if manualAtStart and not _G.ARK_IsManualCharacterOpen then return end
                if not IsValid(_G.ARK_CharacterSelectMenu) and not IsValid(_G.ARK_CharacterCreator)
                    and not IsValid(_G.ARK_AnimatorMenu) and not IsValid(_G.ARK_FactionMenu) then
                    request()
                end
            end)
        end
    end

    request()
end

net.Receive("Ark_OpenCharacterMenu", OuvrirSelectionPersos)

-- SELECTION REFUSEE PAR LE SERVEUR (personnage verrouille ou introuvable).
-- Le client est deja en fondu noir, le menu encore ouvert : l'ecouteur
-- ci-dessus ignorerait une reouverture. On demonte tout, puis on rouvre.
net.Receive("Ark_SelectCharacterRefused", function()
    timer.Remove("Ark_SafetyCleanupBG")
    if IsValid(_G.ARK_AnimatorMenu) then
        _G.ARK_AnimatorMenu:Remove()
        _G.ARK_AnimatorMenu = nil
    end
    if Ark_ForceCleanupMenuOverlays then Ark_ForceCleanupMenuOverlays() end
    _G.ARK_CharacterSelectionCompleted = false
    OuvrirSelectionPersos()
end)

ARK_BIGNET.Receive("Ark_SendCharacters", function(tbl)
    if not IsValid(LocalPlayer()) then return end
    if _G.ARK_CharacterSelectionCompleted then return end

    if IsValid(_G.ARK_CharacterSelectMenu) then return end

    if _G.ARK_CharacterMenu_ManualAttempt and not _G.ARK_IsManualCharacterOpen then
        _G.ARK_CharacterMenu_ManualAttempt = false
        return
    end
    _G.ARK_CharacterMenu_ManualAttempt = false

    LocalPlayer():EmitSound("ark_sound/ark_continue.wav", 80, 100)

    ARK_IsAnimator    = tbl.isAnimator or false
    local maxSlots    = tonumber(tbl.maxSlots) or 1
    local allChars    = tbl.chars or {}

    local characters = {}
    ARK_AnimationCharacters = {}
    for _, char in ipairs(allChars) do
        local isAnim = tonumber(char.ark_is_animation_character) or 0
        if isAnim == 1 then
            table.insert(ARK_AnimationCharacters, char)
        else
            table.insert(characters, char)
        end
    end
    -- « Mes personnages » du createur (cl_creator_ui.lua) : reprendre l'apparence
    -- d'un autre personnage du compte, sans redemander au serveur.
    _G.ARK_MesPersos = characters

    if _G.ARK_REOPEN_ANIMATOR then
        _G.ARK_REOPEN_ANIMATOR = false
        ARK_OpenAnimatorCharacterSelect()
        return
    end

    -- Plus d'ecran de purge : un personnage au-dela des places arrive marque
    -- ark_verrouille, et s'affiche grise, cadenas pose.
    local menu = CreateCharacterSelectionUI(characters, maxSlots)

    -- Une candidature de clan acceptee attend son personnage : l'ecran de
    -- naissance se pose par-dessus la selection.
    _G.ARK_NaissanceEnAttente = istable(tbl.naissance) and tbl.naissance or nil
    if _G.ARK_NaissanceEnAttente and ARK_NAISSANCE_UI and ARK_NAISSANCE_UI.Monter and IsValid(menu) then
        ARK_NAISSANCE_UI.Monter(menu, _G.ARK_NaissanceEnAttente)
    end
end)

-- (Retire) Ark_ShowPurgeWarningPopup, Ark_ShowPurgeConfirmPopup et
-- Ark_OpenPurgeUI : l'ecran qui faisait choisir le personnage a garder apres
-- une expiration de VIP, et tuait les autres. Ils sont verrouilles a la place.

function Ark_ForceCleanupMenuOverlays()
    _G.ARK_MenuCount = 0
    timer.Remove("Ark_RemovePersistentBG")
    if IsValid(_G.ARK_PersistentBG) then
        _G.ARK_PersistentBG:Remove()
        _G.ARK_PersistentBG = nil
    end

    if IsValid(_G.ARK_CharacterSelectMenu) then
        _G.ARK_CharacterSelectMenu:Remove()
        _G.ARK_CharacterSelectMenu = nil
    end

    _G.ARK_CINEMA_ACTIVE = false
    if IsValid(LocalPlayer()) then
        LocalPlayer():SetNoDraw(false)
        if IsValid(LocalPlayer().ARKHead) and not LocalPlayer():GetNWBool("Ark_HideHead", false) then LocalPlayer().ARKHead:SetNoDraw(false) end
    end
    if IsValid(ARK_LoadingScreen) then
        ARK_LoadingScreen:Remove()
        ARK_LoadingScreen = nil
    end

    if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end

    if IsValid(_G.ARK_CharSelectBlackout) then
        _G.ARK_CharSelectBlackout:Remove()
        _G.ARK_CharSelectBlackout = nil
    end

    timer.Remove("Ark_SafetyCleanupBG")
end

net.Receive("Ark_FullySpawned", function()

    if IsValid(_G.ARK_CharacterSelectMenu) then
        _G.ARK_CharacterSelectMenu:Remove()
        _G.ARK_CharacterSelectMenu = nil
    end

    if IsValid(_G.ARK_AnimatorMenu) then
        _G.ARK_AnimatorMenu:Remove()
        _G.ARK_AnimatorMenu = nil
    end

    -- LE JOURNAL DU SERVEUR PASSE EN PREMIER. S'il attend, il prend la place
    -- de l'ecran noir (il le retire en s'ouvrant) et l'avertissement
    -- d'epilepsie passera quand on le refermera (cl_journal.lua). Le planning
    -- du village le suit ; sans journal, il prend la place lui-meme
    -- (ark_planning).
    if not ((_G.ARK_JournalPrendLaMain and _G.ARK_JournalPrendLaMain())
        or (_G.ARK_PlanningPrendLaMain and _G.ARK_PlanningPrendLaMain())) then
        local firstSpawn = not _G.ARK_EpilepsyWarningShown
        if _G.ARK_FadeOutCharSelectBlackout then
            _G.ARK_FadeOutCharSelectBlackout(firstSpawn)
        end
        if firstSpawn then _G.ARK_EpilepsyWarningShown = true end
    end

    timer.Remove("Ark_SafetyCleanupBG")
    _G.ARK_MenuCount = 0
    if IsValid(_G.ARK_PersistentBG) then
        _G.ARK_PersistentBG:Remove()
        _G.ARK_PersistentBG = nil
    end
    _G.ARK_CINEMA_ACTIVE = false
    if IsValid(LocalPlayer()) then
        LocalPlayer():SetNoDraw(false)
        if IsValid(LocalPlayer().ARKHead) and not LocalPlayer():GetNWBool("Ark_HideHead", false) then LocalPlayer().ARKHead:SetNoDraw(false) end
    end
    if IsValid(ARK_LoadingScreen) then
        ARK_LoadingScreen:Remove()
        ARK_LoadingScreen = nil
    end
end)

net.Receive("Ark_OpenCharacterCreatorPage1", function()
    if OpenCharacterCreatorPage1 then OpenCharacterCreatorPage1() end
end)

hook.Add("InitPostEntity", "Ark_LoadingBackgroundEarly", function()
    if ARK_ShowMenuLoadingScreen then ARK_ShowMenuLoadingScreen() end
end)

local EditUI
local Edit = {}

local function ApplySlotLive(slotId)
    local e = Edit[slotId]
    if not e or not Active.slots then return end
    local slot   = Active.slots[slotId]
    local newAng = Angle(0, e.yaw, 0)
    if slot and IsValid(slot.body) then
        local newPos = e.pos + newAng:Forward() * (e.forward or 0)
        slot.body:SetPos(newPos)
        slot.body:SetAngles(newAng)
        local nat = slot.naturalScale or 1
        slot.body:SetModelScale(nat * (e.scale or 1), 0)
    end
    if CHAR_SLOTS[slotId] then
        CHAR_SLOTS[slotId].pos     = e.pos
        CHAR_SLOTS[slotId].ang     = newAng
        CHAR_SLOTS[slotId].forward = e.forward
        CHAR_SLOTS[slotId].scale   = e.scale
    end
end

local function ApplyCamLive()
    CAM_BASE_POS = Vector(Edit.cam.pos)
    CAM_BASE_ANG = Angle(Edit.cam.pitch, Edit.cam.yaw, 0)
    CAM_FOV      = Edit.cam.fov
end

local function ApplyCreationCamLive(slotId)
    local e = Edit[slotId]
    if not e or not e.ccam or not CHAR_SLOTS[slotId] then return end
    CHAR_SLOTS[slotId].ccamPos = Vector(e.ccam.pos)
    CHAR_SLOTS[slotId].ccamAng = Angle(e.ccam.pitch, e.ccam.yaw, 0)
end

local function DumpToConsole()
    print("\n-- ============ COPIE CECI DANS cl_characters_select.lua ============")
    for i = 1, 3 do
        local e = Edit[i]
        print(string.format("local SLOT_%d_POS       = Vector(%.6f, %.6f, %.6f)", i, e.pos.x, e.pos.y, e.pos.z))
        print(string.format("local SLOT_%d_ANG       = Angle(0, %.6f, 0)", i, e.yaw))
        print(string.format("local SLOT_%d_FORWARD   = %.4f", i, e.forward or 0))
        print(string.format("local SLOT_%d_SCALE     = %.4f", i, e.scale or 1))
        if e.ccam then
            print(string.format("local SLOT_%d_CCAM_POS  = Vector(%.6f, %.6f, %.6f)", i, e.ccam.pos.x, e.ccam.pos.y, e.ccam.pos.z))
            print(string.format("local SLOT_%d_CCAM_ANG  = Angle(%.6f, %.6f, 0)", i, e.ccam.pitch, e.ccam.yaw))
        end
        print("")
    end
    local c = Edit.cam
    print(string.format("local CAM_BASE_POS = Vector(%.6f, %.6f, %.6f)", c.pos.x, c.pos.y, c.pos.z))
    print(string.format("local CAM_BASE_ANG = Angle(%.6f, %.6f, 0)", c.pitch, c.yaw))
    print(string.format("local CAM_FOV      = %.2f", c.fov))
    print("-- ===================================================================\n")
end

local function AddNumberRow(parent, label, steps, getter, setter)

    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(5, 2, 5, 2)
    row:SetTall(26)
    row.Paint = function() end

    local lbl = vgui.Create("DLabel", row)
    lbl:Dock(LEFT)
    lbl:SetWide(70)
    lbl:SetText(label)
    lbl:SetContentAlignment(4)

    local entry
    local function MakeBtn(s, side)
        local b = vgui.Create("DButton", row)
        b:Dock(side)
        b:SetWide(36)
        b:DockMargin(1, 1, 1, 1)
        b:SetText((s > 0 and "+" or "") .. tostring(s))
        b.DoClick = function()
            local cur = tonumber(entry:GetText()) or getter()
            local nv = cur + s
            setter(nv)
            entry:SetText(string.format("%g", nv))
        end
    end

    local negs, poss = {}, {}
    for _, s in ipairs(steps) do
        if s < 0 then table.insert(negs, s) else table.insert(poss, s) end
    end
    table.sort(negs)
    table.sort(poss)

    for _, s in ipairs(negs) do MakeBtn(s, LEFT) end
    for i = #poss, 1, -1 do MakeBtn(poss[i], RIGHT) end

    entry = vgui.Create("DTextEntry", row)
    entry:Dock(FILL)
    entry:DockMargin(2, 1, 2, 1)
    entry:SetText(string.format("%g", getter()))
    entry.OnEnter = function(self)
        local v = tonumber(self:GetText())
        if v then setter(v) self:SetText(string.format("%g", v)) end
    end
    entry.OnLoseFocus = function(self)
        local v = tonumber(self:GetText())
        if v then setter(v) self:SetText(string.format("%g", v)) end
    end
end

concommand.Add("ark_charselect_edit", function()
    if not IsValid(Active.menu) then
        chat.AddText(Color(255, 100, 100), "[ARK] Ouvre d'abord le menu de selection chars.")
        return
    end
    if IsValid(EditUI) then EditUI:Remove() end

    local function MakeSlotEdit(i)
        local d = CHAR_SLOTS[i]

        local cp, ca
        if d.ccamPos and d.ccamPos:LengthSqr() > 1 then
            cp = Vector(d.ccamPos)
            ca = Angle(d.ccamAng or angle_zero)
        else
            cp, ca = GetCreationCamTarget(i)
        end
        return {
            pos     = Vector(d.pos),
            yaw     = d.ang.yaw,
            forward = d.forward or 0,
            scale   = d.scale or 1,
            ccam = {
                pos   = cp,
                pitch = ca.pitch,
                yaw   = ca.yaw,
            }
        }
    end

    Edit = {
        [1] = MakeSlotEdit(1),
        [2] = MakeSlotEdit(2),
        [3] = MakeSlotEdit(3),
        cam = {
            pos   = Vector(CAM_BASE_POS),
            pitch = CAM_BASE_ANG.pitch,
            yaw   = CAM_BASE_ANG.yaw,
            fov   = CAM_FOV
        }
    }

    EditUI = vgui.Create("DFrame")
    EditUI:SetSize(380, math.min(820, ScrH() - 50))
    EditUI:SetPos(ScrW() - 400, 30)
    EditUI:SetTitle("Char Select Editor (temporaire)")
    EditUI:SetSizable(true)
    EditUI:MakePopup()

    EditUI.Think = function(self)
        if IsValid(_G.ARK_CharacterCreator) then
            self:MoveToFront()
        end
    end

    local scroll = vgui.Create("DScrollPanel", EditUI)
    scroll:Dock(FILL)

    local POS_STEPS    = {-10, -1, 1, 10}
    local YAW_STEPS    = {-5, -1, 1, 5}
    local FWD_STEPS    = {-5, -1, 1, 5}
    local SCALE_STEPS  = {-0.1, -0.01, 0.01, 0.1}
    local PITCH_STEPS  = {-1, -0.1, 0.1, 1}
    local FOV_STEPS    = {-5, -1, 1, 5}

    for i = 1, 3 do
        local lbl = vgui.Create("DLabel", scroll)
        lbl:Dock(TOP)
        lbl:DockMargin(5, 12, 5, 4)
        lbl:SetText("=== SLOT " .. i .. " ===")
        lbl:SetFont("DermaDefaultBold")
        lbl:SizeToContents()

        local slotId = i
        local e = Edit[slotId]
        AddNumberRow(scroll, "Pos X",   POS_STEPS,   function() return e.pos.x end,
            function(v) e.pos.x = v ApplySlotLive(slotId) end)
        AddNumberRow(scroll, "Pos Y",   POS_STEPS,   function() return e.pos.y end,
            function(v) e.pos.y = v ApplySlotLive(slotId) end)
        AddNumberRow(scroll, "Pos Z",   POS_STEPS,   function() return e.pos.z end,
            function(v) e.pos.z = v ApplySlotLive(slotId) end)
        AddNumberRow(scroll, "Yaw",     YAW_STEPS,   function() return e.yaw end,
            function(v) e.yaw = v ApplySlotLive(slotId) end)
        AddNumberRow(scroll, "Forward", FWD_STEPS,   function() return e.forward end,
            function(v) e.forward = v ApplySlotLive(slotId) end)
        AddNumberRow(scroll, "Scale",   SCALE_STEPS, function() return e.scale end,
            function(v) e.scale = v ApplySlotLive(slotId) end)

        local lblCC = vgui.Create("DLabel", scroll)
        lblCC:Dock(TOP)
        lblCC:DockMargin(5, 6, 5, 2)
        lblCC:SetText("--- Cam Création slot " .. i .. " (Vector(0,0,0) = auto) ---")
        lblCC:SetTextColor(Color(255, 220, 100))
        lblCC:SizeToContents()

        local function setCC(updFn)
            updFn()

            Active.creationMode = slotId
            ApplyCreationCamLive(slotId)
        end
        AddNumberRow(scroll, "CCam X",   POS_STEPS,   function() return e.ccam.pos.x end,
            function(v) setCC(function() e.ccam.pos = Vector(v, e.ccam.pos.y, e.ccam.pos.z) end) end)
        AddNumberRow(scroll, "CCam Y",   POS_STEPS,   function() return e.ccam.pos.y end,
            function(v) setCC(function() e.ccam.pos = Vector(e.ccam.pos.x, v, e.ccam.pos.z) end) end)
        AddNumberRow(scroll, "CCam Z",   POS_STEPS,   function() return e.ccam.pos.z end,
            function(v) setCC(function() e.ccam.pos = Vector(e.ccam.pos.x, e.ccam.pos.y, v) end) end)
        AddNumberRow(scroll, "CCam Pit", PITCH_STEPS, function() return e.ccam.pitch end,
            function(v) setCC(function() e.ccam.pitch = v end) end)
        AddNumberRow(scroll, "CCam Yaw", YAW_STEPS,   function() return e.ccam.yaw end,
            function(v) setCC(function() e.ccam.yaw = v end) end)

        local btnPrev = vgui.Create("DButton", scroll)
        btnPrev:Dock(TOP)
        btnPrev:DockMargin(5, 4, 5, 0)
        btnPrev:SetTall(28)
        btnPrev:SetText("Aperçu Cam Création slot " .. i)
        btnPrev.DoClick = function()
            if Active.creationMode == slotId then
                Active.creationMode = nil
                btnPrev:SetText("Aperçu Cam Création slot " .. i)
            else
                Active.creationMode = slotId
                btnPrev:SetText("Stop aperçu slot " .. i)
            end
        end
    end

    local camLbl = vgui.Create("DLabel", scroll)
    camLbl:Dock(TOP)
    camLbl:DockMargin(5, 12, 5, 4)
    camLbl:SetText("=== CAMERA ===")
    camLbl:SetFont("DermaDefaultBold")
    camLbl:SizeToContents()

    AddNumberRow(scroll, "Cam Pos X", POS_STEPS,   function() return Edit.cam.pos.x end,
        function(v) Edit.cam.pos.x = v ApplyCamLive() end)
    AddNumberRow(scroll, "Cam Pos Y", POS_STEPS,   function() return Edit.cam.pos.y end,
        function(v) Edit.cam.pos.y = v ApplyCamLive() end)
    AddNumberRow(scroll, "Cam Pos Z", POS_STEPS,   function() return Edit.cam.pos.z end,
        function(v) Edit.cam.pos.z = v ApplyCamLive() end)
    AddNumberRow(scroll, "Cam Pitch", PITCH_STEPS, function() return Edit.cam.pitch end,
        function(v) Edit.cam.pitch = v ApplyCamLive() end)
    AddNumberRow(scroll, "Cam Yaw",   YAW_STEPS,   function() return Edit.cam.yaw end,
        function(v) Edit.cam.yaw = v ApplyCamLive() end)
    AddNumberRow(scroll, "Cam FOV",   FOV_STEPS,   function() return Edit.cam.fov end,
        function(v) Edit.cam.fov = v ApplyCamLive() end)

    local btnDump = vgui.Create("DButton", scroll)
    btnDump:Dock(TOP)
    btnDump:DockMargin(5, 20, 5, 5)
    btnDump:SetTall(50)
    btnDump:SetText("DUMP CONSOLE\n(ouvrir la console ~ pour copier)")
    btnDump.DoClick = function()
        DumpToConsole()
        chat.AddText(Color(120, 255, 120),
            "[ARK] Dump effectue. Ouvre la console (~) pour copier les valeurs.")
    end
end)

-- refresh

-- refresh

-- refresh

-- refresh

