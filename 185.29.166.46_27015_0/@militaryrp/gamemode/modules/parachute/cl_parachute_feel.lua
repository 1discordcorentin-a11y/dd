-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute_feel.lua


local P = ParadoxMRP.Parachute


local VIEW_ROLL, VIEW_YAW = 12, 3.5
local VIEW_FORWARD, VIEW_BRAKE = 5, 5

local FALL_ROLL, FALL_DIVE, FALL_FLAT = 15, 17, 7


local SHOCK_PITCH, SHOCK_BACK, SHOCK_UP, SHOCK_FOV, SHOCK_ARMS = 14.4, 12.5, 2, 7, 2
local SHOCK_SHAKE = 0.45
local THROW_TIME = 0.5
local NOD, NOD_AT, NOD_TIME = 9, 0.07, 0.07
local YANK, YANK_TIME = 7, 0.09
local LOAD_RATE, LOAD_MAX = 11, 3

local WRIST_BANK, WRIST_PITCH = 6, 0.35
local MAX_STEP = 1 / 60
local CALM = 0.02
local VIEW_KEYS = {"roll", "pitch", "yaw", "back", "up", "fov"}

local feel

local function noise(seed, time, a, b, c)
return (math.sin(time * a + seed) + 0.7 * math.sin(time * b + seed * 2.3) + 0.5 * math.sin(time * c + seed * 4.1)) / 2.2
end


local function spring(state, key, target, frequency, damping, dt)
local value, speed = state[key] or 0, state[key .. "Speed"] or 0
local rate = frequency * 2 * math.pi
speed = speed + ((target - value) * rate * rate - 2 * damping * rate * speed) * dt
state[key], state[key .. "Speed"] = value + speed * dt, speed
end

local function bump(time, center, width)
return math.exp(-((time - center) / width) ^ 2)
end


local function updateLoad(state, fall, dt)
state.fall = state.fall or fall
local gap = state.fall - fall
state.fall = state.fall - gap * (1 - math.exp(-LOAD_RATE * dt))
state.load = math.Clamp(gap * LOAD_RATE / 600, 0, LOAD_MAX)
end

local function stepFall(state, input, time, dt)
local dive, bank = input.dive, input.bank

spring(state, "roll", -bank * FALL_ROLL, 0.9, 0.55, dt)
spring(state, "pitch", math.max(dive, 0) * FALL_DIVE + math.min(dive, 0) * FALL_FLAT, 0.75, 0.6, dt)
spring(state, "yaw", bank * 3, 0.8, 0.6, dt)
spring(state, "back", 0, 1, 0.6, dt)
spring(state, "up", 0, 1, 0.6, dt)
spring(state, "fov", 12 * dive, 0.7, 0.8, dt)
spring(state, "arms", 0, 1.5, 0.5, dt)


spring(state, "hand", bank, 1.25, 0.42, dt)
spring(state, "wrist", state.handSpeed * WRIST_BANK, 2.4, 0.35, dt)
spring(state, "lift", state.pitchSpeed * WRIST_PITCH, 2.4, 0.35, dt)
end

local function stepCanopy(state, input, time, dt)
local seed, turn, brake, push, open = state.seed, input.turn, input.brake, input.push, input.open
local C = P.Config

local calm = math.Clamp((open - C.stretchTime - 0.8) / 1.5, 0, 1)
local shock = state.load * (1 - calm * 0.7)


local look = bump(open, C.pullTime * 0.55, 0.14)
local tear = bump(open, C.pullTime, 0.12)
local nod = bump(open, C.stretchTime + NOD_AT, NOD_TIME) * math.min(state.load, 1.5)



spring(state, "roll", (-turn * VIEW_ROLL + noise(seed, time, 0.83, 1.37, 2.21) * 1.7) * calm + tear * 5 - shock * 1.2,
0.36 + 0.2 * (1 - calm), 0.34, dt)
spring(state, "pitch", (push * VIEW_FORWARD - brake * VIEW_BRAKE + noise(seed + 2, time, 0.71, 1.19, 1.93) * 1.2) * calm
+ look * 5 - shock * SHOCK_PITCH / math.sqrt(input.pace), 0.34 + 0.52 * (1 - calm), 0.28, dt)
state.nod = nod * NOD - bump(open, C.pullTime, YANK_TIME) * YANK
spring(state, "yaw", (turn * VIEW_YAW + noise(seed + 4, time, 0.47, 0.89, 1.61) * 0.9) * calm - look * 5, 0.5, 0.6, dt)
spring(state, "back", shock * SHOCK_BACK, 1.6, 0.4, dt)
spring(state, "up", shock * SHOCK_UP, 1.2, 0.45, dt)
spring(state, "fov", shock * SHOCK_FOV, 1.8, 0.5, dt)

