-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/healer/client/scene.lua
Aeris.Healer.Scene = Aeris.Healer.Scene or {tList = {}}

local SCENE = Aeris.Healer.Scene
local CFG = Aeris.Healer.Config
local IK = Aeris.Healer.IK

local WALK_SEQUENCE = "walk_all"
local WALK_REFERENCE_SPEED = 80
local TURN_SPEED = 420
local GROUND_UP = 30
local GROUND_DOWN = 60
local PLAYER_HAND_FORWARD = 21
local PLAYER_HAND_HEIGHT = 43
local TRAY_FORWARD = 14.5
local TRAY_HEIGHT = 47.5
local TRAY_WIDTH = 17.4
local TRAY_DEPTH = 12
local TRAY_GAP = 5.2
local TRAY_THICKNESS = 0.6
local TRAY_RIM = 1.5
local TRAY_RIM_WIDTH = 0.6
local TRAY_BALL_HEIGHT = 2.4
local TRAY_SIDE = Vector(12.5, -14.5, -1)
local TRAY_OFFER = 2
local TRAY_BOW = Vector(8, 0, -4)
local TRAY_ORDER = {2, 5, 1, 4, 3, 6}
local SOCKET_DIAMETER = 3.8
local PALM_LENGTH = 3.4
local PALM_THICKNESS = 1.1
local TRAY_CURL = -5
local TRAY_GRIP_BACK = 1.5
local HAND_READY = Vector(15, 9, 52)
local HAND_CLEAR = 0.5
local WORK_HAND_SIDE = -2
local BALL_RADIUS = 2.1
local GRAB_TILT = 0.1
local GRAB_CURL = 27
local GRAB_END = 0.36
local CARRY_END = 0.86
local GRAB_ARC = 8
local CARRY_ARC = 10
local LIFT = 2.5
local ARC_HEIGHT = 16
local BALL_YAW = 90
local LEAN_DEGREES = 20
local SWAY = 0.45
local BOW_DEGREES = 34
local BOW_TIME = 1.2
local EYES_GROUP = 1
local EYES_OPEN = 0
local EYES_CLOSED = 2
local BLINK_PERIOD = 3.1
local BLINK_TIME = 0.13
local HEAD_YAW_LIMIT = 50
local HEAD_PITCH_LIMIT = 28
local SOUND_LEVEL = 65
local SPARKLES = 26
local COLOR_TRAY = Color(232, 236, 244)
local COLOR_TRAY_RIM = Color(236, 122, 150)
local COLOR_SOCKET = Color(150, 160, 182)
local COLOR_GLOW = Color(120, 245, 255)
local COLOR_FLASH = Color(255, 255, 255)
local MATERIAL_TRAY = "models/debug/debugwhite"
local UP = Vector(0, 0, 1)

local matGlow = Material("sprites/light_glow02_add")

local function Smooth(flTime, flStart, flDuration)
	local fl = math.Clamp((flTime - flStart) / flDuration, 0, 1)

	return fl * fl * (3 - 2 * fl)
end

SCENE.Smooth = Smooth

local function Arc(vecFrom, vecTo, flFraction, flHeight)
	return LerpVector(flFraction, vecFrom, vecTo) + UP * (4 * flHeight * flFraction * (1 - flFraction))
end

local function FlatDirection(vecFrom, vecTo)
	local vecDir = vecTo - vecFrom
	vecDir.z = 0
	vecDir:Normalize()

	return vecDir
end

local function GetStandPos(eMachine, eNPC)
	local vecStand = eMachine:LocalToWorld(CFG.StandOffset)
	local tr = util.TraceLine({
		start = vecStand + UP * GROUND_UP,
		endpos = vecStand - UP * GROUND_DOWN,
		mask = MASK_SOLID,
		filter = function(eEntity)
			return eEntity ~= eMachine and eEntity ~= eNPC and not eEntity:IsPlayer()
		end,
	})
	if tr.Hit and not tr.StartSolid then return tr.HitPos end

	return Vector(vecStand.x, vecStand.y, eNPC:GetPos().z)
end

