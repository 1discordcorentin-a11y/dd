-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ghost/ombre_portee.lua
local ATTACK = {}

ATTACK.ID = "ombre_portee"
ATTACK.Name = "Ombre Portée"
ATTACK.Description = "Une ombre qui file au sol et frappe l'ennemi visé"
ATTACK.Type = "ghost"
ATTACK.Icon = "aeris/attacks/ghost/ghost3.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.9

ATTACK.Damage = 54
ATTACK.ChargeTime = 1.3167
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 600
ATTACK.HitRadius = 60
ATTACK.HitDelay = 0.07
ATTACK.ZaParticle = "za0425"

ATTACK.CastSound = "aeris/attacks/za/za0425_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0425_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0425_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

