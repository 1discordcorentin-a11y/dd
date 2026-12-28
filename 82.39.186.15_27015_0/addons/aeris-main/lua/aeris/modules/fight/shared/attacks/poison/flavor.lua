-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/flavor.lua
﻿local ATTACK = {}

ATTACK.ID = "flavor"
ATTACK.Name = "Gaz Toxique"
ATTACK.Description = "Des sphères de poison placées au sol qui blessent dans la zone"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/poison/poison3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Duration = 6
ATTACK.Radius = 200
ATTACK.DPS = 3
ATTACK.Tick = 0.5
ATTACK.PlaceRadius = 400

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

    timer.Simple(0.5, function()
        if not IsValid(pPlayer) then return end

        pPlayer:EmitSound("aeris/combat/divers/sfx_poisonsphere_complete.wav", 75, 100, 0.8)

        local ent = ents.Create("dial_flavor")
        if not IsValid(ent) then return end
        ent.AerisAttackType = ATTACK.Type

        ent:SetOwner(pPlayer)
        ent:SetPos(pPlayer:GetPos())
        ent.Radius = ATTACK.Radius
        ent.Damage = ATTACK.DPS
        ent.Tick = ATTACK.Tick
        ent.LifeTime = ATTACK.Duration
        ent:Spawn()
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

