-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/nuee_de_dards.lua
local ATTACK = {}

ATTACK.ID = "nuee_de_dards"
ATTACK.Name = "Dard-Nuée"
ATTACK.Description = "Cinq dards tirés à la suite sur la cible visée"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect1.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 11
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 1560
ATTACK.Range = 900
ATTACK.HitRadius = 45
ATTACK.Hits = 5
ATTACK.HitInterval = 0.2
ATTACK.ZaParticle = "za0042"

ATTACK.CastSound = "aeris/attacks/za/za0042_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0042_launch.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0042_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0042_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

