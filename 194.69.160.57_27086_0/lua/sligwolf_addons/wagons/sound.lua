-- oink.industries
-- lua source: lua/sligwolf_addons/wagons/sound.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

SLIGWOLF_ADDON:AddSoundScript({
	name = "door",
	channel = CHAN_AUTO,
	level = 75,
	sound = "sligwolf/wagons/door.wav"
})

return true