local function CreateProp(sModel, sMaterial)
	local eProp = ClientsideModel(sModel, RENDERGROUP_OPAQUE)
	if not IsValid(eProp) then return end

	eProp:SetNoDraw(true)
	if sMaterial then eProp:SetMaterial(sMaterial) end

	return eProp
end

local function ScaleProp(eProp, vecSize)
	if not IsValid(eProp) then return end

	local vecMins, vecMaxs = eProp:GetModelBounds()
	local vecModel = vecMaxs - vecMins
	local mScale = Matrix()
	mScale:Scale(Vector(vecSize.x / vecModel.x, vecSize.y / vecModel.y, vecSize.z / math.max(vecModel.z, 0.01)))
	eProp:EnableMatrix("RenderMultiply", mScale)
end

local function GetWorkWeight(tScene, flTime)
	local tTimes = tScene.tTimes
	local flPlacing = Smooth(flTime, tTimes.arrive - 0.15, 0.45) - Smooth(flTime, tTimes.drawerIn - 0.3, 0.35)
	local flCollecting = Smooth(flTime, tTimes.drawerOut, 0.45) - Smooth(flTime, tTimes.leave - 0.35, 0.35)

	return math.max(flPlacing, flCollecting)
end

local function GetOffer(tScene, flTime)
	local tTimes = tScene.tTimes
	local flGive = Smooth(flTime, tTimes.give - 0.3, 0.4) - Smooth(flTime, tTimes.turn - 0.4, 0.4)
	local flReceive = Smooth(flTime, tTimes.receive - 0.2, 0.35) - Smooth(flTime, tTimes.bow - 0.3, 0.4)

	return math.max(flGive, flReceive)
end

local function GetBow(tScene, flTime)
	return math.sin(math.Clamp((flTime - tScene.tTimes.bow) / BOW_TIME, 0, 1) * math.pi)
end

local function GetTrayCenter(tScene, flTime)
	local flWork = GetWorkWeight(tScene, flTime)
	local flBow = GetBow(tScene, flTime)
	local flCarry = TRAY_FORWARD + GetOffer(tScene, flTime) * TRAY_OFFER + flBow * TRAY_BOW.x
	local flForward = Lerp(flWork, flCarry, TRAY_SIDE.x)
	local ang = tScene.angNurse

	return tScene.vecNurse + ang:Forward() * flForward + ang:Right() * (TRAY_SIDE.y * flWork)
		+ UP * (TRAY_HEIGHT + TRAY_SIDE.z * flWork + TRAY_BOW.z * flBow + tScene.flBob)
end

local function GetSocketOffset(iSocket)
	return (iSocket <= 3 and 0.5 or -0.5) * TRAY_GAP, ((iSocket - 1) % 3 - 1) * TRAY_GAP
end

local function GetTraySlot(tScene, iBall, flTime)
	local flForward, flRight = GetSocketOffset(TRAY_ORDER[iBall])
	local ang = tScene.angNurse

	return GetTrayCenter(tScene, flTime) + ang:Forward() * flForward + ang:Right() * flRight + UP * TRAY_BALL_HEIGHT
end

local function GetPlayerHand(tScene)
	local pPlayer = tScene.pPlayer
	local vecDir = FlatDirection(pPlayer:GetPos(), tScene.vecHome)

	return pPlayer:GetPos() + vecDir * PLAYER_HAND_FORWARD + UP * (PLAYER_HAND_HEIGHT * pPlayer:GetModelScale())
end

local function GetPlayerReach(tScene, flTime)
	local tTimes = tScene.tTimes
	local flGive = Smooth(flTime, tTimes.give - 0.45, 0.4) - Smooth(flTime, tTimes.turn - 0.45, 0.4)
	local flReceive = Smooth(flTime, tTimes.receive - 0.1, 0.4) - Smooth(flTime, tTimes.bow, 0.5)

	return math.max(flGive, flReceive)
end

