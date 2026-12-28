-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/aurasphere.lua
local ATTACK = {}

ATTACK.ID = "aurasphere"
ATTACK.Name = "Aurasphère"
ATTACK.Description = "Une sphère d'aura projetée, qui explose sur la cible ou contre un mur"
ATTACK.Type = "fight"
ATTACK.Icon = "aeris/attacks/fight/fight1.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 40
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "projectile"
ATTACK.Speed = 1010
ATTACK.Range = 900
ATTACK.HitRadius = 45
ATTACK.ZaParticle = "za0396"

ATTACK.CastSound = "aeris/attacks/za/za0396_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0396_launch.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0396_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0396_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

