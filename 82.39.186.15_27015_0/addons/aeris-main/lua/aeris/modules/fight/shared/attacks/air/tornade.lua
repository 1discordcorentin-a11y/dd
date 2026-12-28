-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/air/tornade.lua
local ATTACK = {}

ATTACK.ID = "tornade"
ATTACK.Name = "Tornade"
ATTACK.Description = "Une bourrasque tourbillonnante qui blesse et soulève les ennemis"
ATTACK.Type = "air"
ATTACK.Icon = "aeris/attacks/air/air3.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 12
ATTACK.ChargeTime = 1.03
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 800
ATTACK.HitRadius = 90
ATTACK.HitDelay = 0.05
ATTACK.Hits = 3
ATTACK.HitInterval = 0.3
ATTACK.ZaParticle = "za0016"

ATTACK.CastSound = "aeris/attacks/za/za0016_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0016_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0016_hit.wav"

ATTACK.Lift = 200

ATTACK.OnHit = function(_, eVictim)
	if Aeris.Fight.IsDodging(eVictim) then return end

	eVictim:Velocity(Vector(0, 0, ATTACK.Lift))
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

