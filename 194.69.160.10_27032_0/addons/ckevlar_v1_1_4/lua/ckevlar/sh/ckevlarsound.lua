-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/ckevlar/sh/ckevlarsound.lua
--Kevlar Craft Sounds

sound.Add( {
	name = "bconv",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = Conveyor.Config.SoundLevel,
	pitch = { 95, 110 },
	sound = "ambient/machines/turbine_loop_1.wav"
} )

sound.Add( {
	name = "bfurnace",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = Furnace.Config.SoundLevel,
	pitch = { 95, 110 },
	sound = "ambient/wind/wind_outdoors_1.wav"
} )

sound.Add( {
	name = "bloom",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = Loom.Config.SoundLevel,
	pitch = { 95, 110 },
	sound = "ambient/tones/fan2_loop.wav"
} )

sound.Add( {
    name = "armoron",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = Furnace.Config.SoundLevel,
    pitch = { 95, 110 },
    sound = "items/ammopickup.wav"
} )
