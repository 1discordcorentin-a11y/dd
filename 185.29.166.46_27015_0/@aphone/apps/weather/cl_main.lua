-- oink.industries
-- lua source: @aphone/apps/weather/cl_main.lua
local APP = {}

APP.name = aphone.L("Weather") or "Météo"
APP.icon = "akulla/aphone/app_weather.png"
APP.Order = 6

local day = Material("akulla/aphone/after_noon.jpg")
local night = Material("akulla/aphone/night.jpg")
local rainy = Material("akulla/aphone/rainy.jpg")

function APP:Open(main, mainX, mainY)
local mrpUI = aphone.GUI.MRP
local fonts = mrpUI.Fonts()
local scale = aphone.GUI.ScaledSize
local bigFont = aphone:GetFont("Roboto80")
local headerFont = aphone:GetFont("Roboto40")
local hasStormFox = tobool(StormFox or StormFox2)
local mapName = game.GetMap()
local lastMinute = -1
local clockText = ""

function main:Think()
local now = os.time()
local minute = math.floor(now / 60)

if minute == lastMinute then return end

lastMinute = minute
clockText = "Heure locale : " .. os.date("%H:%M", now)
end

main:Think()

function main:Paint(w, h)
if hasStormFox then
if (StormFox2 and StormFox2.Weather.IsRaining()) or (StormFox and StormFox.IsRaining()) then
surface.SetMaterial(rainy)
elseif (StormFox2 and StormFox2.Time.IsDay()) or (StormFox and StormFox.IsDay()) then
surface.SetMaterial(day)
else
surface.SetMaterial(night)
end

surface.SetDrawColor(color_white)
surface.DrawTexturedRect(0, 0, w, h)

local weatherDesc = StormFox2 and StormFox2.Weather.GetDescription() or StormFox.GetWeather()
local timeDisplay = StormFox2 and StormFox2.Time.GetDisplay() or StormFox.GetRealTime(StormFox.GetTime())
local temp = math.Round(StormFox2 and StormFox2.Temperature.Get() or StormFox.GetTemperature(false))

draw.SimpleText(weatherDesc, headerFont, w / 2, h * 0.14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(timeDisplay, fonts.heading, w / 2, h * 0.22, aphone.GUI.Frosted.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(temp .. "°", bigFont, w / 2, h * 0.36, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
else
mrpUI.PaintBackdrop(self, w, h)
local c = mrpUI.Colors()
local pad = scale(18)
local cardH = scale(172)

aphone.GUI.Frosted.Glass(pad, scale(66), w - pad * 2, cardH, 16, c.card)
draw.SimpleText("14°", bigFont, w / 2, scale(122), c.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText("Ciel dégagé · Conditions nominales", fonts.bold, w / 2, scale(176), c.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText("Secteur : " .. mapName, fonts.small, w / 2, scale(206), c.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local infoY = scale(254)
aphone.GUI.Frosted.Glass(pad, infoY, w - pad * 2, scale(92), 14, c.surface)
draw.SimpleText("Visibilité : Optimale", fonts.small, pad + scale(14), infoY + scale(26), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText("Vent : 12 km/h · Nord-Est", fonts.small, pad + scale(14), infoY + scale(52), c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(clockText, fonts.small, pad + scale(14), infoY + scale(74), c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

main:Phone_DrawTop(mainX, mainY, false)
main:aphone_RemoveCursor()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY)
end

aphone.RegisterApp(APP)

