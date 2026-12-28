-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/air/tourbillon_aspirant.lua
local ATTACK = {}

ATTACK.ID = "tourbillon_aspirant"
ATTACK.Name = "Vent Violent"
ATTACK.Description = "Un tourbillon qui attire les ennemis et leur inflige des dégâts"
ATTACK.Type = "air"
ATTACK.Icon = "aeris/attacks/air/air4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 7
ATTACK.ChargeTime = 1.633
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 700
ATTACK.HitRadius = 180
ATTACK.HitDelay = 1.1
ATTACK.Hits = 5
ATTACK.HitInterval = 0.25
ATTACK.ZaParticle = "za0542"

ATTACK.CastSound = "aeris/attacks/za/za0542_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0542_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0542_hit.wav"

ATTACK.Pull = 400

ATTACK.OnHit = function(_, eVictim, vCenter)
	local vDir = vCenter - eVictim:GetPos()
	vDir.z = 0
	eVictim:SetVelocity(vDir:GetNormalized() * ATTACK.Pull)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

