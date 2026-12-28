-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ice/ice.lua
﻿local ATTACK = {}

ATTACK.ID = "ice"
ATTACK.Name = "Lance de Glace"
ATTACK.Description = "Des pics de glace qui jaillissent du sol, blessent les ennemis et les bloquent sur place"
ATTACK.Type = "ice"
ATTACK.Icon = "aeris/attacks/ice/ice3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 39
ATTACK.Stun = 3
ATTACK.Radius = 120
ATTACK.Range = 115
ATTACK.LifeTime = 3

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

    local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.Range + ATTACK.Radius)
    timer.Simple(0.15, function()
        if not IsValid(pPlayer) then return end

        local origin = pPlayer:GetShootPos()

            local targetPos = origin + pPlayer:GetForward() * ATTACK.Range

        local groundTrace = util.TraceLine({
            start = targetPos + Vector(0, 0, 50),
            endpos = targetPos - Vector(0, 0, 200),
            filter = pPlayer
        })

        if groundTrace.Hit then
            targetPos = groundTrace.HitPos
        end

        timer.Simple(0.3, function()
            if not IsValid(pPlayer) then return end

            pPlayer:EmitSound("aeris/combat/divers/sfx_icespell.wav", 75, 100, 0.8)

            local ent = ents.Create("dial_ice")
            if not IsValid(ent) then return end
            ent.AerisAttackType = ATTACK.Type

            ent:SetOwner(pPlayer)
            ent:SetPos(Aeris.Fight.CanHitLocked(pPlayer, eLocked) and eLocked:GetPos() or targetPos)
            ent.Radius = ATTACK.Radius
            ent.Damage = ATTACK.Damage
            ent.Stun = ATTACK.Stun
            ent.LifeTime = ATTACK.LifeTime
            ent:Spawn()
        end)
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

