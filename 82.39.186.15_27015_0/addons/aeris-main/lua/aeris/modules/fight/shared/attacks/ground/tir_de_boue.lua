-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ground/tir_de_boue.lua
local ATTACK = {}

ATTACK.ID = "tir_de_boue"
ATTACK.Name = "Tir de Boue"
ATTACK.Description = "Une salve de boue qui blesse et ralentit la cible touchée"
ATTACK.Type = "ground"
ATTACK.Icon = "aeris/attacks/ground/ground3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 38
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 936
ATTACK.Range = 900
ATTACK.HitRadius = 45
ATTACK.ZaParticle = "za0341"

ATTACK.CastSound = "aeris/attacks/za/za0341_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0341_launch.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0341_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0341_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0341_hit.wav"

ATTACK.SlowMultiplier = 0.5
ATTACK.SlowDuration = 3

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

