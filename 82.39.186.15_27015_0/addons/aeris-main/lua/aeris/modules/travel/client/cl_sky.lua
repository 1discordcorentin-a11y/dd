-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/travel/client/cl_sky.lua
Aeris.Travel.Sky = Aeris.Travel.Sky or {}

local CLOUD_RATIO = 0.5
local CLOUDS_COUNT = 30
local CLOUD_WIDTH = 0.42
local CLOUD_FADE = 0.2
local WINDS_COUNT = 80
local WIND_WIDTH = 0.0016
local WIND_LENGTH = 0.08
local WIND_SPEED = 1.9
local DEPTH_FAR = 7
local DEPTH_NEAR = 0.3
local MODEL_DEPTH = 0.86
local CRUISE_SPEED = 0.42
local ENTRY_BOOST = 0.3
local ENTRY_DAMPING = 3
local EXIT_BOOST = 0.7
local CURTAIN_COLUMNS = 5
local CURTAIN_ROWS = 4
local CURTAIN_WIDTH = 0.62
local CURTAIN_SPREAD = 1.15

local CLOUDS = {
	Material("aeris/travel/cloud_1.png", "smooth"),
	Material("aeris/travel/cloud_2.png", "smooth"),
	(Material("aeris/travel/cloud_3.png", "smooth"))
}
local GRADIENT_UP = Material("gui/gradient_up")
local GRADIENT_DOWN = Material("gui/gradient_down")
local GRADIENT_SIDE = Material("gui/gradient")
local GLOW = Material("sprites/light_glow02_add")

local THEMES = {
	up = {
		horizon = 0.24,
		base = Color(92, 172, 244),
		top = Color(214, 238, 255),
		bottom = Color(34, 96, 200),
		glow = Color(255, 214, 130),
		glowSize = 1.5
	},
	down = {
		horizon = 0.74,
		base = Color(84, 166, 240),
		top = Color(24, 70, 170),
		bottom = Color(206, 240, 255),
		glow = Color(190, 235, 255),
		glowSize = 1.2
	}
}

