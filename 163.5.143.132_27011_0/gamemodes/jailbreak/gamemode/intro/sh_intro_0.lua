-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/intro/sh_intro.lua
-- Join menu camera (user 2026-12-20): when a player joins, a main menu shows over the camera flying through
-- the map along 3D splines, shot after shot in a loop (prison corridor, watchtowers, warehouse...). "Jouer" = in game.
-- Shots are made in the map edit mode (!jbedit, "Caméra d'intro" tab) and saved in data/jailbreak/mapedit/<map>.json.
-- This file: settings + the spline math, shared by the player (cl_intro.lua), the editor and the server (PVS).
JailBreak.Intro = JailBreak.Intro or {}
local IN = JailBreak.Intro

IN.NET = "JailBreak:Intro"

IN.Config = {
    fade = 0.6,          -- seconds of black between two shots
    endFade = 0.8,       -- black that clears when the intro ends
    -- Limits of what the editor can save
    maxShots = 20,
    maxKeys = 24,
    minDur = 2, maxDur = 60, defaultDur = 8,
    minFov = 40, maxFov = 110, defaultFov = 75,
}

---------------------------------------------------------------------------
-- Splines
-- Positions: centripetal Catmull-Rom (no loops or overshoot when keys are unevenly spaced),
-- walked at a constant speed thanks to an arc-length table.
-- Angles: uniform Catmull-Rom on unwrapped pitch/yaw/roll, same parameter as the position.
---------------------------------------------------------------------------
local SAMPLES = 24 -- arc-length samples per segment

local function V(t) return Vector(tonumber(t and t.x) or 0, tonumber(t and t.y) or 0, tonumber(t and t.z) or 0) end

local function Knot(t, a, b)
    return t + math.max(a:Distance(b), 0.001) ^ 0.5
end

-- Centripetal Catmull-Rom between p1 and p2 (Barry-Goldman), t in 0..1
local function Centripetal(p0, p1, p2, p3, t)
    local t0 = 0
    local t1 = Knot(t0, p0, p1)
    local t2 = Knot(t1, p1, p2)
    local t3 = Knot(t2, p2, p3)
    local tt = t1 + (t2 - t1) * t
    local a1 = p0 * ((t1 - tt) / (t1 - t0)) + p1 * ((tt - t0) / (t1 - t0))
    local a2 = p1 * ((t2 - tt) / (t2 - t1)) + p2 * ((tt - t1) / (t2 - t1))
    local a3 = p2 * ((t3 - tt) / (t3 - t2)) + p3 * ((tt - t2) / (t3 - t2))
    local b1 = a1 * ((t2 - tt) / (t2 - t0)) + a2 * ((tt - t0) / (t2 - t0))
    local b2 = a2 * ((t3 - tt) / (t3 - t1)) + a3 * ((tt - t1) / (t3 - t1))
    return b1 * ((t2 - tt) / (t2 - t1)) + b2 * ((tt - t1) / (t2 - t1))
end

