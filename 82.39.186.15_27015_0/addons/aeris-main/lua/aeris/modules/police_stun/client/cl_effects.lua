-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police_stun/client/cl_effects.lua
local CFG = Aeris.PoliceStun.Config

local MAX_DISTANCE = 2500 * 2500
local BOLT_SEGMENTS = 7
local BODY_BOLTS = 5
local BODY_BOLT_MAX = 45
local FLICKER_RATE = 22

local CAGE_TIME = 1.6
local CAGE_BARS = 7
local CAGE_SEGMENTS = 6
local CAGE_MARGIN = 14
local CAGE_SPIN = 70

local BURST_BOLTS = 9
local LOOP_LEVEL = 65
local LOOP_FADE = 0.3

local SHAKE_LOCKED = 1.1
local SHAKE_LIGHT = 0.35

local MAT_CORE = Material("trails/laser")
local MAT_GLOW = Material("sprites/light_glow02_add")
local COLOR_CORE = Color(255, 252, 220)
local COLOR_GLOW = Color(255, 196, 30)

local eBallModel
local tLoops = {}

function Aeris.PoliceStun.DrawBall(vPos, aBall, flScale)
	if not IsValid(eBallModel) then
		eBallModel = ClientsideModel(CFG.Model, RENDERGROUP_OPAQUE)
		eBallModel:SetNoDraw(true)
	end

	eBallModel:SetPos(vPos)
	eBallModel:SetAngles(aBall)
	eBallModel:SetModelScale(flScale)
	eBallModel:SetupBones()
	eBallModel:DrawModel()
end

