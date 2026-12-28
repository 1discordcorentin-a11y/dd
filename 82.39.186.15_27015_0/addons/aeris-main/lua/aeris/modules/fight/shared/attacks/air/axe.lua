-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/air/axe.lua
﻿local ATTACK = {}

ATTACK.ID = "axe"
ATTACK.Name = "Tranch'Air"
ATTACK.Description = "Deux lames tranchantes projetées qui frappent devant soi"
ATTACK.Type = "air"
ATTACK.Icon = "aeris/attacks/air/air1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.Radius = 90
ATTACK.Speed = 1000
ATTACK.LifeTime = 3
ATTACK.SecondSlashDelay = 0.2
ATTACK.SlashTilt = 45

local function SpawnSlash(pPlayer, nTilt)
	local ent = ents.Create("dial_axe")
	if not IsValid(ent) then return end
	ent.AerisAttackType = ATTACK.Type

	ent:SetOwner(pPlayer)
	ent:SetPos(pPlayer:GetShootPos() + pPlayer:GetForward() * 30)
	ent:SetAngles(pPlayer:EyeAngles())
	ent.Damage = ATTACK.Damage
	ent.Radius = ATTACK.Radius
	ent.Speed = ATTACK.Speed
	ent.LifeTime = ATTACK.LifeTime
	ent.SlashTilt = nTilt
	ent:Spawn()
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	pPlayer:EmitSound("aeris/combat/divers/sfx_energybladethrow.wav", 75, 100, 0.7)
	SpawnSlash(pPlayer, -ATTACK.SlashTilt+45)

	timer.Simple(ATTACK.SecondSlashDelay, function()
		if not IsValid(pPlayer) or not pPlayer:Alive() then return end

		pPlayer:EmitSound("aeris/combat/divers/sfx_energybladethrow.wav", 75, 100, 0.7)
		SpawnSlash(pPlayer, ATTACK.SlashTilt+45)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

