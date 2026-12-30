-- oink.industries
-- lua source: addons/ark_animals/lua/autorun/client/cl_ark_animals.lua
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

ARK_Animals = ARK_Animals or {}

local vecZero = Vector()
local angZero = Angle()

-- Eclairage manuel des animaux (voir le DrawModel plus bas). Valeurs alignees sur
-- le boss ours (ark_boss/sh_boss_config) et les pets, pour que tous les modeles
-- poses apres le compile de la map aient le meme rendu.
local AMB_TOP  = { 0.95, 0.93, 0.90 }
local AMB_SIDE = { 0.72, 0.70, 0.68 }
local AMB_BOT  = { 0.42, 0.41, 0.40 }
local DEFAULT_PERCH_BONE = "ValveBiped.Bip01_R_Clavicle"
local DEFAULT_MODEL_BASE_SCALE = 1
local DEFAULT_STATIONARY_THRESHOLD = 4
-- Au-dela de cette distance DERRIERE la camera, un animal n'est pas dessine
-- (multipliee par l'echelle du modele) : bien plus que la taille d'un animal.
local ANIMAL_CULL_MARGIN = 200
local DEFAULT_PERCH_ARRIVAL_DIST = 8
local DEFAULT_PERCH_APPROACH_SPEED = 4

local tPlayers
local iCooldown = 0

local function ARK_GetCachedAnimalSequence(eAnimal, sName, sFallback)
    if not sName or sName == "" then return -1 end

    eAnimal._ArkSeqCache = eAnimal._ArkSeqCache or {}
    local iSeq = eAnimal._ArkSeqCache[sName]

    if iSeq == nil then
        iSeq = eAnimal:LookupSequence(sName)
        -- Pendant un chargement, un index positif peut encore designer un
        -- autre clip. Ne pas memoriser ce resultat provisoire.
        if iSeq and iSeq >= 0 and string.lower(eAnimal:GetSequenceName(iSeq) or "") ~= string.lower(sName) then
            return -1
        end
        eAnimal._ArkSeqCache[sName] = iSeq
    end

    if (not iSeq or iSeq < 0) and sFallback and sFallback ~= sName then
        return ARK_GetCachedAnimalSequence(eAnimal, sFallback)
    end
    return iSeq or -1
end

local _animalCache = {}
local _animalCacheTime = 0
local ANIMAL_CACHE_INTERVAL = 1

local function RefreshAnimalCache()
    local ct = CurTime()
    if ct - _animalCacheTime < ANIMAL_CACHE_INTERVAL then return end
    _animalCacheTime = ct
    for _, p in ipairs(player.GetAll()) do
        local c = _animalCache[p] or {}
        c.model  = p:GetNWString("ARK_AnimalModel", "")
        c.skin   = p:GetNWInt("ARK_AnimalSkin", 0)
        c.hidden = p:GetNWBool("ARK_HideAnimal", false) or p:GetNWBool("ARK_InStaffMode", false)
        _animalCache[p] = c
    end
end

function ARK_Animals:IsHidden(pPlayer)
    local c = _animalCache[pPlayer]
    if c then return c.hidden end
    return pPlayer:GetNWBool("ARK_HideAnimal", false)
        or pPlayer:GetNWBool("ARK_InStaffMode", false)
end

-- ============================================================================
--  UNE MISE A JOUR PAR IMAGE, UN DESSIN PAR VUE (28/09/2026).
--
--  Ce hook tourne a CHAQUE vue de la scene : vue principale, ciel 3D, reflet et
--  refraction de l'eau (5 par image au bord de l'eau). Tout y etait refait a
--  chaque fois : deplacement lisse, choix de sequence, et FrameAdvance —
--  jusqu'a deux fois par passage. Un animal qui marche avancait donc de 4 a 10
--  pas d'animation par image selon l'endroit, et suivait son maitre plus ou
--  moins vite. Aucun animal n'a de vitesse reglee (fPlaybackRate) qui
--  l'aurait compense.
--
--  Maintenant : la mise a jour se fait a la premiere vue de l'image, les vues
--  suivantes ne font que redessiner l'animal la ou il est ; le ciel 3D et la
--  passe de profondeur sont sautes ; l'animation avance une fois par image
--  (ARK_AvancerAnim). Coupe-circuit : ark_formes_anim_temps_reel 0 (serveur)
--  rend exactement l'ancien comportement.
-- ============================================================================
local _animauxImage = -1

