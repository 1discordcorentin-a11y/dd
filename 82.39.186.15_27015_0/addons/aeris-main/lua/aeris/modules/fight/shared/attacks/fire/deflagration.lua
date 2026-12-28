-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/deflagration.lua
local ATTACK = {}

ATTACK.ID = "deflagration"
ATTACK.Name = "Déflagration"
ATTACK.Description = "Un idéogramme de feu géant qui explose sur la cible"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 52
ATTACK.ChargeTime = 1.8
ATTACK.Shot = "projectile"
ATTACK.Speed = 702
ATTACK.Range = 624
ATTACK.HitRadius = 60
ATTACK.SplashRadius = 130
ATTACK.ZaParticle = "za0126"

ATTACK.CastSound = "aeris/attacks/za/za0126_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0126_launch.wav"
ATTACK.ImpactSound = "aeris/attacks/za/za0126_impact.wav"
ATTACK.HitSound = "aeris/attacks/za/za0126_hit.wav"
ATTACK.EndSound = "aeris/attacks/za/za0126_end.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

