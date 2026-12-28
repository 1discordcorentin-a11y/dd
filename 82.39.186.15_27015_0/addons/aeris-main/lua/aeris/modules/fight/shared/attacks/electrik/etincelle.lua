-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/etincelle.lua
local ATTACK = {}

ATTACK.ID = "etincelle"
ATTACK.Name = "Étincelle"
ATTACK.Description = "Une charge électrifiée qui percute l'ennemi"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 0.9

ATTACK.Damage = 42
ATTACK.ChargeTime = 1.1333
ATTACK.Shot = "front"
ATTACK.Reach = 70
ATTACK.HitRadius = 70
ATTACK.HitDelay = 0.12
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0209"

ATTACK.CastSound = "aeris/attacks/za/za0209_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0209_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0209_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

