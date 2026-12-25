-- oink.industries
-- lua source: lua/sligwolf_addons/westernloco/sound.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

SLIGWOLF_ADDON:AddSoundScript({
	name = "bell",
	channel = CHAN_STATIC,
	pitch = 75,
	level = 110,
	sound = "sligwolf/westernloco/bell.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "whistle",
	channel = CHAN_STATIC,
	pitch = 40,
	level = 110,
	sound = "sligwolf/westernloco/wistle2.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "steam",
	channel = CHAN_STATIC,
	volume = 0.25,
	pitch = 170,
	level = 80,
	sound = "sligwolf/westernloco/steamrelease.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "drive",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 90,
	sound = "sligwolf/westernloco/cruise.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "idle",
	channel = CHAN_STATIC,
	volume = 0.25,
	level = 90,
	sound = "sligwolf/westernloco/idle.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "door",
	channel = CHAN_AUTO,
	level = 75,
	sound = "sligwolf/westernloco/door.wav"
})

return true


