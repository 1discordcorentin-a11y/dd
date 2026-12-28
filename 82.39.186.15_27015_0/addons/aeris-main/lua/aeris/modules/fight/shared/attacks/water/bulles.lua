-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/water/bulles.lua
local ATTACK = {}

ATTACK.ID = "bulles"
ATTACK.Name = "Bulles d'O"
ATTACK.Description = "Un souffle de bulles qui blessent les ennemis touchés"
ATTACK.Type = "water"
ATTACK.Icon = "aeris/attacks/water/water1.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 6
ATTACK.ChargeTime = 1.13
ATTACK.Shot = "beam"
ATTACK.Range = 550
ATTACK.Speed = 441
ATTACK.HitRadius = 28
ATTACK.BeamTime = 1.5
ATTACK.HitInterval = 0.3
ATTACK.ZaParticle = "za0061"

ATTACK.CastSound = "aeris/attacks/za/za0061_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0061_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0061_hit.wav"

ATTACK.OverlayDuration = 3

ATTACK.OnHit = function(_, eVictim)
	eVictim:AddWaterOverlay(ATTACK.OverlayDuration)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

