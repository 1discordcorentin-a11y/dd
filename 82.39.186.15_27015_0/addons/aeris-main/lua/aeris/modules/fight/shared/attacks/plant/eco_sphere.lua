-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/eco_sphere.lua
local ATTACK = {}

ATTACK.ID = "eco_sphere"
ATTACK.Name = "Éco-Sphère"
ATTACK.Description = "Une boule d'énergie végétale projetée qui blesse à l'impact"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 19
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 780
ATTACK.Range = 900
ATTACK.HitRadius = 45
ATTACK.ZaParticle = "za0412"

ATTACK.CastSound = "aeris/attacks/za/za0412_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0412_launch.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0412_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0412_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0412_hit.wav"
ATTACK.EndSound = "aeris/attacks/za/za0412_end.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

