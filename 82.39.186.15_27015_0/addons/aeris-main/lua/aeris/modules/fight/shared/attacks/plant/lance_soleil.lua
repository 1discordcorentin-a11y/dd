-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/lance_soleil.lua
local ATTACK = {}

ATTACK.ID = "lance_soleil"
ATTACK.Name = "Lance-Soleil"
ATTACK.Description = "Absorbe la lumière puis la relâche en un rayon dévastateur"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass4.png"
ATTACK.Cooldown = 16
ATTACK.AttackDuration = 1.05

ATTACK.Damage = 65
ATTACK.ChargeTime = 2.97
ATTACK.Shot = "beam"
ATTACK.Speed = 7800
ATTACK.Range = 787
ATTACK.HitRadius = 28
ATTACK.BeamTime = 1.05
ATTACK.ZaParticle = "za0076"

ATTACK.CastSound = "aeris/attacks/za/za0076_cast.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0076_flight.wav"
ATTACK.HitSound = "aeris/attacks/za/za0076_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

