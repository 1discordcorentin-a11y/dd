-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/climatact_2.lua
﻿local ATTACK = {}

ATTACK.ID = "climatact_2"
ATTACK.Name = "Flammèche"
ATTACK.Description = "Une zone de feu sanguinaire qui brûle les ennemis à l'intérieur"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire1.png"
ATTACK.Cooldown = 1
ATTACK.AttackDuration = 1

ATTACK.BurnDamage = 5
ATTACK.BurnTime = 7
ATTACK.BurnTickInterval = 0.5
ATTACK.Radius = 700
ATTACK.SpawnHeight = 700
ATTACK.CeilingGap = 10


ATTACK.ShowEyePos = true
ATTACK.Entity = "climatact_fireball"
ATTACK.AimCircleSize = 140

local function GetSpawnPos(vTarget)
    local tTrace = util.TraceLine({
        start = vTarget + Vector(0, 0, ATTACK.CeilingGap),
        endpos = vTarget + Vector(0, 0, ATTACK.SpawnHeight),
        mask = MASK_SOLID_BRUSHONLY,
    })

    return tTrace.HitPos - Vector(0, 0, ATTACK.CeilingGap)
end

local function GetCrashPos(pPlayer)
    if not IsValid(pPlayer) then return end

    local tEyeTrace = pPlayer:GetEyeTrace()
    local vTarget = tEyeTrace.HitPos
    local vPlayer = pPlayer:GetPos()
    local nMaxRadius = ATTACK.Radius or 60

    if vTarget:Distance(vPlayer) > nMaxRadius then
        vTarget = vPlayer + (vTarget - vPlayer):GetNormalized() * nMaxRadius
    end

    local tDown = util.TraceLine({
        start = vTarget + Vector(0, 0, 100),
        endpos = vTarget - Vector(0, 0, 500),
        filter = pPlayer,
        mask = MASK_SOLID_BRUSHONLY,
    })

    if tDown.Hit then
        return tDown.HitPos, tDown.HitNormal
    end

    return vTarget, vector_up
end

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

    timer.Simple(0.2, function()
        if not IsValid(pPlayer) then return end

        local vTarget = GetCrashPos(pPlayer)
        if not vTarget then return end

        local ent = ents.Create(ATTACK.Entity)
        if not IsValid(ent) then return end
        ent.AerisAttackType = ATTACK.Type

        ent:SetOwner(pPlayer)
        ent:SetPos(GetSpawnPos(vTarget))
        ent:SetAngles(pPlayer:GetAngles())
        ent.BurnDamage = ATTACK.BurnDamage
        ent.BurnTime = ATTACK.BurnTime
        ent.BurnTickInterval = ATTACK.BurnTickInterval
        ent:Spawn()

        timer.Simple(1.5, function()
            if IsValid(ent) then
                ent:Remove()
            end
        end)
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
    local mCircleZone = Material("aeris/fight/circle_zone.png", "smooth noclamp vertexalpha nocull")

    hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:Climatact2Aim", function(bDepth, bSkybox)

        if bDepth or bSkybox then return end

        local pLocal = LocalPlayer()
        if not IsValid(pLocal) or not pLocal:Alive() then return end

        local eWep = pLocal:GetActiveWeapon()
        if not IsValid(eWep) or eWep:GetClass() ~= "aeris_fight_base" then return end
        if pLocal:GetFightSelectedAttack() ~= ATTACK.ID then return end

        local vPos, vNormal = GetCrashPos(pLocal)
        if not vPos then return end

        if vNormal.z < 0.35 then
            vNormal = vector_up
        end

        render.SetMaterial(mCircleZone)
        render.DrawQuadEasy(vPos + vNormal * 2, vNormal, ATTACK.AimCircleSize, ATTACK.AimCircleSize, color_white)
    end)
end

