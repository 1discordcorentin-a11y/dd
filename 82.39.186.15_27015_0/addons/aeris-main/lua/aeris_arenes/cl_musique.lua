-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_musique.lua
local TRACKS = {
	glace = {dir = "circhester_glace"},
	roche = {dir = "circhester_roche", ambience = true},
	feu = {dir = "motostoke_feu", ambience = true},
	eau = {dir = "hulbury_eau", ambience = true},
	combat = {dir = "stow_combat", ambience = true},
	spectre = {dir = "stow_spectre", ambience = true},
	fee = {dir = "ballonlea_fee", ambience = true},
}
local AMBIENCE_GAIN = 0.8
local CHECK_INTERVAL = 0.1

local volume = CreateClientConVar("aeris_arenes_volume", "0.7", true, false, "Volume des épreuves d'arène (0-1)", 0, 1)
local channels = {}
local playing

local function open(zone, key, file, looping, autoplay)
	local path = "sound/pokemon/" .. TRACKS[zone].dir .. "/" .. file .. ".ogg"
	sound.PlayFile(path, "noplay noblock", function(channel)
		if not IsValid(channel) then return end
		if playing ~= zone then return channel:Stop() end

		channel:EnableLooping(looping)
		channels[key] = channel
		if autoplay then channel:Play() end
	end)
end

local function stopAll()
	for _, channel in pairs(channels) do
		if IsValid(channel) then channel:Stop() end
	end
	channels = {}
end

local function switchTo(zone)
	stopAll()
	playing = zone
	if not zone then return end

	open(zone, "loop", "musique_boucle", true, false)
	open(zone, "intro", "musique_intro", false, true)
	if TRACKS[zone].ambience then open(zone, "ambience", "ambiance", true, true) end
end

timer.Create("aeris/arenes/music", CHECK_INTERVAL, 0, function()
	local zone = TRACKS[AerisArenes.CurrentZone] and AerisArenes.CurrentZone or nil
	if zone ~= playing then switchTo(zone) end
	if not playing then return end

	for key, channel in pairs(channels) do
		if IsValid(channel) then channel:SetVolume(volume:GetFloat() * (key == "ambience" and AMBIENCE_GAIN or 1)) end
	end

	local intro, loop = channels.intro, channels.loop
	if not IsValid(intro) or not IsValid(loop) or intro:GetState() ~= GMOD_CHANNEL_STOPPED then return end

	loop:Play()
	channels.intro = nil
end)

