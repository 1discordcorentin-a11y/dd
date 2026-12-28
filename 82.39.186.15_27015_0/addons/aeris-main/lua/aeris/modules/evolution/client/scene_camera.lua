-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/evolution/client/scene_camera.lua
local SCENE = Aeris.Evolution.Scene
local CFG = SCENE.Config
local smooth = SCENE.Smooth

local FOV, MAX_FOV = 48, 100
local FOV_RATIO = 0.75
local BAR_SIZE = 0.1
local FRAME_MARGIN = 1.08
local SURFACE_MARGIN = 14
local HULL = Vector(6, 6, 6)
local ANGLES, WINDOW = 24, 2
local FRONT_OFFSET = 32
local LOOK_HEIGHT, MAX_PUSH, ROOM_WEIGHT = 0.45, 1.18, 4
local BLEND_IN, BLEND_OUT = 1.1, 0.75
local DIP_TIME = 0.3
local DIM_LEVEL = 0.62
local TYPE_SPEED = 42
local BUBBLE_W, BUBBLE_H = 900, 128
local BUBBLE_MARGIN = 26
local UP = Vector(0, 0, 1)

local Clamp, rad, tan, atan = math.Clamp, math.rad, math.tan, math.atan

local active
local released

local function getDirection(yaw, pitch)
	return Angle(pitch, yaw, 0):Forward()
end

local function getFrame(size)
	return math.max(size.height * 0.5, size.radius * 0.5) * FRAME_MARGIN
end

local function getDistance(size, fov)
	return getFrame(size) / (tan(rad(fov) * 0.5) * FOV_RATIO * (1 - BAR_SIZE * 2)) + size.radius * 0.3
end

local function trace(from, to)
	return util.TraceHull({
		start = from,
		endpos = to,
		mins = -HULL,
		maxs = HULL,
		mask = MASK_SOLID,
		filter = function(ent) return ent:IsPlayer() == false and ent:IsNPC() == false and ent:IsNextBot() == false end,
	})
end

local function getCenter(scene, height)
	local base = scene.pos + UP * math.min(height, scene.old.size.height) * 0.4
	local result = trace(base, scene.pos + UP * height)

	return result.StartSolid and scene.pos + UP * height or result.HitPos
end

local function getRoom(center, yaw, pitch, distance)
	local result = trace(center, center + getDirection(yaw, pitch) * distance)

	return result.StartSolid and 0 or result.Fraction
end

local function findYaw(scene, size, low, high, wanted, avoided)
	local center = getCenter(scene, size.height * LOOK_HEIGHT)
	local distance, clear = getDistance(size, FOV) * MAX_PUSH, {}
	for i = 0, ANGLES - 1 do
		local yaw = i * 360 / ANGLES
		clear[i] = math.min(getRoom(center, yaw, low, distance), getRoom(center, yaw, high, distance))
	end

	local best, bestScore = wanted, -math.huge
	for i = 0, ANGLES - 1 do
		local yaw, room = i * 360 / ANGLES, 1
		for step = 0, WINDOW do
			room = math.min(room, clear[(i + step) % ANGLES])
		end
		local score = room * ROOM_WEIGHT - math.abs(math.AngleDifference(yaw, wanted)) / 180
		if avoided and math.abs(math.AngleDifference(yaw, avoided)) < 30 then score = score - 0.3 end
		if score > bestScore then best, bestScore = yaw, score end
	end

	return best
end

function SCENE:TakeCamera(scene)
	active = {scene = scene, start = CurTime()}
	released = nil
	active.first = findYaw(scene, scene.new.size, -7, -3, scene.yaw + FRONT_OFFSET)
	active.second = findYaw(scene, scene.new.size, 5, -4, scene.yaw - FRONT_OFFSET - 15, active.first)
	self.HasCamera = true
	if IsValid(Aeris.Evolution.vFrame) then Aeris.Evolution.vFrame:Remove() end
end

function SCENE:ReleaseCamera(scene)
	if not active or active.scene ~= scene then return end

	released = {time = CurTime(), isFirstPerson = active.isFirstPerson}
	active = nil
	self.HasCamera = false
end

function SCENE:HasCameraOn(scene)
	return active ~= nil and active.scene == scene
end

