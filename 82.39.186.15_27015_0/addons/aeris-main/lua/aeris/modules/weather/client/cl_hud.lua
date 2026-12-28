-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_hud.lua
local REFRESH_INTERVAL = 0.5
local MINUTES_PER_HOUR = 60
local ICON_NIGHT = "icon16/star.png"
local ICON_DAY = "icon16/weather_sun.png"

local materials = {}
local state = {
	hour = "",
	name = "",
	icon = ICON_DAY,
	temp = "",
	nextRefresh = 0
}

local function getMaterial(path)
	local mat = materials[path]
	if not mat then
		mat = Material(path, "smooth")
		materials[path] = mat
	end

	return mat
end

local function refresh()
	local pos = LocalPlayer():EyePos()
	local biome = Aeris.Weather.GetBiome(pos)
	local weather = Aeris.Weather.Get(biome)
	local def = Aeris.Weather.Config.Types[weather]
	local night = Aeris.Weather.IsNight()
	local hour = Aeris.Weather.GetHour()
	local minutes = math.floor(hour % 1 * MINUTES_PER_HOUR)

	state.hour = string.format("%02d:%02d", math.floor(hour), minutes)
	state.name = def.name
	state.icon = (weather == "clair" and night) and ICON_NIGHT or def.icon
	state.temp = Aeris.Weather.GetTemperature(pos) .. "°C"
end

hook.Add("Think", "aeris/weather/refresh-hud", function()
	if not IsValid(LocalPlayer()) then return end
	if RealTime() < state.nextRefresh then return end

	state.nextRefresh = RealTime() + REFRESH_INTERVAL
	refresh()
end)

hook.Add("HUDPaint", "aeris/weather/draw-hud", function()
	if state.name == "" then return end
	if not Aeris.HUD.ShouldDraw() then return end
	if IsValid(Aeris.NPC.vDialog) then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local colors = Aeris.HUD.Colors
	local hourFont = Aeris.HUD.Font(15, "Bold")
	local smallFont = Aeris.HUD.Font(12, "Medium")
	local padX = RY(10)
	local gap = RY(8)
	local iconSize = RY(16)

	surface.SetFont(hourFont)
	local hourW = surface.GetTextSize(state.hour)
	local tempW = surface.GetTextSize(state.temp)
	surface.SetFont(smallFont)
	local nameW = surface.GetTextSize(state.name)

	local panelW = padX * 2 + iconSize + hourW + nameW + tempW + gap * 3
	local panelH = RY(32)
	local panelX = ScrW() - RY(260) + (RY(220) - panelW) / 2
	local panelY = RY(320)
	local centerY = panelY + panelH / 2

	RNDX.DrawShadows(RY(12), panelX, panelY, panelW, panelH, colors.Shadow, RY(5), RY(12))
	RNDX.Draw(RY(12), panelX, panelY, panelW, panelH, colors.Panel)

	local weatherMat = getMaterial(state.icon)
	RNDX.DrawMaterial(0, panelX + padX, centerY - iconSize / 2, iconSize, iconSize, color_white, weatherMat)

	local hourX = panelX + padX + iconSize + gap
	local nameX = hourX + hourW + gap

	draw.SimpleText(state.hour, hourFont, hourX, centerY, colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(state.name, smallFont, nameX, centerY, colors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(state.temp, hourFont, panelX + panelW - padX, centerY, colors.Brand, TEXT_ALIGN_RIGHT,
		TEXT_ALIGN_CENTER)
end)

