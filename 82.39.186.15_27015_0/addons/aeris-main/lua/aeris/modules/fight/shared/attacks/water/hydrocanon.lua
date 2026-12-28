-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/water/hydrocanon.lua
local ATTACK = {}

ATTACK.ID = "hydrocanon"
ATTACK.Name = "Hydrocanon"
ATTACK.Description = "Un énorme jet d'eau sous pression"
ATTACK.Type = "water"
ATTACK.Icon = "aeris/attacks/water/water4.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1.95

ATTACK.Damage = 56
ATTACK.ChargeTime = 2.3
ATTACK.Shot = "beam"
ATTACK.Speed = 7800
ATTACK.Range = 800
ATTACK.HitRadius = 28
ATTACK.BeamTime = 1.7
ATTACK.ZaParticle = "za0056"

ATTACK.CastSound = "aeris/attacks/za/za0056_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0056_launch.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0056_flight.wav"
ATTACK.HitSound = "aeris/attacks/za/za0056_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

