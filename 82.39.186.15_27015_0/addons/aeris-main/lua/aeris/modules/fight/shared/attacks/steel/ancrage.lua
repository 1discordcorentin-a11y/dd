-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/steel/ancrage.lua
local ATTACK = {}

ATTACK.ID = "ancrage"
ATTACK.Name = "Ancrage"
ATTACK.Description = "Une ancre magnétique qui blesse et étourdit l'ennemi ciblé s'il reste à portée"
ATTACK.Type = "steel"
ATTACK.Icon = "aeris/attacks/steel/steel3.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Distance = 600
ATTACK.Delay = 2
ATTACK.Radius = 400
ATTACK.Stun = 2.5
ATTACK.Damage = 38
ATTACK.TargetTraceSize = 40

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance, ATTACK.TargetTraceSize)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local pTarget = GetAimedTarget(pPlayer)
	if not IsValid(pTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	timer.Simple(0.5, function()
		if not IsValid(pPlayer) or not IsValid(pTarget) or not pTarget:Alive() then return end

		Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.SteelCast, true, 0.8, math.random(96, 104))
		Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.SteelHit, true, 0.85, math.random(96, 104))

		local ent = ents.Create("dial_anchor")
		if not IsValid(ent) then return end

		ent.AerisAttackType = ATTACK.Type
		ent:SetOwner(pPlayer)
		ent.Target1 = pPlayer
		ent.Target2 = pTarget
		ent.Delay = ATTACK.Delay
		ent.Radius = ATTACK.Radius
		ent.Stun = ATTACK.Stun
		ent.Damage = ATTACK.Damage
		ent:Spawn()
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("Ancrage", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

