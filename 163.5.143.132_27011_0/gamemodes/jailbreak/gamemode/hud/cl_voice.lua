-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_voice.lua
-- Who is talking (mockup validated 2026-12-22, version B): the color line of the name plate above the head becomes a wave
-- (drawn in cl_overhead.lua). A talker you cannot see is only heard: the 3D sound gives the direction.
-- The game only gives one volume per player (no frequencies): each bar is that volume at one moment,
-- now in the middle, older towards the sides.
-- For yourself: only a fixed microphone icon next to your name while you talk (event "mic", cl_hud_markup.lua).
-- No volume there: the game reads 0 for your own voice unless voice_loopback is on (user 2026-12-23).
local STEP = 0.05      -- seconds between two samples
local HISTORY = 13     -- samples kept per player: enough for the widest wave (25 bars)
local FADE = 0.12      -- seconds to show / hide
local RANGE = 550      -- same as JailBreak.VoiceConfig.distance (server file), only used to dim far voices
local MIN_PEAK = 0.12  -- quieter than this is not amplified

-- No default green voice panel. These also tell when your own microphone opens and closes.
local ownVoice = false
function GM:PlayerStartVoice(ply)
    if IsValid(ply) and ply == LocalPlayer() then ownVoice = true end
end
function GM:PlayerEndVoice(ply)
    if IsValid(ply) and ply == LocalPlayer() then ownVoice = false end
end

local talkers = {} -- [player] = { h = samples (1 = now), peak, talk = 0..1, speaking }
local nextSample = 0
local micShown = false

-- 0..1 while the player talks (fades in and out), then his samples
function JailBreak:VoiceTalk(ply)
    local t = talkers[ply]
    if not t then return 0 end
    return t.talk, t.h
end

-- 1 = next to you, 0 = at the limit of the voice
function JailBreak:VoiceNear(dist)
    return math.Clamp(1.15 - dist / RANGE, 0, 1)
end

-- Bars around the middle, hanging from y. color: already with its alpha
function JailBreak:DrawVoiceWave(h, x, y, w, height, bars, color)
    local step, mid = w / bars, (bars - 1) / 2
    surface.SetDrawColor(color)
    for i = 0, bars - 1 do
        local v = h[math.min(HISTORY, math.floor(math.abs(i - mid)) + 1)] or 0
        local bar = math.max(1, v * height)
        surface.DrawRect(x + i * step, y, math.max(1, step * 0.66), bar)
    end
end

local function Sample(ply)
    local t = talkers[ply]
    local speaking = ply:IsSpeaking()
    if not speaking and not t then return end
    if not t then
        t = { h = {}, peak = MIN_PEAK, talk = 0 }
        for i = 1, HISTORY do t.h[i] = 0 end
        talkers[ply] = t
    end
    t.speaking = speaking

    local volume = speaking and (ply:VoiceVolume() or 0) or 0
    -- Quiet microphones must move too: the wave is relative to the recent loudest moment of this player
    t.peak = math.max(MIN_PEAK, volume, t.peak * 0.99)
    table.insert(t.h, 1, math.min(1, volume / t.peak))
    t.h[HISTORY + 1] = nil
end

-- Own microphone icon in the HUD page: sent only when it changes
local function PushMic(self, me)
    local on = ownVoice or me:IsSpeaking()
    if on == micShown then return end
    micShown = on
    self:HUDEmit("mic", { on = on })
end

JailBreak.AddHook("Think", function(self)
    local me = LocalPlayer()
    if not IsValid(me) then return end

    for ply, t in pairs(talkers) do
        if not IsValid(ply) then
            talkers[ply] = nil
        else
            t.talk = math.Approach(t.talk, t.speaking and 1 or 0, FrameTime() / FADE)
            if t.talk == 0 and not t.speaking then talkers[ply] = nil end
        end
    end

    if RealTime() < nextSample then return end
    nextSample = RealTime() + STEP
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= me then Sample(ply) end
    end
    PushMic(self, me)
end, "Voice_Sample")

-- The names on the sides of the screen were removed (user 2026-12-22: odd in game).
-- This line clears them for players already connected when the file is refreshed.
hook.Remove("HUDPaint", "JailBreak:Voice_Chips")

