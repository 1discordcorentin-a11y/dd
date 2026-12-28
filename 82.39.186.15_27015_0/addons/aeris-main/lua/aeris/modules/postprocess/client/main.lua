-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/postprocess/client/main.lua
local PostProcess = Aeris.PostProcess
local CONFIG = PostProcess.Config

local COOKIE = "aeris_postprocess"
local HOOK_ID = "aeris/postprocess/render"
local DEPTH_HOOK_ID = "aeris/postprocess/focus-depth"
local SAVE_DELAY = 0.5

local BRIGHTNESS_RANGE = 0.25
local CONTRAST_RANGE = 0.6
local TEMPERATURE_RANGE = 0.12
local TINT_RANGE = 0.08

local BLOOM_MULTIPLY = 1.5
local BLOOM_SIZE = 20
local BLOOM_PASSES = 2

local SHARPEN_CONTRAST = 2
local SHARPEN_MIN_DISTANCE = 0.5
local SHARPEN_DISTANCE = 2.5

local SUN_DARKEN = 0.9
local SUN_MULTIPLY = 3
local SUN_MIN_SIZE = 0.02
local SUN_SIZE = 0.13
local SUN_DISTANCE = 4096
local SUN_TRACE = 32768
local SUN_MIN_DOT = 0.7
local SUN_FADE_SPEED = 4

local VIGNETTE_SEGMENTS = 64
local VIGNETTE_RINGS = 12
local VIGNETTE_WIDTH = 0.9
local VIGNETTE_OUTER = 6
local VIGNETTE_FAR = 1
local VIGNETTE_NEAR = 0.3

local FOCUS_BLUR = 8
local FOCUS_MIN_RANGE = 150
local FOCUS_RANGE = 1350
local FOCUS_MIN_RADIUS = 0.2
local FOCUS_RADIUS = 2
local FOCUS_HULL = Vector(20, 20, 20)
local FOCUS_DEPTH_SCALE = 4000
local FOCUS_FADE_START = 0.7
local FOCUS_SPEED = 6

local MOTION_FULL_SPEED = 700
local MOTION_FULL_TURN = 220
local MOTION_TURN_WEIGHT = MOTION_FULL_SPEED / MOTION_FULL_TURN
local MOTION_ALPHA = 0.85
local MOTION_ADD = 0.35
local MOTION_MIN_ADD = 0.06
local MOTION_DELAY = 1 / 120
local MOTION_SMOOTH = 8
local MOTION_TELEPORT = 5000

local OUTLINE_MAX_THRESHOLD = 0.6
local OUTLINE_MIN_THRESHOLD = 0.05

local TILT_MAX_PASSES = 12
local TILT_MIN_HEIGHT = 0.1
local TILT_HEIGHT = 0.4

local GRAIN_ALPHA = 80
local GRAIN_TEXTURE_SIZE = 256
local GRAIN_MIN_SCALE = 0.4
local GRAIN_SCALE = 1.6
local GRAIN_RATE = 24

local GRAIN_MATERIAL = CreateMaterial("AerisPostProcessGrain", "UnlitGeneric", {
	["$basetexture"] = "engine/noise-blur-256x256",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$ignorez"] = 1
})

local VIGNETTE_MATERIAL = CreateMaterial("AerisPostProcessVignette", "UnlitGeneric", {
	["$basetexture"] = "vgui/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$nocull"] = 1,
	["$ignorez"] = 1
})

local vignetteMesh
local sunVisibility = 0
local focusStrength = 0
local focusDistance = 0
local motionStrength = 0
local motionOrigin = Vector()
local motionForward = Vector(1, 0, 0)
local passes = {}
local bypass = false

local function AddVignetteVertex(angle, radius, alpha)
	mesh.Position(Vector(math.cos(angle) * radius, math.sin(angle) * radius, 0))
	mesh.TexCoord(0, 0, 0)
	mesh.Color(0, 0, 0, alpha)
	mesh.AdvanceVertex()
end

local function GetVignetteRing(ring)
	if ring > VIGNETTE_RINGS then return VIGNETTE_OUTER, 255 end

	local progress = ring / VIGNETTE_RINGS

	return 1 + progress * VIGNETTE_WIDTH, math.ease.InOutSine(progress) * 255
