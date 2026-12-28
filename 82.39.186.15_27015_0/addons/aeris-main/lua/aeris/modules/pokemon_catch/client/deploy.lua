-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/client/deploy.lua
local function GetDeployConfig()
    return Aeris.PokemonCatch and Aeris.PokemonCatch.Deploy or {}
end

local vecHandOffset = Vector(3, 3, 0)
local angHandOffset = Angle(-10, -110, -90)

local tHandBones = {
    "ValveBiped.Bip01_R_Hand",
    "Bip01_R_Hand",
}

local function GetHandTransform(pOwner)
    pOwner:InvalidateBoneCache()
    pOwner:SetupBones()

    local iAttachment = pOwner:LookupAttachment(GetDeployConfig().HandAttachment or "anim_attachment_RH")
    if iAttachment and iAttachment > 0 then
        local tData = pOwner:GetAttachment(iAttachment)
        if tData then
            return tData.Pos, tData.Ang
        end
    end

    local vecOrigin = pOwner:GetPos()

    for _, sBone in ipairs(tHandBones) do
        local iBone = pOwner:LookupBone(sBone)
        if not iBone then continue end

        local mMatrix = pOwner:GetBoneMatrix(iBone)
        if not mMatrix then continue end

        local vecPos = mMatrix:GetTranslation()
        if vecPos:DistToSqr(vecOrigin) < 256 then continue end

        return vecPos, mMatrix:GetAngles()
    end
end

local function ApplyHandOffset(vecPos, angRot)
    vecPos = vecPos
        + angRot:Forward() * vecHandOffset.x
        + angRot:Right() * vecHandOffset.y
        + angRot:Up() * vecHandOffset.z

    angRot:RotateAroundAxis(angRot:Up(), angHandOffset.y)
    angRot:RotateAroundAxis(angRot:Right(), angHandOffset.p)
    angRot:RotateAroundAxis(angRot:Forward(), angHandOffset.r)

    return vecPos, angRot
end

local tHandBallModels = {}

local function GetHandBallModel(pPlayer)
    local sModel = GetDeployConfig().HandModel or "models/aeris/props/pokeball/pokeball.mdl"
    local eModel = tHandBallModels[pPlayer]

    if IsValid(eModel) and eModel:GetModel() ~= sModel then
        eModel:Remove()
        eModel = nil
    end

    if not IsValid(eModel) then
        eModel = ClientsideModel(sModel, RENDERGROUP_OPAQUE)
        if IsValid(eModel) then
            eModel:SetNoDraw(true)
        end
        tHandBallModels[pPlayer] = eModel
    end

    return eModel
end

hook.Add("PostDrawTranslucentRenderables", "Aeris.PokemonCatch:HandBall", function(bDepth, bSkybox)
    if bSkybox then return end

    for _, pPlayer in ipairs(player.GetAll()) do
        if (pPlayer:GetNWFloat("AerisHandBallUntil", 0)) <= CurTime() then continue end
        if not pPlayer:Alive() or pPlayer:GetNoDraw() then continue end

        local vecPos, angRot = GetHandTransform(pPlayer)
        if not vecPos then continue end

        vecPos, angRot = ApplyHandOffset(vecPos, angRot)

        local eModel = GetHandBallModel(pPlayer)
        if not IsValid(eModel) then continue end

        eModel:SetPos(vecPos)
        eModel:SetAngles(angRot)
        eModel:SetModelScale(1, 0)
        eModel:DrawModel()
    end
end)

hook.Add("Think", "Aeris.PokemonCatch:HandBallCleanup", function()
    for pPlayer, eModel in pairs(tHandBallModels) do
        if not IsValid(pPlayer) or (pPlayer:GetNWFloat("AerisHandBallUntil", 0)) <= CurTime() - 1 then
            if IsValid(eModel) then eModel:Remove() end
            tHandBallModels[pPlayer] = nil
        end
    end
end)

local bLaserPrecached = false

local function PrecacheRecallLaser()
    if bLaserPrecached then return end
    PrecacheParticleSystem(GetDeployConfig().LaserParticle or "[10]_light_laser")
    bLaserPrecached = true
end

local function GetPokemonModelCenter(pTarget)
    if not IsValid(pTarget) then return vector_origin end

    return Aeris.Bones:GetCenterPos(pTarget)
end

local tRecallLasers = {}

local function StopRecallLaser(pPokemon)
    local fx = tRecallLasers[pPokemon]
    if IsValid(fx) then
        fx:StopEmission()
    end

    tRecallLasers[pPokemon] = nil
