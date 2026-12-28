-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/rock/jet_pierres.lua
local ATTACK = {}

ATTACK.ID = "jet_pierres"
ATTACK.Name = "Jet-Pierres"
ATTACK.Description = "Un gros rocher qui tombe sur l'ennemi visé"
ATTACK.Type = "rock"
ATTACK.Icon = "aeris/attacks/rock/rock1.png"
ATTACK.Cooldown = 3
ATTACK.AttackDuration = 0.9

ATTACK.Damage = 27
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "target"
ATTACK.Range = 800
ATTACK.HitRadius = 80
ATTACK.HitDelay = 0.4
ATTACK.ZaParticle = "za0088"

ATTACK.CastSound = "aeris/attacks/za/za0088_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0088_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0088_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

