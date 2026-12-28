-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/roue_de_feu.lua
local ATTACK = {}

ATTACK.ID = "roue_de_feu"
ATTACK.Name = "Roue de Feu"
ATTACK.Description = "Une ruée enveloppée de flammes qui blesse et brûle l'ennemi"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire2.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 0.75

ATTACK.Damage = 28
ATTACK.ChargeTime = 1.1333
ATTACK.Shot = "front"
ATTACK.Reach = 70
ATTACK.HitRadius = 80
ATTACK.HitDelay = 0.12
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0172"

ATTACK.CastSound = "aeris/attacks/za/za0172_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0172_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0172_hit.wav"

ATTACK.BurnDamage = 2
ATTACK.BurnTime = 7
ATTACK.BurnTickInterval = 0.5

ATTACK.OnHit = function(pPlayer, eVictim)
	Aeris.Fight.Status.ApplyBurn(
		eVictim, ATTACK.BurnTime, pPlayer, pPlayer, ATTACK.BurnDamage, ATTACK.BurnTickInterval
	)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

