-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/rock/rayon_gemme.lua
local ATTACK = {}

ATTACK.ID = "rayon_gemme"
ATTACK.Name = "Rayon Gemme"
ATTACK.Description = "Des éclats de gemme lumineux projetés sur l'ennemi"
ATTACK.Type = "rock"
ATTACK.Icon = "aeris/attacks/rock/rock4.png"
ATTACK.Cooldown = 9
ATTACK.AttackDuration = 2.5

ATTACK.Damage = 46
ATTACK.ChargeTime = 1.6333
ATTACK.Shot = "beam"
ATTACK.Speed = 2340
ATTACK.Range = 800
ATTACK.HitRadius = 24
ATTACK.BeamTime = 2.05
ATTACK.ZaParticle = "za0408"

ATTACK.CastSound = "aeris/attacks/za/za0408_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0408_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0408_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