local function drawPath(tPoints, flWidth, cPath)
	render.StartBeam(#tPoints)
	for i, vPoint in ipairs(tPoints) do
		render.AddBeam(vPoint, flWidth, i / #tPoints, cPath)
	end
	render.EndBeam()
end

function Aeris.PoliceStun.DrawBolt(vFrom, vTo, flWidth, flJitter)
	local flSpread = vFrom:Distance(vTo) * flJitter
	local tPoints = {vFrom}

	for i = 1, BOLT_SEGMENTS - 1 do
		tPoints[i + 1] = LerpVector(i / BOLT_SEGMENTS, vFrom, vTo) + VectorRand() * flSpread
	end
	tPoints[BOLT_SEGMENTS + 1] = vTo

	render.SetMaterial(MAT_CORE)
	drawPath(tPoints, flWidth * 3, COLOR_GLOW)
	drawPath(tPoints, flWidth, COLOR_CORE)
end

function Aeris.PoliceStun.DrawBurst(vCenter, flProgress)
	local flRadius = CFG.ImpactRadius * math.ease.OutCubic(flProgress)
	local flFade = 1 - flProgress

	for i = 1, BURST_BOLTS do
		local flAngle = i / BURST_BOLTS * math.pi * 2 + math.Rand(-0.2, 0.2)
		local vTip = vCenter + Vector(math.cos(flAngle) * flRadius, math.sin(flAngle) * flRadius, math.Rand(0, 12))
		Aeris.PoliceStun.DrawBolt(vCenter, vTip, 4 * flFade, 0.14)
	end

	render.SetMaterial(MAT_GLOW)
	render.DrawSprite(vCenter, 260 * flFade, 260 * flFade, COLOR_GLOW)
end

local function drawCage(ply, flElapsed)
	local vMins, vMaxs = ply:GetModelRenderBounds()
	local flScale = ply:GetModelScale()
	local flRadius = math.max(vMaxs.x - vMins.x, vMaxs.y - vMins.y) * flScale / 4 + CAGE_MARGIN
	local flHeight = (vMaxs.z - math.max(vMins.z, 0)) * flScale + CAGE_MARGIN
	local flFade = 1 - math.ease.InCubic(flElapsed / CAGE_TIME)
	local vBase = ply:GetPos()

	for i = 1, CAGE_BARS do
		local flAngle = math.rad(i / CAGE_BARS * 360 + flElapsed * CAGE_SPIN)
		local vSide = Vector(math.cos(flAngle), math.sin(flAngle), 0)
		local vPrevious = vBase + vSide * flRadius

		for iSegment = 1, CAGE_SEGMENTS do
			local flAt = iSegment / CAGE_SEGMENTS
			local vPoint = vBase + vSide * flRadius * math.sqrt(1 - flAt * flAt) + Vector(0, 0, flHeight * flAt)
			Aeris.PoliceStun.DrawBolt(vPrevious, vPoint, 2.4 * flFade, 0.1)
			vPrevious = vPoint
		end
	end
end

local function pickBodyPoint(ply)
	local mBone = ply:GetBoneMatrix(math.random(0, ply:GetBoneCount() - 1))

	return mBone and mBone:GetTranslation() or ply:WorldSpaceCenter()
end

local function refreshBodyBolts(ply)
	if (ply.flAerisStunFlicker or 0) > CurTime() then return end
	ply.flAerisStunFlicker = CurTime() + 1 / FLICKER_RATE

	local tBolts = {}
	for i = 1, BODY_BOLTS do
		local vFrom, vTo = pickBodyPoint(ply), pickBodyPoint(ply)
		local vDelta = vTo - vFrom
		local flLength = math.min(vDelta:Length(), BODY_BOLT_MAX)
		tBolts[i] = {from = vFrom - ply:GetPos(), to = vFrom + vDelta:GetNormalized() * flLength - ply:GetPos()}
	end
	ply.tAerisStunBolts = tBolts
end

local function drawBody(ply)
	refreshBodyBolts(ply)

	local bLocked = Aeris.PoliceStun.IsLocked(ply)
	for i, tBolt in ipairs(ply.tAerisStunBolts) do
		if not bLocked and i % 2 == 0 then continue end

		Aeris.PoliceStun.DrawBolt(ply:GetPos() + tBolt.from, ply:GetPos() + tBolt.to, bLocked and 2 or 1.3, 0.2)
	end
end

hook.Add("PostDrawTranslucentRenderables", "aeris/police-stun/body", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	for _, ply in player.Iterator() do
		if not Aeris.PoliceStun.IsParalyzed(ply) or ply:IsDormant() then continue end
		if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then continue end
		if ply:GetPos():DistToSqr(EyePos()) > MAX_DISTANCE then continue end

		drawBody(ply)

		local flElapsed = CFG.Duration - Aeris.PoliceStun.GetTimeLeft(ply)
		if flElapsed < CAGE_TIME then
			drawCage(ply, flElapsed)
		end
	end
end)

local function lightBody(ply)
	local tLight = DynamicLight(ply:EntIndex())
	if not tLight then return end

	tLight.pos = ply:WorldSpaceCenter()
	tLight.r, tLight.g, tLight.b = COLOR_GLOW.r, COLOR_GLOW.g, COLOR_GLOW.b
	tLight.brightness = Aeris.PoliceStun.IsLocked(ply) and math.Rand(0.8, 1.8) or 0.5
	tLight.size = 180
	tLight.decay = 1000
	tLight.dietime = CurTime() + 0.1
end

local function shakeBody(ply)
	local flPower = Aeris.PoliceStun.IsLocked(ply) and SHAKE_LOCKED or SHAKE_LIGHT
	ply:ManipulateBonePosition(0, Vector(math.Rand(-flPower, flPower), math.Rand(-flPower, flPower), 0))
end

hook.Add("Think", "aeris/police-stun/loop", function()
	for _, ply in player.Iterator() do
		if not Aeris.PoliceStun.IsParalyzed(ply) or ply:IsDormant() then continue end

		lightBody(ply)
		shakeBody(ply)

		if not tLoops[ply] then
			tLoops[ply] = CreateSound(ply, CFG.Sounds.Loop)
			tLoops[ply]:SetSoundLevel(LOOP_LEVEL)
			tLoops[ply]:Play()
		end
	end

	for ply, sndLoop in pairs(tLoops) do
		if IsValid(ply) and not ply:IsDormant() and Aeris.PoliceStun.IsParalyzed(ply) then continue end

		sndLoop:FadeOut(LOOP_FADE)
		if IsValid(ply) then
			ply:ManipulateBonePosition(0, vector_origin)
		end
		tLoops[ply] = nil
	end
end)

