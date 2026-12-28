-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/afk/client/cl_scene.lua
local CFG = Aeris.Afk.Config

local MODEL_SHEEP = "models/pokemon/turffield/wooloo.mdl"
local MODEL_FENCE = "models/pokemon/foret/fence_wood_01.mdl"
local PICTURE = "aeris/afk/moulin_clairval_nuit.jpg"

local CAMERA_POS = Vector(-6694, 615, -7899.28)
local CAMERA_ANGLES = Angle(-4.5, 55, 0)
local CAMERA_FOV = 86.067
local PICTURE_RATIO = 16 / 9
local NEAR_Z, FAR_Z = 5, 3000

local JUMP_POS = Vector(-6559.2, 807.5, -7934.17)
local RUN_YAW = -35
local RUN_DIR = Angle(0, RUN_YAW, 0):Forward()
local GROUND_STEP = 50
local GROUND_HEIGHTS = {-20.1, -18.7, -17.1, -10.9, -4.3, -1, 0, 0.6, -0.9, -2.5, -4, -5, -5.6}

local RUN_SPEED = 46
local RUN_RATE = 1.5
local SIGHT_TIME = 5.5
local JUMP_TIME = 1.1
local JUMP_HEIGHT = 34
local JUMP_PITCH = 24
local FENCE_HEIGHT = 24
local FENCE_YAW = RUN_YAW + 62
local FENCE_LIFT = 2.5
local POP_TIME = 1.2

local LAMP_X, LAMP_RANGE = -45, 90
local LIGHTS = {
	[BOX_TOP] = {night = Vector(0.066, 0.082, 0.155), lamp = Vector(0.34, 0.2, 0.07)},
	[BOX_BOTTOM] = {night = Vector(0.022, 0.034, 0.055), lamp = Vector(0.08, 0.045, 0.015)},
	[BOX_FRONT] = {night = Vector(0.06, 0.078, 0.125), lamp = Vector(0.28, 0.16, 0.05)},
	[BOX_RIGHT] = {night = Vector(0.06, 0.078, 0.125), lamp = Vector(0.28, 0.16, 0.05)},
	[BOX_BACK] = {night = Vector(0.054, 0.07, 0.11), lamp = Vector(0.06, 0.035, 0.01)},
	[BOX_LEFT] = {night = Vector(0.045, 0.06, 0.095), lamp = Vector(0.03, 0.018, 0.005)}
}
local SHADOW_SIZE = 62
local SHADOW_ALPHA = 255
local SHADOW_OFFSET = Vector(-3, -4, 1.5)

local FIREFLY_SIZE = 7
local FIREFLIES = {
	Vector(-6545, 1010, -7895), Vector(-6420, 905, -7905), Vector(-6350, 820, -7890), Vector(-6250, 870, -7900),
	Vector(-6610, 1060, -7900), Vector(-6390, 1130, -7880), Vector(-6190, 1010, -7895), Vector(-6480, 1180, -7890)
}

local MAT_GRADIENT_DOWN = Material("vgui/gradient-d")

local COLOR_SKY = Color(10, 14, 28)
local COLOR_HORIZON = Color(34, 38, 60)
local COLOR_GROUND = Color(24, 38, 30)
local COLOR_POP = Color(255, 226, 130)
local FALLBACK_GROUND_Y = 0.58

local fireflyPos, fireflyColor = Vector(), Color(255, 255, 255)

local Scene = {}
Aeris.Afk.Scene = Scene

local function createModel(sModel)
	local eModel = ClientsideModel(sModel, RENDERGROUP_OTHER)
	eModel:SetNoDraw(true)

	return eModel
end

function Scene.Create()
	local eSheep = createModel(MODEL_SHEEP)
	eSheep:ResetSequence(eSheep:LookupSequence("walk"))

	local eFence = createModel(MODEL_FENCE)
	local aFence = Angle(0, FENCE_YAW, 0)
	local vMins, vMaxs = eFence:GetModelBounds()
	local flScale = FENCE_HEIGHT / (vMaxs.z - vMins.z)
	eFence:SetModelScale(flScale)
	eFence:SetAngles(aFence)

	local vCenter = (vMins + vMaxs) / 2
	vCenter.z = vMins.z
	vCenter:Rotate(aFence)
	eFence:SetPos(JUMP_POS - vCenter * flScale + Vector(0, 0, FENCE_LIFT))

	return {sheep = eSheep, fence = eFence, picture = Material(PICTURE, "smooth")}
end

function Scene.Remove(tScene)
	tScene.sheep:Remove()
	tScene.fence:Remove()
end

local function paintFallback(w, h)
	surface.SetDrawColor(COLOR_SKY)
	surface.DrawRect(0, 0, w, h)
	surface.SetMaterial(MAT_GRADIENT_DOWN)
	surface.SetDrawColor(COLOR_HORIZON)
	surface.DrawTexturedRect(0, 0, w, h * FALLBACK_GROUND_Y)
	surface.SetDrawColor(COLOR_GROUND)
	surface.DrawRect(0, h * FALLBACK_GROUND_Y, w, h)
end

local function paintPicture(mPicture, w, h)
	if mPicture:IsError() then return paintFallback(w, h) end

	local flW = math.max(w, h * PICTURE_RATIO)
	local flH = flW / PICTURE_RATIO
	surface.SetMaterial(mPicture)
	surface.SetDrawColor(color_white)
	surface.DrawTexturedRect((w - flW) / 2, (h - flH) / 2, flW, flH)
end

local function startCamera(w, h)
	local flCrop = math.min(w / (h * PICTURE_RATIO), 1)
	local flFov = math.deg(math.atan(math.tan(math.rad(CAMERA_FOV / 2)) * flCrop)) * 2
	cam.Start3D(CAMERA_POS, CAMERA_ANGLES, flFov, 0, 0, w, h, NEAR_Z, FAR_Z)
