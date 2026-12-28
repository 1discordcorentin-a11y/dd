-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/direct_toxik.lua
local ATTACK = {}

ATTACK.ID = "direct_toxik"
ATTACK.Name = "Direct Toxik"
ATTACK.Description = "Un coup direct imprégné de poison"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/poison/poison4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 0.45

ATTACK.Damage = 45
ATTACK.ChargeTime = 0.5333
ATTACK.Shot = "front"
ATTACK.Reach = 70
ATTACK.HitRadius = 100
ATTACK.HitDelay = 0.133
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0398"

ATTACK.CastSound = "aeris/attacks/za/za0398_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0398_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0398_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

