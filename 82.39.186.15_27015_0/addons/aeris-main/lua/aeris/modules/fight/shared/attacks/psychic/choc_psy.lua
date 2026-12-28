-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/psychic/choc_psy.lua
local ATTACK = {}

ATTACK.ID = "choc_psy"
ATTACK.Name = "Choc Psy"
ATTACK.Description = "Matérialise des ondes psychiques qui frappent la cible"
ATTACK.Type = "psychic"
ATTACK.Icon = "aeris/attacks/psychic/psychic4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 48
ATTACK.ChargeTime = 1.3
ATTACK.Shot = "target"
ATTACK.Range = 700
ATTACK.HitRadius = 80
ATTACK.HitDelay = 0.1
ATTACK.ZaParticle = "za0473"

ATTACK.CastSound = "aeris/attacks/za/za0473_cast.wav"
ATTACK.LaunchSound = "aeris/attacks/za/za0473_launch.wav"
ATTACK.HitSound = "aeris/attacks/za/za0473_hit.wav"

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