spring(state, "arms", open < C.stretchTime + THROW_TIME and shock * SHOCK_ARMS or 0, 2.8, 0.7, dt)
spring(state, "wrist", 0, 2, 0.5, dt)
spring(state, "lift", 0, 2, 0.5, dt)



local held = math.Clamp((open - C.openTime) / 0.6, 0, 1)
spring(state, "hand", (turn + noise(seed + 6, time, 0.91, 1.73, 3.07) * 0.13) * held, 1.0, 0.5, dt)
spring(state, "brake", (brake + math.max(noise(seed + 8, time, 0.61, 1.13, 1.87), 0) * 0.10) * held, 1.2, 0.6, dt)


spring(state, "sway", state.rollSpeed * 0.05 + noise(seed + 10, time, 1.7, 4.3, 7.9) * 0.16
+ noise(seed + 12, time, 23, 37, 53) * shock * 0.35, 1.4 + 3 * (1 - calm), 0.35, dt)
end

local function settle(state, dt)
local left = 0

for _, key in ipairs(VIEW_KEYS) do
state[key] = (state[key] or 0) * math.exp(-6 * dt)
left = left + math.abs(state[key])
end

return left
end


function P.Feel(ply, wep)
local state = wep:GetChuteState()

if not feel then
if state == P.NONE then return end

feel = {seed = math.Rand(0, 100), frame = 0, rollSpeed = 0, load = 0}
end

if feel.frame == FrameNumber() then return feel end

feel.frame = FrameNumber()

local left = math.min(FrameTime(), 0.1)

if state == P.NONE then

if settle(feel, left) < CALM then feel = nil end

return feel
end

local C, time = P.Config, CurTime()
local falling = state == P.FREEFALL
local input = {
dive = wep:GetDive(),
bank = math.Clamp(wep:GetKeyTurn() / C.freefallTurn, -1, 1),
turn = math.Clamp(wep:GetTurnRate() / C.turnRate, -1, 1),
brake = P.Brake(ply),
push = ply:KeyDown(IN_FORWARD) and 1 or 0,
open = falling and 0 or P.OpenProgress(wep),
pace = falling and 1 or math.max(wep:GetOpenPace(), 1),
}
local fall = -ply:GetVelocity().z

while left > 0 do
local dt = math.min(left, MAX_STEP)
updateLoad(feel, fall, dt)
local step = falling and stepFall or stepCanopy
step(feel, input, time, dt)
left = left - dt
end

return feel
end


function P.FeelView(state, pos, angles)
local flat = Angle(0, angles.y, 0)
local shake = state.load * SHOCK_SHAKE
pos = pos - flat:Forward() * math.Clamp(state.back or 0, -12, 38) + vector_up * math.Clamp(state.up or 0, -6, 6)
angles.p = math.Clamp(angles.p + (state.pitch or 0) + (state.nod or 0) + noise(3, CurTime(), 31, 47, 71) * shake, -89, 89)
angles.y = angles.y + (state.yaw or 0)
angles.r = angles.r + (state.roll or 0) + noise(7, CurTime(), 29, 43, 67) * shake

return pos, angles, state.fov or 0
end


function P.Gust(time)
return math.max(noise(1.3, time, 0.37, 0.83, 1.49), 0)
end



local COMMIT_DELAY = 0.25
local SMOOTH_RATE, SMOOTH_SNAP = 12, 45
local held, landedAt, heldFrame = 0, nil, 0


function P.SmoothYaw(shown, target, rate)
local dt = FrameTime()
shown = shown + rate * dt
local gap = math.AngleDifference(target, shown)

if math.abs(gap) > SMOOTH_SNAP then return target end

return math.NormalizeAngle(shown + gap * (1 - math.exp(-SMOOTH_RATE * dt)))
end

function P.SteerYaw(wep)
if wep:GetChuteState() ~= P.NONE then
landedAt = nil

if heldFrame ~= FrameNumber() then
heldFrame = FrameNumber()
held = P.SmoothYaw(held, wep:GetSteer(), wep:GetKeyTurn())
end
end

return held
end

function P.CommitSteer(ply, wep)
if held == 0 then return end

local flying = wep and wep:GetChuteState() ~= P.NONE

if flying and ply:Alive() then return end

landedAt = landedAt or RealTime()

if RealTime() - landedAt < COMMIT_DELAY and ply:Alive() then return end

local angles = ply:EyeAngles()
angles.y = math.NormalizeAngle(angles.y + held)

if ply:Alive() and not ply:InVehicle() then ply:SetEyeAngles(angles) end

held, landedAt = 0, nil
end

