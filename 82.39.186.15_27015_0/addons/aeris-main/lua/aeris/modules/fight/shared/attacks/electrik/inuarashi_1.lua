-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/inuarashi_1.lua
﻿local ATTACK = {}

ATTACK.ID = "inuarashi_1"
ATTACK.Name = "Éclair"
ATTACK.Description = "Un arc électrique devant soi qui blesse et ralentit les ennemis, puis explose"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.Distance = 300
ATTACK.SlowMultiplier = 0.7
ATTACK.SlowDuration = 2

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

    timer.Simple(0.3, function()
        if not IsValid(pPlayer) then return end

        pPlayer:EmitSound("aeris/combat/inuarashi/SFX_Sento_Inuarashi_RangD_ElectricArc_V2.wav", 100, 100)

        local ent = ents.Create("inu_link")
        if IsValid(ent) then
            ent.AerisAttackType = ATTACK.Type
            ent:SetOwner(pPlayer)
            ent:SetDamage(ATTACK.Damage)
            ent.SlowMultiplier = ATTACK.SlowMultiplier
            ent.SlowDuration = ATTACK.SlowDuration
            ent:Spawn()
            ent:Activate()
        end
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

