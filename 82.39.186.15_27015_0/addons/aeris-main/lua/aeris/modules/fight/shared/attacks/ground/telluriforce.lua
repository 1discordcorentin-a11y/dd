-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ground/telluriforce.lua
local ATTACK = {}

ATTACK.ID = "telluriforce"
ATTACK.Name = "Telluriforce"
ATTACK.Description = "Le sol entre en éruption sous la cible visée, après un court avertissement"
ATTACK.Type = "ground"
ATTACK.Icon = "aeris/attacks/ground/ground1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 45
ATTACK.ChargeTime = 1.8
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 700
ATTACK.HitRadius = 95
ATTACK.HitDelay = 0.3
ATTACK.ZaParticle = "za0414"

ATTACK.CastSound = "aeris/attacks/za/za0414_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0414_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0414_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

