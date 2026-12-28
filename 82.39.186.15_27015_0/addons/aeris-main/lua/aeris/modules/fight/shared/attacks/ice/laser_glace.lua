-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ice/laser_glace.lua
local ATTACK = {}

ATTACK.ID = "laser_glace"
ATTACK.Name = "Laser Glace"
ATTACK.Description = "Un rayon glacé qui traverse les ennemis alignés"
ATTACK.Type = "ice"
ATTACK.Icon = "aeris/attacks/ice/ice1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 45
ATTACK.ChargeTime = 1.6333
ATTACK.Shot = "beam"
ATTACK.Range = 800
ATTACK.HitRadius = 16
ATTACK.BeamTime = 1.7
ATTACK.ZaParticle = "za0058"

ATTACK.CastSound = "aeris/attacks/za/za0058_cast.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0058_flight.wav"
ATTACK.HitSound = "aeris/attacks/za/za0058_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

