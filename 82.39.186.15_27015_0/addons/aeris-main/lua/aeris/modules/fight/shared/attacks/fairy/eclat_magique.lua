-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fairy/eclat_magique.lua
local ATTACK = {}

ATTACK.ID = "eclat_magique"
ATTACK.Name = "Éclat Magique"
ATTACK.Description = "Une explosion magique qui blesse les ennemis autour de soi"
ATTACK.Type = "fairy"
ATTACK.Icon = "aeris/attacks/fairy/fairy3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 30
ATTACK.ChargeTime = 0.983
ATTACK.Shot = "around"
ATTACK.HitRadius = 180
ATTACK.ZaParticle = "za0605"

ATTACK.CastSound = "aeris/attacks/za/za0605_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0605_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0605_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

