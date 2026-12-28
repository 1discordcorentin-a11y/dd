-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ground/boule_de_boue.lua
local ATTACK = {}

ATTACK.ID = "boule_de_boue"
ATTACK.Name = "Tir de Boue"
ATTACK.Description = "Une boule de boue qui blesse et ralentit la cible touchée"
ATTACK.Type = "ground"
ATTACK.Icon = "aeris/attacks/ground/ground3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 38
ATTACK.Duration = 3
ATTACK.Slow = 0.5
ATTACK.Distance = 150
ATTACK.OverlayDuration = 3
ATTACK.Particle = "izox_deiton_protection"

PrecacheParticleSystem(ATTACK.Particle)

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	pPlayer:ViewPunch(1, 0.4)
	pPlayer:Velocity(Vector(0, 0, 250) - pPlayer:GetForward() * 200)
	pPlayer:EmitSound("aeris/combat/arlong/throw_bubble.wav", 100, 100)

	local bubble = ents.Create("arlong_bubble_throw")
	if not IsValid(bubble) then return end
	bubble.AerisAttackType = ATTACK.Type

	bubble:SetOwner(pPlayer)
	bubble:SetPos(pPlayer:GetShootPos() + pPlayer:GetForward() * 30)
	bubble:SetAngles(pPlayer:GetAngles())
	bubble:SetParticle(ATTACK.Particle)
	bubble.Damage = ATTACK.Damage
	bubble.BubbleDuration = ATTACK.Duration
	bubble.Slow = ATTACK.Slow
	bubble.OverlayDuration = ATTACK.OverlayDuration
	bubble:Spawn()
	bubble:Activate()

	timer.Simple(1.5, function()
		if IsValid(bubble) then
			bubble:Remove()
		end
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