end

local function UpdateRecallLaser(pPokemon, pTrainer)
    PrecacheRecallLaser()

    local vecFrom = GetPokemonModelCenter(pPokemon)
    local vecTo = GetHandTransform(pTrainer)
    if not vecTo then return end

    local vecMid = LerpVector(0.5, vecFrom, vecTo)
    local angLaser = (vecTo - vecFrom):Angle()

    local fx = tRecallLasers[pPokemon]

    if not IsValid(fx) then
        fx = CreateParticleSystemNoEntity(GetDeployConfig().LaserParticle or "[10]_light_laser", vecMid, angLaser)
        if not IsValid(fx) then return end

        fx:StartEmission()
        fx:SetShouldDraw(true)
        tRecallLasers[pPokemon] = fx
    end

    fx:SetControlPoint(0, vecFrom)
    fx:SetControlPoint(1, vecTo)
end

hook.Add("Think", "Aeris.PokemonCatch:RecallLaser", function()
    local tActive = {}

    for _, pPokemon in ipairs(player.GetAll()) do
        if (pPokemon:GetNWFloat("AerisRecallUntil", 0)) <= CurTime() then continue end

        local pTrainer = pPokemon:GetNWEntity("AerisRecallTrainer")
        if not IsValid(pTrainer) then continue end

        tActive[pPokemon] = true
        UpdateRecallLaser(pPokemon, pTrainer)
    end

    for pPokemon in pairs(tRecallLasers) do
        if not tActive[pPokemon] then
            StopRecallLaser(pPokemon)
        end
    end
end)

hook.Add("PrePlayerDraw", "Aeris.PokemonCatch:FaintFade", function(pPlayer)
    local flUntil = pPlayer:GetNWFloat("AerisFaintUntil", 0)
    if flUntil <= 0 then return end

    local flStart = pPlayer:GetNWFloat("AerisFaintStart", 0)
    local flDur = flUntil - flStart
    if flDur <= 0 then return end

    local flT = math.Clamp((CurTime() - flStart) / flDur, 0, 1)
    render.SetBlend(1 - flT)
end)

hook.Add("PostPlayerDraw", "Aeris.PokemonCatch:FaintFade", function(pPlayer)
    if pPlayer:GetNWFloat("AerisFaintUntil", 0) <= 0 then return end
    render.SetBlend(1)
end)

local flDamageFlashDuration = 0.35

local function RefreshDamageFlashConfig()
    local tCfg = Aeris.PokemonCatch and Aeris.PokemonCatch.Config or {}
    flDamageFlashDuration = tCfg.DamageFlashDuration or 0.35
end

net.Receive("Aeris.PokemonCatch:DamageFlash", function()
    local iEntIndex = net.ReadUInt(13)
    local pPokemon = Entity(iEntIndex)
    if not IsValid(pPokemon) then return end

    RefreshDamageFlashConfig()
    pPokemon.AerisDamageFlashUntil = CurTime() + flDamageFlashDuration
end)

local tDamageFlashActive = {}

hook.Add("PrePlayerDraw", "Aeris.PokemonCatch:DamageFlash", function(pPlayer)
    local flUntil = pPlayer.AerisDamageFlashUntil
    if not flUntil or flUntil <= CurTime() then return end

    local flT = math.Clamp((flUntil - CurTime()) / flDamageFlashDuration, 0, 1)
    local flGreen = 1 - (0.75 * flT)
    local flBlue = 1 - (0.75 * flT)

    tDamageFlashActive[pPlayer] = true
    render.SetColorModulation(1, flGreen, flBlue)
end)

hook.Add("PostPlayerDraw", "Aeris.PokemonCatch:DamageFlash", function(pPlayer)
    if not tDamageFlashActive[pPlayer] then return end

    tDamageFlashActive[pPlayer] = nil
    render.SetColorModulation(1, 1, 1)
end)

local MAX_VIEW_PITCH = 89
local M_PITCH = GetConVar("m_pitch")
local M_YAW = GetConVar("m_yaw")

local function GetBallView(pPlayer)
    if not IsValid(pPlayer) then return end

    local pTrainer = Aeris.PokemonCatch:GetPokemonBallTrainer(pPlayer)
    if pTrainer and not Aeris.PokemonCatch.aBallView then
        Aeris.PokemonCatch.aBallView = pTrainer:EyeAngles()
        Aeris.PokemonCatch.aBallView:Normalize()
    end

    return Aeris.PokemonCatch.aBallView, pTrainer
