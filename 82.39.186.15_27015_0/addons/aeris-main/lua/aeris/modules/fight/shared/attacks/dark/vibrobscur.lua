-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/vibrobscur.lua
local ATTACK = {}

ATTACK.ID = "vibrobscur"
ATTACK.Name = "Vibrobscur"
ATTACK.Description = "Une onde ténébreuse qui blesse la cible touchée et obscurcit sa vue"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark1.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 30
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 780
ATTACK.Range = 900
ATTACK.HitRadius = 50
ATTACK.DebuffDuration = 2
ATTACK.ZaParticle = "za0399"

ATTACK.CastSound = "aeris/attacks/za/za0399_cast.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0399_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0399_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0399_hit.wav"

ATTACK.OnHit = function(_, eVictim)
	eVictim:AddDarkZoneEffect(ATTACK.DebuffDuration)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

