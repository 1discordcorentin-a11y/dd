-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fairy/pouvoir_lunaire.lua
local ATTACK = {}

ATTACK.ID = "pouvoir_lunaire"
ATTACK.Name = "Pouvoir Lunaire"
ATTACK.Description = "Une sphère de lumière lunaire projetée, qui explose à l'impact"
ATTACK.Type = "fairy"
ATTACK.Icon = "aeris/attacks/fairy/fairy1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 48
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 1010
ATTACK.Range = 900
ATTACK.HitRadius = 60
ATTACK.ZaParticle = "za0585"

ATTACK.CastSound = "aeris/attacks/za/za0585_cast.wav"
ATTACK.FlightSound = "aeris/attacks/za/za0585_flight.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0585_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0585_hit.wav"
ATTACK.EndSound = "aeris/attacks/za/za0585_end.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

