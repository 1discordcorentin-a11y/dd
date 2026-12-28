-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/flammeche.lua
local ATTACK = {}

ATTACK.ID = "flammeche"
ATTACK.Name = "Flammèche"
ATTACK.Description = "Une petite flamme projetée qui brûle la cible touchée"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire1.png"
ATTACK.Cooldown = 4
ATTACK.AttackDuration = 1

ATTACK.Damage = 5
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 1010
ATTACK.Range = 900
ATTACK.HitRadius = 45
ATTACK.BurnDamage = 5
ATTACK.BurnTime = 7
ATTACK.BurnTickInterval = 0.5
ATTACK.ZaParticle = "za0052"

ATTACK.CastSound = "aeris/attacks/za/za0052_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0052_launch.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0052_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0052_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0052_hit.wav"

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