local function ReglageTempsReel()
    local cv = GetConVar("ark_formes_anim_temps_reel")
    return cv ~= nil and cv:GetBool() and ARK_AvancerAnim ~= nil
end

local function AvancerAnimal(eAnimal)
    if ReglageTempsReel() then ARK_AvancerAnim(eAnimal) else eAnimal:FrameAdvance(FrameTime()) end
end

-- Dessin d'un animal deja place (eclairage propre, voir plus bas). Rend vrai
-- s'il a ete dessine (devant la camera).
local function DessinerAnimal(eAnimal, tAnimalConfig, ex, ey, ez, fx, fy, fz)
    -- DERRIERE LA CAMERA, ON NE DESSINE PAS. Le deplacement et l'animation
    -- continuent : quand on se retourne, l'animal est exactement ou il doit
    -- etre. Seul le cout du rendu (os, eclairage, modele) est epargne. Marge
    -- large, a l'echelle du modele : un grand animal a cheval sur le bord de
    -- l'ecran reste dessine.
    local vp = eAnimal.vecPosLerp
    local fMarge = ANIMAL_CULL_MARGIN * (tAnimalConfig.iScale or 1)
    local bDerriere = fx * (vp.x - ex) + fy * (vp.y - ey) + fz * (vp.z - ez) < -fMarge
    if bDerriere then return false end

    eAnimal:SetupBones()

    -- Eclairage propre (meme traitement que le boss ours et les pets) : ce modele
    -- est cree apres le compile de la map, il echantillonne donc la lightmap a son
    -- origine et devient une silhouette noire sous les arbres ou dans une zone non
    -- eclairee. On coupe l'eclairage moteur et on l'eclaire uniformement.
    -- CreateShadow retire au passage : une ombre projetee sur un modele qui
    -- n'obeit plus a la lumiere du decor jure avec le reste.
    render.SuppressEngineLighting(true)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)

    render.SetModelLighting(BOX_TOP,    AMB_TOP[1],  AMB_TOP[2],  AMB_TOP[3])
    render.SetModelLighting(BOX_BOTTOM, AMB_BOT[1],  AMB_BOT[2],  AMB_BOT[3])
    render.SetModelLighting(BOX_FRONT,  AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])
    render.SetModelLighting(BOX_BACK,   AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])
    render.SetModelLighting(BOX_LEFT,   AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])
    render.SetModelLighting(BOX_RIGHT,  AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])

    eAnimal:DrawModel()

    -- Remise imperative : on est dans une BOUCLE sur les joueurs, et d'autres
    -- rendus suivent dans la meme frame. Laisser l'eclairage moteur coupe
    -- repeindrait tout le reste de la scene a plat.
    render.SuppressEngineLighting(false)
    return true
end

-- MODE ULTRA « EXTREME » (09/12/2026, Slayn : « pour ceux qui sont ultra, il faut carrement desactiver tout ce qui
-- est catalyseur, aura, accessoires, animaux »). Pose par le menu /fps (cl_fpsboost.lua, ULTRA_ARK), 100 % local :
-- ce client ne dessine plus et n'anime plus l'animal des autres ; chacun garde le sien (16/12/2026).
-- Les modeles client deja crees sont retires au passage a 1, recrees par ce hook au retour a 0. Aucune entite
-- serveur n'est touchee. La Division de Katsuyu (cl_katsuyu_division.lua) a son propre modele de repli.
local cvSansCompagnons = CreateClientConVar("ark_ultra_sans_compagnons", "0", true, false,
    "1 = mode ULTRA : aucun animal ni familier de compagnie dessine, sauf les siens")