function SCENE:GetDim(now)
	if not active then return 0 end

	local age = now - active.scene.start
	local flash = 0.3 * smooth(CFG.Morph, CFG.Burst, age)

	return (DIM_LEVEL + flash) * smooth(0.2, 1.8, age) * (1 - smooth(CFG.Burst, CFG.Burst + 0.25, age) * 0.55)
		* (1 - smooth(CFG.Duration - 1.6, CFG.Duration - 0.4, age))
end

function SCENE:IsInTheWay(ply)
	if not active or ply == LocalPlayer() then return false end

	local scene = active.scene
	local center = scene.pos + UP * scene.new.size.height * 0.5
	local size = ply:BoundingRadius() + 30

	return util.DistanceToLine(EyePos(), center, ply:WorldSpaceCenter()) < size
end

local function placeCamera(scene, height, look, distance, yaw, pitch)
	local center = getCenter(scene, height * look) + scene.sway
	local wanted = center + getDirection(yaw, pitch) * distance
	local result = trace(center, wanted)
	local origin = result.StartSolid and wanted or result.HitPos
	local isBreaching = scene.surface and scene.pos.z + scene.new.size.height > scene.surface
	if isBreaching then origin.z = math.max(origin.z, scene.surface + SURFACE_MARGIN + distance * 0.12) end
	local missing = distance / math.max(origin:Distance(center), 1)
	local fov = math.deg(atan(tan(rad(FOV) * 0.5) * missing)) * 2

	fov = Clamp(fov, FOV, MAX_FOV)

	return {center = center, origin = origin, angles = (center - origin):Angle(), fov = fov}
end

local function getShot(scene, age)
	local old, new = scene.old.size, scene.new.size
	if age < CFG.Burst then
		local grow = smooth(CFG.Morph - 0.6, CFG.Morph + 0.7, age)
		local size = {height = Lerp(grow, old.height, new.height), radius = Lerp(grow, old.radius, new.radius)}
		local push = Lerp(smooth(0, CFG.Morph, age), 1.35, 1) + 0.18 * grow
		local yaw = active.first + 30 * smooth(0, CFG.Burst, age)

		return placeCamera(scene, size.height, LOOK_HEIGHT, getDistance(size, FOV) * push, yaw, Lerp(grow, -7, -3))
	end

	local after = age - CFG.Burst
	local push = 0.88 + 0.3 * math.ease.OutCubic(Clamp(after / 0.7, 0, 1)) - 0.05 * after

	return placeCamera(scene, new.height, LOOK_HEIGHT, getDistance(new, FOV) * push, active.second + 8 * after, 5 - 3 * after)
end

local function turnAround(first, second, part)
	local center = second.center
	local from, to = first.origin - center, second.origin - center
	local arm = LerpAngle(part, from:Angle(), to:Angle()):Forward() * Lerp(part, from:Length(), to:Length())
	local origin = part > 0 and trace(center, center + arm).HitPos or first.origin
	local aim = LerpAngle(part, (center - first.origin):Angle(), (center - second.origin):Angle())
	local offset = first.angles - (center - first.origin):Angle()
	offset:Normalize()

	return {origin = origin, angles = aim + offset * (1 - part), fov = Lerp(part, first.fov, second.fov)}
end

local function shake(view, age)
	local charge = 0.35 * smooth(CFG.Morph, CFG.Burst, age) * (age < CFG.Burst and 1 or 0)
	local hit = age >= CFG.Burst and 2.2 * math.exp(-(age - CFG.Burst) * 5) or 0
	local power, time = charge + hit, age * 31
	view.angles:Add(Angle(math.sin(time) * power, math.cos(time * 0.83) * power, math.sin(time * 0.61) * power * 0.6))
end

hook.Add("CalcView", "aeris/evolution/camera", function(ply, origin, angles, fov)
	if not active or ply ~= LocalPlayer() then return end

	local age = CurTime() - active.scene.start
	local view = getShot(active.scene, age)
	local player = Aeris.ThirdPerson:GetView(ply, origin, angles, fov)
	active.isFirstPerson = not player or player.drawviewer ~= true
	if active.isFirstPerson == false then
		local part = smooth(0, BLEND_IN, age) * (1 - smooth(CFG.Duration - BLEND_OUT, CFG.Duration, age))
		if part < 1 then view = turnAround(player, view, part) end
	end
	shake(view, age)
	view.drawviewer = true

	return view
end)

hook.Add("InputMouseApply", "aeris/evolution/lock-view", function()
	if active then return true end
end)

