-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/harcelement.lua
local ATTACK = {}

ATTACK.ID = "harcelement"
ATTACK.Name = "Harcèlement"
ATTACK.Description = "Harcèle l'ennemi devant soi et le ronge pendant plusieurs secondes"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect4.png"
ATTACK.Cooldown = 14
ATTACK.AttackDuration = 1

ATTACK.Damage = 18
ATTACK.ChargeTime = 0.983
ATTACK.Shot = "front"
ATTACK.Reach = 100
ATTACK.HitRadius = 117
ATTACK.HitDelay = 0.05
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0611"

ATTACK.CastSound = "aeris/attacks/za/za0611_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0611_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0611_hit.wav"

ATTACK.SwarmDamage = 6
ATTACK.SwarmInterval = 0.5
ATTACK.SwarmTicks = 9

ATTACK.OnHit = function(pPlayer, eVictim)
	if Aeris.Fight.IsDodging(eVictim) then return end

	Aeris.ZaFx.Erode(pPlayer, eVictim, ATTACK, ATTACK.SwarmDamage, ATTACK.SwarmInterval, ATTACK.SwarmTicks)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

