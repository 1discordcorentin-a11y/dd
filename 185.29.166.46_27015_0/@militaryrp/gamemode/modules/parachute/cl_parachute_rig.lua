-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute_rig.lua




local P = ParadoxMRP.Parachute

local LAND_TIME = 1.15
local ARMS_OUT, LEGS_OUT = 0.4, 0.12
local FALL_IN = 0.7
local BANK_ANGLE = 30
local CHEST_TWIST = 10
local YAW_HOLD, YAW_FADE = 0.5, 0.3
local FLARE_START, FLARE_END = 230, 60
local BRAKE_HELD = 0.8


local SWING_PERIOD, SWING_DECAY = 1.55, 1.25
local PIVOT_TIME = 0.35
local LEG_LAG, LEG_LAG_MAX = 0.085, 34
local THROW_TIME = 0.16
local READY_TIME = 0.32
local REACH_TIME = 0.42
local HOLD_TIME = 0.08
local LOWER_TIME = 0.85
local LOOK_UP = 26


local GRIP_STOWED = Vector(-4.5, 9.2, 14.8)
local GRIP_FLIGHT, GRIP_BRAKE = Vector(2.4, 9.2, 15.4), Vector(6.5, 9, -19)
local BRAKE_ARC = Vector(5.5, 3.5, 0)
local GRIP_HANDLE, GRIP_TORN = Vector(8.4, 4.6, -8.5), Vector(10, 15, -7)
local GRIP_READY = Vector(5.5, 11.5, 9)
local REACH_SHARE = 0.5
local HAND_UP, PALM_AHEAD = Vector(0.16, -0.12, 1), Vector(0.90, -0.40, 0)
local GRIP_SIDES = {"pole", "hand", "palm"}
local PALM_ALONG, PALM_DEPTH = 3.3, 1.15
local WRIST_MAX, WRIST_PASSES = 34, 3
local TWIST_MAX = 85

local BONE = "ValveBiped.Bip01_"
local SIDES = {L = 1, R = -1}

local SEGMENTS = {"Spine", "Spine1", "Spine2", "Spine4", "Neck1", "Head1", "L_Clavicle", "R_Clavicle", "L_UpperArm", "R_UpperArm",
"L_Forearm", "R_Forearm", "L_Hand", "R_Hand", "Pelvis", "L_Thigh", "R_Thigh", "L_Calf", "R_Calf", "L_Foot", "R_Foot"}
local UPPER_BODY = 14
local ARCH_SHARE = {0.3, 0.3, 0.25, 0.15}
local NECK_SHARE = 0.4

local TWIST_SHARE = {Forearm = 0.3, Ulna = 0.55, Wrist = 0.8}

local FINGER_DISTANCE = 1200 * 1200

local rigs = {}
local maps = {}
local groundTrace = {mask = MASK_PLAYERSOLID_BRUSHONLY}

local function smooth(value)
value = math.Clamp(value, 0, 1)

return value * value * (3 - 2 * value)
end

local FLARE_REST = 0.1


local function flareAmount(ply, rig)
if CurTime() < (rig.flareAt or 0) then return 0 end

local pos = ply:GetPos()
groundTrace.start, groundTrace.filter = pos, ply
groundTrace.endpos = pos - vector_up * FLARE_START
local tr = util.TraceLine(groundTrace)

if not tr.Hit then
rig.flareAt = CurTime() + FLARE_REST

return 0
end

return smooth((FLARE_START - tr.Fraction * FLARE_START) / (FLARE_START - FLARE_END))
end


local FINGERS = {"1", "2", "3", "4", "0"}
local CURL = {52, 68, 42}
local THUMB_CURL = {12, 28, 30}

local function mapFingers(ply)
local hands = {}

for side in pairs(SIDES) do
local fingers = {}

for _, finger in ipairs(FINGERS) do
local chain = {}

