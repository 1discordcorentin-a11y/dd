-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/air/lame_d_air.lua
local ATTACK = {}

ATTACK.ID = "lame_d_air"
ATTACK.Name = "Lame d'Air"
ATTACK.Description = "Des lames d'air tranchantes projetées droit devant"
ATTACK.Type = "air"
ATTACK.Icon = "aeris/attacks/air/air1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 38
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 1090
ATTACK.Range = 900
ATTACK.HitRadius = 75
ATTACK.ZaParticle = "za0403"

ATTACK.CastSound = "aeris/attacks/za/za0403_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0403_launch.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0403_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0403_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

