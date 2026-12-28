-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ice/eclats_glace.lua
local ATTACK = {}

ATTACK.ID = "eclats_glace"
ATTACK.Name = "Éclats Glace"
ATTACK.Description = "Des éclats de glace projetés qui blessent et ralentissent la cible"
ATTACK.Type = "ice"
ATTACK.Icon = "aeris/attacks/ice/ice1.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 0.7

ATTACK.Damage = 40
ATTACK.ChargeTime = 0.98
ATTACK.Shot = "projectile"
ATTACK.Speed = 1560
ATTACK.Range = 1000
ATTACK.HitRadius = 45
ATTACK.ZaParticle = "za0420"

ATTACK.CastSound = "aeris/attacks/za/za0420_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0420_launch.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0420_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0420_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0420_hit.wav"

ATTACK.SlowMultiplier = 0.5
ATTACK.SlowDuration = 2.5

ATTACK.OnHit = function(_, eVictim)
	eVictim:AddSpeed(ATTACK.SlowMultiplier, ATTACK.SlowDuration)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

