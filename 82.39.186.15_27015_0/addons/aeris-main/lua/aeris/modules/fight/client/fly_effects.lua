-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/fly_effects.lua
local tFly = Aeris.Fight.Config.Fly
local tEffects = tFly.Effects

local TRAIL_MATERIAL = Material("trails/laser")
local TRAIL_STEP = 0.03
local TRAIL_BREAK = 400 ^ 2
local TRAIL_WIDTH_RATIO = 0.25
local TRAIL_MIN_WIDTH = 8
local TRAIL_MAX_WIDTH = 30
local TRAIL_EYE_START = 25
local TRAIL_EYE_FULL = 110
local TRAIL_FADE_SQR = 1200 ^ 2

local WING_SAMPLES = 8
local WING_SYMMETRY = 0.6
local WING_MIN_SPREAD = 5

local DISTANCE_SQR = tEffects.Distance ^ 2
local TICK = 0.06
local BURST_HEIGHT = 110
local BURST_COUNT = 14
local BURST_LIFT = 4
local LANDING_FORCE = 90
local TAKEOFF_FORCE = 150
local PUFF_RISE = 30
local RIPPLE_INTERVAL = 0.24
local MIN_SIZE = 26
local MAX_SIZE = 60
local GROUND_MASK = bit.bor(MASK_PLAYERSOLID_BRUSHONLY, MASK_WATER)

local PUFF = "particle/particle_noisesphere"
local DROP = "effects/splash2"
local DUST_COLOR = Color(222, 208, 180)
local WATER_COLOR = Color(225, 240, 250)
local DROP_GRAVITY = Vector(0, 0, -500)

local colTrail = Color(tEffects.Color.r, tEffects.Color.g, tEffects.Color.b)
local tWings = {}
local tTrails = {}
local oEmitter

local function SumBoneSides(eModel)
	local tSides = {}
	for iSample = 0, WING_SAMPLES - 1 do
		eModel:SetCycle(iSample / WING_SAMPLES)
		eModel:InvalidateBoneCache()
		eModel:SetupBones()
		for iBone = 0, eModel:GetBoneCount() - 1 do
			local mBone = eModel:GetBoneMatrix(iBone)
			local bTail = eModel:GetBoneName(iBone):lower():find("tail", 1, true)
			if mBone and not bTail then
				tSides[iBone] = (tSides[iBone] or 0) + mBone:GetTranslation().y / WING_SAMPLES
			end
		end
	end

	return tSides
end

local function FindWings(sModel, iSequence)
	local eModel = ClientsideModel(sModel)
	if not IsValid(eModel) then return {} end

	eModel:SetNoDraw(true)
	eModel:SetPos(vector_origin)
	eModel:SetAngles(angle_zero)
	eModel:ResetSequence(iSequence)
	local tSides = SumBoneSides(eModel)
	eModel:Remove()

	local iLeft, iRight = table.GetWinningKey(tSides)
	for iBone, flSide in pairs(tSides) do
		if not iRight or flSide < tSides[iRight] then iRight = iBone end
	end
	if not iLeft then return {} end

	local flLeft, flRight = tSides[iLeft], -tSides[iRight]
	local bSymmetric = math.min(flLeft, flRight) > math.max(flLeft, flRight) * WING_SYMMETRY
	if not bSymmetric or flLeft < WING_MIN_SPREAD then return {} end

	return {iLeft, iRight}
end

function Aeris.Fight:GetWingBones(pPlayer)
	local sModel = pPlayer:GetModel()
	tWings[sModel] = tWings[sModel] or FindWings(sModel, pPlayer:GetSequence())

	return tWings[sModel]
end

local function GetSize(pPlayer)
	return math.Clamp(pPlayer:GetModelRadius() * pPlayer:GetModelScale() / 2, MIN_SIZE, MAX_SIZE)
end

local function AddPoint(tTrail, vPos, flStrength)
	local iCount, flNow = #tTrail, CurTime()
	local tLast, tPrevious = tTrail[iCount], tTrail[iCount - 1]
	if tLast and tLast.pos:DistToSqr(vPos) > TRAIL_BREAK then
		table.Empty(tTrail)
		iCount, tPrevious = 0, nil
	end

	if tPrevious and flNow - tPrevious.time < TRAIL_STEP then iCount = iCount - 1 end
	tTrail[iCount + 1] = {pos = vPos, time = flNow, strength = flStrength}
end

