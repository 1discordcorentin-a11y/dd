-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ice/stalactite.lua
local ATTACK = {}

ATTACK.ID = "stalactite"
ATTACK.Name = "Stalactite"
ATTACK.Description = "De gros pics de glace s'écrasent sur la cible"
ATTACK.Type = "ice"
ATTACK.Icon = "aeris/attacks/ice/ice3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1.5

ATTACK.Damage = 50
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "target"
ATTACK.Range = 800
ATTACK.HitRadius = 80
ATTACK.SplashRadius = 100
ATTACK.HitDelay = 0.6
ATTACK.ZaParticle = "za0556"

ATTACK.CastSound = "aeris/attacks/za/za0556_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0556_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0556_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