-- Uniform Catmull-Rom (for the angles)
local function Uniform(p0, p1, p2, p3, t)
    local t2, t3 = t * t, t * t * t
    return (p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * 0.5
end

local Path = {}
Path.__index = Path

-- shot = { keys = { { pos = {x,y,z}, ang = {p,y,r} }, ... }, dur, fov, ease }. nil if fewer than 2 keys.
function IN:Compile(shot)
    if not istable(shot) or not istable(shot.keys) or #shot.keys < 2 then return nil end
    local P, A = {}, {}
    for i, k in ipairs(shot.keys) do
        P[i] = V(k.pos)
        local ang = Vector(tonumber(k.ang and k.ang.p) or 0, tonumber(k.ang and k.ang.y) or 0, tonumber(k.ang and k.ang.r) or 0)
        if i > 1 then -- the shortest turn from the previous key: 170° -> -170° turns 20°, not 340°
            local prev = A[i - 1]
            ang = Vector(prev.x + math.NormalizeAngle(ang.x - prev.x), prev.y + math.NormalizeAngle(ang.y - prev.y), prev.z + math.NormalizeAngle(ang.z - prev.z))
        end
        A[i] = ang
    end
    local n = #P
    -- Mirrored end points: the camera does not slow down or bend at the first and last keys
    P[0], P[n + 1] = P[1] * 2 - P[2], P[n] * 2 - P[n - 1]
    A[0], A[n + 1] = A[1] * 2 - A[2], A[n] * 2 - A[n - 1]

    local path = setmetatable({ P = P, A = A, n = n, lut = {}, length = 0,
        dur = math.Clamp(tonumber(shot.dur) or self.Config.defaultDur, self.Config.minDur, self.Config.maxDur),
        fov = math.Clamp(tonumber(shot.fov) or self.Config.defaultFov, self.Config.minFov, self.Config.maxFov),
        ease = shot.ease == "linear" and "linear" or "smooth",
        name = shot.name or "" }, Path)

    local lut, total = path.lut, 0
    lut[1] = { s = 0, seg = 1, t = 0 }
    local last = P[1]
    for seg = 1, n - 1 do
        for j = 1, SAMPLES do
            local t = j / SAMPLES
            local p = Centripetal(P[seg - 1], P[seg], P[seg + 1], P[seg + 2], t)
            total = total + p:Distance(last)
            last = p
            lut[#lut + 1] = { s = total, seg = seg, t = t }
        end
    end
    path.length = total
    return path
end

-- Segment + local t at a fraction u (0..1) of the path length
function Path:Locate(u)
    u = math.Clamp(u, 0, 1)
    if self.length < 1 then -- the camera only turns on the spot: same time for each segment
        local x = u * (self.n - 1)
        local seg = math.min(math.floor(x) + 1, self.n - 1)
        return seg, x - (seg - 1)
    end
    local target, lut = u * self.length, self.lut
    local lo, hi = 1, #lut
    while hi - lo > 1 do
        local mid = math.floor((lo + hi) / 2)
        if lut[mid].s < target then lo = mid else hi = mid end
    end
    local a, b = lut[lo], lut[hi]
    local f = (b.s - a.s) > 0 and (target - a.s) / (b.s - a.s) or 0
    if a.seg ~= b.seg then a = { seg = b.seg, t = 0 } end -- crossing a key: start of the next segment
    return b.seg, a.t + (b.t - a.t) * f
end

-- Camera at u (0..1): position, angles
function Path:Eval(u)
    local seg, t = self:Locate(u)
    local P, A = self.P, self.A
    local pos = Centripetal(P[seg - 1], P[seg], P[seg + 1], P[seg + 2], t)
    local a = Uniform(A[seg - 1], A[seg], A[seg + 1], A[seg + 2], t)
    return pos, Angle(a.x, a.y, a.z)
end

-- Fraction of the shot reached at "time" seconds, with the easing of the shot
function Path:Progress(time)
    local u = math.Clamp(time / self.dur, 0, 1)
    if self.ease == "smooth" then u = 0.5 - 0.5 * math.cos(u * math.pi) end
    return u
end

-- Points along the path, for the editor lines
function Path:Sample(count)
    local out = {}
    for i = 0, count do
        local seg = math.min(math.floor(i / count * (self.n - 1)) + 1, self.n - 1)
        local t = i / count * (self.n - 1) - (seg - 1)
        out[#out + 1] = Centripetal(self.P[seg - 1], self.P[seg], self.P[seg + 1], self.P[seg + 2], t)
    end
    return out
end

-- Every playable shot of an intro table, in order
function IN:CompileAll(intro)
    local list = {}
    for _, shot in ipairs(istable(intro) and istable(intro.shots) and intro.shots or {}) do
        local path = self:Compile(shot)
        if path then list[#list + 1] = path end
    end
    return list
end

function IN:TotalTime(intro)
    local total = 0
    for _, path in ipairs(self:CompileAll(intro)) do total = total + path.dur end
    return total
end

