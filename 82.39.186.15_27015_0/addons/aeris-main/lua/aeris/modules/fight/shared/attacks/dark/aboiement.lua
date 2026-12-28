-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/aboiement.lua
local ATTACK = {}

ATTACK.ID = "aboiement"
ATTACK.Name = "Aboiement"
ATTACK.Description = "Un hurlement ténébreux qui blesse les ennemis"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.5

ATTACK.Damage = 53
ATTACK.ChargeTime = 0.983
ATTACK.Shot = "front"
ATTACK.Reach = 70
ATTACK.HitRadius = 85
ATTACK.HitDelay = 0.05
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0555"

ATTACK.CastSound = "aeris/attacks/za/za0555_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0555_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0555_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

