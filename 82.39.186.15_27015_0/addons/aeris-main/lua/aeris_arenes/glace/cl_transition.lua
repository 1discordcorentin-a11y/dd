-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/glace/cl_transition.lua
local CONFIG = include("aeris_arenes/glace/sh_epreuve.lua")

local MAT_PATTERN = Material("pokemon/circhester_glace/ui/transition_pattern")
local MAT_EMBLEM = Material("pokemon/circhester_glace/ui/transition_emblem")
local MAT_SHADOW_DOWN = Material("gui/gradient_down")
local MAT_SHADOW_UP = Material("gui/gradient_up")
local SOUND_START = "pokemon/circhester_glace/depart.wav"
local COLOR_EMBLEM_SHADOW = Color(0, 0, 0, 110)
local COLOR_BAR_SHADOW = Color(0, 0, 0, 140)
local CLOSE_END = 0.3
local OPEN_END = 0.6
local KEEP_END = 2.0
local FADE_START = CONFIG.TRANSITION_REVEAL
local BAR_TILT = math.rad(2)
local BAR_REST = 0.1
local BAR_SHADOW = 0.035
local PATTERN_ANGLE = math.rad(-25)
local TILE_HEIGHT = 256 / 1080
local TILE_ASPECT = 176 / 256
local SCROLL_SPEED = 0.35
local EMBLEM_SIZE = 0.5
local EMBLEM_SHADOW_OFFSET = 0.012
local EMBLEM_OVERSHOOT = 1.12

local startTime

local function smooth(t)
	t = math.Clamp(t, 0, 1)

	return t * t * (3 - 2 * t)
end

local function barClosure(t)
	if t < CLOSE_END then return smooth(t / CLOSE_END) end
	if t < OPEN_END then return 1 - smooth((t - CLOSE_END) / (OPEN_END - CLOSE_END)) end
	if t < KEEP_END then return 0 end

	return smooth((t - KEEP_END) / (FADE_START - KEEP_END))
end

local function emblemScale(t)
	if t < CLOSE_END or t > FADE_START then return 0 end
	if t > KEEP_END then return 1 - smooth((t - KEEP_END) / (FADE_START - KEEP_END)) end

	local pop = (t - CLOSE_END) / (OPEN_END - CLOSE_END)
	if pop < 0.7 then return EMBLEM_OVERSHOOT * smooth(pop / 0.7) end

	return Lerp(smooth((pop - 0.7) / 0.3), EMBLEM_OVERSHOOT, 1)
end

local function drawPattern(w, h, t)
	local tileW, tileH = h * TILE_HEIGHT * TILE_ASPECT, h * TILE_HEIGHT
	local cos, sin = math.cos(-PATTERN_ANGLE), math.sin(-PATTERN_ANGLE)
	local scroll = t * SCROLL_SPEED
	local function vertex(x, y)
		local rx, ry = x * cos - y * sin, x * sin + y * cos

		return {x = x, y = y, u = rx / tileW + scroll, v = ry / tileH}
	end
	surface.SetMaterial(MAT_PATTERN)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly({vertex(0, 0), vertex(w, 0), vertex(w, h), vertex(0, h)})
end

local function drawEmblem(w, h, scale)
	if scale <= 0 then return end

	local size = h * EMBLEM_SIZE * scale
	local x, y = (w - size) * 0.5, (h - size) * 0.5
	local offset = h * EMBLEM_SHADOW_OFFSET
	surface.SetMaterial(MAT_EMBLEM)
	surface.SetDrawColor(COLOR_EMBLEM_SHADOW)
	surface.DrawTexturedRect(x + offset, y + offset, size, size)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(x, y, size, size)
end

local function drawBar(w, h, edgeY, top)
	local slope = math.tan(BAR_TILT) * w * 0.5
	local leftY, rightY = edgeY + slope, edgeY - slope
	local far = top and -h or 2 * h
	local shadow = h * BAR_SHADOW * (top and 1 or -1)
	draw.NoTexture()
	surface.SetDrawColor(0, 0, 0, 255)
	if top then
		surface.DrawPoly({{x = 0, y = far}, {x = w, y = far}, {x = w, y = rightY}, {x = 0, y = leftY}})
	else
		surface.DrawPoly({{x = 0, y = leftY}, {x = w, y = rightY}, {x = w, y = far}, {x = 0, y = far}})
	end

	surface.SetMaterial(top and MAT_SHADOW_DOWN or MAT_SHADOW_UP)
	surface.SetDrawColor(COLOR_BAR_SHADOW)
	local v0, v1 = top and 0 or 1, top and 1 or 0
	local strip = {
		{x = 0, y = leftY, u = 0, v = v0},
		{x = w, y = rightY, u = 1, v = v0},
		{x = w, y = rightY + shadow, u = 1, v = v1},
		{x = 0, y = leftY + shadow, u = 0, v = v1},
	}
	if not top then strip = {strip[4], strip[3], strip[2], strip[1]} end
	surface.DrawPoly(strip)
end

net.Receive("aeris/arenes/glace/epreuve/transition", function()
	startTime = RealTime()
	local entering = net.ReadBool()
	if entering then surface.PlaySound(SOUND_START) end
	hook.Run("aeris/arenes/glace/transition-started", entering)
end)

hook.Add("DrawOverlay", "aeris/arenes/glace/transition", function()
	if not startTime then return end

	local t = RealTime() - startTime
	if t > CONFIG.TRANSITION_TIME then
		startTime = nil

		return
	end

	local w, h = ScrW(), ScrH()
	if t >= FADE_START then
		local alpha = 255 * (1 - smooth((t - FADE_START) / (CONFIG.TRANSITION_TIME - FADE_START)))
		surface.SetDrawColor(0, 0, 0, alpha)
		surface.DrawRect(0, 0, w, h)

		return
	end

	if t >= CLOSE_END then
		drawPattern(w, h, t)
		drawEmblem(w, h, emblemScale(t))
	end

	local closure = barClosure(t)
	local rest = h * BAR_REST
	drawBar(w, h, Lerp(closure, rest, h * 0.5), true)
	drawBar(w, h, Lerp(closure, h - rest, h * 0.5), false)
end)

