-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/electrik/tonnerre.lua
local ATTACK = {}

ATTACK.ID = "tonnerre"
ATTACK.Name = "Tonnerre"
ATTACK.Description = "Un éclair foudroyant qui étourdit les ennemis autour de la cible visée"
ATTACK.Type = "electrik"
ATTACK.Icon = "aeris/attacks/electrik/electrik3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.ChargeTime = 1.4667
ATTACK.Shot = "target"
ATTACK.Range = 700
ATTACK.HitRadius = 100
ATTACK.Stun = 1.5
ATTACK.ZaParticle = "za0085"

ATTACK.CastSound = "aeris/attacks/za/za0085_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0085_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0085_hit.wav"

ATTACK.OnHit = function(_, eVictim)
	eVictim:Stun(ATTACK.Stun)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