local function GetTrails(pPlayer, tBones)
	local tPlayerTrails = tTrails[pPlayer]
	if tPlayerTrails and tPlayerTrails.bones == tBones then return tPlayerTrails end

	local flWidth = math.Clamp(GetSize(pPlayer) * 2 * TRAIL_WIDTH_RATIO, TRAIL_MIN_WIDTH, TRAIL_MAX_WIDTH)
	local vMins, vMaxs = pPlayer:GetModelRenderBounds()
	tPlayerTrails = {
		bones = tBones,
		width = tBones[1] and flWidth or flWidth * 2,
		center = vector_up * (vMins.z + vMaxs.z) / 2 * pPlayer:GetModelScale(),
		frame = 0
	}
	for iTrail = 1, math.max(#tBones, 1) do
		tPlayerTrails[iTrail] = {}
	end
	tTrails[pPlayer] = tPlayerTrails

	return tPlayerTrails
end

hook.Add("PostPlayerDraw", "aeris/fight/fly-trails", function(pPlayer)
	if not pPlayer:GetIsFlying() or not Aeris.Fight:HasFlyEffects() then return end
	if EyePos():DistToSqr(pPlayer:GetPos()) > DISTANCE_SQR then return end

	local flSpeed = pPlayer:GetVelocity():Length()
	local flRange = tEffects.TrailFull - tEffects.TrailStart
	local flStrength = math.Clamp((flSpeed - tEffects.TrailStart) / flRange, 0, 1)
	if flStrength == 0 then return end

	local tBones = Aeris.Fight:GetWingBones(pPlayer)
	local tPlayerTrails = GetTrails(pPlayer, tBones)
	if tPlayerTrails.frame == FrameNumber() then return end

	tPlayerTrails.frame = FrameNumber()
	for iTrail, tTrail in ipairs(tPlayerTrails) do
		local mBone = tBones[iTrail] and pPlayer:GetBoneMatrix(tBones[iTrail])
		AddPoint(tTrail, mBone and mBone:GetTranslation() or pPlayer:GetPos() + tPlayerTrails.center, flStrength)
	end
end)

local function GetEyeFade(vEye, vPos)
	return math.Clamp((vEye:Distance(vPos) - TRAIL_EYE_START) / (TRAIL_EYE_FULL - TRAIL_EYE_START), 0, 1)
end

local function DrawTrail(tTrail, flWidth, vEye)
	local flNow = CurTime()
	while tTrail[1] and flNow - tTrail[1].time > tEffects.TrailTime do
		table.remove(tTrail, 1)
	end

	local iCount = #tTrail
	if iCount < 2 then return iCount > 0 end

	local bClose = vEye:DistToSqr(tTrail[iCount].pos) < TRAIL_FADE_SQR
	render.StartBeam(iCount)
	for iPoint, tPoint in ipairs(tTrail) do
		local flLife = 1 - (flNow - tPoint.time) / tEffects.TrailTime
		local flNear = bClose and GetEyeFade(vEye, tPoint.pos) or 1
		colTrail.a = tEffects.TrailAlpha * tPoint.strength * flLife * flNear
		render.AddBeam(tPoint.pos, flWidth * (0.3 + 0.7 * flLife), iPoint / iCount, colTrail)
	end
	render.EndBeam()

	return true
end

hook.Add("PostDrawTranslucentRenderables", "aeris/fight/fly-trails", function(_, bSkybox)
	if bSkybox or next(tTrails) == nil then return end

	local vEye = EyePos()
	render.SetMaterial(TRAIL_MATERIAL)
	for pPlayer, tPlayerTrails in pairs(tTrails) do
		local bAlive = false
		for _, tTrail in ipairs(tPlayerTrails) do
			bAlive = DrawTrail(tTrail, tPlayerTrails.width, vEye) or bAlive
		end
		if not bAlive then tTrails[pPlayer] = nil end
	end
end)

local function AddParticle(sMaterial, vPos, vVelocity, colParticle, flSize)
	if not IsValid(oEmitter) then oEmitter = ParticleEmitter(vPos) end

	oEmitter:SetPos(vPos)
	local oParticle = oEmitter:Add(sMaterial, vPos)
	if not oParticle then return end

	oParticle:SetVelocity(vVelocity)
	oParticle:SetDieTime(math.Rand(0.6, 1))
	oParticle:SetStartAlpha(160)
	oParticle:SetEndAlpha(0)
	oParticle:SetStartSize(flSize * 0.3)
	oParticle:SetEndSize(flSize)
	oParticle:SetRoll(math.Rand(0, 360))
	oParticle:SetRollDelta(math.Rand(-1, 1))
	oParticle:SetAirResistance(120)
	oParticle:SetColor(colParticle.r, colParticle.g, colParticle.b)

	return oParticle
end

local function AddDrop(vPos, vVelocity, flSize)
	local oDrop = AddParticle(DROP, vPos, vVelocity, WATER_COLOR, flSize)
	if not oDrop then return end

	oDrop:SetGravity(DROP_GRAVITY)
	oDrop:SetStartAlpha(220)
	oDrop:SetAirResistance(20)
end

local function TraceGround(pPlayer, flHeight)
	local vPos = pPlayer:GetPos()
	local trGround = util.TraceLine({
		start = vPos + vector_up * BURST_LIFT,
		endpos = vPos - vector_up * flHeight,
		mask = GROUND_MASK,
		filter = pPlayer
	})
	if not trGround.Hit or trGround.StartSolid or trGround.HitSky then return end

	local iContents = util.PointContents(trGround.HitPos - vector_up)

	return trGround.HitPos + trGround.HitNormal, bit.band(iContents, MASK_WATER) ~= 0
end

local function PlayBurst(pPlayer, flForce)
	local vGround, bWater = TraceGround(pPlayer, BURST_HEIGHT)
	if not vGround then return end

	local flSize = GetSize(pPlayer)
	for iPuff = 1, BURST_COUNT do
		local flTurn = iPuff / BURST_COUNT * math.pi * 2
		local vOut = Vector(math.cos(flTurn), math.sin(flTurn), 0)
		local vStart = vGround + vOut * flSize * 0.4 + vector_up * flSize * 0.2
		local vPuff = vOut * (flForce + flSize) + vector_up * PUFF_RISE
		AddParticle(PUFF, vStart, vPuff, bWater and WATER_COLOR or DUST_COLOR, flSize)
		if bWater then AddDrop(vStart, vOut * flForce + vector_up * flForce, flSize * 0.3) end
	end
end

local function PlayRipple(pPlayer, vGround, flSize)
	if (pPlayer.AerisFlyNextRipple or 0) > CurTime() then return end

	pPlayer.AerisFlyNextRipple = CurTime() + RIPPLE_INTERVAL
	local oRipple = EffectData()
	oRipple:SetOrigin(vGround)
	oRipple:SetScale(flSize / 4)
	util.Effect("waterripple", oRipple)
end

local function PlaySkim(pPlayer)
	local vVelocity = pPlayer:GetVelocity()
	local flSpeed = vVelocity:Length2D()
	if flSpeed < tEffects.SkimSpeed then return end

	local vGround, bWater = TraceGround(pPlayer, tEffects.SkimHeight)
	if not vGround then return end

	local flSize = GetSize(pPlayer)
	local vSide = vVelocity:GetNormalized():Cross(vector_up)
	for iSide = -1, 1, 2 do
		local vStart = vGround + vSide * iSide * flSize * math.Rand(0.2, 0.6)
		local vOut = vSide * iSide * math.Rand(40, 90) + vVelocity * 0.25 + vector_up * PUFF_RISE
		AddParticle(PUFF, vStart, vOut, bWater and WATER_COLOR or DUST_COLOR, flSize * 0.8)
		if bWater then AddDrop(vStart, vOut + vector_up * math.Rand(80, 180), flSize * 0.25) end
	end
	if bWater then PlayRipple(pPlayer, vGround, flSize) end
end

local function UpdatePlayer(pPlayer, vEye)
	if pPlayer:IsDormant() or pPlayer:GetNoDraw() or vEye:DistToSqr(pPlayer:GetPos()) > DISTANCE_SQR then
		pPlayer.AerisFlySeen = nil
		return
	end

	local bFlying, bSeen = pPlayer:GetIsFlying(), pPlayer.AerisFlySeen
	pPlayer.AerisFlySeen = bFlying
	if bSeen ~= nil and bSeen ~= bFlying then
		PlayBurst(pPlayer, bFlying and TAKEOFF_FORCE or LANDING_FORCE)
	elseif bFlying then
		PlaySkim(pPlayer)
	end
end

timer.Create("aeris/fight/fly-effects", TICK, 0, function()
	if not Aeris.Fight:HasFlyEffects() then return end

	local vEye = EyePos()
	for _, pPlayer in player.Iterator() do
		UpdatePlayer(pPlayer, vEye)
	end
end)

