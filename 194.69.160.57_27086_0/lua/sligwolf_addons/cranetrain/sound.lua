-- oink.industries
-- lua source: lua/sligwolf_addons/cranetrain/sound.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

SLIGWOLF_ADDON:AddSoundScript({
	name = "idle",
	channel = CHAN_STATIC,
	volume = 0.25,
	level = 80,
	sound = "sligwolf/cranetrain/idle.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "drive",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	sound = "sligwolf/cranetrain/move.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "legsout",
	channel = CHAN_ITEM,
	volume = 0.99,
	level = 80,
	sound = "sligwolf/cranetrain/legsmove.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "legsfix",
	channel = CHAN_ITEM,
	volume = 0.99,
	level = 80,
	sound = "sligwolf/cranetrain/legsfix.wav"
})

return true


