-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/neutral/ultralaser.lua
local ATTACK = {}

ATTACK.ID = "ultralaser"
ATTACK.Name = "Ultralaser"
ATTACK.Description = "Un rayon dévastateur, long à charger, qui traverse les ennemis alignés"
ATTACK.Type = "neutral"
ATTACK.Icon = "aeris/attacks/normal/normal1.png"
ATTACK.Cooldown = 20
ATTACK.AttackDuration = 1

ATTACK.Damage = 75
ATTACK.ChargeTime = 1.8
ATTACK.PlayerChargeTime = 0.55
ATTACK.Shot = "beam"
ATTACK.Range = 800
ATTACK.HitRadius = 28
ATTACK.BeamTime = 2.1
ATTACK.ZaParticle = "za0063"

ATTACK.CastSound = "aeris/attacks/za/za0063_cast.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0063_flight.wav"
ATTACK.HitSound = "aeris/attacks/za/za0063_hit.wav"
ATTACK.EndSound = "aeris/attacks/za/za0063_end.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

