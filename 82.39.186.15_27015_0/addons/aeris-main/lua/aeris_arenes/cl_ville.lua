-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_ville.lua
local CITY = AerisArenes.CITY
if not CITY then return end

local UPDATE_INTERVAL = 0.1
local FADE_STEP = 0.04

local cvVolume = CreateClientConVar("aeris_ville_musique", "0.3", true, false, "Musique de la ville (0-1)", 0, 1)
local channel
local isLoading = false
local fade = 0
local nextPlay = 0

local function load()
	isLoading = true
	sound.PlayFile(CITY.Music.path, "noplay noblock", function(loaded)
		if IsValid(loaded) then channel = loaded end
	end)
end

timer.Create("aeris/arenes/city-music", UPDATE_INTERVAL, 0, function()
	local isInCity = AerisArenes.OutdoorFloor == CITY.Floor and cvVolume:GetFloat() > 0
	if isInCity and not isLoading then load() end
	if not IsValid(channel) then return end

	fade = math.Approach(fade, isInCity and 1 or 0, FADE_STEP)
	channel:SetVolume(system.HasFocus() and fade * cvVolume:GetFloat() or 0)

	local state = channel:GetState()
	if state == GMOD_CHANNEL_PLAYING then
		if fade == 0 then channel:Pause() end
		nextPlay = CurTime() + CITY.Music.pause
	elseif isInCity and (state == GMOD_CHANNEL_PAUSED or CurTime() >= nextPlay) then
		channel:Play()
	end
end)

