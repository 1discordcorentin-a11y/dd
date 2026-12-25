-- oink.industries
-- lua source: lua/sligwolf_addons/cranetruck/sound.lua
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
	sound = "sligwolf/cranetruck/truck_horn.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "legsout",
	channel = CHAN_ITEM,
	volume = 0.99,
	level = 80,
	sound = "sligwolf/cranetruck/legsmove.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "legsfix",
	channel = CHAN_ITEM,
	volume = 0.99,
	level = 80,
	sound = "sligwolf/cranetruck/legsfix.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "engine.idle",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	sound = "sligwolf/cranetruck/idle_loop1.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "engine.start",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	sound = "sligwolf/cranetruck/start_loop1.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "engine.stop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	sound = "sligwolf/cranetruck/stop1.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "rev",
	channel = CHAN_STATIC,
	volume = 0.9,
	level = 80,
	pitchstart = 98,
	pitchend = 105,
	sound = "sligwolf/cranetruck/rev_short_loop1.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "reverse",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitchstart = 100,
	sound = "sligwolf/cranetruck/firstgear_rev_loop1.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "firstgear",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitchstart = 100,
	sound = "sligwolf/cranetruck/first.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "secondgear",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitchstart = 90,
	pitchend = 105,
	sound = "sligwolf/cranetruck/fourth_cruise_loop2.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "firstgear.noshift",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitchstart = 105,
	pitchend = 105,
	sound = "sligwolf/cranetruck/first.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "secondgear.noshift",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitchstart = 105,
	pitchend = 105,
	sound = "sligwolf/cranetruck/fourth_cruise_loop2.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "throttleoff.slowspeed",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitchstart = 90,
	pitchend = 105,
	sound = "sligwolf/cranetruck/throttle_off_slow_loop2.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "throttleoff.fastspeed",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	pitchstart = 90,
	pitchend = 105,
	sound = "sligwolf/cranetruck/throttle_off_fast_loop1.wav"
})

SLIGWOLF_ADDON:AddSoundScript({
	name = "turbo.on",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 80,
	pitchstart = 90,
	pitchend = 110,
	sound = "sligwolf/cranetruck/turbo_on_loop1.wav"
})

return true


