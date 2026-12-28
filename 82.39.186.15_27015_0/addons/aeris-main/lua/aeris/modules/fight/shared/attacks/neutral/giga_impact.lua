-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/neutral/giga_impact.lua
local ATTACK = {}

ATTACK.ID = "giga_impact"
ATTACK.Name = "Giga Impact"
ATTACK.Description = "Une charge de toute sa puissance"
ATTACK.Type = "neutral"
ATTACK.Icon = "aeris/attacks/normal/normal4.png"
ATTACK.Cooldown = 20
ATTACK.AttackDuration = 0.8

ATTACK.Damage = 70
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "front"
ATTACK.Reach = 80
ATTACK.HitRadius = 90
ATTACK.LungeSpeed = 1000
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0416"

ATTACK.CastSound = "aeris/attacks/za/za0416_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0416_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0416_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

