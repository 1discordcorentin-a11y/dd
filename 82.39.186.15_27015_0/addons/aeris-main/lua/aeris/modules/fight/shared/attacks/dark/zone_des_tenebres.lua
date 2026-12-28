-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/zone_des_tenebres.lua
local ATTACK = {}

ATTACK.ID = "zone_des_tenebres"
ATTACK.Name = "Zone des ténèbres"
ATTACK.Description = "Une zone d'ombre qui ralentit les ennemis qui y entrent ou en sortent"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark3.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Radius = 400
ATTACK.Duration = 8
ATTACK.SlowMin = 0.55
ATTACK.SlowMax = 0.95
ATTACK.SlowOscInterval = 0.08
ATTACK.DebuffDuration = 3
ATTACK.TickInterval = 0.15
ATTACK.Particle = "light_hull_attack_copy"
ATTACK.DebugSkipRadius = true

local function GetGroundPos(vOrigin, pFilter)
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pFilter,
		mask = MASK_SOLID_BRUSHONLY,
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vOrigin
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local vZonePos = GetGroundPos(pPlayer:GetPos(), pPlayer)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(vZonePos)
	entParticle:SetAngles(Angle(0, 0, 0))
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.DarkCast, true, 0.95, math.random(96, 104))
	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.DarkAmbientLoop, true, 0.75, 100)

	local sTimer = "Aeris.Fight:ZoneDesTenebres:" .. entParticle:EntIndex()
	local nEndTime = CurTime() + ATTACK.Duration
	local tDebuffed = {}
	local tSlowBoosts = {}
	local tWasInZone = {}
	local tInitiallyInside = {}
	local bFirstTick = true

	local function StopZone()
		timer.Remove(sTimer)
		if sndLoop then
			Aeris.Fight.StopLoopSound(sndLoop)
		end
		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function ApplyDebuff(pTarget)
		if not IsValid(pTarget) or not pTarget:Alive() then return end

		pTarget:AddDarkZoneEffect(ATTACK.DebuffDuration)
		Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.DarkZoneHit, true, math.Rand(0.7, 0.95), math.random(90, 110))

		if tDebuffed[pTarget] and CurTime() < tDebuffed[pTarget] then return end

		if tSlowBoosts[pTarget] then
			pTarget:RemoveSpeedBoost(tSlowBoosts[pTarget])
			tSlowBoosts[pTarget] = nil
		end

		tDebuffed[pTarget] = CurTime() + ATTACK.DebuffDuration
		tSlowBoosts[pTarget] = pTarget:AddOscillatingSpeed(
			ATTACK.SlowMin,
			ATTACK.SlowMax,
			ATTACK.DebuffDuration,
			ATTACK.SlowOscInterval
		)
	end

	local function TickZone()
		if not IsValid(entParticle) or CurTime() >= nEndTime then
			StopZone()
			return
		end

		local tInZone = {}

		for _, ent in ipairs(ents.FindInSphere(vZonePos, ATTACK.Radius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
			tInZone[ent] = true
		end

		if bFirstTick then
			for pTarget in pairs(tInZone) do
				tInitiallyInside[pTarget] = true
			end

			bFirstTick = false
			tWasInZone = tInZone
			return
		end

		for pTarget in pairs(tInZone) do
			if not tWasInZone[pTarget] and not tInitiallyInside[pTarget] then
				ApplyDebuff(pTarget)
			end
		end

		for pTarget in pairs(tWasInZone) do
			if not tInZone[pTarget] then
				ApplyDebuff(pTarget)
			end
		end

		for pTarget in pairs(tInitiallyInside) do
			if not tInZone[pTarget] then
				tInitiallyInside[pTarget] = nil
			end
		end

		tWasInZone = tInZone
	end

	if Aeris.Fight.Debug then
		pPlayer.AerisFightDebugShapes = {{
			type = "sphere",
			pos = vZonePos,
			radius = ATTACK.Radius,
			duration = ATTACK.Duration,
			color = Aeris.Fight.Debug.GetTypeColor(ATTACK.Type),
		}}
	end

	TickZone()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickZone)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

