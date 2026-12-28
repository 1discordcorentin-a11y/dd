-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ice/jugement_glacial.lua
local ATTACK = {}

ATTACK.ID = "jugement_glacial"
ATTACK.Name = "Blizzard"
ATTACK.Description = "Une tempête glaciale qui gèle les ennemis dans la zone ciblée"
ATTACK.Type = "ice"
ATTACK.Icon = "aeris/attacks/ice/ice4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 7
ATTACK.ChargeTime = 1.8
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 700
ATTACK.HitRadius = 220
ATTACK.HitDelay = 1.5
ATTACK.ZaParticle = "za0059"

ATTACK.CastSound = "aeris/attacks/za/za0059_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0059_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0059_hit.wav"

ATTACK.FreezeDuration = 2.4
ATTACK.FreezeInterval = 0.5

ATTACK.OnHit = function(pPlayer, eVictim)
	Aeris.Fight.Status.ApplyFreeze(
		eVictim,
		ATTACK.FreezeDuration,
		pPlayer,
		pPlayer,
		ATTACK.Damage,
		ATTACK.FreezeInterval,
		ATTACK.Type
	)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

