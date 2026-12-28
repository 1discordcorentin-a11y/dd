-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/noeud_herbe.lua
local ATTACK = {}

ATTACK.ID = "noeud_herbe"
ATTACK.Name = "Noeud Herbe"
ATTACK.Description = "Un nœud d'herbe qui immobilise et blesse l'ennemi ciblé"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass2.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 20
ATTACK.Stun = 0.5
ATTACK.Distance = 650
ATTACK.TargetTraceSize = 40
ATTACK.SpawnRadiusMin = 40
ATTACK.SpawnRadiusMax = 90
ATTACK.SpawnAttempts = 12
ATTACK.ModelScale = 0.5
ATTACK.ScaleDuration = 0.4
ATTACK.DescaleDuration = 0.2
ATTACK.LifeTime = 0.6
ATTACK.ParticleEarlyRemove = 1.5
ATTACK.Model = "models/aeris/combat/noeud_herbe/noeud_herbe.mdl"
ATTACK.GroundParticle = "[4]_grass_around_add_copy"
ATTACK.HitParticle = "nui_lifefiber_bomb_helpers_2_copy"

local HULL_MINS = Vector(-12, -12, 0)
local HULL_MAXS = Vector(12, 12, 24)

util.PrecacheModel(ATTACK.Model)
PrecacheParticleSystem(ATTACK.GroundParticle)
PrecacheParticleSystem(ATTACK.HitParticle)

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance, ATTACK.TargetTraceSize)
end

local function GetGroundPos(vPos, tFilter)
	local tDown = util.TraceLine({
		start = vPos + Vector(0, 0, 50),
		endpos = vPos - Vector(0, 0, 250),
		filter = tFilter,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tDown.Hit then
		return tDown.HitPos
	end
end

local function IsSpotFree(vGround, tFilter)
	local tHull = util.TraceHull({
		start = vGround + Vector(0, 0, 2),
		endpos = vGround + Vector(0, 0, 2),
		mins = HULL_MINS,
		maxs = HULL_MAXS,
		filter = tFilter,
		mask = MASK_SOLID
	})

	return not tHull.Hit
end

local function FindFreeSpotAround(pTarget, pAttacker)
	local vCenter = pTarget:GetPos()
	local tFilter = {pTarget, pAttacker}

	for _ = 1, ATTACK.SpawnAttempts do
		local nAng = math.Rand(0, math.pi * 2)
		local nRadius = math.Rand(ATTACK.SpawnRadiusMin, ATTACK.SpawnRadiusMax)
		local vCandidate = vCenter + Vector(math.cos(nAng) * nRadius, math.sin(nAng) * nRadius, 0)
		local vGround = GetGroundPos(vCandidate, tFilter)
		if not vGround then continue end
		if not IsSpotFree(vGround, tFilter) then continue end

		return vGround
	end

	local vFallback = GetGroundPos(vCenter + pAttacker:GetRight() * ATTACK.SpawnRadiusMin, tFilter)
	if vFallback and IsSpotFree(vFallback, tFilter) then
		return vFallback
	end

	return GetGroundPos(vCenter, tFilter) or vCenter
end

local function SpawnGroundParticle(pPlayer, vPos)
	local entFX = ents.Create("heal_entity")
	if not IsValid(entFX) then return end

	entFX.AerisAttackType = ATTACK.Type
	entFX:SetOwner(pPlayer)
	entFX:SetPos(vPos)
	entFX:SetAngles(angle_zero)
	entFX:SetParticle(ATTACK.GroundParticle)
	entFX:Spawn()

	return entFX
end

local function DescaleAndRemove(entKnot)
	if not IsValid(entKnot) then return end

	entKnot:SetModelScale(0, ATTACK.DescaleDuration)
	SafeRemoveEntityDelayed(entKnot, ATTACK.DescaleDuration)
end

local function ApplyHit(pPlayer, pTarget, entKnot)
	if not IsValid(pPlayer) or not IsValid(pTarget) or not pTarget:Alive() then return end
	if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(pTarget) then return end

	ParticleEffect(ATTACK.HitParticle, pTarget:WorldSpaceCenter(), angle_zero, pTarget)

	local dmg = DamageInfo()
	dmg:SetDamage(ATTACK.Damage)
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(IsValid(entKnot) and entKnot or pPlayer)
	dmg:SetDamageType(DAMAGE_ORANGE)
	dmg:SetDamagePosition(pTarget:GetPos())
	pTarget:TakeDamageInfo(dmg)
	pTarget:Stun(ATTACK.Stun, true)

	Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.MeleeHit, true, math.Rand(0.75, 1), math.random(90, 110))
end

local function SpawnKnot(pPlayer, pTarget, vPos)
	local entKnot = ents.Create("prop_dynamic")
	if not IsValid(entKnot) then return end

	entKnot.AerisAttackType = ATTACK.Type
	entKnot:SetModel(ATTACK.Model)
	entKnot:SetOwner(pPlayer)
	entKnot:SetPos(vPos)
	entKnot:SetAngles(Angle(0, math.Rand(0, 360), 0))
	entKnot:Spawn()
	entKnot:Activate()
	entKnot:SetSolid(SOLID_NONE)
	entKnot:SetMoveType(MOVETYPE_NONE)
	entKnot:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	entKnot:DrawShadow(false)
	entKnot:SetModelScale(0, 0)
	entKnot:SetModelScale(ATTACK.ModelScale, ATTACK.ScaleDuration)

	local entFX = SpawnGroundParticle(pPlayer, vPos)

	timer.Simple(ATTACK.ScaleDuration, function()
		if not IsValid(entKnot) then
			if IsValid(entFX) then
				entFX:Remove()
			end

			return
		end

		if not IsValid(pPlayer) or not pPlayer:Alive() then
			if IsValid(entFX) then
				entFX:Remove()
			end
			DescaleAndRemove(entKnot)

			return
		end

		if IsValid(pTarget) and pTarget:Alive() then
			ApplyHit(pPlayer, pTarget, entKnot)
		end

		local nParticleDelay = math.max(ATTACK.LifeTime - ATTACK.ParticleEarlyRemove, 0)
		timer.Simple(nParticleDelay, function()
			if IsValid(entFX) then
				entFX:Remove()
			end
		end)

		timer.Simple(ATTACK.LifeTime, function()
			DescaleAndRemove(entKnot)
		end)
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local pTarget = GetAimedTarget(pPlayer)
	if not IsValid(pTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local vPos = FindFreeSpotAround(pTarget, pPlayer)
	Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.PlantCastB, true, 0.95, math.random(96, 104))
	SpawnKnot(pPlayer, pTarget, vPos)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("NoeudHerbe", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

