-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/steel/griffe_acier.lua
local ATTACK = {}

ATTACK.ID = "griffe_acier"
ATTACK.Name = "Griffe Acier"
ATTACK.Description = "Des griffes d'acier qui lacèrent les ennemis devant soi"
ATTACK.Type = "steel"
ATTACK.Icon = "aeris/attacks/steel/steel1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.6

ATTACK.Damage = 48
ATTACK.ChargeTime = 0.6667
ATTACK.Shot = "front"
ATTACK.Range = 60
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0232"

ATTACK.CastSound = "aeris/attacks/za/za0232_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0232_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0232_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

