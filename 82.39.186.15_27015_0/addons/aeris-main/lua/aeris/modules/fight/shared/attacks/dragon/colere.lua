-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/colere.lua
local ATTACK = {}

ATTACK.ID = "colere"
ATTACK.Name = "Colère"
ATTACK.Description = "Une rage draconique qui frappe tout ce qui se trouve devant soi"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon4.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 0.65

ATTACK.Damage = 50
ATTACK.ChargeTime = 1.32
ATTACK.Shot = "front"
ATTACK.Reach = 120
ATTACK.HitRadius = 98
ATTACK.HitDelay = 0.1
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0200"

ATTACK.CastSound = "aeris/attacks/za/za0200_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0200_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0200_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

