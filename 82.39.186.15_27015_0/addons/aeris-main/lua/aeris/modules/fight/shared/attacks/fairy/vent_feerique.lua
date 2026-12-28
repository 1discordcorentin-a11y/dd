-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fairy/vent_feerique.lua
local ATTACK = {}

ATTACK.ID = "vent_feerique"
ATTACK.Name = "Vent Féérique"
ATTACK.Description = "Un vent féerique qui blesse et ralentit les ennemis"
ATTACK.Type = "fairy"
ATTACK.Icon = "aeris/attacks/fairy/fairy4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 16
ATTACK.ChargeTime = 1.033
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 700
ATTACK.HitRadius = 95
ATTACK.HitDelay = 0.1
ATTACK.Hits = 3
ATTACK.HitInterval = 0.3
ATTACK.ZaParticle = "za0584"

ATTACK.CastSound = "aeris/attacks/za/za0584_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0584_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0584_hit.wav"

ATTACK.SlowMultiplier = 0.55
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

