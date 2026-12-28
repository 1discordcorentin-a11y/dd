-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ground/pietisol.lua
local ATTACK = {}

ATTACK.ID = "pietisol"
ATTACK.Name = "Piétisol"
ATTACK.Description = "Frappe le sol : blesse et ralentit les ennemis autour de soi"
ATTACK.Type = "ground"
ATTACK.Icon = "aeris/attacks/ground/ground3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1.25

ATTACK.Damage = 40
ATTACK.ChargeTime = 1.1333
ATTACK.Shot = "around"
ATTACK.Ground = true
ATTACK.HitRadius = 250
ATTACK.SplashRadius = 250
ATTACK.HitDelay = 0.067
ATTACK.ZaParticle = "za0523"

ATTACK.CastSound = "aeris/attacks/za/za0523_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0523_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0523_hit.wav"

ATTACK.SlowMultiplier = 0.5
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