local bSansCompagnons = cvSansCompagnons:GetBool()
cvars.AddChangeCallback("ark_ultra_sans_compagnons", function(_, _, sNew)
    bSansCompagnons = (tonumber(sNew) or 0) ~= 0
    iCooldown = 0   -- la liste des joueurs est refaite a l'image suivante
    if not bSansCompagnons then return end
    local moi = LocalPlayer()
    for _, p in ipairs(player.GetAll()) do
        if p ~= moi then
            if IsValid(p.ARK_Animal) then p.ARK_Animal:Remove() end
            p.ARK_Animal = nil
        end
    end
end, "ark_animals_ultra")

-- 09/12/2026 (FPS des compagnons). Ce hook passe TOUS les joueurs a chaque image. Allume : l'animal du joueur est
-- lu dans la table du joueur (player.lua y cherche ARK_Animal apres ses deux metas, sans le trouver ailleurs), et un
-- joueur sans modele d'animal en cache ni animal vivant sort tout de suite : l'origine n'y faisait que lire.
-- Les methodes du joueur et tout ce qui touche l'animal (modele client) restent par l'objet.
-- Coupe-circuit : ark_compagnons_rapide 0 (serveur, replique) rend exactement l'ancien chemin.
local cvCompagnonsRapide = GetConVar("ark_compagnons_rapide")
    or CreateConVar("ark_compagnons_rapide", "1", FCVAR_REPLICATED, "", 0, 1)
local rapideCompagnons = cvCompagnonsRapide:GetBool()
timer.Create("ARK_Animals_Rapide", 1, 0, function() rapideCompagnons = cvCompagnonsRapide:GetBool() end)
local GetTableAni = FindMetaTable("Entity").GetTable

-- Un joueur qui part laissait le modele de son animal en memoire jusqu'a la fin de la partie (16/12/2026).
hook.Add("EntityRemoved", "ARK.Animals:Depart", function(ent, bMajComplete)
    if bMajComplete or not ent:IsPlayer() then return end
    if IsValid(ent.ARK_Animal) then ent.ARK_Animal:Remove() end
    ent.ARK_Animal = nil
    _animalCache[ent] = nil
end)

