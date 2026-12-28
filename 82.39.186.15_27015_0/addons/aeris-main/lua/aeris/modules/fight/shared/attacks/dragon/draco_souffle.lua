-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/draco_souffle.lua
local ATTACK = {}

ATTACK.ID = "draco_souffle"
ATTACK.Name = "Draco-Souffle"
ATTACK.Description = "Un souffle draconique qui blesse et ralentit les ennemis devant soi"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1.5

ATTACK.Damage = 4
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "beam"
ATTACK.Speed = 780
ATTACK.Range = 320
ATTACK.HitRadius = 45
ATTACK.BeamTime = 1.2
ATTACK.Hits = 4
ATTACK.HitInterval = 0.3
ATTACK.ZaParticle = "za0225"

ATTACK.CastSound = "aeris/attacks/za/za0225_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0225_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0225_hit.wav"

ATTACK.SlowMultiplier = 0.6
ATTACK.SlowDuration = 1.5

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

