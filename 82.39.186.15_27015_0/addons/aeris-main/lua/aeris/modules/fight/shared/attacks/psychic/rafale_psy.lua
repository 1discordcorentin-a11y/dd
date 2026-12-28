-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/psychic/rafale_psy.lua
local ATTACK = {}

ATTACK.ID = "rafale_psy"
ATTACK.Name = "Rafale Psy"
ATTACK.Description = "Un rayon psychique torsadé qui traverse les ennemis alignés"
ATTACK.Type = "psychic"
ATTACK.Icon = "aeris/attacks/psychic/psychic2.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 33
ATTACK.ChargeTime = 1.63
ATTACK.Shot = "beam"
ATTACK.Range = 787
ATTACK.HitRadius = 12
ATTACK.BeamTime = 1.05
ATTACK.ZaParticle = "za0060"

ATTACK.CastSound = "aeris/attacks/za/za0060_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0060_launch.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0060_flight.wav"
ATTACK.HitSound = "aeris/attacks/za/za0060_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