local function GetBallOnTray(tScene, iBall, flTime)
	local tTimes = tScene.tTimes
	local flGive = tTimes.give + (iBall - 1) * tTimes.giveStep
	local flReceive = tTimes.receive + (iBall - 1) * tTimes.giveStep
	local vecTray = GetTraySlot(tScene, iBall, flTime)
	local vecPalm = GetPlayerHand(tScene) + UP * (BALL_RADIUS + PALM_THICKNESS)

	if flTime < flGive then return end
	if flTime < flGive + tTimes.flight then
		local flFraction = (flTime - flGive) / tTimes.flight

		return Arc(vecPalm, vecTray, flFraction, ARC_HEIGHT), math.min(1, flFraction * 4)
	end

	if flTime < flReceive then return vecTray, 1 end

	local flFraction = (flTime - flReceive) / tTimes.flight
	if flFraction >= 1 then return end

	return Arc(vecTray, vecPalm, flFraction, ARC_HEIGHT), math.min(1, (1 - flFraction) * 4)
end

local function GetPhase(tScene, flTime)
	local tTimes = tScene.tTimes
	if flTime < tTimes.heal then return tTimes.place, tTimes.placeStep, false end

	return tTimes.collect, tTimes.collectStep, true
end

local function GetMove(tScene, iBall, flTime, bCollect)
	local vecTray = GetTraySlot(tScene, iBall, flTime)
	local vecSlot = tScene.eMachine:GetSlotPos(iBall)
	if bCollect then return vecSlot, vecTray end

	return vecTray, vecSlot
end

local function GetBall(tScene, iBall, flTime)
	local tTimes = tScene.tTimes
	local flStart, flStep, bCollect = GetPhase(tScene, flTime)
	local flStage = (flTime - flStart) / flStep - (iBall - 1)
	local flCarry = Smooth(flStage, GRAB_END, CARRY_END - GRAB_END)

	if not tScene.bMine then
		local flScale = bCollect and 1 - flCarry or flCarry
		if flScale <= 0 then return end

		return tScene.eMachine:GetSlotPos(iBall), flScale
	end

	local vecFrom, vecTo = GetMove(tScene, iBall, flTime, bCollect)
	if flCarry <= 0 and bCollect then return vecFrom, 1 end
	if flCarry >= 1 and not bCollect then return vecTo, 1 end
	if flCarry > 0 and flCarry < 1 then return Arc(vecFrom, vecTo, flCarry, CARRY_ARC), 1 end

	return GetBallOnTray(tScene, iBall, flTime)
end

local function GetGrip(tScene, flTime)
	local flStart, flStep, bCollect = GetPhase(tScene, flTime)
	local flEnd = flStart + tScene.iCount * flStep
	local flWeight = Smooth(flTime, flStart - 0.25, 0.3) - Smooth(flTime, flEnd, 0.35)
	if flWeight <= 0 then return end

	local flIndex = math.Clamp((flTime - flStart) / flStep, 0, tScene.iCount - 0.001)
	local iBall = math.floor(flIndex) + 1
	local flStage = flIndex % 1
	local vecFrom, vecTo = GetMove(tScene, iBall, flTime, bCollect)

	if flStage >= CARRY_END then
		return vecTo + UP * LIFT * Smooth(flStage, CARRY_END, 1 - CARRY_END), flWeight
	end
	if flStage >= GRAB_END then
		return Arc(vecFrom, vecTo, Smooth(flStage, GRAB_END, CARRY_END - GRAB_END), CARRY_ARC), flWeight
	end

	local vecPrevious = vecFrom
	if iBall > 1 then
		local _, vecLast = GetMove(tScene, iBall - 1, flTime, bCollect)
		vecPrevious = vecLast
	end

	return Arc(vecPrevious + UP * LIFT, vecFrom, Smooth(flStage, 0, GRAB_END), GRAB_ARC), flWeight
end

local function PlaceHand(eModel, sSide, vecPalmPos, vecFingers, vecPalm, vecPole, flCurl)
	vecFingers:Normalize()
	vecPalm:Normalize()
	IK:Reach(eModel, sSide, vecPalmPos - vecFingers * PALM_LENGTH - vecPalm * PALM_THICKNESS, 1, vecPole)
	IK:OrientHand(eModel, sSide, vecFingers, vecPalm)
	IK:Curl(eModel, sSide, flCurl)
