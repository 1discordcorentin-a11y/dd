-- oink.industries
-- lua source: lua/sligwolf_addons/metrotrain/sound.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

SLIGWOLF_ADDON:AddSoundScript({
	name = "drive",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 80,
	sound = "sligwolf/metrotrain/move.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "idle",
	channel = CHAN_STATIC,
	volume = 0.25,
	level = 80,
	sound = "sligwolf/metrotrain/idle.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "horn",
	channel = CHAN_AUTO,
	level = 120,
	sound = "sligwolf/metrotrain/signalhorn_single.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "build",
	channel = CHAN_AUTO,
	level = 80,
	sound = "sligwolf/metrotrain/buildbendi.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "door",
	channel = CHAN_AUTO,
	volume = 0.75,
	level = 75,
	pitch = 150,
	sound = "sligwolf/metrotrain/door.wav"
})

return true


