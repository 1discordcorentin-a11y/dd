-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/detect/sh_detect.lua
-- Anti-cheat, settings. Tab "Détections" of the admin menu, server code in sv_detect*.lua, screen grabs in *_grab.lua.
-- User rules 2026-12-22: the staff decides, nothing is punished by default. Players testing net messages are only
-- written down. No speedhack detection.
JailBreak.DetectConfig = {
    keepDays = 30,          -- older detections are deleted
    alertEvery = 300,       -- seconds between two chat alerts about the same player and the same detection

    -- impossible shop / craft request
    farMargin = 600,        -- units beyond the use distance (about 11 m): lag alone does not reach that
    moveGrace = 8,          -- seconds without this check after a teleport, a respawn or a change of role
    jumpDist = 1000,        -- units in a quarter of a second that count as a teleport

    floodMax = 100,         -- net messages per second
    floodGrace = 30,        -- seconds after the join when nothing is counted

    pitchMax = 91,          -- degrees, the game stops at 89
    pitchTicks = 10,        -- commands in a row, so one odd frame is nothing

    -- aim, all of them are only suspicions
    window = 600,           -- seconds: the events below are counted over this time
    snapDeg = 45,           -- the view turns at least this much...
    snapCmds = 2,           -- ...in this many commands (66 per second)
    snapBefore = 0.15,      -- and the bullet hits this soon after
    snapStill = 4,          -- degrees the view may still move between the two
    snapCount = 4,          -- events before it is written. A flick that goes straight back counts double.
    snapQuiet = 8,          -- commands before the turn when the view was still too: a slow computer shows a normal turn in jumps
    backCmds = 8, backDeg = 3, -- "straight back": within this many commands, this close to where he looked before

    farDist = 35,           -- meters: headshot from at least this far...
    farSpeed = 100,         -- ...while moving at this speed (walk = 160)
    farTurns = 2,           -- ...and changing direction this many times in the 1.5 s before
    farCount = 2,           -- events before it is written

    trigCmds = 3,           -- fired at most this many commands after the enemy entered the crosshair
    trigShots = 20, trigShare = 0.9, -- this share of the last shots

    bhopChain = 18, bhopPerfect = 16, -- jumps on the exact command of the landing

    headDist = 10,          -- meters: closer hits are not counted
    headHits = 40, headShare = 0.7, -- this share of the last hits on moving players, in the head

    recoilShots = 8,        -- shots in a row while the view does not move at all (ArcCW moves it at every shot)

    -- follows somebody he cannot see
    wallDeg = 3, wallMean = 2,      -- degrees around the hidden player: at most, and on average
    wallTime = 2.5,                 -- seconds in a row...
    wallSweep = 30,                 -- ...while his view turned this much to stay on him
    wallThick = 16,                 -- units of world between them: a grid or a window is thinner
    wallNear = 400, wallFar = 3000, -- units
    wallCount = 3,                  -- events before it is written

    shareMax = 6,           -- more accounts than this on one address: school, proxy... it means nothing

    grabTimeout = 25,       -- seconds before "no answer"
    grabMax = 1500000,      -- bytes of one image
    grabChunk = 30000,
    grabHeights = { 270, 540, 720, 1080 }, -- "pixel by pixel": lines the staff can choose, never more than his screen
    grabHeight = 720,       -- when nothing is chosen
    grabWidth = 3840,       -- columns at most
    grabStrip = 56000,      -- bytes of one strip of pixels before compression (a net message holds 65533)
    grabBudget = 0.005,     -- seconds per frame the player's game spends reading pixels: no visible freeze
    grabCooldown = 5,       -- seconds between two requests of one admin
}

-- Lines in one strip of pixels, same count on both sides and in the page (grabstrip)
function JailBreak:GrabRows(w) return math.floor(self.DetectConfig.grabStrip / (w * 3)) end