end

local function PoseHead(tScene, eNurse, flTime, flLean, vecGrip)
	local tTimes = tScene.tTimes
	local vecTarget = tScene.pPlayer:EyePos()
	if vecGrip then
		vecTarget = vecGrip
	elseif flTime > tTimes.turn and flTime < tTimes.home - 0.4 then
		return
	end

	local angLook = (vecTarget - (tScene.vecNurse + UP * 58)):Angle()
	local flYaw = math.AngleDifference(angLook.y, tScene.angNurse.y)
	local flPitch = math.AngleDifference(angLook.p, 0) - flLean
	tScene.flHeadYaw = Lerp(FrameTime() * 7, tScene.flHeadYaw, math.Clamp(flYaw, -HEAD_YAW_LIMIT, HEAD_YAW_LIMIT))
	tScene.flHeadPitch = Lerp(
		FrameTime() * 7,
		tScene.flHeadPitch,
		math.Clamp(flPitch, -HEAD_PITCH_LIMIT, HEAD_PITCH_LIMIT)
	)

	IK:Rotate(eNurse, "ValveBiped.Bip01_Head1", UP, tScene.flHeadYaw)
	IK:Rotate(eNurse, "ValveBiped.Bip01_Head1", -tScene.angNurse:Right(), tScene.flHeadPitch)
end

local function PoseNurse(tScene, eNurse)
	local flTime = CurTime() - tScene.flStart
	local vecForward, vecRight = tScene.angNurse:Forward(), tScene.angNurse:Right()
	local flWork = GetWorkWeight(tScene, flTime)
	local flBow = GetBow(tScene, flTime) * BOW_DEGREES
	local vecGrip, flGrip = GetGrip(tScene, flTime)

	IK:Rotate(eNurse, "ValveBiped.Bip01_Spine", -vecRight, flWork * LEAN_DEGREES + flBow)
	PoseHead(tScene, eNurse, flTime, flWork * LEAN_DEGREES, vecGrip)

	local vecTray = GetTrayCenter(tScene, flTime) - UP * (TRAY_THICKNESS * 0.5 + 1) - vecForward * TRAY_GRIP_BACK
	local flEdge = TRAY_WIDTH * 0.5 - 1.6
	local vecLeft = vecTray - vecRight * Lerp(flWork, flEdge, WORK_HAND_SIDE)
	local vecLeftFingers = vecForward + vecRight * Lerp(flWork, 0.35, -0.1)
	local vecLeftPole = -UP - vecRight * Lerp(flWork, 0.35, 0.3) - vecForward * 0.3
	PlaceHand(eNurse, "L", vecLeft, vecLeftFingers, UP, vecLeftPole, TRAY_CURL)

	local vecReady = tScene.vecNurse + vecForward * HAND_READY.x + vecRight * HAND_READY.y + UP * HAND_READY.z
	local flRaise = Smooth(flWork, HAND_CLEAR, 1 - HAND_CLEAR)
	local vecPalmPos = LerpVector(flWork, vecTray + vecRight * flEdge, vecReady)
	vecPalmPos.z = Lerp(flRaise, vecTray.z, vecReady.z)

	local vecFingers = vecForward - vecRight * Lerp(flWork, 0.35, 0)
	local vecPalm = LerpVector(flRaise, UP, -UP) - vecRight * math.sin(flRaise * math.pi)
	local vecPole = -UP + vecRight * 0.6 - vecForward * 0.3
	local flCurl = TRAY_CURL
	if vecGrip then
		local vecGrabFingers = (vecForward - UP * GRAB_TILT):GetNormalized()
		local vecGrabPalm = (-UP - vecForward * GRAB_TILT):GetNormalized()
		vecPalmPos = LerpVector(flGrip, vecPalmPos, vecGrip - vecGrabPalm * BALL_RADIUS)
		vecFingers = LerpVector(flGrip, vecFingers, vecGrabFingers)
		vecPalm = LerpVector(flGrip, vecPalm, vecGrabPalm)
		vecPole = LerpVector(flGrip, vecPole, vecRight + UP * 0.3)
		flCurl = Lerp(flGrip, flCurl, GRAB_CURL)
	end

	PlaceHand(eNurse, "R", vecPalmPos, vecFingers, vecPalm, vecPole, flCurl)
