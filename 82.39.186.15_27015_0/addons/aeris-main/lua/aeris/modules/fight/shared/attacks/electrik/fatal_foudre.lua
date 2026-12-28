-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/fatal_foudre.lua
local ATTACK = {}

ATTACK.ID = "fatal_foudre"
ATTACK.Name = "Fatal-Foudre"
ATTACK.Description = "La foudre tombe du ciel sur la cible visée, après un court avertissement"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik4.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Damage = 55
ATTACK.ChargeTime = 1.633
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 800
ATTACK.HitRadius = 79
ATTACK.HitDelay = 0.9
ATTACK.ZaParticle = "za0087"

ATTACK.CastSound = "aeris/attacks/za/za0087_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0087_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0087_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

