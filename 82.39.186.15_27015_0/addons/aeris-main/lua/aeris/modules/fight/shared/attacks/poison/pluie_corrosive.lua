-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/pluie_corrosive.lua
local ATTACK = {}

ATTACK.ID = "pluie_corrosive"
ATTACK.Name = "Multitoxik"
ATTACK.Description = "Une pluie corrosive qui suit l'ennemi ciblé, le blesse et le ralentit"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/poison/poison2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 10
ATTACK.ResidueDamage = 15 / 3
ATTACK.Radius = 128
ATTACK.Duration = 8
ATTACK.ResidueTicks = 3
ATTACK.TickInterval = 1
ATTACK.SlowMultiplier = 0.85
ATTACK.FollowSpeed = 120
ATTACK.Distance = 600
ATTACK.TargetTraceSize = 40
ATTACK.Entity = "pluie_corrosive"

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance, ATTACK.TargetTraceSize)
end

local function GetGroundPos(vPos, tFilter)
	local tTrace = util.TraceLine({
		start = vPos + Vector(0, 0, 50),
		endpos = vPos - Vector(0, 0, 500),
		filter = tFilter,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tTrace.Hit then
		return tTrace.HitPos + Vector(0, 0, 10)
	end

	return vPos
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local pTarget = GetAimedTarget(pPlayer)
	if not IsValid(pTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	pPlayer:Stun(0.5)

	timer.Simple(0.2, function()
		if not IsValid(pPlayer) or not IsValid(pTarget) or not pTarget:Alive() then return end

		local tFilter = {pPlayer, pTarget}
		local ent = ents.Create(ATTACK.Entity)
		if not IsValid(ent) then return end

		ent.AerisAttackType = ATTACK.Type
		ent:SetOwner(pPlayer)
		ent.TargetPlayer = pTarget
		ent.Damage = ATTACK.Damage
		ent.ResidueDamage = ATTACK.ResidueDamage
		ent.Radius = ATTACK.Radius
		ent.Duration = ATTACK.Duration
		ent.ResidueTicks = ATTACK.ResidueTicks
		ent.DamageInterval = ATTACK.TickInterval
		ent.SlowMultiplier = ATTACK.SlowMultiplier
		ent.FollowSpeed = ATTACK.FollowSpeed
		ent:SetPos(GetGroundPos(pTarget:GetPos(), tFilter))
		ent:SetAngles(Angle(0, 0, 0))
		ent:Spawn()
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("PluieCorrosive", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