end

local function PosePlayer(tScene, pPlayer)
	if not tScene.bMine then return end

	local flWeight = GetPlayerReach(tScene, CurTime() - tScene.flStart)
	if flWeight <= 0 then return end

	local vecForward = FlatDirection(pPlayer:GetPos(), tScene.vecHome)
	local vecPole = vecForward:Cross(UP) * 0.4 - UP
	IK:Reach(pPlayer, "R", GetPlayerHand(tScene) - vecForward * PALM_LENGTH, flWeight, vecPole)
	if flWeight > 0.5 then IK:OrientHand(pPlayer, "R", vecForward, UP) end
end

local function CreateTray(tScene)
	local flBase = TRAY_THICKNESS + TRAY_RIM
	local flX, flY = (TRAY_DEPTH + TRAY_RIM_WIDTH) * 0.5, (TRAY_WIDTH + TRAY_RIM_WIDTH) * 0.5
	local vecLong = Vector(TRAY_RIM_WIDTH, TRAY_WIDTH + TRAY_RIM_WIDTH * 2, flBase)
	local vecShort = Vector(TRAY_DEPTH + TRAY_RIM_WIDTH * 2, TRAY_RIM_WIDTH, flBase)
	local tParts = {
		{vecSize = Vector(TRAY_DEPTH, TRAY_WIDTH, TRAY_THICKNESS), vecPos = Vector(0, 0, 0), colTint = COLOR_TRAY},
		{vecSize = vecLong, vecPos = Vector(flX, 0, TRAY_RIM * 0.5), colTint = COLOR_TRAY_RIM},
		{vecSize = vecLong, vecPos = Vector(-flX, 0, TRAY_RIM * 0.5), colTint = COLOR_TRAY_RIM},
		{vecSize = vecShort, vecPos = Vector(0, flY, TRAY_RIM * 0.5), colTint = COLOR_TRAY_RIM},
		{vecSize = vecShort, vecPos = Vector(0, -flY, TRAY_RIM * 0.5), colTint = COLOR_TRAY_RIM},
	}

	for iSocket = 1, CFG.MaxBalls do
		local flForward, flRight = GetSocketOffset(iSocket)
		tParts[#tParts + 1] = {
			sModel = CFG.SocketModel,
			vecSize = Vector(SOCKET_DIAMETER, SOCKET_DIAMETER, 0.1),
			vecPos = Vector(flForward, flRight, TRAY_THICKNESS * 0.5 + 0.06),
			colTint = COLOR_SOCKET,
		}
	end

	for _, tPart in ipairs(tParts) do
		tPart.eProp = CreateProp(tPart.sModel or CFG.TrayModel, MATERIAL_TRAY)
		ScaleProp(tPart.eProp, tPart.vecSize)
	end

	return tParts
end

local function CreateActors(tScene)
	local eNurse = ClientsideModel(tScene.eNPC:GetModel(), RENDERGROUP_OPAQUE)
	if IsValid(eNurse) then
		eNurse:SetSkin(tScene.eNPC:GetSkin())
		eNurse:SetModelScale(tScene.eNPC:GetModelScale())
		eNurse:ResetSequence(eNurse:LookupSequence(WALK_SEQUENCE))
		eNurse:AddCallback("BuildBonePositions", function(eModel)
			PoseNurse(tScene, eModel)
		end)
	end

	tScene.eNurse = eNurse
	tScene.eNPC.bHealScene = true
	tScene.iPlayerCallback = tScene.pPlayer:AddCallback("BuildBonePositions", function(pPlayer)
		PosePlayer(tScene, pPlayer)
	end)

	tScene.tTray = CreateTray(tScene)
end

