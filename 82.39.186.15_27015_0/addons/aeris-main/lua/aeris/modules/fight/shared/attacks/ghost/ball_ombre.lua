-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ghost/ball_ombre.lua
local ATTACK = {}

ATTACK.ID = "ball_ombre"
ATTACK.Name = "Ball'Ombre"
ATTACK.Description = "Une sphère d'ombre chargée puis projetée, qui explose sur la cible ou contre un mur"
ATTACK.Type = "ghost"
ATTACK.Icon = "aeris/attacks/ghost/ghost1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 40
ATTACK.ChargeTime = 59 / 60
ATTACK.Shot = "projectile"
ATTACK.Speed = 700
ATTACK.Range = 900
ATTACK.HitRadius = 45
ATTACK.ZaParticle = "za0247"

ATTACK.CastSound = "aeris/attacks/ghost/shadow_ball_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/ghost/shadow_ball_launch.wav"
ATTACK.FlightSound = "aeris/attacks/ghost/shadow_ball_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/ghost/shadow_ball_impact.wav"
ATTACK.HitSound = "aeris/attacks/ghost/shadow_ball_hit.wav"
ATTACK.EndSound = "aeris/attacks/ghost/shadow_ball_end.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

