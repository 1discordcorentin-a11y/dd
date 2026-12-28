-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/machouille.lua
local ATTACK = {}

ATTACK.ID = "machouille"
ATTACK.Name = "Mâchouille"
ATTACK.Description = "Des crocs ténébreux se referment sur l'ennemi"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark3.png"
ATTACK.Cooldown = 7
ATTACK.AttackDuration = 1

ATTACK.Damage = 40
ATTACK.ChargeTime = 0.4
ATTACK.Shot = "front"
ATTACK.Range = 60
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.HitDelay = 0.267
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0242"

ATTACK.CastSound = "aeris/attacks/za/za0242_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0242_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0242_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

