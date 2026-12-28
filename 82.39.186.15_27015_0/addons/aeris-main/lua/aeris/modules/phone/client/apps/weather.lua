-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/weather.lua
local Phone = Aeris.Phone
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local LIST_TOP = D.HeaderBottom
local LIST_BOTTOM = Screen.H - Screen.Bottom
local LEFT, WIDTH = 14, 372
local ROW_HEIGHT, ROW_GAP = 72, 10
local HERO_HEIGHT = 158
local LINE_HEIGHT = 21
local EFFECT_SIZE = 16
local EFFECT_WIDTH = 318
local MINUTE, HOUR = 60, 3600
local MINUTES_PER_HOUR = 60
local STORM_RAIN = 0.3
local CLOUDY = 0.5
local FOGGY = 0.7

local SUN = Color(255, 214, 84)
local MOON = Color(236, 240, 255)
local CRATER = Color(204, 212, 238)
local CLOUD = Color(255, 255, 255)
local STORM_CLOUD = Color(206, 212, 230)
local DROP = Color(150, 214, 255)

local SKIES = {
	clair = {top = Color(70, 160, 245), bottom = Color(32, 100, 208)},
	nuageux = {top = Color(116, 142, 180), bottom = Color(74, 94, 130)},
	bruine = {top = Color(92, 136, 178), bottom = Color(52, 88, 134)},
	pluie = {top = Color(74, 112, 170), bottom = Color(38, 62, 116)},
	orage = {top = Color(88, 82, 142), bottom = Color(38, 34, 74)},
	neige = {top = Color(104, 162, 214), bottom = Color(60, 110, 172)},
	blizzard = {top = Color(88, 128, 186), bottom = Color(44, 72, 130)},
	brouillard = {top = Color(126, 138, 156), bottom = Color(82, 92, 112)},
}
local NIGHT_SKY = {top = Color(52, 62, 140), bottom = Color(18, 20, 52)}

local function DrawSun(x, y, iSize)
	for i = 0, 7 do
		local flAngle = math.rad(i * 45)
		D.Circle(x + math.cos(flAngle) * iSize * 0.42, y + math.sin(flAngle) * iSize * 0.42, iSize * 0.1, SUN)
	end

	D.Circle(x, y, iSize * 0.58, SUN)
end

local function DrawMoon(x, y, iSize)
	D.Circle(x, y, iSize * 0.7, MOON)
	D.Circle(x - iSize * 0.12, y - iSize * 0.1, iSize * 0.17, CRATER)
	D.Circle(x + iSize * 0.14, y + iSize * 0.02, iSize * 0.11, CRATER)
	D.Circle(x - iSize * 0.04, y + iSize * 0.18, iSize * 0.13, CRATER)
end

local function DrawCloud(x, y, iSize, cColor)
	D.Circle(x - iSize * 0.19, y + iSize * 0.02, iSize * 0.34, cColor)
	D.Circle(x + iSize * 0.03, y - iSize * 0.08, iSize * 0.46, cColor)
	D.Circle(x + iSize * 0.24, y + iSize * 0.04, iSize * 0.3, cColor)
	D.Box(iSize * 0.1, x - iSize * 0.36, y, iSize * 0.75, iSize * 0.2, cColor)
end

local function DrawBolt(x, y, iSize)
	local function Corner(flX, flY)
		return {x = D.Px(x + D.ox + flX * iSize), y = D.Px(y + D.oy + flY * iSize)}
	end

	draw.NoTexture()
	surface.SetDrawColor(SUN)
	surface.DrawPoly({Corner(0.02, 0.1), Corner(0.16, 0.1), Corner(0.08, 0.28), Corner(-0.09, 0.32)})
	surface.DrawPoly({Corner(-0.02, 0.26), Corner(0.15, 0.26), Corner(-0.06, 0.52)})
end

local function DrawFall(x, y, iSize, flAmount, bSnow)
	local iCount = math.ceil(flAmount * 3) + 1
	for i = 1, iCount do
		local flX = x + ((i - 0.5) / iCount - 0.5) * iSize * 0.72
		local flY = y + iSize * (i % 2 == 0 and 0.38 or 0.3)
		if bSnow then
			D.Circle(flX, flY, iSize * 0.1, C.white)
		else
			D.Box(iSize * 0.03, flX - iSize * 0.03, flY - iSize * 0.06, iSize * 0.06, iSize * 0.17, DROP)
		end
	end
end

