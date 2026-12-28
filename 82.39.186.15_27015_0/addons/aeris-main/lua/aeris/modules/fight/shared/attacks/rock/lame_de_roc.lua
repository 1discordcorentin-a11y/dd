-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/rock/lame_de_roc.lua
local ATTACK = {}

ATTACK.ID = "lame_de_roc"
ATTACK.Name = "Lame de Roc"
ATTACK.Description = "Des lames de pierre jaillissent du sol devant soi"
ATTACK.Type = "rock"
ATTACK.Icon = "aeris/attacks/rock/rock1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 50
ATTACK.ChargeTime = 1.1333
ATTACK.Shot = "front"
ATTACK.Ground = true
ATTACK.Reach = 118
ATTACK.HitRadius = 80
ATTACK.ZaParticle = "za0444"

ATTACK.CastSound = "aeris/attacks/za/za0444_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0444_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0444_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