end

local function getGround(flX)
	local flStep = math.Clamp(flX / GROUND_STEP + (#GROUND_HEIGHTS + 1) / 2, 1, #GROUND_HEIGHTS)
	local iStep = math.min(math.floor(flStep), #GROUND_HEIGHTS - 1)
	local vGround = JUMP_POS + RUN_DIR * flX
	vGround.z = vGround.z + Lerp(flStep - iStep, GROUND_HEIGHTS[iStep], GROUND_HEIGHTS[iStep + 1])

	return vGround
end

local function getSheep(flElapsed)
	local tSheep = {}
	local flInterval = CFG.JumpInterval
	local iFirst = math.max(math.ceil((flElapsed - SIGHT_TIME) / flInterval), 1)
	for iJump = iFirst, math.floor((flElapsed + SIGHT_TIME) / flInterval) do
		local flTime = flElapsed - iJump * flInterval
		local flJump = math.Clamp(flTime / JUMP_TIME, -0.5, 0.5) * 2
		tSheep[#tSheep + 1] = {
			time = flTime,
			x = flTime * RUN_SPEED,
			ground = getGround(flTime * RUN_SPEED),
			lift = (1 - flJump ^ 2) * JUMP_HEIGHT,
			pitch = math.abs(flJump) < 1 and flJump * JUMP_PITCH or 0
		}
	end

	return tSheep
end

local function projectSheep(tSheep, w, h)
	startCamera(w, h)
	for _, tOne in ipairs(tSheep) do
		tOne.top = (tOne.ground + Vector(0, 0, tOne.lift + JUMP_HEIGHT)):ToScreen()
	end
	cam.End3D()
end

local function drawShadows(tSheep, flAlpha)
	render.SetMaterial(Aeris.Biomes.Glow)
	render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	for _, tOne in ipairs(tSheep) do
		local flLift = tOne.lift / JUMP_HEIGHT
		local iAlpha = SHADOW_ALPHA * (1 - flLift * 0.5) * flAlpha
		local flSize = SHADOW_SIZE * (1 - flLift * 0.2)
		render.DrawQuadEasy(tOne.ground + SHADOW_OFFSET, vector_up, flSize, flSize, Color(0, 0, 0, iAlpha), 0)
	end
	render.OverrideBlend(false)
end

local function setLighting(flX)
	local flLamp = math.exp(-((flX - LAMP_X) / LAMP_RANGE) ^ 2)
	for iSide, tLight in pairs(LIGHTS) do
		local vLight = tLight.night + tLight.lamp * flLamp
		render.SetModelLighting(iSide, vLight.x, vLight.y, vLight.z)
	end
end

local function drawSheep(eSheep, tOne)
	setLighting(tOne.x)
	eSheep:SetPos(tOne.ground + Vector(0, 0, tOne.lift))
	eSheep:SetAngles(Angle(tOne.pitch, RUN_YAW, 0))
	eSheep:SetCycle(tOne.time * RUN_RATE % 1)
	eSheep:InvalidateBoneCache()
	eSheep:SetupBones()
	eSheep:DrawModel()
end

local function drawFence(tScene)
	local bInPicture = tScene.picture:IsError() == false
	setLighting(0)
	if bInPicture then render.OverrideColorWriteEnable(true, false) end
	tScene.fence:DrawModel()
	if bInPicture then render.OverrideColorWriteEnable(false) end
end

local function drawFireflies(flAlpha)
	local flTime = RealTime()
	render.SetMaterial(Aeris.Biomes.Glow)
	for i, vFirefly in ipairs(FIREFLIES) do
		local flPulse = math.max(math.sin(flTime * 1.1 + i * 2.4), 0) * flAlpha
		fireflyPos:SetUnpacked(
			vFirefly.x + 40 * math.sin(flTime * 0.3 + i * 2.4),
			vFirefly.y + 40 * math.cos(flTime * 0.26 + i * 4.8),
			vFirefly.z + 14 * math.sin(flTime * 0.5 + i * 2.4)
		)
		fireflyColor:SetUnpacked(190 * flPulse, 255 * flPulse, 80 * flPulse, 255)
		render.DrawSprite(fireflyPos, FIREFLY_SIZE, FIREFLY_SIZE, fireflyColor)
	end
end

local function drawWorld(tScene, tSheep, flAlpha, w, h)
	startCamera(w, h)
	drawShadows(tSheep, flAlpha)
	render.SuppressEngineLighting(true)
	render.SetBlend(flAlpha)
	drawFence(tScene)
	for _, tOne in ipairs(tSheep) do
		drawSheep(tScene.sheep, tOne)
	end
	render.SetBlend(1)
	render.SuppressEngineLighting(false)
	drawFireflies(flAlpha)
	cam.End3D()
end

local function paintPop(tSheep, flAlpha)
	for _, tOne in ipairs(tSheep) do
		if tOne.time < 0 or tOne.time > POP_TIME then continue end

		local flFade = 1 - tOne.time / POP_TIME
		draw.SimpleText("+1", Aeris:Font(48, "ExtraBold"), tOne.top.x, tOne.top.y - RY(40 * (1 - flFade)),
			ColorAlpha(COLOR_POP, 255 * flFade * flAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
end

function Scene.Paint(tScene, flElapsed, bEarning, flAlpha, w, h)
	local tSheep = getSheep(flElapsed)
	projectSheep(tSheep, w, h)

	paintPicture(tScene.picture, w, h)
	drawWorld(tScene, tSheep, flAlpha, w, h)
	if bEarning then paintPop(tSheep, flAlpha) end
end

