-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/lightsout/sh_lightsout.lua
-- Lights Out: death and hit effects (user 2026-12-23). Taken from the Workshop addon "Lights Out - Realistic Death"
-- (3856100837): its pictures and sounds are used as they are, its code is rewritten here.
-- NOT taken: the slowdown at each bullet (user's choice: whoever shoots first would win), its Q menu,
-- and the camera in the eyes of the body (the screen is covered from the first instant, nobody would see it).
local settings = {
    dir = "kortez_lightsout/",

    -- Death: white, then red, then black and silent until the respawn
    death = true,
    white = 0.03, -- seconds
    red = 0.055,
    volume = 3, -- 1 = the file as it is
    sounds = {
        head = { "arma3_head_grass", "arma3_head_gravel", "arma3_head_sand", "arma3_head_concrete" }, -- headshot, explosion
        body = { "arma3_heart_grass", "arma3_heart_gravel", "arma3_heart_sand", "arma3_heart_concrete" },
    },

    -- Cries of the body, for the players around. None after a headshot or an explosion.
    cries = true,
    cryLevel = 55, -- dB: heard from close only
    cryFiles = { chest = 5, belly = 5, limb = 5 }, -- voice_<part>_1.wav to voice_<part>_5.wav

    -- Blood on the screen of a player hit by a bullet, and of the ones standing right next to somebody who is hit
    blood = true,
    nearDist = 75, -- units
    bloodFiles = 30, -- blood_1.png to blood_30.png
    bloodLoaded = 12, -- drawn at random for each player at his arrival: all 30 would fill 120 MB of video memory
    markFiles = 15, -- shot1.png to shot15.png
    hold = 0.42, -- seconds before the fade
    fade = 1.5,
}

-- Always the same table: the other files keep a reference to it, so a Lua refresh of this file alone applies at once
JailBreak.LightsOut = JailBreak.LightsOut or {}
table.Empty(JailBreak.LightsOut)
for k, v in pairs(settings) do JailBreak.LightsOut[k] = v end

