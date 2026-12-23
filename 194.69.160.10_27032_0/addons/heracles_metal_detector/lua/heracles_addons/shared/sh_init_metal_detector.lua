-- oink.industries
-- lua source: addons/heracles_metal_detector/lua/heracles_addons/shared/sh_init_metal_detector.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

HeraclesMetalDetector = HeraclesMetalDetector or {}

if SERVER then
	resource.AddWorkshop( 898423864 )
end

sound.Add( 
{
    name = "metal_detector_alarm",
    channel = CHAN_STATIC,
    volume = 1.0,
    soundlevel = 100,
    sound = "npc/turret_floor/alarm.wav"
})

sound.Add( 
{
    name = "metal_detector_ping",
    channel = CHAN_STATIC,
    volume = 1.0,
    soundlevel = 100,
    sound = "npc/turret_floor/ping.wav"
})
