-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_tidal_wave/cl_screen.lua
local FOLDER = "aeris/attacks/tidal_wave/"
local CAST = {
	time = 1.9, rise = 0.32, hold = 0.12, fall = 0.75, peak = 0.12, tint = 0.3, drops = 10, dropDelay = 0.15,
	shake = 2.6, shakeTime = 0.8, warp = 0.03,
}
local HIT = {
	time = 3.6, rise = 0.24, hold = 0.42, fall = 0.8, peak = 1.2, tint = 0.62, drops = 26, dropDelay = 0.75,
	shake = 9, shakeTime = 0.9, warp = 0.2, bubbles = 24,
}
local COLUMNS = 32
local PUFFS = 78
local WARP_MATERIAL = "effects/water_warp01"
local SHAKE_FREQUENCY = 9
local WATER_HIGH, WATER_LOW = Color(70, 205, 235), Color(12, 82, 168)

local sin, Clamp, Rand = math.sin, math.Clamp, math.Rand

local Screen = {}
local effect
local froth, lens, bubble
local gradientUp, gradientDown = Material("vgui/gradient-u"), Material("vgui/gradient-d")
local gradientLeft, gradientRight = Material("vgui/gradient-l"), Material("vgui/gradient-r")

local function smoothstep(low, high, value)
	local part = Clamp((value - low) / (high - low), 0, 1)

	return part * part * (3 - 2 * part)
end

local function getLevel(style, age)
	if age < style.rise then return style.peak * smoothstep(0, style.rise, age) end

	return style.peak * (1 - smoothstep(style.rise + style.hold, style.rise + style.hold + style.fall, age))
end

local function createDrops(style)
	local drops = {}
	for i = 1, style.drops do
		local x = Rand(0, 1)
		if style == CAST then x = i % 2 == 0 and Rand(0, 0.2) or Rand(0.8, 1) end
		drops[i] = {
			x = x, y = Rand(0.02, 0.85), size = Rand(0.018, 0.055), start = style.dropDelay + Rand(0, 0.35),
			wait = Rand(0.1, 0.9), speed = Rand(0.12, 0.5), life = Rand(1.1, 2.3), sway = Rand(0, 6),
		}
	end

	return drops
end

local function createBubbles(style)
	local bubbles = {}
	for i = 1, style.bubbles or 0 do
		bubbles[i] = {x = Rand(0, 1), y = Rand(0.7, 1.3), size = Rand(0.008, 0.03), speed = Rand(0.6, 1.5), sway = Rand(0, 6)}
	end

	return bubbles
end

local function createPuffs()
	local puffs = {}
	for i = 1, PUFFS do
		puffs[i] = {
			x = (i - 0.5) / PUFFS + Rand(-0.01, 0.01), shift = Rand(-0.02, 0.055), size = Rand(0.05, 0.19),
			angle = Rand(0, 360), spin = Rand(-50, 50), sway = Rand(0, 6),
		}
	end

	return puffs
end

local function start(style)
	if effect and effect.style == HIT and style == CAST then return end

	froth = froth or Material(FOLDER .. "embrun.png", "smooth")
	lens = lens or Material(FOLDER .. "lentille.png", "smooth")
	bubble = bubble or Material(FOLDER .. "goutte.png", "smooth")
	effect = {
		style = style,
		start = CurTime(),
		drops = createDrops(style),
		bubbles = createBubbles(style),
		puffs = createPuffs(),
	}
	util.ScreenShake(EyePos(), style.shake, SHAKE_FREQUENCY, style.shakeTime, 0, true)
end

local function getFront(part, age, level)
	local swell = sin(part * 9 + age * 7) * 0.035 + sin(part * 21 - age * 5) * 0.014

	return 1 - level - swell * math.min(level * 3, 1)
end

local corners = {{}, {}, {}, {}}

local function drawBand(x, wide, left, right, height)
	for i, corner in ipairs(corners) do
		local isRight, isLow = i == 2 or i == 3, i > 2
		corner.x = isRight and x + wide or x
		corner.y = (isRight and right or left) + (isLow and height or 0)
		corner.u, corner.v = isRight and 1 or 0, isLow and 1 or 0
	end
	surface.DrawPoly(corners)
end

