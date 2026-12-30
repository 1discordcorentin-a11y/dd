-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_animator.lua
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

if SERVER then return end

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

local ARK_ANIMATOR_VERSION = "v2.1-inworld-2026-05-27-A"
print("[ARK][animator] cl_characters_animator.lua LOADED " .. ARK_ANIMATOR_VERSION)

ARK_IsAnimator              = ARK_IsAnimator or false
ARK_AnimationCharacters     = ARK_AnimationCharacters or {}
ARK_CreatingAnimationChar   = ARK_CreatingAnimationChar or false

surface.CreateFont("Ark_AnimSelectName", {
    font = "Chinese Rocks Rg",
    size = 40,
    weight = 500,
    antialias = true,
})

surface.CreateFont("Ark_AnimSelectName_Big", {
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

local SLOT_2_POS       = Vector(-10471.500000, -13225.900391, 11957.500000)
local SLOT_2_ANG       = Angle(0, -117.252998, 0)
local SLOT_2_SEQ       = "arkaia_custom_sit_04"
local SLOT_2_END_SEQ   = nil
local SLOT_2_END_DELAY = 0
local SLOT_2_FORWARD   = -10.0000
local SLOT_2_SCALE     = 2.8000

local SLOT_3_POS       = Vector(-10524.299805, -13166.700195, 12291.299805)
local SLOT_3_ANG       = Angle(0, -83.300056, 0)
local SLOT_3_SEQ       = "arkaia_custom_sit_05"
local SLOT_3_END_SEQ   = nil
local SLOT_3_END_DELAY = 0
local SLOT_3_FORWARD   = -2.0000
local SLOT_3_SCALE     = 2.1000

local CAM_BASE_POS = Vector(-10393.900391, -14060.000000, 12107.799805)
local CAM_BASE_ANG = Angle(-5.114640, 93.168198, 0)
local CAM_FOV      = 65

local CHAR_SLOTS = {
    [1] = { pos = SLOT_1_POS, ang = SLOT_1_ANG, sequence = SLOT_1_SEQ, endSequence = SLOT_1_END_SEQ, endDelay = SLOT_1_END_DELAY, forward = SLOT_1_FORWARD, scale = SLOT_1_SCALE },
    [2] = { pos = SLOT_2_POS, ang = SLOT_2_ANG, sequence = SLOT_2_SEQ, endSequence = SLOT_2_END_SEQ, endDelay = SLOT_2_END_DELAY, forward = SLOT_2_FORWARD, scale = SLOT_2_SCALE },
    [3] = { pos = SLOT_3_POS, ang = SLOT_3_ANG, sequence = SLOT_3_SEQ, endSequence = SLOT_3_END_SEQ, endDelay = SLOT_3_END_DELAY, forward = SLOT_3_FORWARD, scale = SLOT_3_SCALE }
}

-- ═══════════════════════════════════════════════════════════════
--  LES SEPT PLACES SUPPLEMENTAIRES
-- ═══════════════════════════════════════════════════════════════
--
-- Le decor n'a que trois poses ecrites a la main. Un animateur en veut dix, et
-- il n'y a pas dix branches a inventer : on en CALCULE sept de plus, sur deux
-- rangs derriere le trio, et on pose chacune au SOL par un trace vertical.
--
-- Pourquoi un trace et pas une hauteur en dur : la butte du lobby n'est pas
-- plate. Une constante Z ferait flotter les uns et enfoncerait les autres, et
-- il faudrait la reprendre a chaque retouche de la map.
--
-- Les trois premieres places gardent leurs poses d'auteur : ce sont elles
-- qu'on voit en premier, elles doivent rester les plus soignees.
--
-- CES CHIFFRES SE REGLENT A L'OEIL. Ils donnent une disposition lisible, pas
-- une mise en scene : ecarter les rangs, les eloigner, changer l'assise se
-- fait ici et nulle part ailleurs.
-- Le trio d'auteur est a ~810 unites de la camera, groupe au centre. Les sept
-- autres forment UN RANG derriere lui, a 1050 : assez loin pour ne pas le
-- masquer, assez pres pour rester lisibles. A cette distance le cadre fait
-- environ 1340 unites de large (FOV 65), d'ou des ecarts qui tiennent dedans.
--
-- Le creux au milieu n'est pas un oubli : le gros tronc est pile dans l'axe de
-- la camera, une place a cet endroit serait cachee derriere.
--
-- CE QUI COMPTE, C'EST LE RAPPORT lateral / profondeur, pas l'ecart en unites.
-- Deux places de profondeurs differentes qui partagent ce rapport partagent la
-- meme ligne de visee : elles se superposent a l'ecran, l'une devant l'autre.
-- C'est exactement ce qui arrivait avec +300 (rapport +0,286) et la premiere
-- place d'auteur (+0,287) — le « + » se posait sur la tete du personnage.
--
-- Rapports des trois places d'auteur, a ne pas croiser :
--     place 1  +0,287      place 2  -0,031      place 3  -0,090
-- Ceux du rang ci-dessous :
--     -0,590  -0,457  -0,324  -0,190  +0,190  +0,400  +0,590
local RANGS = {
    -- distance depuis la camera, ecarts lateraux, echelle, assise
    { profondeur = 1050,
      lateral = { -620, -480, -340, -200, 200, 420, 620 },
      scale = 2.40, seq = "arkaia_custom_sit_04" },
}

local SOL_HAUT, SOL_BAS = 500, 1200   -- fenetre du trace vertical

local function PoserAuSol(xy)
    local tr = util.TraceLine({
        start  = xy + Vector(0, 0, SOL_HAUT),
        endpos = xy - Vector(0, 0, SOL_BAS),
        mask   = MASK_SOLID,
    })
    if tr.Hit then return tr.HitPos end
    return xy
end

-- Construit les places 4 a 10. Fait une seule fois : un trace par place, pas
-- par image.
local function ConstruirePlaces()
    if CHAR_SLOTS[4] then return end

    local avant  = Angle(0, CAM_BASE_ANG.y, 0):Forward()
    local droite = avant:Cross(Vector(0, 0, 1))
    local sol    = SLOT_2_POS.z   -- hauteur de reference, le trace corrige

    local id = 3
    for _, rang in ipairs(RANGS) do
        for _, ecart in ipairs(rang.lateral) do
            id = id + 1
            local xy = Vector(
                CAM_BASE_POS.x + avant.x * rang.profondeur + droite.x * ecart,
                CAM_BASE_POS.y + avant.y * rang.profondeur + droite.y * ecart,
                sol)

            CHAR_SLOTS[id] = {
                pos      = PoserAuSol(xy),
                -- Face a la camera, comme les trois autres.
                ang      = Angle(0, CAM_BASE_ANG.y + 180, 0),
                sequence = rang.seq,
                forward  = 0,
                scale    = rang.scale,
            }
        end
    end
end

-- Nombre de places, donc de personnages d'animation affichables d'un coup.
local NB_PLACES = 10

local HOVER_TRANSLATE_AMOUNT = 35
local HOVER_ROT_BLEND        = 0.18
local CAM_LERP_SPEED         = 6

local HOVER_RADIUS_ENTER   = 180
local HOVER_RADIUS_EXIT    = 230
local HOVER_SOUND_COOLDOWN = 0.3

local BLINK_DURATION = 1.2

local Active = {
    menu            = nil,
    slots           = nil,
    hoveredSlot     = nil,
    camPos          = nil,
    camAng          = nil,
    fadeMode        = nil,
    fadeStart       = 0,
    endAnimPlaying  = false,
    lastCamRefresh  = 0,
    lastHoverSound  = 0,
    creationMode    = nil,   -- slot en cours de creation, cf. plus bas
}

local function ClearActiveState()
    Active.menu           = nil
    Active.slots          = nil
    Active.hoveredSlot    = nil
    Active.camPos         = nil
    Active.camAng         = nil
    Active.fadeMode       = nil
    Active.fadeStart      = 0
    Active.endAnimPlaying = false
    Active.lastCamRefresh = 0
    Active.lastHoverSound = 0
    Active.creationMode   = nil
    Active.menuCache      = nil
end

local scale, offsetX, offsetY = 1, 0, 0
local function RS(v) return v * scale end

local function RecomputeScale()
    local wRatio = ScrW() / 1920
    local hRatio = ScrH() / 1080
    scale = math.min(wRatio, hRatio)
    offsetX = (ScrW() - (1920 * scale)) / 2
    offsetY = (ScrH() - (1080 * scale)) / 2
end

local function SpawnSlotModel(charData, slotDef)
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
        faction = charData.ark_faction or "konoha"
    }

    if ApplyDraftToEntities then
        ApplyDraftToEntities(nil, body, head, draft)
    end

    local naturalScale = tonumber(charData.ark_scale) or 1
    return { body = body, head = head, naturalScale = naturalScale }
end

local function CleanupSlotModels()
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

-- ═══════════════════════════════════════════════════════════════
--  CREATION EN PLACE — le meme principe que l'ecran de selection
-- ═══════════════════════════════════════════════════════════════
--
-- L'ecran animateur retirait sa scene avant d'ouvrir la creation : plus de
-- mannequin, donc plus d'apercu. Il la GARDE maintenant, et expose son slot au
-- createur exactement comme le fait la selection — meme apercu, meme camera,
-- meme reglage de taille.

local CREATION_CAM_DIST = 130
local CREATION_CAM_UP   = 25

local function GetAnimCreationCamTarget(slotId)
    local def = CHAR_SLOTS[slotId]
    if not def then return CAM_BASE_POS, CAM_BASE_ANG end

    local foot    = def.pos + def.ang:Forward() * (def.forward or 0)
    local headPos = foot + Vector(0, 0, 60)
    local camPos  = headPos + def.ang:Forward() * CREATION_CAM_DIST + Vector(0, 0, CREATION_CAM_UP)
    local camAng  = (headPos - camPos):Angle()

    local slot = Active.slots and Active.slots[slotId]
    if ARK_CreatorCamAppliquer then
        return ARK_CreatorCamAppliquer(camPos, camAng, slot and slot.body, headPos, foot)
    end
    return camPos, camAng
end

-- Refait le mannequin du slot a partir d'un brouillon. Meme signature et meme
-- role que _G.ARK_RespawnInWorldSlot cote selection : le createur appelle l'un
-- ou l'autre selon l'ecran d'ou il vient.
function _G.ARK_AnimRespawnInWorldSlot(slotId, draft)
    local slot = Active.slots and Active.slots[slotId]
    local def  = CHAR_SLOTS[slotId]
    if not slot or not def or not draft then return nil, nil end

    if IsValid(slot.body) then SafeRemoveEntity(slot.body) end
    if IsValid(slot.head) then SafeRemoveEntity(slot.head) end
    slot.body, slot.head = nil, nil

    local f = draft.faction or "konoha"
    local capFaction = (f:sub(1, 1):upper() .. f:sub(2):lower())
    local bodyMdl = (ARK_CHAR_FACTION_MODELS and ARK_CHAR_FACTION_MODELS[capFaction])
        or ARK_CHAR_DEFAULT_MODEL
        or "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"

    local fausse = {
        ark_body_model      = draft.bodyModel or bodyMdl,
        ark_head_model      = draft.headModel or "models/arkaia/slayn/2/naruto_head/head_01.mdl",
        ark_hair_submat     = draft.submaterials and draft.submaterials.hair,
        ark_eye_submat_left = draft.submaterials and draft.submaterials.eyes,
        ark_skin_color      = draft.submaterials and draft.submaterials.body_skin,
        ark_bandeau_submat  = draft.submaterials and draft.submaterials.bandeau_base,
        ark_hair_bodygroup  = (draft.bodygroups and draft.bodygroups.hair) or 0,
        ark_flex_data       = "",
        ark_scale           = "1",
        ark_faction         = string.lower(f),
        ark_is_dead         = "0",
    }

    local models = SpawnSlotModel(fausse, def)
    if models then
        slot.body         = models.body
        slot.head         = models.head
        slot.naturalScale = models.naturalScale
        return slot.body, slot.head
    end
    return nil, nil
end

-- Fin de creation : on rend le slot a son etat de depart. Le mannequin de
-- brouillon disparait, le « + » revient.
function _G.ARK_AnimExitCreation()
    local slotId = Active.creationMode
    Active.creationMode = nil
    _G.ARK_CharCreator_InWorld = nil
    if not slotId then return end

    local slot = Active.slots and Active.slots[slotId]
    if slot then
        if IsValid(slot.body) then SafeRemoveEntity(slot.body) end
        if IsValid(slot.head) then SafeRemoveEntity(slot.head) end
        slot.body, slot.head = nil, nil
    end
end

local function GetHoveredSlotByCursor(currentHover)
    if not Active.slots then return nil end
    local mx, my  = gui.MousePos()
    local closest = nil
    local closestDist = math.huge
    local scaleFactor = ScrH() / 1080

    for slotId = 1, NB_PLACES do
        local slot = Active.slots[slotId]
        if slot and not slot.locked and not slot.dead then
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

local function CharAnimCalcView(ply, origin, angles, fov)
    if not IsValid(Active.menu) then return end

    local targetPos = Vector(CAM_BASE_POS)
    local targetAng = Angle(CAM_BASE_ANG)

    if Active.creationMode then
        targetPos, targetAng = GetAnimCreationCamTarget(Active.creationMode)
    end

    local hoveredId = not Active.creationMode and Active.hoveredSlot or nil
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
    Active.camFired = false
    hook.Add("CalcView", "Ark_CharAnim3D_Cam", function(ply, origin, angles, fov)
        if not Active.camFired then
            Active.camFired = true
            print("[ARK][animator] CalcView FIRED, target=" .. tostring(CAM_BASE_POS))
        end
        return CharAnimCalcView(ply, origin, angles, fov)
    end)
end

local function RefreshCameraHook()
    hook.Remove("CalcView", "Ark_CharAnim3D_Cam")
    hook.Add("CalcView", "Ark_CharAnim3D_Cam", function(ply, origin, angles, fov)
        return CharAnimCalcView(ply, origin, angles, fov)
    end)
end

local function InstallThinkHook()
    hook.Add("Think", "Ark_CharAnim3D_Think", function()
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

        -- Le menu porte le grand titre « ANIMATEUR » et ses boutons. On le
        -- MASQUE pendant la creation au lieu de le detruire : ses hooks
        -- continuent de faire vivre la scene et les mannequins.
        local creating = Active.creationMode and true or false
        if Active.menuCache ~= creating then
            Active.menuCache = creating
            Active.menu:SetVisible(not creating)
        end

        if Active.creationMode and Active.slots then
            -- L'echelle de mise en scene du slot, multipliee par la taille que
            -- le joueur est en train de choisir. Ce Think la re-impose a chaque
            -- image : le createur passe donc un multiplicateur plutot que de la
            -- poser lui-meme, elle serait ecrasee dans la foulee.
            local slot = Active.slots[Active.creationMode]
            local def  = CHAR_SLOTS[Active.creationMode]
            if slot and def and IsValid(slot.body) then
                local cible = (slot.naturalScale or 1) * (def.scale or 1)
                    * (tonumber(_G.ARK_CreatorScaleMul) or 1)
                if math.abs((slot.body:GetModelScale() or 0) - cible) > 0.01 then
                    slot.body:SetModelScale(cible, 0)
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
    local font = hovered and "Ark_AnimSelectName_Big" or "Ark_AnimSelectName"

    draw.SimpleText(string.upper(text), font, screen.x + 2, screen.y + 2,
        Color(0, 0, 0, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(string.upper(text), font, screen.x, screen.y,
        col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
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
        draw.SimpleText("+", "Ark_AnimSelectName", screen.x, screen.y,
            Color(255, 255, 255, hovered and 255 or 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if hovered then
        draw.SimpleText("CRÉER UN PERSONNAGE D'ANIM", "Ark_AnimSelectName",
            screen.x + 2, screen.y + RS(40) + 2,
            Color(0, 0, 0, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("CRÉER UN PERSONNAGE D'ANIM", "Ark_AnimSelectName",
            screen.x, screen.y + RS(40),
            Color(255, 215, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end

local function InstallHUDHook()
    hook.Add("HUDPaint", "Ark_CharAnim3D_HUD", function()
        if not IsValid(Active.menu) then return end
        if not Active.slots then return end

        -- Pendant une creation, l'ecran de dessous se tait : plus de noms de
        -- personnages ni de « + » d'emplacement vide par-dessus le createur.
        -- Le fondu, lui, continue — il couvre les transitions.
        if not Active.creationMode then
        for slotId = 1, NB_PLACES do
            local slot = Active.slots[slotId]
            if slot then
                if slot.isEmpty then
                    DrawEmptyPlus(slotId)
                elseif slot.data then
                    DrawSlotName(slotId, slot.data.ark_firstname or "Sans Nom")
                    if slot.dead then
                        local anchor = GetSlotHeadAnchor(slotId)
                        if anchor then
                            local s = (anchor + Vector(0, 0, 110)):ToScreen()
                            if s.visible then
                                draw.SimpleText("DÉCÉDÉ", "Ark_AnimSelectName",
                                    s.x, s.y, Color(220, 60, 60),
                                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                            end
                        end
                    elseif ARK_PERSOS_ANIM_CL then
                        -- kit pas encore valide par un RMJ (ark_persos_animation)
                        local lib, col = ARK_PERSOS_ANIM_CL.Etiquette(slot.data.ark_char_id)
                        local anchor = lib and GetSlotHeadAnchor(slotId)
                        if anchor then
                            local s = (anchor + Vector(0, 0, 110)):ToScreen()
                            if s.visible then
                                draw.SimpleText(lib, "Ark_AnimSelectName", s.x, s.y, col,
                                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                            end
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
                    _G.ARK_LobbyMusic:SetVolume(0.6 * (1 - t2))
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
    if not Active.slots then return end
    local slot = Active.slots[slotId]
    if not slot then return end
    if slot.dead then return end
    if not IsValid(LocalPlayer()) then return end

    LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)

    if slot.isEmpty then
        ARK_CreatingAnimationChar = true
        _G.ARK_REOPEN_ANIMATOR    = true

        LocalPlayer().ActiveCreationDraft = {
            name            = "",
            faction         = "konoha",
            gender          = "boy",
            submaterials    = {},
            colors          = {},
            bodygroups      = {},
            flexs           = {},
            size            = 1,
            isAnimationChar = true,
        }

        -- LA SCENE RESTE DEBOUT. On ne retire plus le menu ni les mannequins :
        -- le createur se pose par-dessus et habille celui de ce slot, comme il
        -- le fait depuis l'ecran de selection. C'est ce qui donne l'apercu.
        if ArkCreator and ArkCreator.OuvrirAnimation then
            local brouillon = LocalPlayer().ActiveCreationDraft
            Active.creationMode = slotId
            Active.hoveredSlot  = nil

            local body, head = _G.ARK_AnimRespawnInWorldSlot(slotId, brouillon)

            _G.ARK_CharCreator_InWorld = {
                slotId    = slotId,
                body      = body or (Active.slots[slotId] and Active.slots[slotId].body),
                head      = head or (Active.slots[slotId] and Active.slots[slotId].head),
                slotScale = CHAR_SLOTS[slotId].scale or 1,
                animMode  = true,
            }

            ArkCreator.OuvrirAnimation()
            return
        end

        -- Repli : sans l'addon de creation, l'ancien parcours reprend la main,
        -- et lui a besoin que la scene disparaisse.
        if IsValid(Active.menu) then Active.menu:Remove() end
        _G.ARK_AnimatorMenu = nil
        if Ark_OpenFactionSelector then Ark_OpenFactionSelector() end
        return
    end

    if slot.data then
        local charId = slot.data.ark_char_id or 0
        local def    = CHAR_SLOTS[slotId]

        -- Kit pas encore valide par un RMJ : on ouvre le kit, on ne joue pas.
        if ARK_PERSOS_ANIM_CL and ARK_PERSOS_ANIM_CL.Bloque(charId) then
            ARK_PERSOS_ANIM_CL.Ouvrir(charId)
            return
        end

        local function StartFadeAndFinalize()
            Active.fadeMode  = "out"
            Active.fadeStart = CurTime()

            timer.Simple(BLINK_DURATION / 2, function()
                if not IsValid(Active.menu) then return end
                _G.ARK_CharacterSelectionCompleted = true

                if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end

                if _G.ARK_ShowMenuLoadingScreen then _G.ARK_ShowMenuLoadingScreen() end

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

local function CloseAndRequestRegular()
    ARK_CreatingAnimationChar = false
    _G.ARK_REOPEN_ANIMATOR    = false

    if IsValid(Active.menu) then Active.menu:Remove() end
    _G.ARK_AnimatorMenu = nil

    net.Start("Ark_RequestCharacters")
    net.SendToServer()
end

net.Receive("Ark_SendAnimatorStatus", function()
    ARK_IsAnimator = net.ReadBool()
end)

-- (Retire) Ark_SendAnimationCharacters : chemin mort — aucun client n'envoyait
-- la requete correspondante, le serveur ne l'emet plus.

net.Receive("Ark_OpenAnimatorPage", function()
    ARK_OpenAnimatorCharacterSelect()
end)

-- ═══════════════════════════════════════════════════════════════
--  PAGINATION — l'animateur a plus de trois personnages
-- ═══════════════════════════════════════════════════════════════
--
-- Le decor ne compte que trois places, et il n'y a pas de quatrieme branche a
-- inventer. On tourne donc les pages : la molette fait defiler la liste par
-- groupes de trois, le « + » se pose apres le dernier personnage.
--
-- Trois places a l'ecran, mais autant de personnages qu'on veut en base.

-- Dix places a l'ecran, dix personnages : plus de pagination a tenir.
function ARK_AnimConstruirePage()
    ConstruirePlaces()

    local characters = ARK_AnimationCharacters or {}

    if Active.slots then CleanupSlotModels() end
    Active.slots = {}
    Active.hoveredSlot = nil

    for slotId = 1, NB_PLACES do
        local data = characters[slotId]
        local def  = CHAR_SLOTS[slotId]
        local dead = data and tonumber(data.ark_is_dead) == 1 or false

        -- TOUTES les places libres portent leur « + ». C'est ce qu'on attend
        -- d'une grille d'emplacements : on doit VOIR combien il en reste, pas
        -- deviner qu'il y en a d'autres derriere le seul qui s'affiche.
        local slot = {
            data    = data,
            dead    = dead,
            isEmpty = (not data),
            locked  = false,
            body    = nil,
            head    = nil
        }

        if data and def then
            local ok, models = pcall(SpawnSlotModel, data, def)
            if ok and models then
                slot.body         = models.body
                slot.head         = models.head
                slot.naturalScale = models.naturalScale
            elseif not ok then
                print("[ARK][animator] SpawnSlotModel error slot " .. slotId .. ": " .. tostring(models))
            end
        end

        Active.slots[slotId] = slot
    end
end

function ARK_OpenAnimatorCharacterSelect()
    print("[ARK][animator] OPEN " .. ARK_ANIMATOR_VERSION .. " | chars=" .. (#(ARK_AnimationCharacters or {})))
    -- statuts des kits (ark_persos_animation) : etiquettes et clic vers le kit
    if ARK_PERSOS_ANIM_CL and ARK_PERSOS_ANIM_CL.DemanderStatuts then ARK_PERSOS_ANIM_CL.DemanderStatuts() end

    if IsValid(_G.ARK_AnimatorMenu)        then _G.ARK_AnimatorMenu:Remove()        end
    if IsValid(_G.ARK_CharacterSelectMenu) then _G.ARK_CharacterSelectMenu:Remove() end
    if IsValid(_G.ARK_CharacterCreator)    then _G.ARK_CharacterCreator:Remove()    end
    if IsValid(_G.ARK_FactionMenu)         then _G.ARK_FactionMenu:Remove()         end

    hook.Remove("CalcView", "Ark_CharAnim3D_Cam")
    hook.Remove("Think",    "Ark_CharAnim3D_Think")
    hook.Remove("HUDPaint", "Ark_CharAnim3D_HUD")
    hook.Remove("Think",    "Ark_CharAnim3D_DelBtns")
    if Active.slots then CleanupSlotModels() end
    ClearActiveState()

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

    if _G.ARK_EnsureLobbyMusic then _G.ARK_EnsureLobbyMusic() end

    Active.fadeMode  = "in"
    Active.fadeStart = CurTime()

    RecomputeScale()

    local AnimatorMenu = vgui.Create("DFrame")
    AnimatorMenu:SetSize(ScrW(), ScrH())
    AnimatorMenu:SetPos(0, 0)
    AnimatorMenu:SetTitle("")
    AnimatorMenu:ShowCloseButton(false)
    AnimatorMenu:SetDraggable(false)
    AnimatorMenu:SetSizable(false)
    AnimatorMenu:SetDeleteOnClose(true)
    AnimatorMenu:MakePopup()
    AnimatorMenu:SetKeyboardInputEnabled(false)
    AnimatorMenu.Paint = function() end
    _G.ARK_AnimatorMenu = AnimatorMenu

    if ARK_MENU and ARK_MENU.Set then
        ARK_MENU:Set(AnimatorMenu, true)
    end

    AnimatorMenu.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local slotId = Active.hoveredSlot
        if slotId then HandleSlotClick(slotId) end
    end

    Active.menu          = AnimatorMenu
    Active.slots         = {}
    Active.hoveredSlot   = nil
    Active.endAnimPlaying = false

    InstallCameraHook()
    InstallThinkHook()
    InstallHUDHook()

    ARK_AnimConstruirePage()

    if SELECT_UI_DIMENSIONS and SELECT_UI_DIMENSIONS.TITLE_ANIM
        and SELECT_UI_POSITIONS  and SELECT_UI_POSITIONS.TITLE_ANIM
        and SELECT_UI_PATHS      and SELECT_UI_PATHS.TITlE_ANIM
    then
        local tDim = SELECT_UI_DIMENSIONS.TITLE_ANIM
        local tPos = SELECT_UI_POSITIONS.TITLE_ANIM
        local tx, ty = offsetX + (tPos.x * scale), offsetY + (tPos.y * scale)
        local tw, th = tDim.w * scale, tDim.h * scale

        local title = vgui.Create("DImage", AnimatorMenu)
        title:SetPos(math.Round(tx), math.Round(ty))
        title:SetSize(math.Round(tw), math.Round(th))
        title:SetMaterial(Material(SELECT_UI_PATHS.TITlE_ANIM, "smooth noclamp"))
        title:SetMouseInputEnabled(false)
    end

    if SELECT_UI_DIMENSIONS and SELECT_UI_DIMENSIONS.BTN_BACK
        and SELECT_UI_POSITIONS and SELECT_UI_POSITIONS.BTN_BACK
        and SELECT_UI_PATHS     and SELECT_UI_PATHS.BTN_BACK
    then
        local dimBack = SELECT_UI_DIMENSIONS.BTN_BACK
        local posBack = SELECT_UI_POSITIONS.BTN_BACK
        local bw, bh = dimBack.w * scale, dimBack.h * scale
        local bx, by = posBack.x * scale, offsetY + (posBack.y * scale)

        local btnBack = vgui.Create("DButton", AnimatorMenu)
        btnBack:SetPos(math.Round(bx), math.Round(by))
        btnBack:SetSize(math.Round(bw), math.Round(bh))
        btnBack:SetText("")
        btnBack.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(MatUI(SELECT_UI_PATHS.BTN_BACK, "smooth noclamp"))
            surface.DrawTexturedRect(0, 0, w, h)
        end
        btnBack.OnCursorEntered = function()
            if IsValid(LocalPlayer()) then
                LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
            end
        end
        btnBack.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
            CloseAndRequestRegular()
        end
    end

    if ARK_CHARACTER_CREATOR_PAGE2_UI
        and ARK_CHARACTER_CREATOR_PAGE2_UI.DIMENSIONS
        and ARK_CHARACTER_CREATOR_PAGE2_UI.DIMENSIONS.BUTTON_DISCONNECT
        and ARK_CHARACTER_CREATOR_PAGE2_UI.PATHS
        and ARK_CHARACTER_CREATOR_PAGE2_UI.PATHS.BUTTON_DISCONNECT
    then
        local dDim = ARK_CHARACTER_CREATOR_PAGE2_UI.DIMENSIONS.BUTTON_DISCONNECT
        local dx, dy = math.Round(32 * scale), math.Round(offsetY + (23 * scale))
        local dw, dh = math.Round(dDim.w * scale), math.Round(dDim.h * scale)

        local btnDeco = vgui.Create("DButton", AnimatorMenu)
        btnDeco:SetPos(dx, dy)
        btnDeco:SetSize(dw, dh)
        btnDeco:SetText("")
        btnDeco.Paint = function(_, w, h)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(MatUI(ARK_CHARACTER_CREATOR_PAGE2_UI.PATHS.BUTTON_DISCONNECT, "smooth noclamp"))
            surface.DrawTexturedRect(0, 0, w, h)
        end
        btnDeco.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
            RunConsoleCommand("disconnect")
        end
    end

    local delBtns, kitBtns = {}, {}
    for slotId = 1, NB_PLACES do
        local slot = Active.slots[slotId]
        if slot and slot.data and not slot.locked and not slot.dead then
            local b = vgui.Create("DButton", AnimatorMenu)
            b:SetText("")
            b:SetVisible(false)
            b.Paint = function(self, w, h)
                local col = self:IsHovered() and Color(255, 100, 100) or Color(200, 50, 50)
                surface.SetDrawColor(0, 0, 0, 200)
                surface.DrawRect(0, 0, w, h)
                surface.SetDrawColor(col.r, col.g, col.b, 230)
                surface.DrawOutlinedRect(0, 0, w, h, 2)
                draw.SimpleText("SUPPRIMER", "DermaDefaultBold", w / 2, h / 2,
                    col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                Derma_Query("Voulez-vous vraiment supprimer ce personnage d'animation ?",
                    "CONFIRMATION", "OUI", function()
                        net.Start("Ark_DeleteCharacter")
                        net.WriteUInt(slot.data.ark_char_id, 32)
                        net.SendToServer()
                        _G.ARK_REOPEN_ANIMATOR = true
                        if IsValid(AnimatorMenu) then AnimatorMenu:Remove() end
                        _G.ARK_AnimatorMenu = nil
                    end, "NON")
            end
            delBtns[slotId] = b

            -- Son kit (ark_persos_animation) : le voir, ou demander un ajout.
            if ARK_PERSOS_ANIM_CL and ARK_PERSOS_ANIM_CL.Ouvrir then
                local k = vgui.Create("DButton", AnimatorMenu)
                k:SetText("")
                k:SetVisible(false)
                local clair, normal = Color(255, 215, 90), Color(232, 168, 72)
                k.Paint = function(self, w, h)
                    local col = self:IsHovered() and clair or normal
                    surface.SetDrawColor(0, 0, 0, 200)
                    surface.DrawRect(0, 0, w, h)
                    surface.SetDrawColor(col.r, col.g, col.b, 230)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                    draw.SimpleText("KIT", "DermaDefaultBold", w / 2, h / 2,
                        col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                k.DoClick = function()
                    if Active.fadeMode == "out" or Active.endAnimPlaying then return end
                    LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                    ARK_PERSOS_ANIM_CL.Ouvrir(slot.data.ark_char_id)
                end
                kitBtns[slotId] = k
            end
        end
    end

    local dbw, dbh = math.Round(170 * scale), math.Round(34 * scale)
    local kbw, ecart = math.Round(54 * scale), math.Round(6 * scale)   -- les deux boutons tiennent dans dbw
    hook.Add("Think", "Ark_CharAnim3D_DelBtns", function()
        if not IsValid(AnimatorMenu) then return end
        for slotId, b in pairs(delBtns) do
            if IsValid(b) then
                local k = kitBtns[slotId]
                if not IsValid(k) then k = nil end
                local foot = GetSlotFootAnchor(slotId)
                if foot then
                    local screen = (foot + Vector(0, 0, -4)):ToScreen()
                    if screen.visible then
                        local x, y = math.Round(screen.x - dbw / 2), math.Round(screen.y)
                        local pris = k and (kbw + ecart) or 0
                        b:SetVisible(true)
                        b:SetSize(dbw - pris, dbh)
                        b:SetPos(x + pris, y)
                        if k then
                            k:SetVisible(true)
                            k:SetSize(kbw, dbh)
                            k:SetPos(x, y)
                        end
                    else
                        b:SetVisible(false)
                        if k then k:SetVisible(false) end
                    end
                else
                    b:SetVisible(false)
                    if k then k:SetVisible(false) end
                end
            end
        end
    end)

    AnimatorMenu.OnRemove = function()
        if Active.menu ~= AnimatorMenu then
            if _G.ARK_AnimatorMenu == AnimatorMenu then _G.ARK_AnimatorMenu = nil end
            return
        end

        hook.Remove("CalcView", "Ark_CharAnim3D_Cam")
        hook.Remove("Think",    "Ark_CharAnim3D_Think")
        hook.Remove("HUDPaint", "Ark_CharAnim3D_HUD")
        hook.Remove("Think",    "Ark_CharAnim3D_DelBtns")
        CleanupSlotModels()
        ClearActiveState()

        if not _G.ARK_CharacterSelectionCompleted then
            _G.ARK_CINEMA_ACTIVE = false
            if IsValid(LocalPlayer()) then
                LocalPlayer():SetNoDraw(false)
                if IsValid(LocalPlayer().ARKHead) and not LocalPlayer():GetNWBool("Ark_HideHead", false) then LocalPlayer().ARKHead:SetNoDraw(false) end
            end
        end

        if _G.ARK_AnimatorMenu == AnimatorMenu then _G.ARK_AnimatorMenu = nil end
    end
end

