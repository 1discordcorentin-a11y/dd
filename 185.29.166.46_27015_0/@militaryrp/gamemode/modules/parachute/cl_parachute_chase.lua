-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute_chase.lua




local P = ParadoxMRP.Parachute


local FALL = {back = 126, right = 32, up = 0, rate = 4.5}
local CANOPY = {back = 338, right = 26, up = 88, rate = 5.5}
local LANDING = {back = 215, right = 34, up = 36, rate = 4}
local LANDING_HEIGHT, LANDING_RAMP = 460, 1.5
local STEEP = {back = 150, up = 12}
local STEEP_START, STEEP_RANGE = 10, 34
local GROUND_RATE = 4.5
local DIVE_BACK = 22
local INERTIA_RATE, INERTIA, INERTIA_MAX = 3, 0.1, 50
local DRAG_RATE = 14
local ROLL_SHARE, FOV_SHARE = 0.3, 0.25
local GROUND_GAP = 1

local LOOK_DOWN = Vector(0, 0, -LANDING_HEIGHT)
local down = {mask = MASK_PLAYERSOLID_BRUSHONLY}

local view = {}
local offset, speed, velocity, drag, frame


local function groundShare(ply)
down.start = ply:GetPos()
down.endpos = down.start + LOOK_DOWN

return math.Clamp((1 - util.TraceLine(down).Fraction) * LANDING_RAMP, 0, 1)
end

local function wanted(ply, state, wep)
if state == P.FREEFALL then return FALL, math.max(wep:GetDive(), 0) * DIVE_BACK end

return CANOPY, 0, groundShare(ply)
end


local function follow(ply, dt, landed)
local current = ply:GetVelocity()
velocity = velocity and LerpVector(1 - math.exp(-INERTIA_RATE * dt), velocity, current) or current

local goal = landed and Vector() or (velocity - current) * INERTIA
goal.z = 0

if goal:Length() > INERTIA_MAX then goal = goal:GetNormalized() * INERTIA_MAX end

drag = LerpVector(1 - math.exp(-DRAG_RATE * dt), drag, goal)
end


local function glide(key, goal, rate, dt)
local gap, decay = offset[key] - goal, math.exp(-rate * dt)
local push = (speed[key] + gap * rate) * dt
speed[key] = (speed[key] - rate * push) * decay
offset[key] = goal + (gap + push) * decay
end


local function shorten(key, share)
view[key] = offset[key] + math.min(STEEP[key] - offset[key], 0) * share
end


function P.ChaseCamera(ply, wep, back, right, up)
local state = wep and wep:GetChuteState() or P.NONE

if state == P.NONE and not offset then return end

if frame ~= FrameNumber() then

if frame and FrameNumber() - frame > 5 then offset, velocity = nil, nil end

frame = FrameNumber()

local dt = math.min(FrameTime(), 0.1)
local target, extra, close = {back = back, right = right, up = up, rate = GROUND_RATE}, 0

if state ~= P.NONE then target, extra, close = wanted(ply, state, wep) end

if not offset then
offset, speed, drag = {back = back, right = right, up = up}, {back = 0, right = 0, up = 0}, Vector()
end

close = close or 0
local rate = Lerp(close, target.rate, LANDING.rate)
glide("back", Lerp(close, target.back, LANDING.back) + extra, rate, dt)
glide("right", Lerp(close, target.right, LANDING.right), rate, dt)
glide("up", Lerp(close, target.up, LANDING.up), rate, dt)
local steep = state == P.CANOPY and math.Clamp((ply:EyeAngles().p - STEEP_START) / STEEP_RANGE, 0, 1) or 0
shorten("back", steep)
shorten("up", steep)
view.right = offset.right
follow(ply, dt, state == P.NONE or ply:OnGround())

if state == P.NONE and math.abs(offset.back - back) < GROUND_GAP then
offset, velocity = nil, nil

return
end
end

local feel = wep and P.EffectsEnabled:GetBool() and P.Feel(ply, wep)

return view, drag, feel and (feel.roll or 0) * ROLL_SHARE or 0, feel and (feel.fov or 0) * FOV_SHARE or 0
end