end

local function BuildVignette()
	vignetteMesh = Mesh()

	mesh.Begin(vignetteMesh, MATERIAL_QUADS, VIGNETTE_SEGMENTS * (VIGNETTE_RINGS + 1))

	for ring = 0, VIGNETTE_RINGS do
		local inner, innerAlpha = GetVignetteRing(ring)
		local outer, outerAlpha = GetVignetteRing(ring + 1)

		for segment = 1, VIGNETTE_SEGMENTS do
			local from = (segment - 1) / VIGNETTE_SEGMENTS * math.pi * 2
			local to = segment / VIGNETTE_SEGMENTS * math.pi * 2

			AddVignetteVertex(from, inner, innerAlpha)
			AddVignetteVertex(from, outer, outerAlpha)
			AddVignetteVertex(to, outer, outerAlpha)
			AddVignetteVertex(to, inner, innerAlpha)
		end
	end

	mesh.End()
end

local builders = {}

function builders.colors(values)
	local temperature = values.temperature / 100 * TEMPERATURE_RANGE
	local tint = values.tint / 100 * TINT_RANGE
	local modify = {
		["$pp_colour_addr"] = temperature,
		["$pp_colour_addg"] = -tint,
		["$pp_colour_addb"] = -temperature,
		["$pp_colour_brightness"] = values.brightness / 100 * BRIGHTNESS_RANGE,
		["$pp_colour_contrast"] = 1 + values.contrast / 100 * CONTRAST_RANGE,
		["$pp_colour_colour"] = 1 + values.saturation / 100,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
		["$pp_colour_inv"] = 0
	}

	return function()
		DrawColorModify(modify)
	end
end

function builders.bloom(values)
	local darken = values.threshold / 100
	local multiply = values.intensity / 100 * BLOOM_MULTIPLY
	local size = values.size / 100 * BLOOM_SIZE

	return function()
		DrawBloom(darken, multiply, size, size, BLOOM_PASSES, 1, 1, 1, 1)
	end
end

function builders.sharpen(values)
	local contrast = values.strength / 100 * SHARPEN_CONTRAST
	local distance = SHARPEN_MIN_DISTANCE + values.radius / 100 * SHARPEN_DISTANCE

	return function()
		DrawSharpen(contrast, distance)
	end
end

local function UpdateSunVisibility(eye, direction)
	local tr = util.TraceLine({
		start = eye,
		endpos = eye + direction * SUN_TRACE,
		mask = MASK_OPAQUE
	})
	local target = (tr.HitSky or not tr.Hit) and 1 or 0

	sunVisibility = math.Approach(sunVisibility, target, FrameTime() * SUN_FADE_SPEED)
end

function builders.sunbeams(values)
	local multiply = values.intensity / 100 * SUN_MULTIPLY
	local size = SUN_MIN_SIZE + values.size / 100 * SUN_SIZE

	return function()
		local direction = Aeris.Weather.GetSunDirection()
		local facing = (direction:Dot(EyeVector()) - SUN_MIN_DOT) / (1 - SUN_MIN_DOT)
		if facing <= 0 or direction.z <= 0 then return end

		local eye = EyePos()
		UpdateSunVisibility(eye, direction)

		local state = Aeris.Weather.State
		local strength = multiply * facing * sunVisibility * state.daylight * (1 - state.dark)
		if strength <= 0 then return end

		local screen = (eye + direction * SUN_DISTANCE):ToScreen()
		DrawSunbeams(SUN_DARKEN, strength, size, screen.x / ScrW(), screen.y / ScrH())
	end
end

function builders.vignette(values)
	if not vignetteMesh then BuildVignette() end

	local alpha = values.intensity / 100
	local radius = Lerp(values.size / 100, VIGNETTE_FAR, VIGNETTE_NEAR)
	local matrix = Matrix()

	return function()
		local halfW, halfH = ScrW() / 2, ScrH() / 2
		matrix:Identity()
		matrix:Translate(Vector(halfW, halfH, 0))
		matrix:Scale(Vector(halfW * radius, halfH * radius, 1))

		VIGNETTE_MATERIAL:SetFloat("$alpha", alpha)
		render.SetMaterial(VIGNETTE_MATERIAL)
		cam.Start2D()
			cam.PushModelMatrix(matrix)
				vignetteMesh:Draw()
			cam.PopModelMatrix()
		cam.End2D()
	end