function D.WeatherIcon(sWeather, x, y, iSize, bNight)
	local tType = Aeris.Weather.Config.Types[sWeather]
	if tType.clouds < CLOUDY then
		return (bNight and DrawMoon or DrawSun)(x, y, iSize)
	end

	local bWet = tType.rain > 0 or tType.snow > 0
	local bFoggy = not bWet and tType.fog >= FOGGY
	if not bWet and not bFoggy then DrawSun(x + iSize * 0.2, y - iSize * 0.18, iSize * 0.6) end

	local flCloudY = (bWet or bFoggy) and y - iSize * 0.1 or y + iSize * 0.1
	DrawCloud(x, flCloudY, iSize, tType.thunder and STORM_CLOUD or CLOUD)
	if tType.rain > 0 then DrawFall(x, y, iSize, tType.thunder and STORM_RAIN or tType.rain, false) end
	if tType.snow > 0 then DrawFall(x, y, iSize, tType.snow, true) end
	if tType.thunder then DrawBolt(x, y, iSize) end
	if not bFoggy then return end

	D.Box(iSize * 0.04, x - iSize * 0.36, y + iSize * 0.17, iSize * 0.62, iSize * 0.08, CLOUD)
	D.Box(iSize * 0.04, x - iSize * 0.22, y + iSize * 0.31, iSize * 0.6, iSize * 0.08, CLOUD)
end

local function DrawSky(r, x, y, w, h, sWeather, bNight)
	local tSky = bNight and sWeather == "clair" and NIGHT_SKY or SKIES[sWeather] or SKIES.nuageux
	D.Box(r, x, y, w, h, tSky.bottom)
	D.Material(r, x, y, w, h, Argon:Material("vgui/gradient-u"), tSky.top)
end

function D.Delay(flSeconds)
	if flSeconds < MINUTE then return math.floor(flSeconds) .. " s" end

	local iMinutes = math.ceil(flSeconds / MINUTE)
	if iMinutes < MINUTES_PER_HOUR then return iMinutes .. " min" end

	return string.format("%d h %02d", math.floor(iMinutes / MINUTES_PER_HOUR), iMinutes % MINUTES_PER_HOUR)
end

local function GetEffects(sWeather)
	local tEffects = Aeris.Weather.Config.Effects

	return tEffects and tEffects[sWeather] or {}
end

local function GetAfterRainEffects(sBiome)
	local fnIsAfterRain = Aeris.Weather.IsAfterRain
	if not fnIsAfterRain or not fnIsAfterRain(sBiome) then return {} end

	return Aeris.Weather.Config.AfterRainEffects or {}
end