hook.Add("PostDrawOpaqueRenderables", "ARK.Animals:DrawAnimal", function(bDepth, _, b3DSky)
    if ARK_KIRI_RENDU then return end   -- salle du ciel de Kiri (ark_cycle_map.lua) : aucun animal (fps)
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end

    if ReglageTempsReel() then
        -- Ni ciel 3D ni passe de profondeur : aucun animal n'y vit.
        --
        -- LE TROISIEME ARGUMENT, PAS LE DEUXIEME. Dans ce hook, le deuxieme
        -- (« dessin du ciel ») vaut VRAI dans la vue principale des qu'elle
        -- dessine le ciel 2D, ce qui est le cas en ville sur notre carte :
        -- mesure du 30/09, 29 appels sur 29 a vrai. Le tester sautait toutes
        -- les images, et plus aucun animal n'apparaissait.
        if bDepth or b3DSky then return end
        local image = FrameNumber()
        if _animauxImage == image then
            -- Vue suivante de la meme image : on redessine seulement les
            -- animaux mis a jour a la premiere vue, la ou ils sont.
            if not tPlayers then return end
            local vecEye, vecFwd = EyePos(), EyeVector()
            local ex, ey, ez = vecEye.x, vecEye.y, vecEye.z
            local fx, fy, fz = vecFwd.x, vecFwd.y, vecFwd.z
            for _, pPlayer in ipairs(tPlayers) do
                local eAnimal = IsValid(pPlayer) and (rapideCompagnons and GetTableAni(pPlayer) or pPlayer).ARK_Animal
                if IsValid(eAnimal) and eAnimal._ArkMajImage == image and eAnimal._ArkMajConfig then
                    DessinerAnimal(eAnimal, eAnimal._ArkMajConfig, ex, ey, ez, fx, fy, fz)
                end
            end
            return
        end
        _animauxImage = image
    end

    local vecLocalPos = pLocal:GetPos()
    local iFrameTime = FrameTime()
    local iCurTime = CurTime()

    RefreshAnimalCache()

    if iCooldown < iCurTime then
        iCooldown = iCurTime + 10
        tPlayers = bSansCompagnons and { pLocal } or player.GetAll()
    end

    if not tPlayers then return end

    -- La camera, relevee UNE fois par passage, en scalaires.
    local vecEye, vecFwd = EyePos(), EyeVector()
    local ex, ey, ez = vecEye.x, vecEye.y, vecEye.z
    local fx, fy, fz = vecFwd.x, vecFwd.y, vecFwd.z

    for _, pPlayer in ipairs(tPlayers) do
        if not IsValid(pPlayer) then continue end
        local pt = pPlayer
        if rapideCompagnons then
            local tb = GetTableAni(pPlayer)
            if tb then pt = tb end
            -- sans modele d'animal en cache ni animal vivant : l'origine ne faisait ici que lire
            local c0 = _animalCache[pPlayer]
            if c0 and c0.model == "" and not IsValid(pt.ARK_Animal) then continue end
        end
        if pPlayer:GetNoDraw() then continue end
        -- UN JOUEUR DORMANT N'EST PAS DESSINE PAR LE MOTEUR : son animal etait
        -- pourtant anime et dessine a sa derniere position connue, un animal
        -- fantome derriere les murs, paye plein tarif. A son retour, l'animal
        -- repart de la ou il etait, exactement comme avant.
        if pPlayer:IsDormant() then continue end

        local c = _animalCache[pPlayer]
        local sModel = c and c.model or pPlayer:GetNWString("ARK_AnimalModel", "")

        if ARK_Animals:IsHidden(pPlayer) or sModel == "" then
            if IsValid(pt.ARK_Animal) then
                pt.ARK_Animal:Remove()
                pt.ARK_Animal = nil
            end
            continue
        end

        local tAnimalConfig = ARK_Animals.Config["tAnimals"][sModel]
        if not tAnimalConfig then
            if IsValid(pt.ARK_Animal) then
                pt.ARK_Animal:Remove()
                pt.ARK_Animal = nil
            end
            continue
        end

        -- L'animal ne trahit pas un maitre que personne ne voit (16/12/2026). Le modele est garde, pas dessine ; sa place
        -- est oubliee, sinon il revenait a l'ancienne et glissait vers son maitre a travers les murs. Pareil au loin.
        if ARK_CorpsCache and ARK_CorpsCache(pPlayer) then
            if IsValid(pt.ARK_Animal) then pt.ARK_Animal.vecPosLerp = nil end
            continue
        end

        local iSkin = c and c.skin or pPlayer:GetNWInt("ARK_AnimalSkin", 0)
        local vecPlayerPos = pPlayer:GetPos()

        -- Guerre fluide (cl_guerre_fluide.lua) : sous charge, meme distance que les accessoires.
        if vecPlayerPos:DistToSqr(vecLocalPos) > math.min(3000000, ARK_GF_COSM2 or 3000000) then
            if IsValid(pt.ARK_Animal) then pt.ARK_Animal.vecPosLerp = nil end
            continue
        end

        if not IsValid(pt.ARK_Animal) then
            pt.ARK_Animal = ClientsideModel(sModel)
            pt.ARK_Animal:SetNoDraw(true)
        end

        if pt.ARK_Animal:GetModel() ~= sModel then
            pt.ARK_Animal:SetModel(sModel)
            pt.ARK_Animal._ArkSeqCache = nil
        end

        if pt.ARK_Animal:GetSkin() ~= iSkin then
            pt.ARK_Animal:SetSkin(iSkin)
        end

        local eAnimal = pt.ARK_Animal
        local ta = rapideCompagnons and GetTableAni(eAnimal) or eAnimal

        ta.iDelta = ta.iDelta or 0
        ta.iLerpDelta = Lerp(iFrameTime * 5, ta.iLerpDelta or 0, 0)
        ta.vecPosLerp = ta.vecPosLerp or vecPlayerPos

        local fBaseRate = tonumber(tAnimalConfig.fPlaybackRate) or 1
        local bShoulderPerchEnabled = tAnimalConfig.bShoulderPerch == true
        local fStationaryThreshold = tonumber(tAnimalConfig.fStationaryThreshold) or DEFAULT_STATIONARY_THRESHOLD

        local bMovementKey = pPlayer:KeyDown(IN_FORWARD) or pPlayer:KeyDown(IN_MOVELEFT) or pPlayer:KeyDown(IN_MOVERIGHT) or pPlayer:KeyDown(IN_BACK)
        local bPlayerMoving = bMovementKey or (pPlayer:GetVelocity():LengthSqr() > fStationaryThreshold)

        if bShoulderPerchEnabled then
            ta.iLastMoveTime = ta.iLastMoveTime or iCurTime
            local iPerchDelay = tonumber(tAnimalConfig.iPerchDelay) or 10

            if bPlayerMoving then
                ta.iLastMoveTime = iCurTime
                ta.bShoulderPerch = false
            elseif (iCurTime - ta.iLastMoveTime) >= iPerchDelay then
                ta.bShoulderPerch = true
            end
        else
            ta.bShoulderPerch = nil
            ta.iLastMoveTime = nil
        end

        local bPerchActive = bShoulderPerchEnabled and ta.bShoulderPerch
        if not bPerchActive then
            ta.bPerchArrived = false
        end

        local vecTargetPos
        local angTarget = Angle(0, pPlayer:EyeAngles().y, 0)

        if bPerchActive then

            local fSizeRatio = (pPlayer:GetModelScale() or 1) / DEFAULT_MODEL_BASE_SCALE
            if not fSizeRatio or fSizeRatio <= 0 or fSizeRatio ~= fSizeRatio or fSizeRatio == math.huge or fSizeRatio == -math.huge then
                fSizeRatio = 1
            end

            local vecShoulderOffset = (tAnimalConfig.vecShoulderOffset or vecZero) * fSizeRatio
            local angShoulderOffset = tAnimalConfig.angShoulderOffset or angZero
            local sShoulderBone = tAnimalConfig.sShoulderBone or DEFAULT_PERCH_BONE
            local bHasBoneTarget = false

            if sShoulderBone then
                local iShoulderBone = pPlayer:LookupBone(sShoulderBone)
                if iShoulderBone then
                    local oBoneMatrix = pPlayer:GetBoneMatrix(iShoulderBone)
                    local vecBonePos, angBone

                    if oBoneMatrix then
                        vecBonePos = oBoneMatrix:GetTranslation()
                        angBone = oBoneMatrix:GetAngles()
                    else
                        vecBonePos, angBone = pPlayer:GetBonePosition(iShoulderBone)
                    end

                    if vecBonePos and angBone then
                        vecTargetPos, angTarget = LocalToWorld(
                            vecShoulderOffset,
                            angShoulderOffset,
                            vecBonePos,
                            angBone
                        )
                        bHasBoneTarget = true
                    end
                end
            end

            if not bHasBoneTarget then
                local angEye = pPlayer:EyeAngles()
                angEye.x = 0
                vecTargetPos = pPlayer:GetPos()
                vecTargetPos = vecTargetPos + angEye:Right() * vecShoulderOffset.x
                vecTargetPos = vecTargetPos + angEye:Forward() * vecShoulderOffset.y
                vecTargetPos.z = vecTargetPos.z + vecShoulderOffset.z
                angTarget = Angle(angEye.p + (angShoulderOffset.p or 0), angEye.y + (angShoulderOffset.y or 0), (angShoulderOffset.r or 0))
            end
        else

            if isfunction(tAnimalConfig.fnPosOffset) then
                vecTargetPos = vecPlayerPos + tAnimalConfig.fnPosOffset(pPlayer)
            else
                vecTargetPos = pPlayer:LocalToWorld(tAnimalConfig.vecOffset or vecZero)
            end

            vecTargetPos.z = vecPlayerPos.z + 30

            local vecTraceStart = vecTargetPos
            ta._ArkLastTracePos = ta._ArkLastTracePos or vecTraceStart
            ta._ArkNextTraceTime = ta._ArkNextTraceTime or 0

            local bDoTrace = (iCurTime >= ta._ArkNextTraceTime) or (ta._ArkLastTracePos:DistToSqr(vecTraceStart) > 2500)
            if bDoTrace then
                local tDownTrace = util.TraceLine({
                    start = vecTraceStart,
                    endpos = vecTraceStart + Vector(0, 0, -10000000),
                    filter = {pPlayer, eAnimal}
                })
                ta._ArkLastGroundZ = tDownTrace.HitPos.z
                ta._ArkLastTracePos = vecTraceStart
                ta._ArkNextTraceTime = iCurTime + 0.1
            end

            local fGroundZ = ta._ArkLastGroundZ or vecTraceStart.z
            vecTargetPos.z = fGroundZ

            if tAnimalConfig.iZOffset then
                vecTargetPos.z = vecTargetPos.z + tAnimalConfig.iZOffset
            end

            if tAnimalConfig.iAngleOffset then
                angTarget.y = angTarget.y + tAnimalConfig.iAngleOffset
            end
        end

        local fPerchArrivalDist = tonumber(tAnimalConfig.fPerchArrivalDist) or DEFAULT_PERCH_ARRIVAL_DIST
        local bPerchArrived = bPerchActive and (eAnimal:GetPos():DistToSqr(vecTargetPos) <= (fPerchArrivalDist * fPerchArrivalDist))
        ta.bPerchArrived = bPerchArrived

        local fApproachSpeed = tonumber(tAnimalConfig.fPerchApproachSpeed) or DEFAULT_PERCH_APPROACH_SPEED
        local fPosLerpSpeed = (bPerchActive and fApproachSpeed or 1)

        if bPerchActive and bPerchArrived then
            ta.vecPosLerp = vecTargetPos
        else
            ta.vecPosLerp = LerpVector(iFrameTime * fPosLerpSpeed, ta.vecPosLerp, vecTargetPos)
        end

        ta.vecAngLerp = ta.vecAngLerp or angTarget

        local iSqrDist = ta.vecPosLerp:DistToSqr(eAnimal:GetPos())
        if (not bPerchActive) and iSqrDist > 0.02 then
            local angLook = (ta.vecPosLerp - eAnimal:GetPos()):Angle()
            angLook.p = 0
            angLook.r = 0
            if tAnimalConfig.iAngleOffset then
                angLook.y = angLook.y + tAnimalConfig.iAngleOffset
            end
            angTarget = angLook
        end

        ta.iDelta = iSqrDist
        local fAngLerpSpeed = (bPerchActive and 10 or 5)

        if bPerchActive and bPerchArrived then
            ta.vecAngLerp = angTarget
        else
            ta.vecAngLerp = LerpAngle(iFrameTime * fAngLerpSpeed, ta.vecAngLerp, angTarget)
        end

        local i = tAnimalConfig.iScale
        if i and (ta._ArkRenderScale ~= i or ta._ArkRenderScaleModel ~= sModel) then
            local oMatrix = Matrix()
            oMatrix:Scale(Vector(1, 1, 1) * i)
            eAnimal:EnableMatrix("RenderMultiply", oMatrix)
            ta._ArkRenderScale, ta._ArkRenderScaleModel = i, sModel
        elseif not i and ta._ArkRenderScale ~= false then
            eAnimal:DisableMatrix("RenderMultiply")
            ta._ArkRenderScale, ta._ArkRenderScaleModel = false, sModel
        end

        eAnimal:SetPos(ta.vecPosLerp)
        eAnimal:SetAngles(ta.vecAngLerp)

        DessinerAnimal(eAnimal, tAnimalConfig, ex, ey, ez, fx, fy, fz)
        -- Place pour cette image : les vues suivantes le redessinent tel quel.
        ta._ArkMajImage, ta._ArkMajConfig = FrameNumber(), tAnimalConfig

        AvancerAnimal(eAnimal)

        local tSequences = tAnimalConfig.sSequences or {}

        if pPlayer:KeyPressed(IN_JUMP) and not tAnimalConfig.bNoJumpAnimation then
            if bShoulderPerchEnabled then
                ta.bShoulderPerch = false
                ta.iLastMoveTime = iCurTime
                ta.bPerchArrived = false
            end

            local iSeq, iDuration = eAnimal:LookupSequence(tSequences["jump"])
            -- Une sequence introuvable rend -1, et -1 est VRAI en Lua : sans ce
            -- test l'animal se figeait sur sa premiere pose au lieu de garder
            -- celle qu'il jouait. Ca ne leve pas d'erreur, ca ne se voit qu'en jeu.
            if iSeq and iSeq >= 0 then eAnimal:ResetSequence(iSeq) end
            eAnimal:SetPlaybackRate(1 * fBaseRate)
            AvancerAnimal(eAnimal)
            ta.iTempOther = iCurTime + iDuration
            continue
        end

        if (ta.iTempOther or 0) > iCurTime then continue end

        local sIdleSequence = tSequences["idle"]
        local bShouldMoveAnim = bMovementKey or ((not bPerchActive) and ta.iDelta > 0.01) or (bPerchActive and not ta.bPerchArrived)

        if bShouldMoveAnim then
            local sDesiredSequence
            local fDesiredPlayback = 1 * fBaseRate

            if bPerchActive and not ta.bPerchArrived then
                sDesiredSequence = tAnimalConfig.sPerchApproachSequence or tSequences["walk"] or sIdleSequence
            else
                local sWalkSequence = tSequences["walk"]
                local bIsWalking = pPlayer:IsWalking()
                local bIsRunning = pPlayer:IsSprinting()

                if pPlayer:Crouching() and tSequences["crouch_walk"] then
                    sWalkSequence = tSequences["crouch_walk"]
                elseif bIsWalking and tSequences["walk_alt"] then
                    sWalkSequence = tSequences["walk_alt"]
                elseif bIsRunning and tSequences["run"] then
                    sWalkSequence = tSequences["run"]
                    fDesiredPlayback = 2 * fBaseRate
                end

                sDesiredSequence = sWalkSequence or sIdleSequence
            end

            if sDesiredSequence then
                local iSeq = ARK_GetCachedAnimalSequence(eAnimal, sDesiredSequence, tAnimalConfig.sSequenceFallback)
                if iSeq >= 0 then
                    eAnimal:SetSequence(iSeq)
                    eAnimal:SetPlaybackRate(fDesiredPlayback)
                end
            end
            AvancerAnimal(eAnimal)
            continue
        end

        if bPerchActive then
            if ta.bPerchArrived then
                local sPerchedSequence = tAnimalConfig.sPerchedSequence or "idle"
                local iPerchedSeq = ARK_GetCachedAnimalSequence(eAnimal, sPerchedSequence)
                if iPerchedSeq < 0 and sIdleSequence then
                    iPerchedSeq = ARK_GetCachedAnimalSequence(eAnimal, sIdleSequence)
                end
                if iPerchedSeq >= 0 then
                    eAnimal:SetSequence(iPerchedSeq)
                    eAnimal:SetPlaybackRate(1 * fBaseRate)
                end
            end
        else
            if sIdleSequence then
                local iIdleSeq = ARK_GetCachedAnimalSequence(eAnimal, sIdleSequence, tAnimalConfig.sSequenceFallback)
                if iIdleSeq >= 0 then
                    eAnimal:SetSequence(iIdleSeq)
                    eAnimal:SetPlaybackRate(1 * fBaseRate)
                end
            end

            if pPlayer:Crouching() then
                local sCrouchSequence = tSequences["crouch"]
                if sCrouchSequence then
                    local iSeq = ARK_GetCachedAnimalSequence(eAnimal, sCrouchSequence, tAnimalConfig.sSequenceFallback)
                    if iSeq >= 0 then
                        eAnimal:SetSequence(iSeq)
                        eAnimal:SetPlaybackRate(1 * fBaseRate)
                    end
                end
            end
        end
    end
end)

print("[ARK Animals] Systeme d'animaux cosmetiques client charge")

