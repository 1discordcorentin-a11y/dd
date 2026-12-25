-- oink.industries
-- lua source: lua/sligwolf_addons/dieselemd/sound.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

SLIGWOLF_ADDON:AddSoundScript({
	name = "horn",
	channel = CHAN_STATIC,
	level = 110,
	sound = "sligwolf/dieselemd/horn.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "door",
	channel = CHAN_AUTO,
	level = 75,
	sound = "sligwolf/dieselemd/door.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "idle",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 90,
	sound = "sligwolf/dieselemd/idle.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "drive",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 90,
	sound = "sligwolf/dieselemd/move.wav"
})

return true


