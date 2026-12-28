-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/air/rapace.lua
local ATTACK = {}

ATTACK.ID = "rapace"
ATTACK.Name = "Rapace"
ATTACK.Description = "Un piqué à pleine vitesse sur l'ennemi"
ATTACK.Type = "air"
ATTACK.Icon = "aeris/attacks/air/air3.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 0.7

ATTACK.Damage = 58
ATTACK.ChargeTime = 1.13
ATTACK.Shot = "front"
ATTACK.Reach = 70
ATTACK.HitRadius = 75
ATTACK.HitDelay = 0.05
ATTACK.LungeSpeed = 860
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0413"

ATTACK.CastSound = "aeris/attacks/za/za0413_cast.wav"
ATTACK.HitSound = "aeris/attacks/za/za0413_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

