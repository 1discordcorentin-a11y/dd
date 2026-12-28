-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/neutral/charge.lua
local ATTACK = {}

ATTACK.ID = "charge"
ATTACK.Name = "Charge"
ATTACK.Description = "Une ruée frontale qui percute les ennemis devant soi"
ATTACK.Type = "neutral"
ATTACK.Icon = "aeris/attacks/normal/normal1.png"
ATTACK.Cooldown = 4
ATTACK.AttackDuration = 1

ATTACK.Damage = 20
ATTACK.ChargeTime = 0.6667
ATTACK.Shot = "front"
ATTACK.Reach = 60
ATTACK.HitRadius = 60
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0033"

ATTACK.CastSound = "aeris/attacks/za/za0033_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0033_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0033_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

