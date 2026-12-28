-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/client/cl_roll.lua
local CFG = Aeris.Chatbox.Config.Roll

local HOLD_TIME = 2.8
local APPEAR_TIME = 0.2
local LEAVE_TIME = 0.25
local LABEL_TIME = 0.3
local BURST_TIME = 0.55
local TURNS = 1440
local HIDDEN_TURN = 180
local BOUNCES = {
	{from = 0, to = 0.44, height = 1.15},
	{from = 0.44, to = 0.76, height = 0.42},
	{from = 0.76, to = 1, height = 0.12},
}
local REST_HEIGHT = 0.62
local LABEL_HEIGHT = 1.84
local LABEL_UNITS = 100
local SPARKS = 12
local SIZE_RATIO = 0.15
local MIN_SIZE, MAX_SIZE = 10, 40
local FAR_RATIO = 0.045
local SCREEN_MARGIN = 0.12
local HUD_SIZE = 86
local HUD_HEIGHT = 0.36
local HUD_FOV = 40
local HUD_DIE = 10
local HUD_DIRECTION = Vector(1, 0, 0)
local MAX_PITCH = 40
local SHADOW_WIDTH = 72
local COLOR_SHADOW = Color(8, 20, 48, 110)

local DICE = {
	{
		side = -0.72,
		stop = 0.8,
		tilt = Angle(15, -17, 4),
		axis = Vector(0.25, 1, 0.35),
		style = {
			base = Color(255, 255, 255),
			dark = Color(120, 142, 190),
			ink = Color(22, 119, 242),
			bevel = Color(255, 255, 255),
			gloss = 0.35,
		},
	},
	{
		side = 0.72,
		stop = 1,
		tilt = Angle(15, 17, -5),
		axis = Vector(-0.2, 1, -0.45),
		style = {
			base = Color(36, 134, 255),
			dark = Color(6, 40, 120),
			ink = Color(255, 255, 255),
			bevel = Color(8, 62, 160),
			gloss = 1,
		},
	},
}
for _, die in ipairs(DICE) do die.axis:Normalize() end

local rolls = {}
local burstColor = Color(92, 177, 253)

