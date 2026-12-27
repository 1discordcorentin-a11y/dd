-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute_sway.lua



local P = ParadoxMRP.Parachute




local EYES = {trail = 16, back = 42, damping = 0.72}
local OUTSIDE = {trail = 6, back = 14, damping = 0.85}
local PULL_TIME = 0.3
local TWIST, TWIST_FADE = 20, 1.3
local SETTLE_TIME = 0.9
local HUNT = 7

local PUSH, BRAKE = 9, 13
local BANK, LEAD = 27, 9
local GUST_PITCH, GUST_ROLL, GUST_YAW = 2.4, 2.8, 2
local SPEED_LEAN, SPEED_LEAN_MAX = 0.07, 7

local TIP_FLEX, TIP_LAG, EDGE_FLUTTER = 5, 0.11, 1.3
local STRETCH = 0.014
local CLOTH_NEAR, CLOTH_FAR = 1400, 2200
local CLOTH_CENTER = 0.2
local CLOTH_PIXEL = 0.0004
local MAX_STEP, MAX_FRAME = 1 / 60, 0.1

local offset = Vector()
local input = {turn = 0, push = 0, brake = 0, speed = 0}

local function noise(seed, time, a, b, c)
return (math.sin(time * a + seed) + 0.7 * math.sin(time * b + seed * 2.3) + 0.5 * math.sin(time * c + seed * 4.1)) / 2.2
end


local function spring(state, key, target, frequency, damping, dt)
local speedKey = key .. "Speed"
local rate = frequency * 2 * math.pi
local speed = state[speedKey] + ((target - state[key]) * rate * rate - 2 * damping * rate * state[speedKey]) * dt
state[key], state[speedKey] = state[key] + speed * dt, speed
end


local function newSway(ply, opening, speed, view)
local seed = ply:EntIndex() * 2.17 % 10
local side = math.sin(seed * 7) > 0 and 1 or -1

return {
seed = seed, side = side, speed = opening and 0 or speed, last = CurTime(),
lean = opening and -view.trail or 0, leanSpeed = 0, roll = 0, rollSpeed = 0, yaw = opening and TWIST * side or 0, yawSpeed = 0,
bodyLean = 0, bodyLeanSpeed = 0, bodyRoll = 0, bodyRollSpeed = 0, flex = 0, flexSpeed = 0,
}
end

local function stepOpening(state, open, shock, view, dt)
local C = P.Config
local pulling = open >= C.stretchTime and open < C.stretchTime + PULL_TIME
local side = state.side * HUNT * shock

spring(state, "lean", pulling and -view.back * shock or open < C.stretchTime and -view.trail or 0, pulling and 1.3 or 0.55,
pulling and 0.3 or view.damping, dt)
spring(state, "roll", side * math.sin((open - C.stretchTime) * 3.4) * math.Clamp(open - C.stretchTime, 0, 1), 0.9, 0.35, dt)
spring(state, "yaw", TWIST * state.side * math.Clamp(1 - (open - C.stretchTime) / TWIST_FADE, 0, 1), 0.9, 0.4, dt)
spring(state, "flex", pulling and -shock or 0, 1.7, 0.2, dt)
end

local function stepFlight(state, time, dt)
local seed, turn = state.seed, input.turn
local surge = math.Clamp((input.speed - state.speed) * SPEED_LEAN, -SPEED_LEAN_MAX, SPEED_LEAN_MAX)

spring(state, "lean", input.push * PUSH - input.brake * BRAKE + surge + noise(seed, time, 0.67, 1.31, 2.03) * GUST_PITCH, 0.45, 0.26, dt)
spring(state, "roll", -turn * BANK + noise(seed + 3, time, 0.53, 1.09, 1.87) * GUST_ROLL, 0.62, 0.32, dt)
spring(state, "yaw", turn * LEAD + noise(seed + 5, time, 0.41, 0.97, 1.63) * GUST_YAW, 0.8, 0.4, dt)
spring(state, "flex", noise(seed + 7, time, 1.3, 2.9, 4.7) * 0.35 + input.brake * 0.4 - math.abs(turn) * 0.4, 1.5, 0.22, dt)
end