end

hook.Add("InputMouseApply", "Aeris.PokemonCatch:BallLook", function(_, flX, flY)
    local aView = GetBallView(LocalPlayer())
    if not aView then return end

    aView.p = math.Clamp(aView.p + flY * M_PITCH:GetFloat(), -MAX_VIEW_PITCH, MAX_VIEW_PITCH)
    aView.y = math.NormalizeAngle(aView.y - flX * M_YAW:GetFloat())
end)

hook.Add("CalcView", "Aeris.PokemonCatch:BallChaseCam", function(pPlayer, vOrigin, aAngles, flFov)
    if not IsValid(pPlayer) or pPlayer ~= LocalPlayer() then return end
    if not pPlayer:GetNWBool("AerisInPokeball", false) then return end

    local aView, pTrainer = GetBallView(pPlayer)
    if not pTrainer then return end

    local tCfg = GetDeployConfig()
    local flDist = tCfg.ChaseDistance or 130
    local flHeight = tCfg.ChaseHeight or 25

    local vTarget = pTrainer:EyePos()
    local vDesired = vTarget - aView:Forward() * flDist + Vector(0, 0, flHeight)

    local tr = util.TraceHull({
        start = vTarget,
        endpos = vDesired,
        mins = Vector(-4, -4, -4),
        maxs = Vector(4, 4, 4),
        filter = function(eHit) return not eHit:IsPlayer() end,
        mask = MASK_SOLID,
    })

    local vPos = vDesired
    if tr.Hit then
        vPos = tr.HitPos + (vTarget - vDesired):GetNormalized() * 4
    end

    Aeris.ThirdPerson:SnapCamera(vPos, aView)

    return {
        origin = vPos,
        angles = aView,
        fov = flFov,
        drawviewer = true,
    }
end)

hook.Add("CreateMove", "Aeris.PokemonCatch:BallSyncView", function(cmd)
    local pPlayer = LocalPlayer()
    local aView, pTrainer = GetBallView(pPlayer)
    if not aView then return end

    cmd:SetViewAngles(aView)
    if pTrainer or pPlayer:IsFrozen() then return end

    pPlayer:SetEyeAngles(aView)
    Aeris.PokemonCatch.aBallView = nil
end)

hook.Add("HUDShouldDraw", "Aeris.PokemonCatch:BallHideHUD", function(sName)
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:GetNWBool("AerisInPokeball", false) then return end

    if sName == "CHudCrosshair" or sName == "CHudDamageIndicator" then
        return false
    end
end)

hook.Add("HUDPaint", "Aeris.PokemonCatch:BallPrompt", function()
    if not Aeris.HUD.ShouldDraw() then return end
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end
    if not pPlayer:GetNWBool("AerisInPokeball", false) then return end

    local iScrW = ScrW()
    local iScrH = ScrH()
    local iX = iScrW / 2
    local iY = iScrH - iScrH * 0.10

    local sFont = Aeris and Aeris.Font and Aeris:Font(18, "SemiBold") or "DermaDefault"
    local col = Color(255, 255, 255, 220)

    if pPlayer:GetNWBool("AerisFainted", false) then
        draw.SimpleText("Vous êtes K.O. — votre dresseur doit vous soigner au Centre Pokémon", sFont, iX, iY, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    local bRequesting = pPlayer:GetNWBool("AerisRequestingDeploy", false)

    if bRequesting then
        draw.SimpleText("Appuyez sur R pour arrêter la demande", sFont, iX, iY, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText("Appuyez sur E pour demander à sortir", sFont, iX, iY, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

hook.Add("PlayerButtonDown", "Aeris.PokemonCatch:BallButtons", function(pPlayer, iButton)
    if not IsFirstTimePredicted() then return end
    if pPlayer ~= LocalPlayer() then return end
    if not pPlayer:GetNWBool("AerisInPokeball", false) then return end
    if pPlayer:GetNWBool("AerisFainted", false) then return end

    if iButton == KEY_E then
        if pPlayer:GetNWBool("AerisRequestingDeploy", false) then return end

        net.Start("Aeris.PokemonCatch:RequestDeploy")
        net.SendToServer()
        return true
    end

    if iButton == KEY_R then
        if not pPlayer:GetNWBool("AerisRequestingDeploy", false) then return end

        net.Start("Aeris.PokemonCatch:CancelDeployRequest")
        net.SendToServer()
        return true
    end
end)

