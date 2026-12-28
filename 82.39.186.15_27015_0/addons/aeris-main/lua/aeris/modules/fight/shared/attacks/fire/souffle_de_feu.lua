-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/souffle_de_feu.lua
local ATTACK = {}

ATTACK.ID = "souffle_de_feu"
ATTACK.Name = "Lance-Flammes"
ATTACK.Description = "Un souffle de flammes qui blesse en continu les ennemis devant soi"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 9
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "beam"
ATTACK.Range = 400
ATTACK.Speed = 531
ATTACK.HitRadius = 39
ATTACK.BeamTime = 1.3
ATTACK.HitInterval = 0.325
ATTACK.ZaParticle = "za0053"

ATTACK.CastSound = "aeris/attacks/za/za0053_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0053_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0053_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

