-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/bourdon.lua
local ATTACK = {}

ATTACK.ID = "bourdon"
ATTACK.Name = "Bourdon"
ATTACK.Description = "Des ondes sonores qui traversent tous les ennemis devant soi"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect2.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 16
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Pierce = true
ATTACK.Speed = 780
ATTACK.Range = 780
ATTACK.HitRadius = 70
ATTACK.ZaParticle = "za0405"

ATTACK.CastSound = "aeris/attacks/za/za0405_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0405_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0405_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

