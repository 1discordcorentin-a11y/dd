-- oink.industries
-- lua source: @militaryrp/gamemode/modules/heliborne/cl_motion.lua

local H = ParadoxMRP.Heliborne
local C = H.Config

local LAND_TIME = 0.62
local motions = {}

local function ease(value)
value = math.Clamp(value, 0, 1)

return value * value * (3 - 2 * value)
end

H.Ease = ease

local function follow(current, target, rate, dt)
return current + (target - current) * (1 - math.exp(-rate * dt))
end


local function spring(state, key, speed, push, stiffness, damping, limit, dt)
state[speed] = state[speed] + (push - stiffness * state[key] - damping * state[speed]) * dt
state[key] = math.Clamp(state[key] + state[speed] * dt, -limit, limit)
end

local function start(ply, line)
return {
line = line, since = CurTime(), frame = -1, phase = ply:EntIndex() * 2.4,
along = H.Along(ply), yaw = H.BodyYaw(ply), speed = 0, brake = 0, fast = 0, reach = 0,
lean = 0, leanSpeed = 0, roll = 0, rollSpeed = 0, drop = 0, dropSpeed = 0,
vx = 0, vy = 0,
}
end


local function update(ply, state, line)
if state.frame == FrameNumber() then return end

local dt = math.min(FrameTime(), 0.05)
state.frame = FrameNumber()

if dt <= 0 then return end

local age = CurTime() - state.since
state.yaw = H.BodyYaw(ply)
state.along = H.RideAlong(ply)

local speed = H.Speed(ply)
local anchor, tip = line:GetAnchor(), line:GetPos()
local _, held = H.RidePosition(anchor, tip, state.along, state.yaw)


if state.held then
local vx, vy = (held.x - state.held.x) / dt, (held.y - state.held.y) / dt
vx, vy = follow(state.vx, vx, 14, dt), follow(state.vy, vy, 14, dt)
local ax, ay = math.Clamp((vx - state.vx) / dt, -900, 900), math.Clamp((vy - state.vy) / dt, -900, 900)
state.vx, state.vy = vx, vy

local yaw = math.rad(state.yaw)
local fx, fy = math.cos(yaw), math.sin(yaw)
local along, across = ax * fx + ay * fy, ax * fy - ay * fx
spring(state, "lean", "leanSpeed", -along * 0.55, 46, 5, 16, dt)
spring(state, "roll", "rollSpeed", -across * 0.55, 46, 5, 16, dt)
end

state.held = held

local pull = math.Clamp((speed - state.speed) / dt, -1200, 1200)
spring(state, "drop", "dropSpeed", pull * 0.28, 120, 13, 4.5, dt)
state.speed = speed

local sliding = age > 0.9
state.brake = follow(state.brake, sliding and math.Clamp(1 - speed / C.slideSpeed, 0, 1) or 0, 9, dt)
state.fast = follow(state.fast, sliding and math.Clamp((speed - C.slideSpeed) / (C.fastSpeed - C.slideSpeed), 0, 1) or 0, 7, dt)


local clear = held.z - tip.z - C.handHeight
state.reach = line:GetGrounded() and 1 - ease((clear - 25) / 95) or 0
end


local function released(ply, state)
local line = state.line

if not IsValid(line) or line:GetCutAt() ~= 0 or not ply:Alive() or ply:InVehicle() or H.IsDown(ply) then return end

state.release = state.release or CurTime()

local progress = (CurTime() - state.release) / LAND_TIME


if progress >= 1 or progress > 0.3 and not ply:OnGround() then return end


state.progress = math.max(state.progress or 0, progress, progress * (0.8 + ply:GetVelocity():Length2D() / 160))

return state.progress < 1
end


function H.Motion(ply)
local line, state = H.Line(ply), motions[ply]

if line then
if not state or state.line ~= line or state.release then
state = start(ply, line)
motions[ply] = state
end

update(ply, state, line)

return state
end

if state and not released(ply, state) then
motions[ply], state = nil, nil
end

return state
end


function H.Leaving(ply)
if H.Line(ply) or not motions[ply] then return end

local state = H.Motion(ply)

return state and state.progress, state
end


function H.Frame(ply, state)
local line = state.line
local up = line:GetAnchor() - line:GetPos()
up:Normalize()

local yaw = math.rad(state.yaw)
local forward = Vector(math.cos(yaw), math.sin(yaw), 0)
forward:Sub(up * forward:Dot(up))
forward:Normalize()

local _, held = H.RidePosition(line:GetAnchor(), line:GetPos(), state.along, state.yaw)
held = held + (state.release and vector_origin or H.RideShift(ply, line, state.along))

return held, forward, forward:Cross(up), up
end

hook.Add("EntityRemoved", "ParadoxMRP:HeliborneMotion", function(ent) motions[ent] = nil end)

