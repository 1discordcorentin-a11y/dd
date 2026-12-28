-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/neutral/zone.lua
local ATTACK = {}

ATTACK.ID = "zone"
ATTACK.Name = "Mégaphone"
ATTACK.Description = "Un cri dont les ondes blessent les ennemis devant soi"
ATTACK.Type = "neutral"
ATTACK.Icon = "aeris/attacks/normal/normal3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 30
ATTACK.ChargeTime = 1.133
ATTACK.Shot = "beam"
ATTACK.Range = 230
ATTACK.Speed = 195
ATTACK.HitRadius = 71
ATTACK.BeamTime = 1.6
ATTACK.ZaParticle = "za0304"

ATTACK.CastSound = "aeris/attacks/za/za0304_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0304_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0304_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

