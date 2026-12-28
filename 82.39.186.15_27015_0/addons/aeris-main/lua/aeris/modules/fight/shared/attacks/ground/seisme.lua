-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ground/seisme.lua
local ATTACK = {}

ATTACK.ID = "seisme"
ATTACK.Name = "Séisme"
ATTACK.Description = "Un séisme qui blesse et ralentit les ennemis dans la zone"
ATTACK.Type = "ground"
ATTACK.Icon = "aeris/attacks/ground/ground1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 15
ATTACK.ChargeTime = 1.233
ATTACK.Shot = "around"
ATTACK.Ground = true
ATTACK.HitRadius = 235
ATTACK.Hits = 3
ATTACK.HitInterval = 0.3
ATTACK.ZaParticle = "za0089"

ATTACK.CastSound = "aeris/attacks/za/za0089_cast.wav"
ATTACK.HitSound = "aeris/attacks/za/za0089_hit.wav"

ATTACK.SlowMultiplier = 0.5
ATTACK.SlowDuration = 2

ATTACK.OnHit = function(_, eVictim, _, bLast)
	eVictim:AddSpeed(ATTACK.SlowMultiplier, bLast and ATTACK.SlowDuration or ATTACK.HitInterval)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

