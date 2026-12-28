-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/tranch_herbe.lua
local ATTACK = {}

ATTACK.ID = "tranch_herbe"
ATTACK.Name = "Tranch'Herbe"
ATTACK.Description = "Une volée de feuilles tranchantes qui blesse les ennemis devant soi"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass2.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 28
ATTACK.ChargeTime = 1.133
ATTACK.Shot = "beam"
ATTACK.Range = 250
ATTACK.Speed = 1170
ATTACK.HitRadius = 59
ATTACK.BeamTime = 0.8
ATTACK.ZaParticle = "za0075"

ATTACK.CastSound = "aeris/attacks/za/za0075_cast.wav"
ATTACK.HitSound = "aeris/attacks/za/za0075_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

