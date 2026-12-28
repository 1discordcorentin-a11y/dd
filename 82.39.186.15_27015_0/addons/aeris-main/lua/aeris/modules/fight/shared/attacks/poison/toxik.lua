-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/toxik.lua
local ATTACK = {}

ATTACK.ID = "toxik"
ATTACK.Name = "Toxik"
ATTACK.Description = "Un poison violent qui jaillit sous la cible et la blesse pendant plusieurs secondes"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/poison/poison1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 6
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "target"
ATTACK.Ground = true
ATTACK.Range = 700
ATTACK.HitRadius = 90
ATTACK.HitDelay = 0.15
ATTACK.ZaParticle = "za0092"

ATTACK.CastSound = "aeris/attacks/za/za0092_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0092_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0092_hit.wav"

ATTACK.PoisonDamage = 6
ATTACK.PoisonInterval = 0.5
ATTACK.PoisonTicks = 6

ATTACK.OnHit = function(pPlayer, eVictim)
	Aeris.ZaFx.Erode(pPlayer, eVictim, ATTACK, ATTACK.PoisonDamage, ATTACK.PoisonInterval, ATTACK.PoisonTicks)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