local function CreateRing(iCount, flMin, flMax)
	local tItems = {}
	for i = 1, iCount do
		local flAngle = math.Rand(0, math.pi * 2)
		local flRadius = math.Rand(flMin, flMax)

		tItems[i] = {
			mat = CLOUDS[math.random(#CLOUDS)],
			phase = i / iCount,
			x = math.cos(flAngle) * flRadius,
			y = math.sin(flAngle) * flRadius,
			angle = -math.deg(flAngle),
			radius = flRadius,
			scale = math.Rand(0.7, 1.3)
		}
	end

	return tItems
end

local function CreateCurtain()
	local tCurtain = {}
	for iRow = 1, CURTAIN_ROWS do
		for iColumn = 1, CURTAIN_COLUMNS do
			local flX = (iColumn - 0.5) / CURTAIN_COLUMNS - 0.5
			local flY = (iRow - 0.5) / CURTAIN_ROWS - 0.5
			local flLength = math.max(math.sqrt(flX * flX + flY * flY), 0.01)

			tCurtain[#tCurtain + 1] = {
				mat = CLOUDS[math.random(#CLOUDS)],
				x = flX,
				y = flY,
				dirX = flX / flLength,
				dirY = flY / flLength,
				width = CURTAIN_WIDTH * math.Rand(0.85, 1.2)
			}
		end
	end

	return tCurtain
end

function Aeris.Travel.Sky:Create(bUp)
	return {
		theme = bUp and THEMES.up or THEMES.down,
		clouds = CreateRing(CLOUDS_COUNT, 0.6, 1.5),
		winds = CreateRing(WINDS_COUNT, 0.35, 1.3),
		curtain = CreateCurtain()
	}
end

local function GetDistance(flTime, flExit)
	return flTime * CRUISE_SPEED
		+ (1 - math.exp(-flTime * ENTRY_DAMPING)) * ENTRY_BOOST
		+ flExit * flExit * EXIT_BOOST
end

local function DrawCloud(tCloud, flPhase, flHorizon, w, h)
	local flScale = 1 / Lerp(flPhase, DEPTH_FAR, DEPTH_NEAR)
	local flWidth = CLOUD_WIDTH * tCloud.scale * flScale * w
	local flHeight = flWidth * CLOUD_RATIO
	local x = w * 0.5 + tCloud.x * flScale * w * 0.5
	local y = flHorizon + tCloud.y * flScale * w * 0.5

	surface.SetMaterial(tCloud.mat)
	surface.SetDrawColor(255, 255, 255, math.min(flPhase / CLOUD_FADE, 1) * 255)
	surface.DrawTexturedRect(x - flWidth * 0.5, y - flHeight * 0.5, flWidth, flHeight)
end

local function DrawClouds(tSky, flDistance, flFrom, flTo, w, h)
	local tClouds = tSky.clouds
	local iCount = #tClouds
	local iFirst = math.ceil((1 - flDistance % 1) * iCount)

	for i = 0, iCount - 1 do
		local tCloud = tClouds[(iFirst + i - 1) % iCount + 1]
		local flPhase = (tCloud.phase + flDistance) % 1

		if flPhase >= flFrom and flPhase < flTo then
			DrawCloud(tCloud, flPhase, tSky.theme.horizon * h, w, h)
		end
	end
end

local function DrawWinds(tSky, flDistance, w, h)
	surface.SetMaterial(GRADIENT_SIDE)

	for _, tWind in ipairs(tSky.winds) do
		local flPhase = (tWind.phase + flDistance * WIND_SPEED) % 1
		local flNear = 1 / Lerp(flPhase, DEPTH_FAR, DEPTH_NEAR)
		local flFar = 1 / Lerp(math.max(flPhase - WIND_LENGTH, 0), DEPTH_FAR, DEPTH_NEAR)
		local flMiddle = (flNear + flFar) * 0.5 * w * 0.5
		local flLength = (flNear - flFar) * tWind.radius * w * 0.5

		surface.SetDrawColor(255, 255, 255, flPhase * 210)
		surface.DrawTexturedRectRotated(
			w * 0.5 + tWind.x * flMiddle,
			tSky.theme.horizon * h + tWind.y * flMiddle,
			flLength,
			math.max(1, WIND_WIDTH * flNear * w),
			tWind.angle + 180
		)
	end
end

local function DrawBackground(tTheme, w, h)
	surface.SetDrawColor(tTheme.base)
	surface.DrawRect(0, 0, w, h)

	surface.SetMaterial(GRADIENT_DOWN)
	surface.SetDrawColor(tTheme.top)
	surface.DrawTexturedRect(0, 0, w, h)

	surface.SetMaterial(GRADIENT_UP)
	surface.SetDrawColor(tTheme.bottom)
	surface.DrawTexturedRect(0, 0, w, h)

	local flGlow = tTheme.glowSize * w
	surface.SetMaterial(GLOW)
	surface.SetDrawColor(tTheme.glow)
	surface.DrawTexturedRect((w - flGlow) * 0.5, tTheme.horizon * h - flGlow * 0.5, flGlow, flGlow)
end

function Aeris.Travel.Sky:DrawBack(tSky, flTime, flExit, w, h)
	local flDistance = GetDistance(flTime, flExit)

	DrawBackground(tSky.theme, w, h)
	DrawClouds(tSky, flDistance, 0, MODEL_DEPTH, w, h)
	DrawWinds(tSky, flDistance, w, h)
end

function Aeris.Travel.Sky:DrawFront(tSky, flTime, flExit, w, h)
	DrawClouds(tSky, GetDistance(flTime, flExit), MODEL_DEPTH, 1, w, h)
end

function Aeris.Travel.Sky:DrawCurtain(tSky, flCover, w, h)
	if flCover <= 0 then return end

	local flSpread = (1 - flCover) * CURTAIN_SPREAD
	local flAlpha = math.min(flCover * 3, 1) * 255

	for _, tCloud in ipairs(tSky.curtain) do
		local flWidth = tCloud.width * (1 + flSpread) * w
		local flHeight = flWidth * CLOUD_RATIO
		local x = (0.5 + tCloud.x + tCloud.dirX * flSpread) * w
		local y = (0.5 + tCloud.y + tCloud.dirY * flSpread) * h

		surface.SetMaterial(tCloud.mat)
		surface.SetDrawColor(255, 255, 255, flAlpha)
		surface.DrawTexturedRect(x - flWidth * 0.5, y - flHeight * 0.5, flWidth, flHeight)
	end

	surface.SetDrawColor(238, 246, 255, flCover ^ 4 * 255)
	surface.DrawRect(0, 0, w, h)
end

