-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ambiance/client/main.lua
local MAP_SOUND_PREFIX = "ambient/"
local SOUNDSCAPE_REFRESH = 1
local SILENCE_DELAY = 0.5
local RESTART_DELAY = 0.1

local cvMap = CreateClientConVar("aeris_ambiance", "1", true, false, "Volume des sons ambiants de la map", 0, 1)
local cvWeather = CreateClientConVar("aeris_weather_volume", "1", true, false, "Volume de la météo", 0, 1)

function Aeris.Ambiance.MapVolume()
	return cvMap:GetFloat()
end

function Aeris.Ambiance.WeatherVolume()
	return cvWeather:GetFloat()
end

local function isMuted()
	return cvMap:GetFloat() <= 0
end

local function isWeather(sName)
	local tSounds = Aeris.Weather.Config.Sounds

	return sName == tSounds.Rain
		or sName == tSounds.Wind
		or sName == tSounds.Night
		or table.HasValue(tSounds.Thunder, sName)
end

local function isMapAmbient(tData)
	local ent = tData.Entity
	if not IsValid(ent) or ent:IsWorld() then
		return true
	end

	return ent:GetClass() == "ambient_generic"
end

local function silenceMap()
	if not isMuted() then return end

	RunConsoleCommand("soundscape_flush")
	RunConsoleCommand("stopsound")
	timer.Simple(RESTART_DELAY, Aeris.Weather.RestartSounds)
end

local function scheduleSilence()
	timer.Create("aeris/ambiance/silence", SILENCE_DELAY, 1, silenceMap)
end

cvars.AddChangeCallback("aeris_ambiance", scheduleSilence, "aeris/ambiance/silence")
hook.Add("InitPostEntity", "aeris/ambiance/silence", scheduleSilence)

hook.Add("EntityEmitSound", "aeris/ambiance/mute-map", function(tData)
	if not isMuted() then return end

	local sName = string.lower(tData.SoundName)
	if isWeather(sName) then return end

	if string.StartsWith(sName, MAP_SOUND_PREFIX) or isMapAmbient(tData) then
		return false
	end
end)

timer.Create("aeris/ambiance/soundscape", SOUNDSCAPE_REFRESH, 0, function()
	if not isMuted() then return end

	RunConsoleCommand("soundscape_flush")
end)

local function openMenu()
	Aeris.Settings:OpenMenu("son")
end

net.Receive("Aeris.Ambiance:Open", openMenu)

concommand.Add("aeris_ambiance_menu", openMenu)

