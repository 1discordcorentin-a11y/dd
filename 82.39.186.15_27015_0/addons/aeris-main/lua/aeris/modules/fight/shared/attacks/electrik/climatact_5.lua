-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/climatact_5.lua
﻿local ATTACK = {}

ATTACK.ID = "climatact_5"
ATTACK.Name = "Tonnerre"
ATTACK.Description = "Un éclair foudroyant ciblé qui étourdit les ennemis proches"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.Stun = 1.5
ATTACK.Radius = 700
ATTACK.RadiusStun = 100

ATTACK.ShowEyePos = true
ATTACK.AimCircleSize = 140
ATTACK.Entity = "climatact_lightning"

local function GetCrashPos(pPlayer)
    if not IsValid(pPlayer) then return end

    local eLocked = Aeris.Fight.GetLockedTarget(pPlayer) and Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Radius)
    if eLocked then return eLocked:GetPos(), vector_up end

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

    local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.Radius)
    timer.Simple(0.2, function()
        if not IsValid(pPlayer) then return end

        local vTarget = Aeris.Fight.CanHitLocked(pPlayer, eLocked) and eLocked:GetPos() or GetCrashPos(pPlayer)
        if not vTarget then return end

        pPlayer:EmitSound("aeris/combat/climatact/SFX_ElectricLoadingSpell_Impact.wav", 100, 100)

        local ent = ents.Create(ATTACK.Entity)
        if not IsValid(ent) then return end
        ent.AerisAttackType = ATTACK.Type

        ent:SetOwner(pPlayer)
        ent:SetPos(vTarget)
        ent:SetAngles(pPlayer:GetAngles())
        ent.Radius = ATTACK.RadiusStun
        ent.Damage = ATTACK.Damage
        ent.Stun = ATTACK.Stun
        ent:Spawn()
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
    local mCircleZone = Material("aeris/fight/circle_zone.png", "smooth noclamp vertexalpha nocull")

    hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:Climatact5Aim", function(bDepth, bSkybox)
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

