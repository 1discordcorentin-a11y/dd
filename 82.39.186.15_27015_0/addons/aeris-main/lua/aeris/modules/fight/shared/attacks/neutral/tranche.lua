-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/neutral/tranche.lua
local ATTACK = {}

ATTACK.ID = "tranche"
ATTACK.Name = "Tranche"
ATTACK.Description = "Un coup de griffe tranchant devant soi"
ATTACK.Type = "neutral"
ATTACK.Icon = "aeris/attacks/normal/normal4.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 0.6

ATTACK.Damage = 28
ATTACK.ChargeTime = 0.6667
ATTACK.Shot = "front"
ATTACK.Range = 60
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0163"

ATTACK.CastSound = "aeris/attacks/za/za0163_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0163_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0163_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

