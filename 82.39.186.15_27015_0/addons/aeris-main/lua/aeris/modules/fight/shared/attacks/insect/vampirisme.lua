-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/vampirisme.lua
local ATTACK = {}

ATTACK.ID = "vampirisme"
ATTACK.Name = "Vampirisme"
ATTACK.Description = "Aspire la vie de l'ennemi et rend la moitié des dégâts infligés"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1.75

ATTACK.Damage = 34
ATTACK.ChargeTime = 0.4667
ATTACK.Shot = "front"
ATTACK.Range = 60
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.HitDelay = 0.517
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0141"

ATTACK.CastSound = "aeris/attacks/za/za0141_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0141_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0141_hit.wav"

ATTACK.HealRatio = 0.5

ATTACK.OnHit = function(pPlayer, eVictim)
	if Aeris.Fight.IsDodging(eVictim) then return end

	local nHealth = pPlayer:Health()
	pPlayer:SetHealth(math.max(nHealth, math.min(nHealth + ATTACK.Damage * ATTACK.HealRatio, pPlayer:GetMaxHealth())))
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