end

local function UpdateFocus(range)
	local eye = EyePos()
	local tr = util.TraceHull({
		start = eye,
		endpos = eye + EyeVector() * range,
		mins = -FOCUS_HULL,
		maxs = FOCUS_HULL,
		filter = LocalPlayer(),
		mask = MASK_SHOT
	})
	local step = math.min(FrameTime() * FOCUS_SPEED, 1)
	local found = IsValid(tr.Entity)
	local target = found and math.Clamp((1 - tr.Fraction) / (1 - FOCUS_FADE_START), 0, 1) or 0

	focusStrength = Lerp(step, focusStrength, target)
	if found then focusDistance = Lerp(step, focusDistance, range * tr.Fraction) end
end

function builders.focus(values)
	local blur = values.intensity / 100 * FOCUS_BLUR
	local range = FOCUS_MIN_RANGE + values.range / 100 * FOCUS_RANGE
	local radius = FOCUS_MIN_RADIUS + values.radius / 100 * FOCUS_RADIUS

	return function()
		UpdateFocus(range)
		if focusStrength < 0.02 then return end

		DrawBokehDOF(blur * focusStrength, focusDistance / FOCUS_DEPTH_SCALE, radius)
	end
end

local function UpdateMotion()
	local frame = FrameTime()
	if frame <= 0 then return end

	local eye, forward = EyePos(), EyeVector()
	local speed = eye:Distance(motionOrigin) / frame
	local turn = math.deg(math.acos(math.Clamp(forward:Dot(motionForward), -1, 1))) / frame
	motionOrigin, motionForward = eye, forward
	if speed > MOTION_TELEPORT then speed = 0 end

	local target = math.min((speed + turn * MOTION_TURN_WEIGHT) / MOTION_FULL_SPEED, 1)
	motionStrength = Lerp(math.min(frame * MOTION_SMOOTH, 1), motionStrength, target)
end

function builders.motion(values)
	local alpha = values.intensity / 100 * MOTION_ALPHA
	local add = Lerp(values.length / 100, MOTION_ADD, MOTION_MIN_ADD)

	return function()
		UpdateMotion()
		if motionStrength < 0.02 or LocalPlayer().AerisDarkZoneEffect then return end

		DrawMotionBlur(add, alpha * motionStrength, MOTION_DELAY)
	end
end

function builders.outline(values)
	local threshold = Lerp(values.strength / 100, OUTLINE_MAX_THRESHOLD, OUTLINE_MIN_THRESHOLD)

	return function()
		DrawSobel(threshold)
	end
end

function builders.tiltshift(values)
	local count = math.ceil(values.intensity / 100 * TILT_MAX_PASSES)
	local height = TILT_MIN_HEIGHT + values.size / 100 * TILT_HEIGHT

	return function()
		DrawToyTown(count, math.floor(ScrH() * height))
	end
end

function builders.grain(values)
	local alpha = values.intensity / 100 * GRAIN_ALPHA
	local tile = GRAIN_TEXTURE_SIZE * (GRAIN_MIN_SCALE + values.size / 100 * GRAIN_SCALE)
	local offsetU, offsetV, nextShift = 0, 0, 0

	return function()
		if RealTime() >= nextShift then
			nextShift = RealTime() + 1 / GRAIN_RATE
			offsetU, offsetV = math.random(), math.random()
		end

		local w, h = ScrW(), ScrH()
		cam.Start2D()
			surface.SetMaterial(GRAIN_MATERIAL)
			surface.SetDrawColor(255, 255, 255, alpha)
			surface.DrawTexturedRectUV(0, 0, w, h, offsetU, offsetV, offsetU + w / tile, offsetV + h / tile)
		cam.End2D()
	end
end

