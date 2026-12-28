-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/close_combat.lua
local ATTACK = {}

ATTACK.ID = "close_combat"
ATTACK.Name = "Close Combat"
ATTACK.Description = "Une rafale de coups au corps à corps"
ATTACK.Type = "fight"
ATTACK.Icon = "aeris/attacks/fight/fight4.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 0.85

ATTACK.Damage = 57
ATTACK.ChargeTime = 1.6333
ATTACK.Shot = "front"
ATTACK.Reach = 90
ATTACK.HitRadius = 110
ATTACK.HitDelay = 0.05
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0370"

ATTACK.CastSound = "aeris/attacks/za/za0370_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0370_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0370_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

