-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/steel/magnet_bomb.lua
local ATTACK = {}

ATTACK.ID = "magnet_bomb"
ATTACK.Name = "Bombe Aimant"
ATTACK.Description = "Des bombes magnétiques qui explosent et ralentissent les ennemis"
ATTACK.Type = "steel"
ATTACK.Icon = "aeris/attacks/steel/steel4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 760
ATTACK.Range = 550
ATTACK.HitRadius = 45
ATTACK.SplashRadius = 150
ATTACK.ZaParticle = "za0443"

ATTACK.CastSound = "aeris/attacks/za/za0443_cast.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0443_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0443_hit.wav"

ATTACK.SlowMultiplier = 0.7
ATTACK.SlowDuration = 2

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

