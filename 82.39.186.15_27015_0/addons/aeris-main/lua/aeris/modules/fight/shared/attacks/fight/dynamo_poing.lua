-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/dynamo_poing.lua
local ATTACK = {}

ATTACK.ID = "dynamo_poing"
ATTACK.Name = "Dynamo-Poing"
ATTACK.Description = "Un coup de poing puissant qui blesse et projette l'ennemi en l'air"
ATTACK.Type = "fight"
ATTACK.Icon = "aeris/attacks/fight/fight2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.8

ATTACK.Damage = 54
ATTACK.ChargeTime = 1.8
ATTACK.Shot = "front"
ATTACK.Reach = 70
ATTACK.HitRadius = 100
ATTACK.HitDelay = 0.05
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0223"

ATTACK.CastSound = "aeris/attacks/za/za0223_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0223_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0223_hit.wav"

ATTACK.Knockback = 100
ATTACK.KnockbackUp = 250

ATTACK.OnHit = function(pPlayer, eVictim)
	if Aeris.Fight.IsDodging(eVictim) then return end

	eVictim:Velocity(pPlayer:GetForward() * ATTACK.Knockback + Vector(0, 0, ATTACK.KnockbackUp))
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

