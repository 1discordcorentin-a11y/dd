-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fairy/calinerie.lua
local ATTACK = {}

ATTACK.ID = "calinerie"
ATTACK.Name = "Câlinerie"
ATTACK.Description = "Un assaut espiègle au corps à corps"
ATTACK.Type = "fairy"
ATTACK.Icon = "aeris/attacks/fairy/fairy4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.8

ATTACK.Damage = 48
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "front"
ATTACK.Reach = 70
ATTACK.HitRadius = 65
ATTACK.LungeSpeed = 800
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0583"

ATTACK.CastSound = "aeris/attacks/za/za0583_cast.wav"
ATTACK.HitSound = "aeris/attacks/za/za0583_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

