-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ghost/griffe_ombre.lua
local ATTACK = {}

ATTACK.ID = "griffe_ombre"
ATTACK.Name = "Griffe Ombre"
ATTACK.Description = "Des griffes d'ombre qui lacèrent les ennemis devant soi"
ATTACK.Type = "ghost"
ATTACK.Icon = "aeris/attacks/ghost/ghost4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 0.6

ATTACK.Damage = 44
ATTACK.ChargeTime = 0.6667
ATTACK.Shot = "front"
ATTACK.Range = 60
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0421"

ATTACK.CastSound = "aeris/attacks/za/za0421_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0421_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0421_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

