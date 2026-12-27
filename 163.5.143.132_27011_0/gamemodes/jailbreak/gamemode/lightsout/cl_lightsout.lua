-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/lightsout/cl_lightsout.lua
-- Lights Out, on the screen of the player (see sh_lightsout.lua)
-- cl_ files load before sh_ files (alphabetical order): the settings are not there yet at the first load
if not JailBreak.LightsOut then include("sh_lightsout.lua") end
local LO = JailBreak.LightsOut

-- Kept through a Lua refresh: a player dead at that moment must get his sound back
JailBreak.LightsOutState = JailBreak.LightsOutState or { snd = {} }
local S = JailBreak.LightsOutState -- dead = RealTime of the death, snd = loaded death sounds, playing = the one of this death

---------------------------------------------------------------------------
-- Death
---------------------------------------------------------------------------
-- soundfade only turns the volume down: the alarm, the machines and the map sounds go on and come back at the respawn
local function Mute(on) RunConsoleCommand("soundfade", on and "100" or "0", on and "3600" or "0", "0", "0") end

-- Loaded in advance. They are not played by the engine, so soundfade does not touch them.
local function Load(name)
    if IsValid(S.snd[name]) then return end
    sound.PlayFile("sound/" .. LO.dir .. name .. ".wav", "noplay", function(ch) S.snd[name] = IsValid(ch) and ch or nil end)
end

local function LoadAll()
    for _, list in pairs(LO.sounds) do for _, name in ipairs(list) do Load(name) end end
end

local function Lights()
    if not S.dead then return end
    S.dead = nil
    Mute(false)
    local ch = S.playing and S.snd[S.playing]
    if IsValid(ch) then ch:Stop() end
    if S.playing then
        S.snd[S.playing] = nil
        Load(S.playing)
        S.playing = nil
    end
end

local splashes, marks = {}, {}

net.Receive("JailBreak:LightsOut_Death", function()
    local head = net.ReadBool()
    S.dead = RealTime()
    splashes, marks = {}, {}
    Mute(true)
    local ready = {}
    for _, name in ipairs(head and LO.sounds.head or LO.sounds.body) do
        if IsValid(S.snd[name]) then ready[#ready + 1] = name end
    end
    S.playing = ready[math.random(math.max(#ready, 1))]
    local ch = S.playing and S.snd[S.playing]
    if ch then
        ch:SetVolume(LO.volume)
        ch:SetTime(0)
        ch:Play()
    end
end)

-- Over at the respawn, and at once when the join menu or the staff duty takes the screen
JailBreak.AddHook("Think", function(self)
    if not S.dead then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- 0.3 s: the message can arrive before the client knows that he is dead
    if (ply:Alive() and RealTime() - S.dead > 0.3) or self:OnDuty(ply) or (self.Intro and self.Intro.Active) then Lights() end
end, "LightsOut_Respawn")

-- Leaving the server while dead: the sound must not stay off in the game menu
JailBreak.AddHook("ShutDown", function() if S.dead then Mute(false) end end, "LightsOut_Leave")

-- Under the HUD: chat, kill feed, timer and menus stay readable on the black screen
JailBreak.AddHook("RenderScreenspaceEffects", function()
    if not S.dead or RealTime() - S.dead < LO.white + LO.red then return end
    cam.Start2D()
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(-1, -1, ScrW() + 2, ScrH() + 2)
    cam.End2D()
end, "LightsOut_Black")

JailBreak.AddHook("DrawOverlay", function()
    if not S.dead then return end
    local t = RealTime() - S.dead
    if t >= LO.white + LO.red then return end
    if t < LO.white then surface.SetDrawColor(255, 255, 255, 255) else surface.SetDrawColor(255, 0, 0, 255) end
    surface.DrawRect(-1, -1, ScrW() + 2, ScrH() + 2)
end, "LightsOut_Flash")

JailBreak.AddHook("HUDShouldDraw", function(self, name)
    if S.dead and name == "CHudDamageIndicator" then return false end
end, "LightsOut_Red")

---------------------------------------------------------------------------
-- Blood
---------------------------------------------------------------------------
local bloodMats, markMats = {}, {}

-- One picture at a time after the arrival: loading them during a fight would freeze the game for an instant
local function LoadPictures()
    local ids = {}
    for i = 1, LO.bloodFiles do ids[i] = i end
    table.Shuffle(ids)
    local queue = {}
    for i = 1, math.min(LO.bloodLoaded, #ids) do queue[#queue + 1] = { bloodMats, "blood_" .. ids[i] } end
    for i = 1, LO.markFiles do queue[#queue + 1] = { markMats, "shot" .. i } end
    timer.Create("JailBreak:LightsOut_Pictures", 0.25, #queue, function()
        local q = table.remove(queue)
        if not q then return end
        local mat = Material(LO.dir .. q[2] .. ".png", "smooth")
        if not mat:IsError() then q[1][#q[1] + 1] = mat end
    end)
end

local function Start()
    LoadAll()
    LoadPictures()
end
JailBreak.AddHook("InitPostEntity", function()
    Mute(false)
    timer.Simple(5, Start) -- after the weapons (gameplay/sh_precache.lua)
end, "LightsOut_Load")
if IsValid(LocalPlayer()) then Start() end -- Lua refresh

net.Receive("JailBreak:LightsOut_Blood", function()
    local own = net.ReadBool()
    if S.dead then return end
    local now = RealTime()
    if #bloodMats > 0 then
        if #splashes >= 8 then table.remove(splashes, 1) end
        splashes[#splashes + 1] = { mat = bloodMats[math.random(#bloodMats)], t = now }
    end
    if own and #markMats > 0 then
        if #marks >= 15 then table.remove(marks, 1) end
        local w, h = ScrW(), ScrH()
        local m = h * 0.24
        marks[#marks + 1] = { mat = markMats[math.random(#markMats)], t = now, x = math.Rand(m, w - m), y = math.Rand(m, h - m) }
    end
end)

local function Draw(list, size)
    for i = #list, 1, -1 do
        local b = list[i]
        local a = 255 * (1 - math.max(RealTime() - b.t - LO.hold, 0) / LO.fade)
        if a <= 0 then
            table.remove(list, i)
        else
            surface.SetMaterial(b.mat)
            surface.SetDrawColor(255, 255, 255, a)
            if size then surface.DrawTexturedRect(b.x, b.y, size, size) else surface.DrawTexturedRect(0, 0, ScrW(), ScrH()) end
        end
    end
end

JailBreak.AddHook("HUDPaint", function()
    if S.dead or (#splashes == 0 and #marks == 0) then return end
    Draw(marks, ScrH() * 0.21)
    Draw(splashes)
end, "LightsOut_Blood")

