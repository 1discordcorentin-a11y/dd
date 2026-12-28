-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ghost/eclosion.lua
local ATTACK = {}

ATTACK.ID = "eclosion"
ATTACK.Name = "Éclosion"
ATTACK.Description = "Une zone fantôme qui ralentit fortement les ennemis à l'intérieur"
ATTACK.Type = "ghost"
ATTACK.Icon = "aeris/attacks/ghost/ghost4.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Radius = 250
ATTACK.Duration = 8
ATTACK.SlowMin = 0.2
ATTACK.SlowMax = 0.5
ATTACK.SlowOscInterval = 0.08
ATTACK.DebuffDuration = 3
ATTACK.TickInterval = 0.15
ATTACK.Particle = "[0]_mugen_eclosion_add"
ATTACK.DebugSkipRadius = true

local function GetGroundPos(vOrigin, pFilter)
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pFilter,
		mask = MASK_SOLID_BRUSHONLY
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

	local sndZone = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.GhostAmbient, true, 0.75, 100)
	local sTimer = "Aeris.Fight:Eclosion:" .. entParticle:EntIndex()
	local nEndTime = CurTime() + ATTACK.Duration
	local tDebuffed = {}
	local tSlowBoosts = {}
	local tWasInZone = {}

	local function ClearDebuff(pTarget)
		if not IsValid(pTarget) then
			tDebuffed[pTarget] = nil
			tSlowBoosts[pTarget] = nil
			return
		end

		pTarget:RemoveDarkZoneEffect()

		if tSlowBoosts[pTarget] then
			pTarget:RemoveSpeedBoost(tSlowBoosts[pTarget])
			tSlowBoosts[pTarget] = nil
		end

		tDebuffed[pTarget] = nil
	end

	local function StopZone()
		timer.Remove(sTimer)
		Aeris.Fight.StopLoopSound(sndZone)

		local tToClear = {}
		for pTarget in pairs(tDebuffed) do
			tToClear[pTarget] = true
		end
		for pTarget in pairs(tSlowBoosts) do
			tToClear[pTarget] = true
		end
		for pTarget in pairs(tToClear) do
			ClearDebuff(pTarget)
		end

		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function ApplyDebuff(pTarget)
		if not IsValid(pTarget) or not pTarget:Alive() then return end

		local nRemaining = math.max(nEndTime - CurTime(), 0.1)

		pTarget:AddDarkZoneEffect(nRemaining)

		if tDebuffed[pTarget] and CurTime() < tDebuffed[pTarget] then return end

		if tSlowBoosts[pTarget] then
			pTarget:RemoveSpeedBoost(tSlowBoosts[pTarget])
			tSlowBoosts[pTarget] = nil
		end

		tDebuffed[pTarget] = nEndTime
		tSlowBoosts[pTarget] = pTarget:AddOscillatingSpeed(
			ATTACK.SlowMin,
			ATTACK.SlowMax,
			nRemaining,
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

		for pTarget in pairs(tInZone) do
			if not tWasInZone[pTarget] then
				ApplyDebuff(pTarget)
			end
		end

		for pTarget in pairs(tWasInZone) do
			if not tInZone[pTarget] then
				ClearDebuff(pTarget)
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
			color = Aeris.Fight.Debug.GetTypeColor(ATTACK.Type)
		}}
	end

	TickZone()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickZone)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