local function splitResult(result, max)
	local digits = math.max(#tostring(max - 1), 2)
	local right = math.floor(digits / 2)
	local power = 10 ^ right

	return {
		string.format("%0" .. digits - right .. "d", math.floor(result / power)),
		string.format("%0" .. right .. "d", result % power),
	}
end

net.Receive("Aeris:Chatbox:Roll", function()
	local ply = net.ReadPlayer()
	local min, max, result = net.ReadUInt(CFG.Bits), net.ReadUInt(CFG.Bits), net.ReadUInt(CFG.Bits)
	if IsValid(ply) == false then return end

	rolls[ply] = {
		start = CurTime(),
		texts = splitResult(result, max),
		result = tostring(result),
		range = min == 1 and "/ " .. max or min .. "-" .. max,
	}
end)

local function getBounce(progress)
	for _, bounce in ipairs(BOUNCES) do
		if progress <= bounce.to then
			local x = (progress - bounce.from) / (bounce.to - bounce.from)

			return bounce.height * 4 * x * (1 - x)
		end
	end

	return 0
end

local function getView(direction)
	local angle = (-direction):Angle()
	local forward, left = angle:Forward(), -angle:Right()

	return {angle = angle, x = forward, y = left, z = angle:Up(), plane = left:AngleEx(forward)}
end

local function drawShadow(origin, view, size, side, height)
	local RNDX = Argon.RNDX
	local ratio = 1 - math.min(height, 1) * 0.55
	local width = SHADOW_WIDTH * ratio

	cam.Start3D2D(origin + view.y * side * size, view.plane, size / LABEL_UNITS)
		RNDX.DrawShadows(4, -width / 2, -4, width, 8, COLOR_SHADOW, 14, 14)
	cam.End3D2D()
end

local function getDie(config, roll, index, origin, view, size, elapsed)
	local progress = math.min(elapsed / (CFG.Duration * config.stop), 1)
	local remaining = TURNS * (1 - progress) ^ 2
	local height = getBounce(progress)
	local spread = config.side * math.ease.OutCubic(math.min(progress * 1.6, 1))

	local _, angle = LocalToWorld(vector_origin, config.tilt, vector_origin, view.angle)
	local axis = view.x * config.axis.x + view.y * config.axis.y + view.z * config.axis.z
	angle:RotateAroundAxis(axis, -remaining)

	return {
		pos = origin + view.y * spread * size + view.z * (REST_HEIGHT + height) * size,
		angle = angle,
		size = size,
		style = config.style,
		text = remaining < HIDDEN_TURN and roll.texts[index] or nil,
	}, spread, height
end

local function drawBurst(elapsed)
	local progress = elapsed / BURST_TIME
	if progress >= 1 then return end

	local RNDX = Argon.RNDX
	local reach = math.ease.OutCubic(progress)
	burstColor.a = 255 * (1 - progress)
	for i = 1, SPARKS do
		local turn = i / SPARKS * math.pi * 2
		local distance = Lerp(reach, 70, i % 2 == 0 and 190 or 160)
		local x, y = math.cos(turn) * distance * 1.15, math.sin(turn) * distance * 0.75
		RNDX.DrawCircle(x, y, Lerp(progress, i % 2 == 0 and 18 or 12, 2), burstColor)
	end
end

local function drawLabel(roll)
	local RNDX = Argon.RNDX
	local colors = Aeris.HUD.Colors
	local resultFont, rangeFont = Aeris.HUD.Font(46, "ExtraBold"), Aeris.HUD.Font(24, "Bold")
	local resultWidth = Argon:GetTextWidth(roll.result, resultFont)
	local rangeWidth = Argon:GetTextWidth(roll.range, rangeFont)
	local gap, height = RY(10), RY(64)
	local width = resultWidth + gap + rangeWidth + RY(48)
	local x = -width / 2 + RY(24)

	RNDX.DrawShadows(height / 2, -width / 2, -height / 2, width, height, colors.Shadow, RY(8), RY(18))
	RNDX.Draw(height / 2, -width / 2, -height / 2, width, height, colors.Panel)
	draw.SimpleText(roll.result, resultFont, x, 0, colors.Brand, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(roll.range, rangeFont, x + resultWidth + gap, RY(5), colors.Muted, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
end

local function drawResult(roll, origin, view, size, elapsed)
	local scale = size / RY(LABEL_UNITS) * math.ease.OutBack(math.min(elapsed / LABEL_TIME, 1))
	cam.Start3D2D(origin + view.z * size * LABEL_HEIGHT, view.plane, scale)
		drawLabel(roll)
	cam.End3D2D()
end

local function getLeaveScale(elapsed)
	local left = CFG.Duration + HOLD_TIME - elapsed

	return math.ease.OutCubic(math.Clamp(left / LEAVE_TIME, 0, 1))
end

local function drawRoll(roll, origin, direction, size, eyePos)
	local elapsed = CurTime() - roll.start
	local view = getView(direction)
	size = size * math.ease.OutBack(math.min(elapsed / APPEAR_TIME, 1)) * getLeaveScale(elapsed)
	if size <= 0.01 then return end

	local settled = elapsed - CFG.Duration
	if settled > 0 then
		cam.Start3D2D(origin + view.z * size * REST_HEIGHT, view.plane, size / LABEL_UNITS)
			drawBurst(settled)
		cam.End3D2D()
	end

	for i, config in ipairs(DICE) do
		local die, side, height = getDie(config, roll, i, origin, view, size, elapsed)
		drawShadow(origin, view, size, side, height)
		Aeris.Chatbox:DrawDie(die, eyePos, view)
	end

	if settled > 0 then drawResult(roll, origin, view, size, settled) end
end

local function getPlacement(ply, roll)
	local origin = Aeris.AnimationWheel:GetAnchor(ply, roll)
	local size = math.Clamp((origin.z - ply:GetPos().z) * SIZE_RATIO, MIN_SIZE, MAX_SIZE)

	return origin, math.max(size, origin:Distance(EyePos()) * FAR_RATIO)
end

local function isInFrame(ply, roll)
	if ply:ShouldDrawLocalPlayer() == false or Aeris.AnimationWheel:IsOverheadHidden(ply) then return false end

	local origin, size = getPlacement(ply, roll)
	local center = origin + Vector(0, 0, size)
	if math.abs(math.NormalizeAngle((center - EyePos()):Angle().p)) > MAX_PITCH then return false end

	local screen = center:ToScreen()
	local marginX, marginY = ScrW() * SCREEN_MARGIN, ScrH() * SCREEN_MARGIN
	if not screen.visible or screen.x < marginX or screen.x > ScrW() - marginX then return false end
	if screen.y < marginY or screen.y > ScrH() - marginY then return false end

	return not util.TraceLine({start = EyePos(), endpos = center, mask = MASK_SOLID_BRUSHONLY}).Hit
end

local function drawWorldRoll(ply, roll)
	if ply == LocalPlayer() and roll.onScreen ~= false then return end
	if Aeris.AnimationWheel:IsOverheadHidden(ply) then return end

	local origin, size = getPlacement(ply, roll)
	drawRoll(roll, origin, origin - EyePos(), size, EyePos())
end

local function drawScreenRoll(roll)
	local width, height = ScrW(), ScrH()
	local unit = HUD_DIE / RY(HUD_SIZE)
	local distance = width * unit / (2 * math.tan(math.rad(HUD_FOV / 2)))
	local origin = Vector(distance, 0, (0.5 - HUD_HEIGHT) * height * unit - HUD_DIE)
	local oldClipping = DisableClipping(true)

	cam.Start3D(vector_origin, angle_zero, HUD_FOV, 0, 0, width, height)
		cam.IgnoreZ(true)
		drawRoll(roll, origin, HUD_DIRECTION, HUD_DIE, vector_origin)
		cam.IgnoreZ(false)
	cam.End3D()
	DisableClipping(oldClipping)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/chatbox/draw-dice", function(isDepth, isSkybox)
	if isDepth or isSkybox or not next(rolls) then return end
	if not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end

	for ply, roll in pairs(rolls) do
		if IsValid(ply) == false or CurTime() - roll.start >= CFG.Duration + HOLD_TIME then
			rolls[ply] = nil
		else
			drawWorldRoll(ply, roll)
		end
	end
end)

hook.Add("HUDPaint", "aeris/chatbox/draw-own-dice", function()
	local ply = LocalPlayer()
	local roll = rolls[ply]
	if not roll or not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end

	if not roll.onScreen then roll.onScreen = not isInFrame(ply, roll) end
	if roll.onScreen then drawScreenRoll(roll) end
end)

