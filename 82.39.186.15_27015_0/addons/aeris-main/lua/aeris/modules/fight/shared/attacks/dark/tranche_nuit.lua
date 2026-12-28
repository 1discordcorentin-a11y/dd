-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/tranche_nuit.lua
local ATTACK = {}

ATTACK.ID = "tranche_nuit"
ATTACK.Name = "Tranche-Nuit"
ATTACK.Description = "Un coup de lame des ténèbres devant soi"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 0.55

ATTACK.Damage = 43
ATTACK.ChargeTime = 0.6667
ATTACK.Shot = "front"
ATTACK.Range = 60
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.LungeSpeed = 900
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0400"

ATTACK.CastSound = "aeris/attacks/za/za0400_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0400_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0400_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

