-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/water/arlong_4.lua
﻿local ATTACK = {}

ATTACK.ID = "arlong_4"
ATTACK.Name = "Siphon"
ATTACK.Description = "Un vent aquatique qui avance, blesse et repousse les ennemis sur son passage"
ATTACK.Type = "water"
ATTACK.Icon = "aeris/attacks/water/water4.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 28
ATTACK.PushForce = 100
ATTACK.Range = 800
ATTACK.Width = 100
ATTACK.Duration = 5
ATTACK.SlowMultiplier = 0.3
ATTACK.TornadoSpeed = 400

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

    pPlayer:EmitSound("aeris/combat/arlong/SFX_Sento_Arlong_RangA_WaterAttack_V1.wav", 100, 100)

    local spawnPos = pPlayer:GetPos() + pPlayer:GetForward() * 100 + Vector(0, 0, 10)

    local ent = ents.Create("arlong_water_tornado")
    if not IsValid(ent) then return end
    ent.AerisAttackType = ATTACK.Type

    ent:SetPos(spawnPos)
    ent:SetAngles(pPlayer:GetAngles())
    ent:SetOwner(pPlayer)
    ent.Damage = ATTACK.Damage
    ent.Range = ATTACK.Width
    ent.BumpForce = ATTACK.PushForce
    ent.Duration = ATTACK.Duration
    ent.Speed = ATTACK.TornadoSpeed
    ent:Spawn()
    ent:Activate()
    ent:EmitSound("aeris/combat/arlong/geyser.wav", 70, 100)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

