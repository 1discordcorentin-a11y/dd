-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/eclair.lua
local ATTACK = {}

ATTACK.ID = "eclair"
ATTACK.Name = "Éclair"
ATTACK.Description = "Une décharge qui tombe sur la cible visée et la ralentit"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.ChargeTime = 1.4667
ATTACK.Shot = "target"
ATTACK.Range = 700
ATTACK.HitRadius = 60
ATTACK.SlowMultiplier = 0.7
ATTACK.SlowDuration = 2
ATTACK.ZaParticle = "za0084"

ATTACK.CastSound = "aeris/attacks/za/za0084_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0084_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0084_hit.wav"

ATTACK.OnHit = function(_, eVictim)
	Aeris.Fight.Status.ApplyParalysisSlow(eVictim, ATTACK.SlowMultiplier, ATTACK.SlowDuration)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

