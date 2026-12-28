-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/surchauffe.lua
local ATTACK = {}

ATTACK.ID = "surchauffe"
ATTACK.Name = "Surchauffe"
ATTACK.Description = "Une déferlante de flammes à pleine puissance"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire2.png"
ATTACK.Cooldown = 14
ATTACK.AttackDuration = 1

ATTACK.Damage = 60
ATTACK.ChargeTime = 1.13
ATTACK.Shot = "around"
ATTACK.Ground = true
ATTACK.HitRadius = 143
ATTACK.HitDelay = 0.05
ATTACK.ZaParticle = "za0315"

ATTACK.CastSound = "aeris/attacks/za/za0315_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0315_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0315_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