local function drawSheet(w, h, age, level, style)
	local step = w / COLUMNS
	for i = 0, COLUMNS - 1 do
		local left, right = getFront(i / COLUMNS, age, level) * h, getFront((i + 1) / COLUMNS, age, level) * h
		draw.NoTexture()
		surface.SetDrawColor(WATER_LOW.r, WATER_LOW.g, WATER_LOW.b, 255 * style.tint)
		drawBand(i * step, step, left, right, h * 2)
		surface.SetMaterial(gradientUp)
		surface.SetDrawColor(WATER_HIGH.r, WATER_HIGH.g, WATER_HIGH.b, 255 * style.tint)
		drawBand(i * step, step, left, right, h * 0.6)
	end

	surface.SetMaterial(froth)
	surface.SetDrawColor(255, 255, 255, 245)
	local power = math.min(level * 5, 1)
	for _, puff in ipairs(effect.puffs) do
		local size = puff.size * h * power
		local y = getFront(puff.x, age, level) + puff.shift + 0.012 * sin(age * 8 + puff.sway)
		surface.DrawTexturedRectRotated(puff.x * w, y * h, size, size, puff.angle + age * puff.spin)
	end
end

local function drawVignette(w, h, alpha)
	surface.SetDrawColor(WATER_HIGH.r, WATER_HIGH.g, WATER_HIGH.b, alpha)
	surface.SetMaterial(gradientLeft)
	surface.DrawTexturedRect(0, 0, w * 0.22, h)
	surface.SetMaterial(gradientRight)
	surface.DrawTexturedRect(w * 0.78, 0, w * 0.22, h)
	surface.SetMaterial(gradientDown)
	surface.DrawTexturedRect(0, h * 0.7, w, h * 0.3)
end

local function drawBubbles(w, h, age, level)
	surface.SetMaterial(bubble)
	for _, spot in ipairs(effect.bubbles) do
		local x, y = spot.x + 0.012 * sin(age * 6 + spot.sway), spot.y - spot.speed * age
		if y > 1.06 - level then
			surface.SetDrawColor(255, 255, 255, 150)
			surface.DrawTexturedRectRotated(x * w, y * h, spot.size * h, spot.size * h, 0)
		end
	end
end

local function drawDrops(w, h, age)
	surface.SetMaterial(lens)
	for _, spot in ipairs(effect.drops) do
		local time = age - spot.start
		if time > 0 and time < spot.life then
			local slide = math.max(time - spot.wait, 0)
			local fall = spot.speed * slide * slide
			local stretch = 1 + math.min(slide * spot.speed * 1.6, 0.9)
			local size = spot.size * h * smoothstep(0, 0.12, time)
			surface.SetDrawColor(255, 255, 255, 230 * (1 - smoothstep(spot.life * 0.65, spot.life, time)))
			surface.DrawTexturedRectRotated((spot.x + 0.004 * sin(slide * 9 + spot.sway)) * w, (spot.y + fall) * h,
				size, size * stretch, 0)
		end
	end
end

hook.Add("HUDPaintBackground", "aeris/tidal-wave/screen", function()
	if not effect then return end

	local style, age = effect.style, CurTime() - effect.start
	if age > style.time or LocalPlayer():Alive() == false then
		effect = nil

		return
	end

	local w, h = ScrW(), ScrH()
	local level = getLevel(style, age)
	local veil = smoothstep(0, 0.2, age) * (1 - smoothstep(style.time * 0.35, style.time, age))
	drawVignette(w, h, 95 * veil)
	if level > 0.005 then
		drawBubbles(w, h, age, level)
		drawSheet(w, h, age, level, style)
	end
	drawDrops(w, h, age)
end)

hook.Add("RenderScreenspaceEffects", "aeris/tidal-wave/screen-warp", function()
	if not effect then return end

	local style, age = effect.style, CurTime() - effect.start
	local full = style.rise + style.hold
	local power = smoothstep(0, style.rise, age) * (1 - smoothstep(full, full + style.fall * 1.3, age))
	if power > 0.01 then DrawMaterialOverlay(WARP_MATERIAL, style.warp * power) end
end)

net.Receive("Aeris.Fight:TidalWaveHit", function()
	start(HIT)
end)

function Screen.Cast()
	start(CAST)
end

return Screen

