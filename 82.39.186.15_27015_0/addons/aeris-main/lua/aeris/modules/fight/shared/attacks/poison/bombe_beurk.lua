-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/bombe_beurk.lua
local ATTACK = {}

ATTACK.ID = "bombe_beurk"
ATTACK.Name = "Bombe Beurk"
ATTACK.Description = "Une boule de déchets lancée en cloche, qui éclabousse autour de son point de chute"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/feu_follet.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 45
ATTACK.ChargeTime = 1.1333
ATTACK.Shot = "arc"
ATTACK.Speed = 860
ATTACK.Range = 900
ATTACK.ArcAngle = 35
ATTACK.HitRadius = 45
ATTACK.SplashRadius = 113
ATTACK.ZaParticle = "za0188"

ATTACK.CastSound = "aeris/attacks/za/za0188_cast.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0188_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0188_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0188_hit.wav"
ATTACK.EndSound = "aeris/attacks/za/za0188_end.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

