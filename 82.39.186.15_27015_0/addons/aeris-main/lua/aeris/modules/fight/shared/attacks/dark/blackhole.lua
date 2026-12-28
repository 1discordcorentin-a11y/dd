-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/blackhole.lua
local ATTACK = {}

ATTACK.ID = "blackhole"
ATTACK.Name = "Trou Noir"
ATTACK.Description = "Un vortex sombre qui attire les ennemis et leur inflige des dégâts"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark2.png"
ATTACK.Cooldown = 30
ATTACK.AttackDuration = 1

ATTACK.Damage = 6
ATTACK.ChargeTime = 1.8
ATTACK.Shot = "arc"
ATTACK.Range = 900
ATTACK.Speed = 936
ATTACK.ArcAngle = 25
ATTACK.HitRadius = 45
ATTACK.SplashRadius = 150
ATTACK.Hits = 5
ATTACK.HitInterval = 0.25
ATTACK.ZaParticle = "za0464"

ATTACK.CastSound = "aeris/attacks/za/za0464_cast.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0464_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0464_hit.wav"

ATTACK.Pull = 150
ATTACK.SlowMultiplier = 0.4
ATTACK.SlowDuration = 0.4

ATTACK.OnHit = function(_, eVictim, vCenter, bLast)
	local vDir = vCenter - eVictim:GetPos()
	vDir.z = 0
	eVictim:SetVelocity(vDir:GetNormalized() * ATTACK.Pull)
	eVictim:AddSpeed(ATTACK.SlowMultiplier, bLast and ATTACK.SlowDuration or ATTACK.HitInterval)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

