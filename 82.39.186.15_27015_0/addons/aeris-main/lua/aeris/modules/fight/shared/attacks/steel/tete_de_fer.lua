-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/steel/tete_de_fer.lua
local ATTACK = {}

ATTACK.ID = "tete_de_fer"
ATTACK.Name = "Tête de Fer"
ATTACK.Description = "Un coup de tête dur comme l'acier"
ATTACK.Type = "steel"
ATTACK.Icon = "aeris/attacks/steel/steel2.png"
ATTACK.Cooldown = 9
ATTACK.AttackDuration = 0.4

ATTACK.Damage = 46
ATTACK.ChargeTime = 0.8167
ATTACK.Shot = "front"
ATTACK.Reach = 60
ATTACK.HitRadius = 65
ATTACK.LungeSpeed = 500
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0442"

ATTACK.CastSound = "aeris/attacks/za/za0442_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0442_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0442_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