local function RemoveActors(tScene)
	SafeRemoveEntity(tScene.eNurse)
	for _, tPart in ipairs(tScene.tTray or {}) do
		SafeRemoveEntity(tPart.eProp)
	end
	tScene.tTray = nil
	if IsValid(tScene.eNPC) then tScene.eNPC.bHealScene = nil end

	if tScene.iPlayerCallback and IsValid(tScene.pPlayer) then
		tScene.pPlayer:RemoveCallback("BuildBonePositions", tScene.iPlayerCallback)
		tScene.iPlayerCallback = nil
	end
end

local function GetCues(tScene)
	local tTimes, tSounds = tScene.tTimes, CFG.Sounds
	local tCues = {
		{flTime = tTimes.drawerIn, sSound = tSounds.drawer},
		{flTime = tTimes.heal, sSound = tSounds.jingle},
		{flTime = tTimes.healed, sSound = tSounds.done},
		{flTime = tTimes.drawerOut, sSound = tSounds.drawer},
	}

	for iBall = 1, tScene.iCount do
		local flPlace = tTimes.place + (iBall - 1 + CARRY_END) * tTimes.placeStep
		tCues[#tCues + 1] = {flTime = flPlace, sSound = tSounds.place}
		if not tScene.bMine then continue end

		local flStep = (iBall - 1) * tTimes.giveStep + tTimes.flight
		tCues[#tCues + 1] = {flTime = tTimes.give + flStep, sSound = tSounds.give, iPitch = 95 + iBall * 6}
		tCues[#tCues + 1] = {flTime = tTimes.receive + flStep, sSound = tSounds.give, iPitch = 95 + iBall * 6}
	end

	return tCues
end

function SCENE:Start(pPlayer, eNPC, eMachine, tPatients, flWalk, bMine)
	local iCount = #tPatients
	local tCurrent = self.tList[eMachine]
	if tCurrent and not bMine then return end
	if tCurrent then self:Stop(tCurrent) end

	local tScene = {
		pPlayer = pPlayer,
		eNPC = eNPC,
		eMachine = eMachine,
		iCount = iCount,
		tPatients = tPatients,
		bMine = bMine,
		tTimes = Aeris.Healer:GetTimeline(iCount, flWalk),
		flStart = CurTime(),
		flBob = 0,
		flCycle = 0,
		flSway = 0,
		flHeadYaw = 0,
		flHeadPitch = 0,
		vecHome = eNPC:GetPos(),
		vecStand = GetStandPos(eMachine, eNPC),
		tBalls = {},
	}
	tScene.vecNurse = tScene.vecHome
	tScene.angNurse = FlatDirection(tScene.vecHome, pPlayer:GetPos()):Angle()
	tScene.tCues = GetCues(tScene)

	for iBall = 1, iCount do
		tScene.tBalls[iBall] = CreateProp(CFG.BallModel)
	end

	self.tList[eMachine] = tScene
	eMachine:SetHealing(true)
	if not bMine then return end

	CreateActors(tScene)
	Aeris.Healer.Cinematic:Start(tScene)
end

function SCENE:Release(tScene)
	if not tScene.bMine then return end

	tScene.bMine = false
	RemoveActors(tScene)
end

function SCENE:Stop(tScene)
	RemoveActors(tScene)
	for _, eBall in pairs(tScene.tBalls) do
		SafeRemoveEntity(eBall)
	end

	if IsValid(tScene.eMachine) then tScene.eMachine:SetHealing(false) end
	self.tList[tScene.eMachine] = nil
	Aeris.Healer.Cinematic:Abort(tScene)
end

local function UpdateNurse(tScene, flTime)
	local tTimes = tScene.tTimes
	local flWalk = tTimes.arrive - tTimes.turn
	local flAway = Smooth(flTime, tTimes.turn, flWalk) - Smooth(flTime, tTimes.leave, flWalk)
	local vecNew = LerpVector(flAway, tScene.vecHome, tScene.vecStand)
	local flSpeed
	local bGoing = flTime >= tTimes.turn and flTime < tTimes.arrive - 0.25
	local bComing = flTime >= tTimes.leave and flTime < tTimes.home - 0.3
	local flYaw = tScene.eMachine:GetAngles().y + 180

	if bGoing then
		flYaw = FlatDirection(tScene.vecHome, tScene.vecStand):Angle().y
	elseif bComing then
		flYaw = FlatDirection(tScene.vecStand, tScene.vecHome):Angle().y
	elseif flTime < tTimes.turn or flTime >= tTimes.leave then
		flYaw = FlatDirection(tScene.vecHome, tScene.pPlayer:GetPos()):Angle().y
	end

	local vecGrip = GetGrip(tScene, flTime)
	local flSway = vecGrip and (tScene.eMachine:WorldToLocal(vecGrip).y - CFG.StandOffset.y) * SWAY or 0
	tScene.flSway = Lerp(FrameTime() * 5, tScene.flSway, flSway * GetWorkWeight(tScene, flTime))
	vecNew = vecNew - tScene.eMachine:GetRight() * tScene.flSway
	flSpeed = vecNew:Distance(tScene.vecNurse) / math.max(FrameTime(), 0.001)

	tScene.vecNurse = vecNew
	tScene.angNurse = Angle(0, math.ApproachAngle(tScene.angNurse.y, flYaw, TURN_SPEED * FrameTime()), 0)
	tScene.flCycle = (tScene.flCycle + FrameTime() * math.max(flSpeed / WALK_REFERENCE_SPEED, 0.25)) % 1
	tScene.flBob = math.sin(CurTime() * 2) * 0.25

	local eNurse = tScene.eNurse
	if not IsValid(eNurse) then return end

	eNurse:SetPos(vecNew)
	eNurse:SetAngles(tScene.angNurse)
	eNurse:SetPoseParameter("move_x", math.min(flSpeed / WALK_REFERENCE_SPEED, 1))
	eNurse:SetCycle(tScene.flCycle)
	local bSmiling = flTime >= tTimes.bow + 0.2 and flTime < tTimes.bow + BOW_TIME - 0.1
	local bBlinking = CurTime() % BLINK_PERIOD < BLINK_TIME
	eNurse:SetBodygroup(EYES_GROUP, (bSmiling or bBlinking) and EYES_CLOSED or EYES_OPEN)
	eNurse:InvalidateBoneCache()
end

local function UpdateMachine(tScene, flTime)
	local tTimes = tScene.tTimes
	local eMachine = tScene.eMachine
	local flHeal = Smooth(flTime, tTimes.drawerIn, tTimes.drawerTime) - Smooth(flTime, tTimes.healed, 0.5)
	local flFlash = Smooth(flTime, tTimes.healed - 0.1, 0.1) - Smooth(flTime, tTimes.healed, 0.7)

	eMachine.flDrawer = Smooth(flTime, tTimes.drawerIn, tTimes.drawerTime)
		- Smooth(flTime, tTimes.drawerOut, tTimes.drawerTime)
	eMachine.flGlow = flHeal * (0.6 + 0.4 * math.sin((flTime - tTimes.heal) * 7)) + flFlash
	tScene.flHeal = flHeal
	tScene.flFlash = flFlash
	if eMachine.flGlow <= 0 then return end

	local tLight = DynamicLight(eMachine:EntIndex())
	if not tLight then return end

	tLight.pos = eMachine:LocalToWorld(Vector(28, 8.7, 46))
	tLight.r, tLight.g, tLight.b = COLOR_GLOW.r, COLOR_GLOW.g, COLOR_GLOW.b
	tLight.brightness = eMachine.flGlow * 1.5 - 1
	tLight.decay = 1000
	tLight.size = 170
	tLight.dietime = CurTime() + 0.2
end

local function PlayCues(tScene, flTime)
	for iCue = #tScene.tCues, 1, -1 do
		local tCue = tScene.tCues[iCue]
		if flTime < tCue.flTime then continue end

		tScene.eMachine:EmitSound(tCue.sSound, SOUND_LEVEL, tCue.iPitch or 100)
		table.remove(tScene.tCues, iCue)
	end
end

local function IsSceneValid(tScene)
	if not IsValid(tScene.eMachine) or not IsValid(tScene.eNPC) then return false end

	return not tScene.bMine or IsValid(tScene.pPlayer)
end

hook.Add("Think", "Aeris.Healer:Scene", function()
	for _, tScene in pairs(SCENE.tList) do
		local flTime = CurTime() - tScene.flStart
		local flEnd = tScene.bMine and tScene.tTimes.stop + 2 or tScene.tTimes.leave + 0.5
		if not IsSceneValid(tScene) or flTime > flEnd then
			SCENE:Stop(tScene)
			continue
		end

		UpdateMachine(tScene, flTime)
		PlayCues(tScene, flTime)
		if tScene.bMine then UpdateNurse(tScene, flTime) end
	end
end)

local function DrawTray(tScene, flTime)
	if not tScene.tTray or tScene.bHideNurse then return end

	local vecTray = GetTrayCenter(tScene, flTime)
	for _, tPart in ipairs(tScene.tTray) do
		if not IsValid(tPart.eProp) then continue end

		tPart.eProp:SetPos(LocalToWorld(tPart.vecPos, angle_zero, vecTray, tScene.angNurse))
		tPart.eProp:SetAngles(tScene.angNurse)
		render.SetColorModulation(tPart.colTint.r / 255, tPart.colTint.g / 255, tPart.colTint.b / 255)
		tPart.eProp:DrawModel()
	end
	render.SetColorModulation(1, 1, 1)
end

local function DrawBall(tScene, iBall, flTime)
	local eBall = tScene.tBalls[iBall]
	local vecPos, flScale = GetBall(tScene, iBall, flTime)
	if not vecPos or not IsValid(eBall) then return end

	eBall:SetPos(vecPos)
	eBall:SetAngles(Angle(0, tScene.eMachine:GetAngles().y + BALL_YAW, 0))
	eBall:SetModelScale(math.max(flScale, 0.05))
	eBall:SetupBones()
	eBall:DrawModel()
end

hook.Add("PreDrawOpaqueRenderables", "Aeris.Healer:Props", function(bDepth, bSkybox)
	if bSkybox then return end

	for _, tScene in pairs(SCENE.tList) do
		if not IsValid(tScene.eMachine) then continue end

		local flTime = CurTime() - tScene.flStart
		DrawTray(tScene, flTime)
		for iBall = 1, tScene.iCount do
			DrawBall(tScene, iBall, flTime)
		end
	end
end)

local function DrawSparkles(tScene)
	for iSparkle = 1, SPARKLES do
		local flSeed = iSparkle * 0.618
		local flLife = (CurTime() * (0.5 + flSeed % 0.4) + flSeed) % 1
		local vecLocal = Vector(-4 + (iSparkle * 3.7) % 11, -4 + (iSparkle * 7.3) % 26, 36 + flLife * 13)
		local flSize = math.sin(flLife * math.pi) * 3 * tScene.flHeal

		render.DrawSprite(tScene.eMachine:LocalToWorld(vecLocal), flSize, flSize, COLOR_GLOW)
	end
end

local function DrawBallGlow(tScene, flTime)
	for iBall = 1, tScene.iCount do
		local flPulse = 0.5 + 0.5 * math.sin((flTime - tScene.tTimes.heal) * 9 - iBall * 0.9)
		local flSize = (6 + flPulse * 9) * tScene.flHeal

		render.DrawSprite(tScene.eMachine:GetSlotPos(iBall), flSize, flSize, COLOR_GLOW)
	end
end

hook.Add("PostDrawTranslucentRenderables", "Aeris.Healer:Glow", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	for _, tScene in pairs(SCENE.tList) do
		if not IsValid(tScene.eMachine) or (tScene.flHeal or 0) <= 0 and (tScene.flFlash or 0) <= 0 then continue end

		render.SetMaterial(matGlow)
		DrawSparkles(tScene)
		DrawBallGlow(tScene, CurTime() - tScene.flStart)

		local flSize = 110 * tScene.flFlash
		render.DrawSprite(tScene.eMachine:LocalToWorld(Vector(10, 8.7, 42)), flSize, flSize * 0.7, COLOR_FLASH)
	end
end)

