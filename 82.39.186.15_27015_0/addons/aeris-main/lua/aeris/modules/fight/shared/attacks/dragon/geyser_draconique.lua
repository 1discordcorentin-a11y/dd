-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/geyser_draconique.lua
local ATTACK = {}

ATTACK.ID = "geyser_draconique"
ATTACK.Name = "Draco-Choc"
ATTACK.Description = "Une onde de choc draconique qui blesse et projette les ennemis devant soi"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 46
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "beam"
ATTACK.Range = 600
ATTACK.Speed = 827
ATTACK.HitRadius = 35
ATTACK.BeamTime = 0.95
ATTACK.ZaParticle = "za0406"

ATTACK.CastSound = "aeris/attacks/za/za0406_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0406_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0406_hit.wav"

ATTACK.Knockback = 400
ATTACK.KnockbackUp = 220

ATTACK.OnHit = function(_, eVictim, vStart)
	local vAway = eVictim:GetPos() - vStart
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

