-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/plaie_croix.lua
local ATTACK = {}

ATTACK.ID = "plaie_croix"
ATTACK.Name = "Plaie-Croix"
ATTACK.Description = "Deux lames croisées qui lacèrent les ennemis devant soi"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect3.png"
ATTACK.Cooldown = 7
ATTACK.AttackDuration = 0.65

ATTACK.Damage = 40
ATTACK.ChargeTime = 0.9833
ATTACK.Shot = "front"
ATTACK.Range = 60
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0404"

ATTACK.CastSound = "aeris/attacks/za/za0404_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0404_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0404_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