hook.Add("HUDShouldDraw", "aeris/evolution/hide-hud", function()
	if active then return false end
end)

hook.Add("Aeris:Loaded", "aeris/evolution/hide-hud", function()
	local shouldDraw = Aeris.HUD.ShouldDraw

	function Aeris.HUD.ShouldDraw()
		if active then return false end

		return shouldDraw()
	end
end)

hook.Add("RenderScreenspaceEffects", "aeris/evolution/bloom", function()
	if not active then return end

	local age = CurTime() - active.scene.start
	local charge = smooth(CFG.Coat, CFG.Burst, age) * (1 - smooth(CFG.Burst + 0.3, CFG.Burst + 1.6, age))
	if charge > 0.01 then DrawBloom(0.8, 0.4 * charge, 14, 14, 2, 1, 1, 1, 1) end
end)

local function drawBars(w, h, age)
	local open = smooth(0, 0.7, age) * (1 - smooth(CFG.Duration - 0.6, CFG.Duration, age))
	local size = math.ceil(h * BAR_SIZE * open)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, w, size)
	surface.DrawRect(0, h - size, w, size)
end

local function drawBubble(w, h, sText, age, alpha)
	if alpha <= 0 then return end

	local wide, tall = RY(BUBBLE_W), RY(BUBBLE_H)
	local x, y = (w - wide) / 2, h - tall - RY(BUBBLE_MARGIN) + RY(30) * (1 - alpha)
	local visible = utf8.sub(sText, 1, math.max(math.floor(age * TYPE_SPEED), 1))
	surface.SetAlphaMultiplier(alpha)
	Aeris.NPC.UI.DrawPanel(RY(22), x, y, wide, tall)
	draw.SimpleText(visible, Aeris:Font(33, "SemiBold"), w / 2, y + tall / 2, Aeris.HUD.Colors.Text, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function drawSkip(w, h, alpha)
	if alpha <= 0 then return end

	local font = Aeris.HUD.Font(15, "Medium")
	surface.SetAlphaMultiplier(alpha)
	draw.SimpleText("Espace : passer", font, w - RY(40), h * BAR_SIZE * 0.5, color_white, TEXT_ALIGN_RIGHT,
		TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function getName(sId)
	return Aeris.Config.Pokemons[sId].name
end

local function drawFlash(w, h, age)
	local flash = smooth(CFG.Burst - 0.12, CFG.Burst, age) * (1 - smooth(CFG.Burst + 0.06, CFG.Burst + 0.55, age))
	if flash <= 0 then return end

	surface.SetDrawColor(255, 255, 255, 255 * flash)
	surface.DrawRect(0, 0, w, h)
end

local function drawDip(w, h, alpha)
	if alpha <= 0 then return end

	surface.SetDrawColor(0, 0, 0, 255 * alpha)
	surface.DrawRect(0, 0, w, h)
end

hook.Add("DrawOverlay", "aeris/evolution/cinematic", function()
	if not active and not released or gui.IsGameUIVisible() then return end

	local w, h, now = ScrW(), ScrH(), CurTime()
	if not active then
		local part = (now - released.time) / DIP_TIME
		if released.isFirstPerson and part < 1 then return drawDip(w, h, 1 - part) end
		released = nil

		return
	end

	local scene = active.scene
	local age = now - scene.start
	local sOld, sNew = getName(scene.old.id), getName(scene.new.id)
	drawFlash(w, h, age)
	drawBars(w, h, age)
	drawBubble(w, h, "Quoi ? " .. sOld .. " évolue !", age - 0.4,
		smooth(0.35, 0.6, age) * (1 - smooth(CFG.Morph - 0.4, CFG.Morph - 0.1, age)))
	drawBubble(w, h, "Félicitations ! " .. sOld .. " a évolué en " .. sNew .. " !", age - CFG.Burst - 0.7,
		smooth(CFG.Burst + 0.65, CFG.Burst + 0.9, age) * (1 - smooth(CFG.Duration - 0.5, CFG.Duration - 0.2, age)))
	drawSkip(w, h, smooth(CFG.SkipDelay, CFG.SkipDelay + 0.3, age) * (1 - smooth(CFG.Burst, CFG.Burst + 0.3, age)))
	if active.isFirstPerson then
		drawDip(w, h, 1 - smooth(0, DIP_TIME, age) + smooth(CFG.Duration - DIP_TIME, CFG.Duration, age))
	end
end)