for _, joint in ipairs({"", "1", "2"}) do
chain[#chain + 1] = ply:LookupBone(BONE .. side .. "_Finger" .. finger .. joint)
end

if #chain == 3 then fingers[finger] = chain end
end

hands[side] = fingers
end

return hands
end


local function mapBones(ply)
local segments, groups, twists = {}, {}, {}

for _, name in ipairs(SEGMENTS) do
local id = ply:LookupBone(BONE .. name)

if not id then return end

segments[id], groups[name] = name, {}
end

for bone = 0, ply:GetBoneCount() - 1 do
local parent = bone

while parent and parent >= 0 and not segments[parent] do
parent = ply:GetBoneParent(parent)
end

if parent and parent >= 0 then
local group = groups[segments[parent]]
group[#group + 1] = bone
local kind = string.match(ply:GetBoneName(bone) or "", "_(%a+)$")
twists[bone] = TWIST_SHARE[kind] and kind or nil
end
end


for id, name in pairs(segments) do
local group = groups[name]

for index, bone in ipairs(group) do
if bone == id then group[1], group[index] = group[index], group[1] end
end
end

return groups, twists
end


local function rotationAround(center, axis, degrees)
local x, y, z = axis:Unpack()
local cx, cy, cz = center:Unpack()
local angle = math.rad(degrees)
local sin, cos = math.sin(angle), math.cos(angle)
local t = 1 - cos
local xx, xy, xz = t * x * x + cos, t * x * y - sin * z, t * x * z + sin * y
local yx, yy, yz = t * x * y + sin * z, t * y * y + cos, t * y * z - sin * x
local zx, zy, zz = t * x * z - sin * y, t * y * z + sin * x, t * z * z + cos
local turn = Matrix()
turn:SetUnpacked(xx, xy, xz, cx - xx * cx - xy * cy - xz * cz,
yx, yy, yz, cy - yx * cx - yy * cy - yz * cz,
zx, zy, zz, cz - zx * cx - zy * cy - zz * cz,
0, 0, 0, 1)

return turn
end

local function rotate(turn, direction)
local xx, xy, xz, _, yx, yy, yz, _, zx, zy, zz = turn:Unpack()
local x, y, z = direction:Unpack()

return Vector(xx * x + xy * y + xz * z, yx * x + yy * y + yz * z, zx * x + zy * y + zz * z)
end

local function flatten(vector, normal)
local x, y, z = vector:Unpack()
local nx, ny, nz = normal:Unpack()
local along = x * nx + y * ny + z * nz
local flat = Vector(x - nx * along, y - ny * along, z - nz * along)
flat:Normalize()

return flat
end


local function basis(matrix)
return {front = matrix:GetForward(), left = -matrix:GetRight(), up = matrix:GetUp()}
end

local function toWorld(frame, side, vector)
local x, y, z = vector:Unpack()
local fx, fy, fz = frame.front:Unpack()
local lx, ly, lz = frame.left:Unpack()
local ux, uy, uz = frame.up:Unpack()
y = y * side

return Vector(fx * x + lx * y + ux * z, fy * x + ly * y + uy * z, fz * x + lz * y + uz * z)
end


local function solveLimb(root, target, pole, lengthA, lengthB)
local reach = target - root
local distance = math.Clamp(reach:Length(), math.abs(lengthA - lengthB) + 1, (lengthA + lengthB) * 0.995)
reach:Normalize()

local along = (lengthA * lengthA - lengthB * lengthB + distance * distance) / (2 * distance)
local middle = reach * along + flatten(pole, reach) * math.sqrt(math.max(lengthA * lengthA - along * along, 0))

return middle:GetNormalized(), (reach * distance - middle):GetNormalized()
end


local function limitWrist(hand, fore)
local bend = math.deg(math.acos(math.Clamp(hand:Dot(fore), -1, 1)))

return bend > WRIST_MAX and P.MixDirection(fore, hand, WRIST_MAX / bend) or hand
end


local function place(matrix, pos, forward, up)
local fx, fy, fz = forward:Unpack()
local ux, uy, uz = up:Unpack()
local px, py, pz = pos:Unpack()
local along = ux * fx + uy * fy + uz * fz
ux, uy, uz = ux - fx * along, uy - fy * along, uz - fz * along
local length = math.max(math.sqrt(ux * ux + uy * uy + uz * uz), 0.000001)
ux, uy, uz = ux / length, uy / length, uz / length
matrix:SetUnpacked(fx, uy * fz - uz * fy, ux, px,
fy, uz * fx - ux * fz, uy, py,
fz, ux * fy - uy * fx, uz, pz,
0, 0, 0, 1)
end


local function twistOf(forearm, hand)
local axis = hand:GetForward()
local from, to = flatten(forearm:GetUp(), axis), hand:GetUp()

return math.deg(math.atan2(from:Cross(to):Dot(axis), from:Dot(to)))
end


local function placeArm(mats, side, upper, fore, hinge, hand, palm, lengths)
local arm, forearm, tip = mats[side .. "_UpperArm"], mats[side .. "_Forearm"], mats[side .. "_Hand"]
local shoulder, rest = arm:GetTranslation(), twistOf(forearm, tip)
local elbow = shoulder + upper * lengths[1]
place(arm, shoulder, upper, hinge)
place(forearm, elbow, fore, hinge)
place(tip, elbow + fore * lengths[2], hand, hand:Cross(-palm))


local twist = math.AngleDifference(twistOf(forearm, tip), rest)
local limited = math.Clamp(twist, -TWIST_MAX, TWIST_MAX)

if limited ~= twist then
local angles = tip:GetAngles()
angles:RotateAroundAxis(hand, limited - twist)
tip:SetAngles(angles)
end

return limited
end

local function placeLeg(mats, side, thigh, calf, foot, left, lengths)
local hip = mats[side .. "_Thigh"]:GetTranslation()
local knee = hip + thigh * lengths[3]
place(mats[side .. "_Thigh"], hip, thigh, left)
place(mats[side .. "_Calf"], knee, calf, left)
place(mats[side .. "_Foot"], knee + calf * lengths[4], foot, left)
end


local function closeFinger(ply, name, chain, hand, sign, curl)
local first, second, third = ply:GetBoneMatrix(chain[1]), ply:GetBoneMatrix(chain[2]), ply:GetBoneMatrix(chain[3])

if not first or not second or not third then return end

local mats = {first, second, third}
local axis, bends = -hand:GetUp(), CURL

if name == "0" then
axis, bends = first:GetForward():Cross(hand:GetRight() - hand:GetUp() * sign), THUMB_CURL
axis:Normalize()
end

local total

for joint, bone in ipairs(chain) do
local bent = total and total * mats[joint] or mats[joint]
local turn = rotationAround(bent:GetTranslation(), axis, bends[joint] * curl)
total = total and turn * total or turn
ply:SetBoneMatrix(bone, turn * bent)
end
end


local function closeHand(ply, rig, fingers, hand, sign, amount, wind, now)
for name, chain in pairs(fingers) do
local ripple = name == "0" and 0 or wind * P.Flutter(rig.seed + sign * 3 + tonumber(name) * 0.8, now, 6.1)
closeFinger(ply, name, chain, hand, sign, name == "0" and amount or math.max(amount + ripple, -0.1))
end
end


local function ripcordAmounts(open)
local pull = P.Config.pullTime

return smooth(open / (pull * 0.55)), smooth((open - pull * 0.65) / (pull * 0.45)), smooth((open - pull - 0.04) / READY_TIME)
end


local function crouchAmount(time)
if time < 0.16 then return smooth(time / 0.16) end

return 1 - smooth((time - 0.24) / (LAND_TIME - 0.24))
end



function P.BodyYaw(rig, viewYaw, now)
if not rig.landedAt then
local yaw = rig.steer

if rig.openedAt and rig.heading then
local hung = smooth((rig.open - P.Config.stretchTime) / PIVOT_TIME)
yaw = yaw + math.AngleDifference(rig.heading, viewYaw + rig.steer) * hung
end

rig.bodyYaw = viewYaw + yaw

return yaw
end

local left = 1 - smooth((now - rig.landedAt - YAW_HOLD) / YAW_FADE)

return math.AngleDifference(rig.bodyYaw or viewYaw, viewYaw) * left
end


local function currentPose(rig, open, pulled)
local poses = P.Poses
local dive = rig.dive


if rig.openedAt and pulled >= 1 then return poses.hang end
if not rig.openedAt and dive == 0 then return poses.box end

local pose = P.MixPose(rig.pose, poses.box, dive > 0 and poses.dive or poses.slow, smooth(math.abs(dive)))

if rig.openedAt then
local reach = ripcordAmounts(open)
P.MixPose(pose, pose, poses.reach, reach * REACH_SHARE)

if pulled > 0 then
P.MixPose(pose, pose, poses.thrown, smooth(pulled / THROW_TIME))
P.MixPose(pose, pose, poses.hang, smooth((pulled - 0.3) / 0.7))
end
end

return pose
end


local function pendulum(start, pulled, shock)
local rate = 2 * math.pi / SWING_PERIOD
local decay = math.exp(-SWING_DECAY * pulled)
local angle = start * decay * math.cos(rate * pulled)
local speed = -start * decay * (SWING_DECAY * math.cos(rate * pulled) + rate * math.sin(rate * pulled))


if pulled > SWING_PERIOD / 4 then angle, speed = angle * shock, speed * shock end

return angle, speed
end


local function poseSpine(mats, frame, pose, body, twist, headPitch, headYaw)

local total = Matrix()

for index = 1, 6 do
local name = SEGMENTS[index]
local bent = total * mats[name]
local pivot = bent:GetTranslation()
local yaw, pitch

if index <= 4 then
yaw, pitch = twist * 0.25, pose.arch * ARCH_SHARE[index]
else
local share = index == 5 and NECK_SHARE or 1 - NECK_SHARE
yaw, pitch = headYaw * share, headPitch * share
end

local move = rotationAround(pivot, frame.up, yaw * body) * rotationAround(pivot, frame.left, -pitch * body)
mats[name] = move * bent
total = move * total


if index == 4 then
for part = 7, UPPER_BODY do
mats[SEGMENTS[part]] = total * mats[SEGMENTS[part]]
end
end
end
end


local function raiseShoulder(mats, side, sign, chest, direction, amount)
local height, reach = direction:Dot(chest.up), direction:Dot(chest.front)
local lift = Lerp(math.Clamp((height + 0.35) / 1.35, 0, 1), -2, 24) * amount
local pivot = mats[side .. "_Clavicle"]:GetTranslation()
local move = rotationAround(pivot, chest.front, lift * sign) * rotationAround(pivot, chest.up, -12 * reach * sign * amount)

for _, name in ipairs({"_Clavicle", "_UpperArm", "_Forearm", "_Hand"}) do
mats[side .. name] = move * mats[side .. name]
end
end


local function sideDirections(pose, rig, sign, now, fall)
local seed = sign * 1.9 + rig.seed
local inner, outer = math.max(rig.bank * sign, 0) * fall, math.max(-rig.bank * sign, 0) * fall
local slow, quick = P.Flutter(seed, now, 2.1), P.Flutter(seed + 4, now, 7.3)
local shiver = P.Flutter(seed + 9, now, 31) * 0.022 * fall
local loose = 0.35 + 0.65 * fall

return {
upper = pose.upper + Vector(0.30 * inner - 0.26 * outer + 0.05 * slow * loose, 0, -0.30 * inner + 0.26 * outer + 0.05 * quick * fall),
fore = pose.fore + Vector(0.34 * inner - 0.30 * outer + (0.07 * slow + shiver) * fall, 0.10 * outer + 0.05 * quick * fall, -0.12 * inner),

hand = pose.hand + Vector(0.14 * inner + (0.10 * quick + shiver) * fall, (0.34 * inner - 0.42 * outer) + 0.10 * slow * fall, 0),
palm = pose.palm,
hinge = pose.hinge,
thigh = pose.thigh + Vector(0.16 * inner - 0.12 * outer + 0.04 * slow * loose, 0, 0),
calf = pose.calf + Vector(0.16 * inner - 0.10 * outer + (0.06 * quick + shiver) * loose, 0.04 * slow * loose, 0),
foot = pose.foot,
}
end


local function phases(rig, now)
rig.open = rig.openedAt and (now - rig.openedAt) * rig.pace or 0
local open = rig.open
local pulled = rig.openedAt and open - P.Config.stretchTime or 0
local body = smooth((now - (rig.fallingAt or now)) / FALL_IN)
local s = {
now = now, open = open, pulled = pulled,
body = body, arms = body, legs = body,
hung = rig.openedAt and smooth(pulled / PIVOT_TIME) or 0,
fall = rig.openedAt and 1 - smooth(pulled / 0.5) or 1,
grabbed = smooth((open - P.Config.grabTime) / REACH_TIME + 1),
lowered = smooth((open - P.Config.lowerTime) / LOWER_TIME),
reach = 0, tear = 0, ready = 0, crouch = 0,
}

if rig.landedAt then
s.landing = now - rig.landedAt
s.body, s.arms, s.legs = 1 - smooth(s.landing / ARMS_OUT), 1 - smooth(s.landing / ARMS_OUT), 1 - smooth(s.landing / LEGS_OUT)
s.fall, s.hung, s.crouch = 0, 1, crouchAmount(s.landing) * rig.impact
elseif rig.openedAt then
s.reach, s.tear, s.ready = ripcordAmounts(open)
end

return s
end


local function headAngles(s, rig, eye, bodyYaw)
local look = math.Clamp(eye.p, -50, 60)
local pitch = s.pose.head * (1 - 0.6 * math.max(look, 0) / 60 * s.fall) - look * 0.55 * (1 - s.fall)
+ LOOK_UP * smooth((s.pulled - 0.65) / 0.35) * (1 - smooth((s.pulled - 1.6) / 0.5))
local yaw = math.Clamp(math.AngleDifference(eye.y + rig.steer, bodyYaw), -60, 60) * 0.8 + rig.bank * 14 * s.fall

return pitch, yaw
end


local function attitude(s, rig)
local flying = 0.5 * P.Flutter(rig.seed, s.now, 1.6)
local pitch = s.pose.pitch + 7 * rig.drift * s.fall + 2.4 * flying
local roll, speed = -rig.bank * BANK_ANGLE + 3.4 * P.Flutter(rig.seed + 3, s.now, 1.3), 0

if s.pulled > 0 then
pitch, speed = pendulum(rig.fallPitch, s.pulled, rig.shock)
pitch = pitch + (P.Poses.hang.pitch + (rig.sway and rig.sway.bodyLean or 0) * s.lowered) * s.hung + 1.6 * flying
roll = Lerp(s.hung, roll, rig.roll + 1.5 * flying)
elseif rig.openedAt then
rig.fallPitch = pitch
end

return pitch * s.body, roll * s.body, speed
end

local function shoulders(mats)
return (mats.L_UpperArm:GetTranslation() + mats.R_UpperArm:GetTranslation()) * 0.5
end


local function tiltBody(s, rig, upright)
local mats, frame = s.mats, s.frame
local pitch, roll, speed = attitude(s, rig)
local pelvis, harness = mats.Pelvis:GetTranslation(), shoulders(mats)
local tilt = rotationAround(pelvis, frame.front, roll) * rotationAround(pelvis, frame.left, pitch)

if s.hung > 0 then
local shift = Matrix()
shift:SetTranslation((harness - rotate(tilt, harness) - tilt:GetTranslation()) * s.hung * (s.landing and s.body or 1))
tilt = shift * tilt
end


local lower = Matrix()
lower:SetTranslation(-vector_up * (13 * s.crouch) - frame.front * (3.2 * s.crouch))
s.footAt = {L = mats.L_Foot:GetTranslation(), R = mats.R_Foot:GetTranslation()}

local moved = lower * tilt
local bent = s.crouch > 0 and rotationAround(pelvis + lower:GetTranslation(), frame.left, 24 * s.crouch) * moved or moved

for index, name in ipairs(SEGMENTS) do
mats[name] = (index <= UPPER_BODY and bent or moved) * mats[name]
end

s.harness = shoulders(mats)
s.pelvis = basis(tilt * upright)
s.chest = basis(tilt * rotationAround(vector_origin, frame.up, rig.bank * CHEST_TWIST * s.fall * s.body)
* rotationAround(vector_origin, frame.left, -s.pose.arch * s.body) * upright)

local sway = rig.sway
s.canopy = basis(rotationAround(vector_origin, frame.front, sway and sway.roll or 0)
* rotationAround(vector_origin, frame.left, sway and sway.lean or 0) * upright)

s.lag = math.Clamp(-speed * LEG_LAG, -22, LEG_LAG_MAX) * s.body
end

local function poseLeg(s, rig, side, sign, directions)
local mats, frame = s.mats, s.pelvis
local upper, lower, foot = mats[side .. "_Thigh"], mats[side .. "_Calf"], mats[side .. "_Foot"]
local trail = rotationAround(vector_origin, frame.left, s.lag - 9 * rig.flare * (1 - s.fall))
local bend = rotationAround(vector_origin, frame.left, s.lag * 0.9 + math.abs(s.lag) * 0.5)
local restThigh, restCalf = upper:GetForward(), lower:GetForward()

if s.landing then
restThigh, restCalf = solveLimb(upper:GetTranslation(), s.footAt[side], s.frame.front + s.frame.left * (sign * 0.18),
s.lengths[3], s.lengths[4])
end

placeLeg(mats, side,
P.MixDirection(restThigh, rotate(trail, toWorld(frame, sign, directions.thigh)), s.legs),
P.MixDirection(restCalf, rotate(bend, toWorld(frame, sign, directions.calf)), s.legs),
P.MixDirection(foot:GetForward(), rotate(bend, toWorld(frame, sign, directions.foot)), s.legs),
P.MixDirection(upper:GetUp(), frame.left, s.legs), s.lengths)
end


local function chestGrip(s, sign)
local right = sign < 0
local spot = right and LerpVector(s.tear, GRIP_HANDLE, GRIP_TORN) or GRIP_READY
local hand = right and LerpVector(s.tear, Vector(0.25, -0.95, -0.2), Vector(0.55, 0.75, 0.2)) or HAND_UP
local palm = right and LerpVector(s.tear, Vector(-0.8, -0.2, -0.5), Vector(-0.3, 0.1, -0.95)) or PALM_AHEAD

return {
at = s.harness + toWorld(s.chest, sign, LerpVector(s.ready, spot, GRIP_READY)), hold = right and s.reach or s.ready,
pole = toWorld(s.chest, sign, LerpVector(s.ready, Vector(-0.35, 1, -0.2), Vector(-0.25, 0.85, -0.7))),
hand = toWorld(s.chest, sign, LerpVector(s.ready, hand, HAND_UP)),
palm = toWorld(s.chest, sign, LerpVector(s.ready, palm, PALM_AHEAD)),
}
end


local function toggleGrip(s, rig, sign)
local brake = math.max(rig.flare, math.Clamp(rig.turn * sign, 0, 1) * 0.62)
local down = brake * s.lowered
local spot = LerpVector(s.lowered, GRIP_STOWED, LerpVector(brake, GRIP_FLIGHT, GRIP_BRAKE) + BRAKE_ARC * math.sin(math.pi * brake))

spot = spot + Vector(0, 0, 0.5 * P.Flutter(rig.seed + sign * 2, s.now, 2.7) * s.lowered)

return {
at = s.harness + toWorld(s.canopy, sign, spot), hold = s.grabbed,
pole = toWorld(s.canopy, sign, Vector(-0.25 - 0.2 * down, 0.85, -0.7 + 0.35 * down)),
hand = toWorld(s.canopy, sign, Vector(0.16 + 0.7 * down, -0.12, 1 - 1.4 * down)),
palm = toWorld(s.canopy, sign, Vector(0.90, -0.40, -0.35 * down)),
}
end


local function gripOf(s, rig, sign)
local toggle = s.grabbed > 0 and toggleGrip(s, rig, sign) or nil

if s.reach <= 0 or s.grabbed >= 1 then return toggle end

local grip = chestGrip(s, sign)

if not toggle then return grip end

grip.at, grip.hold = LerpVector(s.grabbed, grip.at, toggle.at), Lerp(s.grabbed, grip.hold, 1)

for _, key in ipairs(GRIP_SIDES) do
grip[key] = P.MixDirection(grip[key]:GetNormalized(), toggle[key]:GetNormalized(), s.grabbed)
end

return grip
end


local function poseArm(s, rig, side, sign, directions)
local mats, lengths, arms = s.mats, s.lengths, s.arms
local upper = toWorld(s.chest, sign, directions.upper):GetNormalized()
local fore = toWorld(s.chest, sign, directions.fore):GetNormalized()
local hand = toWorld(s.chest, sign, directions.hand):GetNormalized()
local palm = toWorld(s.chest, sign, directions.palm)

local hinge = toWorld(s.chest, sign, directions.hinge) * sign
local grip, toward = gripOf(s, rig, sign), upper

if grip then
hand, palm = P.MixDirection(hand, grip.hand, grip.hold), P.MixDirection(palm, grip.palm, grip.hold)
toward = P.MixDirection(upper, (grip.at - mats[side .. "_UpperArm"]:GetTranslation()):GetNormalized(), grip.hold)
end

palm = flatten(palm, hand)
raiseShoulder(mats, side, sign, s.chest, toward, arms)

if grip then
local shoulder = mats[side .. "_UpperArm"]:GetTranslation()
local free = shoulder + upper * lengths[1] + fore * lengths[2]
local pole = P.MixDirection(upper, grip.pole:GetNormalized(), grip.hold)


for _ = 1, WRIST_PASSES do
local wrist = LerpVector(grip.hold, free, grip.at - hand * PALM_ALONG - palm * PALM_DEPTH)
upper, fore = solveLimb(shoulder, wrist, pole, lengths[1], lengths[2])
hand = limitWrist(hand, fore)
palm = flatten(palm, hand)
end

hinge = P.MixDirection(hinge, fore:Cross(upper):GetNormalized(), grip.hold)
else
hand = limitWrist(hand, fore)
palm = flatten(palm, hand)
end

local restArm, restFore, restHand = mats[side .. "_UpperArm"], mats[side .. "_Forearm"], mats[side .. "_Hand"]
local sweep = P.ARM_SWEEP

return placeArm(mats, side, P.MixDirection(restArm:GetForward(), upper, arms),
P.MixDirection(restFore:GetForward(), fore, arms, toWorld(s.frame, sign, sweep.fore)),
P.MixDirection(restArm:GetUp(), hinge, arms),
P.MixDirection(restHand:GetForward(), hand, arms, toWorld(s.frame, sign, sweep.hand)),
P.MixDirection(restHand:GetRight(), palm, arms), lengths)
end


local function keepMoves(rig, s, before, twists)
for _, name in ipairs(SEGMENTS) do
rig.moves[name] = s.mats[name] * before[name]
end

for side, twist in pairs(twists) do
local fore = s.mats[side .. "_Forearm"]
local spins = rig.spins[side .. "_Forearm"]
local center, axis = fore:GetTranslation(), fore:GetForward()

for kind, share in pairs(TWIST_SHARE) do
spins[kind] = rotationAround(center, axis, twist * share) * rig.moves[side .. "_Forearm"]
end
end
end


local function applyBones(ply, rig)
for _, name in ipairs(SEGMENTS) do
local move, spins = rig.moves[name], rig.spins[name]

for _, bone in ipairs(rig.groups[name]) do
local old = ply:GetBoneMatrix(bone)

if old then ply:SetBoneMatrix(bone, (spins and spins[rig.twists[bone]] or move) * old) end
end
end
end


local function poseFingers(ply, rig, s)
local pull = P.Config.pullTime
local loose = s.pose.curl < 0.9 and s.pose.curl or 0.15

for side, fingers in pairs(rig.fingers) do
local sign = SIDES[side]
local grip = math.max(s.grabbed, sign < 0 and s.reach * smooth((s.open - pull * 0.45) / (pull * 0.2)) or 0)
local wind = s.fall * s.arms * 0.13 * (1 - grip)

closeHand(ply, rig, fingers, s.mats[side .. "_Hand"], sign, Lerp(grip, loose, 1) * s.arms, wind, s.now)
end
end

function P.PoseBody(ply, rig, now)
local mats, before = {}, {}

for _, name in ipairs(SEGMENTS) do
local matrix = ply:GetBoneMatrix(rig.groups[name][1])

if not matrix then return end

mats[name], before[name] = matrix, matrix:GetInverseTR()
rig.starts[name], rig.aims[name] = matrix:GetTranslation(), matrix:GetForward()
end

local function span(from, to)
return mats[from]:GetTranslation():Distance(mats[to]:GetTranslation())
end

local s = phases(rig, now)
s.mats, s.pose = mats, currentPose(rig, s.open, s.pulled)

s.lengths = {span("L_UpperArm", "L_Forearm"), span("L_Forearm", "L_Hand"), span("L_Thigh", "L_Calf"), span("L_Calf", "L_Foot")}


local viewYaw = ply:GetRenderAngles() and ply:GetRenderAngles().y or ply:EyeAngles().y
local turned = P.BodyYaw(rig, viewYaw, now)
local upright = Matrix()
upright:SetAngles(Angle(0, viewYaw + turned, 0))
s.frame = basis(upright)

if math.abs(turned) > 0.1 then
local spin = rotationAround(ply:GetRenderOrigin() or ply:GetPos(), vector_up, turned)

for name, matrix in pairs(mats) do
mats[name] = spin * matrix
end
end

poseSpine(mats, s.frame, s.pose, s.body, rig.bank * CHEST_TWIST * s.fall, headAngles(s, rig, ply:EyeAngles(), viewYaw + turned))
tiltBody(s, rig, upright)

local twists = {}

for side, sign in pairs(SIDES) do
local directions = sideDirections(s.pose, rig, sign, now, s.fall)
poseLeg(s, rig, side, sign, directions)
twists[side] = poseArm(s, rig, side, sign, directions)
end


local origin = ply:GetPos()
rig.shoulders = s.harness - origin
rig.held = smooth((s.open - P.Config.grabTime) / HOLD_TIME) * (s.landing and s.arms or 1)

for side in pairs(SIDES) do
local hand = mats[side .. "_Hand"]
rig.grips[side] = hand:GetTranslation() + hand:GetForward() * PALM_ALONG + hand:GetRight() * PALM_DEPTH - origin
end

keepMoves(rig, s, before, twists)

return s
end


local function sameStart(ply, rig)
for _, name in ipairs(SEGMENTS) do
local matrix = ply:GetBoneMatrix(rig.groups[name][1])

if not matrix or matrix:GetTranslation() ~= rig.starts[name] or matrix:GetForward() ~= rig.aims[name] then return false end
end

return true
end




local function poseBody(ply, rig)
local frame = FrameNumber()

if rig.frame ~= frame or not rig.phase or not sameStart(ply, rig) then
rig.frame = frame
rig.phase = P.PoseBody(ply, rig, CurTime())
end

if not rig.phase then return end

applyBones(ply, rig)

if ply:GetPos():DistToSqr(EyePos()) < FINGER_DISTANCE then poseFingers(ply, rig, rig.phase) end
end

local function removeRig(ply)
local rig = rigs[ply]
rigs[ply] = nil

if rig and IsValid(ply) then ply:RemoveCallback("BuildBonePositions", rig.callback) end
end

local function getRig(ply)
local rig = rigs[ply]
local model = ply:GetModel()

if rig and rig.model == model then return rig end

removeRig(ply)

if not maps[model] then
local groups, twists = mapBones(ply)

if not groups then return end

maps[model] = {groups = groups, twists = twists, fingers = mapFingers(ply)}
end

local map = maps[model]
rig = {model = model, groups = map.groups, twists = map.twists, fingers = map.fingers, moves = {}, starts = {}, aims = {},
spins = {L_Forearm = {}, R_Forearm = {}}, pose = {}, seed = ply:EntIndex() * 1.37,
flare = 0, turn = 0, roll = 0, drift = 0, dive = 0, bank = 0, push = 0, steer = 0, fallPitch = P.Poses.box.pitch,
open = 0, pace = 1, shock = 1, impact = 1, held = 0, grips = {}}
rigs[ply] = rig
rig.callback = ply:AddCallback("BuildBonePositions", function(entity)
if rigs[entity] == rig then poseBody(entity, rig) end
end)

return rig
end

function P.GetRig(ply)
return rigs[ply]
end


function P.Brake(ply)
local rig = rigs[ply]

return rig and rig.flare or 0
end

function P.UpdateRig(ply, wep, state)
if state == P.FREEFALL then
local rig = getRig(ply)

if not rig then return end

rig.fallingAt = rig.fallingAt or wep:GetChuteStateAt()
rig.dive = wep:GetDive()
rig.bank = math.Clamp(wep:GetKeyTurn() / P.Config.freefallTurn, -1, 1)
rig.steer = P.SmoothYaw(rig.steer, wep:GetSteer(), wep:GetKeyTurn())
rig.speed = -ply:GetVelocity().z
rig.drift = math.Clamp(ply:GetVelocity():Length2D() / P.Config.freefallDrift, 0, 1) * (1 - math.max(-rig.dive, 0))

return
end

if state == P.CANOPY then
local rig = getRig(ply)

if not rig then return end

if rig.openedAt ~= wep:GetChuteStateAt() then

rig.shock = math.Clamp(-ply:GetVelocity().z / P.Config.terminalSpeed, 0.4, 1.3)
rig.openedAt = wep:GetChuteStateAt()

rig.fallingAt = rig.fallingAt or rig.openedAt
end

rig.landedAt, rig.pace = nil, math.max(wep:GetOpenPace(), 1)
rig.steer = P.SmoothYaw(rig.steer, wep:GetSteer(), wep:GetKeyTurn())
rig.dive = math.Approach(rig.dive, 0, FrameTime() * 2)
rig.bank = math.Approach(rig.bank, 0, FrameTime() * 2)

local C = P.Config
local push = math.Clamp((-ply:GetVelocity().z - C.descentSpeed) / (C.fastDescentSpeed - C.descentSpeed), 0, 1)
rig.push = math.Approach(rig.push, P.OpenProgress(wep) > C.openTime and push or 0, FrameTime() * 2)
rig.turn = wep:GetTurnRate() / P.Config.turnRate

rig.heading = P.SmoothYaw(rig.heading or wep:GetHeading(), wep:GetHeading(), wep:GetTurnRate())
local canopy = P.GetCanopy(ply)
rig.sway = IsValid(canopy) and canopy.mrpSway or rig.sway
rig.roll = rig.sway and rig.sway.bodyRoll or 0

local held = ply == LocalPlayer() and ply:KeyDown(IN_BACK) and BRAKE_HELD or 0
rig.flare = math.Approach(rig.flare, math.max(flareAmount(ply, rig), held), FrameTime() * 3)
rig.speed = -ply:GetVelocity().z

return
end

local rig = rigs[ply]

if not rig then return end

if not rig.landedAt then
if not rig.openedAt or not ply:OnGround() or ply:InVehicle() then return removeRig(ply) end

rig.landedAt = CurTime()
rig.impact = math.Clamp((rig.speed or 0) / P.Config.descentSpeed, 0.6, 1.2)
P.LandingEffects(ply)
end


if ply:GetVelocity():Length2DSqr() > 14400 and CurTime() - rig.landedAt > 0.45 then
rig.impact = math.Approach(rig.impact, 0, FrameTime() * 5)
end

if CurTime() - rig.landedAt > LAND_TIME or not ply:OnGround() then removeRig(ply) end
end

P.RemoveRig = removeRig

function P.LandingEffects(ply)
local pos = ply:GetPos()
local dust = EffectData()
dust:SetOrigin(pos)
dust:SetScale(40)
dust:SetEntity(ply)
util.Effect("ThumperDust", dust, true, true)
ply:EmitSound("npc/combine_soldier/zipline_hitground" .. math.random(2) .. ".wav", 70, 95, 0.5)
end