function P.UpdateSway(ply, wep, canopy, open)
local C, rig, now = P.Config, P.GetRig(ply), CurTime()
local opening = open < C.stretchTime + PULL_TIME + SETTLE_TIME
local speed = ply:GetVelocity():Length2D()
local view = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() and EYES or OUTSIDE
local state = canopy.mrpSway or newSway(ply, opening, speed, view)
canopy.mrpSway = state

local left = math.Clamp(now - state.last, 0, MAX_FRAME)
state.last = now

local pace = math.max(wep:GetOpenPace(), 1)
input.turn = math.Clamp(wep:GetTurnRate() / C.turnRate, -1, 1)
input.push, input.brake, input.speed = rig and rig.push or 0, P.Brake(ply), speed

while left > 0 do
local dt = math.min(left, MAX_STEP)
left = left - dt

if opening then
stepOpening(state, open, rig and rig.shock or 1, view, dt * pace)
else
stepFlight(state, now, dt)
end

state.speed = Lerp(1 - math.exp(-2 * dt), state.speed, input.speed)

spring(state, "bodyLean", state.lean * 0.7, 0.55, 0.65, dt * pace)
spring(state, "bodyRoll", state.roll * 0.85, 0.55, 0.65, dt * pace)
end
end


function P.CanopyAngles(state, heading)
local flat = Angle(0, heading, 0)
local angles = Angle(0, heading + state.yaw, 0)
angles:RotateAroundAxis(-flat:Right(), state.lean)
angles:RotateAroundAxis(flat:Forward(), state.roll)

return angles
end


function P.CanopyStretch(state)
return 1 - state.flex * STRETCH
end


local function clothBones(canopy)
local bones = {}

for index = 0, canopy:GetBoneCount() - 1 do
local column, row = string.match(canopy:GetBoneName(index) or "", "^[hb](%d)(%d)$")

local side = column and (tonumber(column) - 3.5) / 3.5
local edge = row == "2"

if side and (edge or math.abs(side) > CLOTH_CENTER) then
bones[#bones + 1] = {index = index, side = side, phase = tonumber(column) * 1.3, edge = edge}
end
end

return bones
end


function P.FlexCanopy(canopy, opened)
local state = canopy.mrpSway

if not state or opened < 0.5 then return end

local distance = canopy:GetPos():Distance(EyePos())
local calm = math.Clamp((CLOTH_FAR - distance) / (CLOTH_FAR - CLOTH_NEAR), 0, 1)

if calm <= 0 then return end

canopy.mrpCloth = canopy.mrpCloth or clothBones(canopy)

local weight = math.min((opened - 0.5) * 2, 1) * calm
local time, hidden = CurTime(), distance * CLOTH_PIXEL
local forwardX, forwardY, forwardZ = canopy:GetForward():Unpack()
local upX, upY, upZ = canopy:GetUp():Unpack()
local speed = math.Clamp(state.rollSpeed, -60, 60)
local pitchSpeed = math.Clamp(state.leanSpeed, -60, 60)

for _, bone in ipairs(canopy.mrpCloth) do
local side = bone.side
local reach = side * side
local lift = reach * state.flex * TIP_FLEX - side * math.abs(side) * speed * TIP_LAG
local drag = -reach * pitchSpeed * TIP_LAG

if bone.edge then lift = lift + math.sin(time * 11 + bone.phase) * EDGE_FLUTTER end

lift, drag = lift * weight, drag * weight
local matrix = math.abs(lift) + math.abs(drag) > hidden and canopy:GetBoneMatrix(bone.index)

if matrix then
local x, y, z = matrix:GetTranslation():Unpack()
offset:SetUnpacked(x + upX * lift + forwardX * drag, y + upY * lift + forwardY * drag, z + upZ * lift + forwardZ * drag)
matrix:SetTranslation(offset)
canopy:SetBoneMatrix(bone.index, matrix)
end
end
end

