-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/psychic/psyko.lua
local ATTACK = {}

ATTACK.ID = "psyko"
ATTACK.Name = "Psyko"
ATTACK.Description = "Une onde psychique sur la cible visée, qui la ralentit et la désoriente"
ATTACK.Type = "psychic"
ATTACK.Icon = "aeris/attacks/psychic/psychic2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 20
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "target"
ATTACK.Range = 700
ATTACK.HitRadius = 80
ATTACK.SlowMultiplier = 0.45
ATTACK.SlowDuration = 3
ATTACK.SpinDuration = 3
ATTACK.SpinSpeed = 920
ATTACK.SpinPitchSpeed = 380
ATTACK.ZaParticle = "za0094"

ATTACK.CastSound = "aeris/attacks/za/za0094_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0094_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0094_hit.wav"

ATTACK.OnHit = function(_, eVictim)
	if Aeris.Fight.IsImmuneToPsychicEffects(eVictim) then return end

	eVictim:AddSpeed(ATTACK.SlowMultiplier, ATTACK.SlowDuration)
	Aeris.Fight.Status.ApplySpinView(eVictim, ATTACK.SpinDuration, ATTACK.SpinSpeed, ATTACK.SpinPitchSpeed)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