local function GetForecast()
	local tForecast = {}
	for sBiome, sWeather in string.gmatch(GetGlobalString("Aeris.Weather:Forecast"), "([^:,]+):([^:,]+)") do
		tForecast[#tForecast + 1] = {biome = sBiome, weather = sWeather}
	end

	return tForecast
end

function D.WrapBullets(tTexts)
	local tLines = {}
	for _, sText in ipairs(tTexts) do
		for i, sLine in ipairs(D.Wrap(sText, EFFECT_SIZE, "Medium", EFFECT_WIDTH)) do
			tLines[#tLines + 1] = {text = sLine, first = i == 1}
		end
	end

	return tLines
end

function D.Bullets(tLines, y, cColor, cDot)
	for i, tLine in ipairs(tLines) do
		local flLineY = y + (i - 0.5) * LINE_HEIGHT
		if tLine.first then D.Circle(LEFT + 25, flLineY, 6, cDot) end

		D.Text(tLine.text, EFFECT_SIZE, "Medium", LEFT + 38, flLineY, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

function D.Section(sTitle, y)
	D.Text(sTitle, 16, "SemiBold", LEFT + 4, y, C.muted)

	return y + 28
end

local function DrawHero(sBiome, y)
	local tWeather = Aeris.Weather
	local sWeather = tWeather.Get(sBiome)
	local bNight = tWeather.IsNight()
	local tLines = D.WrapBullets(GetEffects(sWeather))
	local tAfterRain = D.WrapBullets(GetAfterRainEffects(sBiome))
	local iHeight = HERO_HEIGHT
	if #tLines > 0 then iHeight = iHeight + #tLines * LINE_HEIGHT + 14 end
	if #tAfterRain > 0 then iHeight = iHeight + #tAfterRain * LINE_HEIGHT + 40 end

	DrawSky(22, LEFT, y, WIDTH, iHeight, sWeather, bNight)
	D.WeatherIcon(sWeather, 308, y + 80, 112, bNight)
	D.Text(tWeather.Config.BiomeNames[sBiome], 22, "Bold", LEFT + 22, y + 18, C.white)
	D.Text(tWeather.GetTemperature(LocalPlayer():EyePos()) .. "°C", 54, "Bold", LEFT + 22, y + 46, C.white)
	D.Text(tWeather.Config.Types[sWeather].name, 18, "SemiBold", LEFT + 22, y + 116, C.white)

	local flLinesY = y + HERO_HEIGHT
	D.Bullets(tLines, flLinesY, C.white, C.white)
	if #tAfterRain == 0 then return y + iHeight end

	if #tLines > 0 then flLinesY = flLinesY + #tLines * LINE_HEIGHT + 14 end
	D.Text("Après la pluie", 15, "Bold", LEFT + 22, flLinesY, C.white)
	D.Bullets(tAfterRain, flLinesY + 26, C.white, C.white)

	return y + iHeight
end

local function DrawRow(tPage, iRow, tEvent, y, sTop, sBottom)
	local sId = "weather" .. iRow
	local tLines = D.WrapBullets(GetEffects(tEvent.weather))
	local bOpen = tPage.open == sId and #tLines > 0
	local iHeight = ROW_HEIGHT + (bOpen and #tLines * LINE_HEIGHT + 12 or 0)
	D.Card(18, LEFT, y, WIDTH, iHeight)

	if #tLines > 0 then
		local bClicked, bHovered = Screen:Button(sId, LEFT, y, WIDTH, iHeight)
		if bHovered then D.Box(18, LEFT, y, WIDTH, iHeight, C.press) end
		if bClicked then tPage.open = not bOpen and sId or nil end

		D.Icon("next", 372, y + ROW_HEIGHT / 2, 14, C.hint)
	end

	local iRight = #tLines > 0 and 356 or 370
	local tConfig = Aeris.Weather.Config
	DrawSky(14, 26, y + 11, 50, 50, tEvent.weather)
	D.WeatherIcon(tEvent.weather, 51, y + 36, 40)
	D.Text(tConfig.BiomeNames[tEvent.biome], 19, "Bold", 88, y + 13, C.text)
	D.Text(tConfig.Types[tEvent.weather].name, 16, "Medium", 88, y + 38, C.muted)
	D.Text(sTop, 19, "Bold", iRight, y + 13, C.text, TEXT_ALIGN_RIGHT)
	D.Text(sBottom, 15, "Medium", iRight, y + 38, C.muted, TEXT_ALIGN_RIGHT)
	if bOpen then D.Bullets(tLines, y + ROW_HEIGHT, C.text, C.accent) end

	return y + iHeight + ROW_GAP
end

local function DrawEvents(tPage, y)
	local sActive = GetGlobalString("Aeris.Weather:Active")
	if sActive == "" then return y end

	local flLeft = math.max(GetGlobalFloat("Aeris.Weather:EventEnd") - CurTime(), 0)
	local bEndless = flLeft == math.huge
	local tEvent = {biome = sActive, weather = Aeris.Weather.Get(sActive)}
	local sLeft = flLeft >= HOUR and D.Delay(flLeft) or D.Duration(flLeft)
	y = D.Section("En ce moment", y)
	y = DrawRow(tPage, 0, tEvent, y, bEndless and "Sans fin" or sLeft, bEndless and "prévue" or "restantes")
	y = D.Section("Prochains biomes touchés", y + 10)

	for i, tNext in ipairs(GetForecast()) do
		local flDelay = flLeft + (i - 1) * Aeris.Weather.Config.EventDuration
		local sHour = bEndless and "À venir" or os.date("%H:%M", math.floor(os.time() + flDelay))
		y = DrawRow(tPage, i, tNext, y, sHour, bEndless and "heure inconnue" or "dans " .. D.Delay(flDelay))
	end

	return y
end

Phone:RegisterApp("weather", {
	Draw = function(tPage)
		D.Background()
		local iHeight = LIST_BOTTOM - LIST_TOP
		local flOffset = Screen:Scroll("weather", 0, LIST_TOP, Screen.W, iHeight, tPage.height or 0)
		local flStart = LIST_TOP + 14 - flOffset
		D.PushClip(0, LIST_TOP, Screen.W, iHeight)
		local y = DrawHero(Aeris.Weather.GetBiome(LocalPlayer():EyePos()), flStart)
		y = DrawEvents(tPage, y + 20)
		D.PopClip()

		tPage.height = y - flStart + 14
		D.Header("Météo")
	end,
})

