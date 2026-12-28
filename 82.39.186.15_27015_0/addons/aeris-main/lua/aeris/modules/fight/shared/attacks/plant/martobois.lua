-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/martobois.lua
local ATTACK = {}

ATTACK.ID = "martobois"
ATTACK.Name = "Martobois"
ATTACK.Description = "Un marteau de bois géant qui s'abat sur l'ennemi"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 35
ATTACK.ChargeTime = 0.55
ATTACK.Shot = "front"
ATTACK.Ground = true
ATTACK.Range = 78
ATTACK.Reach = 78
ATTACK.HitRadius = 80
ATTACK.HitDelay = 0.52
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0452"

ATTACK.CastSound = "aeris/attacks/za/za0452_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0452_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0452_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

