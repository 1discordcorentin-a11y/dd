-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/draco_griffe.lua
local ATTACK = {}

ATTACK.ID = "draco_griffe"
ATTACK.Name = "Draco-Griffe"
ATTACK.Description = "Trois griffes draconiques qui lacèrent les ennemis devant soi"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon3.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 30
ATTACK.ChargeTime = 0.6667
ATTACK.Shot = "front"
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0337"

ATTACK.CastSound = "aeris/attacks/za/za0337_cast.wav"
ATTACK.HitSound = "aeris/attacks/za/za0337_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

