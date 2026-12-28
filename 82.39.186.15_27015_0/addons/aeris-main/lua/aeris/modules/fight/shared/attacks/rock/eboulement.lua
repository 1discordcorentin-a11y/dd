-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/rock/eboulement.lua
local ATTACK = {}

ATTACK.ID = "eboulement"
ATTACK.Name = "Éboulement"
ATTACK.Description = "Une pluie de rochers qui écrase les ennemis dans la zone"
ATTACK.Type = "rock"
ATTACK.Icon = "aeris/attacks/rock/rock3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 19
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 650
ATTACK.HitRadius = 160
ATTACK.HitDelay = 0.75
ATTACK.Hits = 3
ATTACK.HitInterval = 0.35
ATTACK.ZaParticle = "za0157"

ATTACK.CastSound = "aeris/attacks/za/za0157_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0157_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0157_hit.wav"

ATTACK.SlowMultiplier = 0.65
ATTACK.SlowDuration = 1.4
ATTACK.Knockback = 380
ATTACK.KnockbackUp = 220

ATTACK.OnHit = function(_, eVictim, vCenter, bLast)
	eVictim:AddSpeed(ATTACK.SlowMultiplier, bLast and ATTACK.SlowDuration or ATTACK.HitInterval)
	if not bLast then return end

	local vAway = eVictim:GetPos() - vCenter
	vAway.z = 0
	eVictim:SetVelocity(vAway:GetNormalized() * ATTACK.Knockback + Vector(0, 0, ATTACK.KnockbackUp))
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