local ORDER = {
	"focus", "motion", "sunbeams", "bloom", "outline", "colors", "sharpen", "tiltshift", "vignette", "grain"
}

local function Render()
	for i = 1, #passes do
		passes[i]()
	end
end

local function NeedsDepth()
	if focusStrength >= 0.01 then return true end
end

local function Rebuild()
	local active = PostProcess.Enabled and not bypass
	passes = {}

	if active and PostProcess.Effects.focus.on then
		hook.Add("NeedsDepthPass", DEPTH_HOOK_ID, NeedsDepth)
	else
		hook.Remove("NeedsDepthPass", DEPTH_HOOK_ID)
	end

	if active then
		for _, id in ipairs(ORDER) do
			local values = PostProcess.Effects[id]
			if values.on then passes[#passes + 1] = builders[id](values) end
		end
	end

	if #passes == 0 then
		hook.Remove("RenderScreenspaceEffects", HOOK_ID)

		return
	end

	hook.Add("RenderScreenspaceEffects", HOOK_ID, Render)
end

local function Sanitize(source)
	source = istable(source) and source or {}
	local effects = {}

	for _, effect in ipairs(CONFIG.Effects) do
		local from = source[effect.id]
		local values = {on = istable(from) and from.on ~= false}

		for _, param in ipairs(effect.params) do
			local value = istable(from) and tonumber(from[param.id]) or param.default
			values[param.id] = math.Clamp(math.Round(value), param.min, param.max)
		end

		effects[effect.id] = values
	end

	return effects
end

local function Save()
	cookie.Set(COOKIE, util.TableToJSON({
		enabled = PostProcess.Enabled,
		preset = PostProcess.Preset,
		effects = PostProcess.Effects,
		saved = PostProcess.Saved
	}))
end

local function Commit()
	Rebuild()
	timer.Create("aeris/postprocess/save", SAVE_DELAY, 1, Save)
end

local function Load()
	local data = util.JSONToTable(cookie.GetString(COOKIE, "")) or {}

	PostProcess.Enabled = data.enabled == true
	PostProcess.Preset = isstring(data.preset) and data.preset or nil
	PostProcess.Effects = Sanitize(data.effects)
	PostProcess.Saved = {}

	for _, preset in ipairs(istable(data.saved) and data.saved or {}) do
		if not istable(preset) or not isstring(preset.name) then continue end

		table.insert(PostProcess.Saved, {name = preset.name, effects = Sanitize(preset.effects)})
	end

	Rebuild()
end

function PostProcess:SetEnabled(enabled)
	self.Enabled = enabled
	Commit()
end

function PostProcess:SetEffect(id, enabled)
	self.Effects[id].on = enabled
	self.Preset = nil
	if enabled then self.Enabled = true end
	Commit()
end

function PostProcess:SetValue(id, param, value)
	if self.Effects[id][param] == value then return end

	self.Effects[id][param] = value
	self.Preset = nil
	Commit()
end

function PostProcess:ApplyPreset(key, effects)
	self.Effects = Sanitize(effects)
	self.Preset = key
	self.Enabled = true
	Commit()
end

function PostProcess:Reset()
	self.Effects = Sanitize()
	self.Preset = nil
	self.Enabled = false
	Commit()
end

function PostProcess:SavePreset(name)
	name = string.Trim(utf8.sub(utf8.force(string.Trim(name)), 1, CONFIG.MaxNameLength))
	if name == "" then return end

	local saved = self.Saved
	local index = #saved + 1

	for i, preset in ipairs(saved) do
		if preset.name == name then index = i end
	end

	if index > CONFIG.MaxSaved then return end

	saved[index] = {name = name, effects = table.Copy(self.Effects)}
	self.Preset = "saved:" .. name
	Commit()
end

function PostProcess:DeletePreset(name)
	for i, preset in ipairs(self.Saved) do
		if preset.name ~= name then continue end

		table.remove(self.Saved, i)
		break
	end

	if self.Preset == "saved:" .. name then self.Preset = nil end
	Commit()
end

function PostProcess:SetBypass(enabled)
	if bypass == enabled then return end

	bypass = enabled
	Rebuild()
end

Load()

