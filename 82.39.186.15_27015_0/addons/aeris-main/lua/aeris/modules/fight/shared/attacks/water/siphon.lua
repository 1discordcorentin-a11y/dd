-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/water/siphon.lua
local ATTACK = {}

ATTACK.ID = "siphon"
ATTACK.Name = "Siphon"
ATTACK.Description = "Un tourbillon d'eau qui emprisonne la cible, la blesse et la ralentit"
ATTACK.Type = "water"
ATTACK.Icon = "aeris/attacks/water/water4.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 7
ATTACK.ChargeTime = 0.9833
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 800
ATTACK.HitRadius = 85
ATTACK.HitDelay = 0.12
ATTACK.Hits = 4
ATTACK.HitInterval = 1.1
ATTACK.ZaParticle = "za0250"

ATTACK.CastSound = "aeris/attacks/za/za0250_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0250_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0250_hit.wav"

ATTACK.SlowMultiplier = 0.3
ATTACK.SlowDuration = 1.2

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

