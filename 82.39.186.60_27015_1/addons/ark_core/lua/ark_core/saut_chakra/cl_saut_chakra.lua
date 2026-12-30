-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/saut_chakra/cl_saut_chakra.lua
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

local iAngle = 10
local cBlue = Color(0, 169, 236)
local cBG = Color(0, 0, 0, 80)
local iMaxChargeTime = 2.5

local eIndicator = nil
local bChakraFullChargeSfxPlayed = false

net.Receive("ChakraCharging", function()
    local charging = net.ReadBool()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    ply.ChakraCharging = charging

    if charging then
        ply.ChakraChargeStart = CurTime()
        bChakraFullChargeSfxPlayed = false
    else
        -- meme retenue que le serveur (sv_saut_chakra.lua) : pas de saut normal predit
        ply.Ark_ChakraJumpLaunch = CurTime() + 0.3
        bChakraFullChargeSfxPlayed = false

        if IsValid(eIndicator) then
            SafeRemoveEntity(eIndicator)
            eIndicator = nil
        end
    end
end)

local iOldHealth = 0

hook.Add("PostDrawTranslucentRenderables", "ARK_ChakraJump_ChargeBar", function(bDrawingDepth, bDrawingSkybox)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if bDrawingSkybox then return end

    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or not pLocal:Alive() then return end

    local bDamaged = iOldHealth > pLocal:Health()
    iOldHealth = pLocal:Health()

    if not pLocal.ChakraCharging or bDamaged then
        if bDamaged then
            bChakraFullChargeSfxPlayed = false
        end
        if IsValid(eIndicator) then
            SafeRemoveEntity(eIndicator)
            eIndicator = nil
        end
        return
    end

    local iTimePassed = math.Clamp(CurTime() - (pLocal.ChakraChargeStart or 0), 0, iMaxChargeTime)

    local iHeadBone = pLocal:LookupBone("ValveBiped.Bip01_Head1")
    if not iHeadBone then return end

    local vecPos = pLocal:GetBonePosition(iHeadBone) + pLocal:GetRight() * 20 + Vector(0, 0, 10)
    local angEye = pLocal:EyeAngles()
    local ang = Angle(0, angEye.y - 90, 90 - angEye.x)
    local iRatio = iTimePassed / iMaxChargeTime

    if iRatio >= 1 and not bChakraFullChargeSfxPlayed then
        bChakraFullChargeSfxPlayed = true
        if not pLocal:GetNWBool("Ark_Invisible", false) then
            pLocal:EmitSound("ark_sound/chakra_end_reload.wav", 72, 100, 1, CHAN_AUTO)
        end
    end

    cam.Start3D2D(vecPos, ang, 0.01)
        draw.RoundedBox(50, 0, 0, 200, 1000, cBG)
        draw.RoundedBox(50, 0, 1000 * (1 - iRatio), 200, 1000 * iRatio, cBlue)
    cam.End3D2D()

    if not IsValid(eIndicator) then
        eIndicator = ClientsideModel("models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl")
        if IsValid(eIndicator) then
            eIndicator:SetNoDraw(true)
        end
    end

    if IsValid(eIndicator) then
        eIndicator:SetPos(pLocal:GetPos())

        local angDir = pLocal:EyeAngles()
        angDir.x = math.min(angDir.x, -iAngle)
        eIndicator:SetAngles(angDir + Angle(180, 0, 0))

        if not eIndicator.Ark_Particle and not pLocal:GetNWBool("Ark_Invisible", false) then
            eIndicator.Ark_Particle = CreateParticleSystem(
                eIndicator, "arkaia_white_main",
                PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0)
            )
        end
    end
end)

local chakraCamBlend  = 0
local chakraCamActive = false

hook.Add("CalcView", "ArkCam_ChakraJumpCharge", function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() then return end

    local dt = FrameTime()

    if ply.ChakraCharging or ply:GetNWBool("IsChakraJumping", false) then
        chakraCamActive = true
    end

    if chakraCamActive
        and not ply.ChakraCharging
        and not ply:GetNWBool("IsChakraJumping", false)
        and ply:IsOnGround()
    then
        chakraCamActive = false
    end

    if chakraCamActive then
        chakraCamBlend = math.Approach(chakraCamBlend, 1, dt * 3)
    else
        chakraCamBlend = math.Approach(chakraCamBlend, 0, dt * 4)
        if chakraCamBlend <= 0 then return end
    end

    local eyePos   = ply:EyePos()
    local forward  = angles:Forward()
    local targetPos = eyePos - forward * 180 + Vector(0, 0, 120)

    local tr = util.TraceLine({
        start  = eyePos,
        endpos = targetPos,
        filter = ply,
        mask   = MASK_SOLID
    })
    if tr.Hit then
        targetPos = tr.HitPos + tr.HitNormal * 5
    end

    local targetAng = (eyePos - targetPos):Angle()

    -- Distance de camera reglee par le joueur : le fondu part de SA vue et y revient. Depuis les yeux, la camera
    -- reculee sauterait d'autant plus loin a l'atterrissage.
    if ARK_CAM_REGLAGES.Distance() ~= 1 then
        local vue = ARK_GetArkCameraTPSView(ply, angles, fov)
        origin, angles = vue.origin, vue.angles
    end

    return {
        origin     = LerpVector(chakraCamBlend, origin, targetPos),
        angles     = LerpAngle(chakraCamBlend, angles, targetAng),
        fov        = ARK_CamFov(fov),
        drawviewer = true
    }
end)

