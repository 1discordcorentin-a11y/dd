-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/draco_meteore.lua
local ATTACK = {}

ATTACK.ID = "draco_meteore"
ATTACK.Name = "Draco-Météore"
ATTACK.Description = "Des comètes tombent du ciel sur la cible"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon2.png"
ATTACK.Cooldown = 14
ATTACK.AttackDuration = 1.15

ATTACK.Damage = 5
ATTACK.ChargeTime = 1.97
ATTACK.Shot = "target"
ATTACK.Range = 800
ATTACK.Ground = true
ATTACK.Speed = 2340
ATTACK.HitRadius = 80
ATTACK.SplashRadius = 240
ATTACK.HitDelay = 0.88
ATTACK.Hits = 12
ATTACK.HitInterval = 0.1
ATTACK.ZaParticle = "za0434"

ATTACK.CastSound = "aeris/attacks/za/za0434_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0434_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0434_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

