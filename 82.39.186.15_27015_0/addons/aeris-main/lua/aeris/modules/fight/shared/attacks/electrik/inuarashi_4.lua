-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/inuarashi_4.lua
﻿local ATTACK = {}

ATTACK.ID = "inuarashi_4"
ATTACK.Name = "Onde de Choc"
ATTACK.Description = "Une onde de choc électrique qui blesse et étourdit autour de soi"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 38
ATTACK.Radius = 400
ATTACK.Stun = 1.5

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")

    timer.Simple(0.1, function()
        if not IsValid(pPlayer) then return end
        pPlayer:EmitSound("aeris/combat/inuarashi/SFX_Sento_Inuarashi_Ranga_Explosion_V2.wav", 100, 100)
    end)

    timer.Simple(0.6, function()
        if not IsValid(pPlayer) then return end

        local ent = ents.Create("inu_shockwave")
        if IsValid(ent) then
            ent.AerisAttackType = ATTACK.Type
            ent:SetPos(pPlayer:GetPos())
            ent:SetAngles(pPlayer:GetAngles())
            ent:SetOwner(pPlayer)
            ent.Damage = ATTACK.Damage
            ent.Radius = ATTACK.Radius
            ent.Stun = ATTACK.Stun
            ent:Spawn()
            ent:Activate()
        end
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

