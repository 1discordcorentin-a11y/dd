-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/sabo_1.lua
﻿local ATTACK = {}

ATTACK.ID = "sabo_1"
ATTACK.Name = "Dynamo-Poing"
ATTACK.Description = "Un coup de poing puissant qui blesse et projette en l'air les ennemis devant soi"
ATTACK.Type = "fight"
ATTACK.Icon = "aeris/attacks/fight/fight2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.Distance = 350
ATTACK.AngleRange = 60
ATTACK.StunDuration = 3.0

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")

    local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.Distance)
    timer.Simple(0.25, function()
        if not IsValid(pPlayer) then return end

        ParticleEffect("[10]_garp_punch", pPlayer:GetPos() + pPlayer:GetForward() * 50 + Vector(0, 0, 50), pPlayer:GetAngles(), pPlayer)
        pPlayer:EmitSound("aeris/combat/sabo/fist.wav", 100, 100)

        local tTargets = ents.FindInCone(pPlayer:GetPos(), pPlayer:GetForward(), ATTACK.Distance, math.cos(math.rad(ATTACK.AngleRange)))
        local eAimed = Aeris.Fight.CanHitLocked(pPlayer, eLocked) and eLocked
            or Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance)
        if eAimed and not table.HasValue(tTargets, eAimed) then
            tTargets[#tTargets + 1] = eAimed
        end

        for k, ent in pairs(tTargets) do
            if IsValid(ent) and Aeris.Fight.IsTarget(ent) and not Aeris.Fight.IsFriendly(pPlayer, ent) then
                local dmgInfo = DamageInfo()
                dmgInfo:SetAttacker(pPlayer)
                dmgInfo:SetInflictor(pPlayer)
                dmgInfo:SetDamage(ATTACK.Damage)
                dmgInfo:SetDamageType(DMG_GENERIC)
                ent:TakeDamageInfo(dmgInfo)

                ent:Velocity(pPlayer:GetForward() * 100 + Vector(0, 0, 250))
            end
        end
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

