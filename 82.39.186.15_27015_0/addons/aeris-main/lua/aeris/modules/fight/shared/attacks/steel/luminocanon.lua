-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/steel/luminocanon.lua
local ATTACK = {}

ATTACK.ID = "luminocanon"
ATTACK.Name = "Luminocanon"
ATTACK.Description = "Un condensé de lumière projeté, qui explose à l'impact"
ATTACK.Type = "steel"
ATTACK.Icon = "aeris/attacks/steel/steel1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 40
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 1170
ATTACK.Range = 900
ATTACK.HitRadius = 53
ATTACK.ZaParticle = "za0430"

ATTACK.CastSound = "aeris/attacks/za/za0430_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0430_launch.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0430_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0430_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0430_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

