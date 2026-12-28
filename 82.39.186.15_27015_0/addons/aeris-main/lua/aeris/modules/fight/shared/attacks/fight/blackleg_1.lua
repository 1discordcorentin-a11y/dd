-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/blackleg_1.lua
local ATTACK = {}
local Blackleg = Aeris.Fight.Blackleg

ATTACK.ID = "blackleg_1"
ATTACK.Name = "Mach Punch"
ATTACK.Description = "Un coup de poing éclair qui envoie l'ennemi vers l'arrière"
ATTACK.Type = "fight"
ATTACK.Icon = "aeris/attacks/fight/fight1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 0.28

ATTACK.Damage = 54
ATTACK.ChargeTime = 0.28
ATTACK.Shot = "front"
ATTACK.Reach = 60
ATTACK.HitRadius = 70
ATTACK.HitDelay = 0.05
ATTACK.LungeSpeed = 1000
ATTACK.Animation = "attack_fist"
ATTACK.ZaParticle = "za0183"

ATTACK.CastSound = "aeris/attacks/za/za0183_cast.wav"
ATTACK.HitSound = "aeris/attacks/za/za0183_hit.wav"

ATTACK.Knockback = 400
ATTACK.KnockbackUp = 250

ATTACK.OnHit = function(pPlayer, eVictim)
	Blackleg.ClearStunnedEye(eVictim)
	Blackleg.ApplySpinBlowoff(eVictim, pPlayer, ATTACK.Knockback, ATTACK.KnockbackUp)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end

	Aeris.ZaFx.Cast(pPlayer, ATTACK)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

