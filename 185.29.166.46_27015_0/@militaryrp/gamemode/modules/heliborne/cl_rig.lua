-- oink.industries
-- lua source: @militaryrp/gamemode/modules/heliborne/cl_rig.lua

local H = ParadoxMRP.Heliborne
local HEAD = "ValveBiped.Bip01_Head1"
local NAMES = {
pelvis = "ValveBiped.Bip01_Pelvis", spine = "ValveBiped.Bip01_Spine2", neck = "ValveBiped.Bip01_Neck1", head = HEAD,
rUpper = "ValveBiped.Bip01_R_UpperArm", rFore = "ValveBiped.Bip01_R_Forearm", rHand = "ValveBiped.Bip01_R_Hand",
lUpper = "ValveBiped.Bip01_L_UpperArm", lFore = "ValveBiped.Bip01_L_Forearm", lHand = "ValveBiped.Bip01_L_Hand",
rThigh = "ValveBiped.Bip01_R_Thigh", rCalf = "ValveBiped.Bip01_R_Calf", rFoot = "ValveBiped.Bip01_R_Foot",
rToe = "ValveBiped.Bip01_R_Toe0", lToe = "ValveBiped.Bip01_L_Toe0",
lThigh = "ValveBiped.Bip01_L_Thigh", lCalf = "ValveBiped.Bip01_L_Calf", lFoot = "ValveBiped.Bip01_L_Foot",
}
local rigs, chains = {}, {}



local FIST = {{0.87, 0.5, 0}, {0.17, 0.98, 0}, {-0.57, 0.82, 0}}
local THUMB = {{0.59, 0.53, 0.62}, {0.55, 0.43, 0.71}}

local ROPE_BACK, ROPE_PALM = 0.15, 1.75

local function rigOf(ent)
local model = ent:GetModel()
local rig = rigs[model]

if rig then return rig end

rig = {fingers = {R = {}, L = {}}}

for key, name in pairs(NAMES) do rig[key] = ent:LookupBone(name) end

for side, list in pairs(rig.fingers) do
for finger = 0, 4 do
local prefix = "ValveBiped.Bip01_" .. side .. "_Finger" .. finger
list[finger] = {ent:LookupBone(prefix), ent:LookupBone(prefix .. "1"), ent:LookupBone(prefix .. "2")}
end
end

rigs[model] = rig

return rig
end

local function chain(ent, root)
local key = ent:GetModel() .. "#" .. root
local list = chains[key]

if list then return list end

list = {root}
local index = 1

while list[index] do
for _, child in ipairs(ent:GetChildBones(list[index])) do list[#list + 1] = child end

index = index + 1
end

chains[key] = list

return list
end

local function position(ent, bone)
local matrix = bone and ent:GetBoneMatrix(bone)

return matrix and matrix:GetTranslation()
end

local function rotate(ent, root, pivot, axis, degrees)
if math.abs(degrees) < 0.05 then return end

local rotation = Angle()
rotation:RotateAroundAxis(axis, degrees)

for _, bone in ipairs(chain(ent, root)) do
local matrix = ent:GetBoneMatrix(bone)

if matrix then
local offset = matrix:GetTranslation() - pivot
offset:Rotate(rotation)
local angles = matrix:GetAngles()
angles:RotateAroundAxis(axis, degrees)
matrix:SetTranslation(pivot + offset)
matrix:SetAngles(angles)
ent:SetBoneMatrix(bone, matrix)
end
end
end

local function aim(ent, root, pivot, from, to, amount)
local axis = from:Cross(to)
local size = axis:Length()

if size < 0.0001 then return end

axis:Mul(1 / size)
rotate(ent, root, pivot, axis, math.deg(math.atan2(size, from:Dot(to))) * (amount or 1))
end


local function limb(ent, upper, lower, tip, target, pole)
local a, b, c = position(ent, upper), position(ent, lower), position(ent, tip)

if not (a and b and c) then return end

local first, second = a:Distance(b), b:Distance(c)
local direction = target - a
local distance = math.Clamp(direction:Length(), math.abs(first - second) + 0.5, first + second - 0.3)
direction:Normalize()
local along = (first * first - second * second + distance * distance) / (2 * distance)
local bend = pole - a
bend:Sub(direction * bend:Dot(direction))

if bend:LengthSqr() < 0.01 then return end

bend:Normalize()
aim(ent, upper, a, b - a, direction * along + bend * math.sqrt(math.max(first * first - along * along, 0)))
b, c = position(ent, lower), position(ent, tip)
aim(ent, lower, b, c - b, a + direction * distance - b)
end




local function grip(ent, hand, fingers, across, inward, mirror, amount)
local pivot = position(ent, hand)
local middle, index, little = position(ent, fingers[2][1]), position(ent, fingers[1][1]), position(ent, fingers[4][1])

if not (pivot and middle and index and little) then return end

aim(ent, hand, pivot, middle - pivot, inward, amount)
local forward = position(ent, fingers[2][1]) - pivot
forward:Normalize()
local knuckles = position(ent, fingers[4][1]) - position(ent, fingers[1][1])
knuckles:Sub(forward * knuckles:Dot(forward))
local wish = across - forward * across:Dot(forward)
wish:Normalize()


rotate(ent, hand, pivot, forward, math.deg(math.atan2(forward:Dot(knuckles:Cross(wish)), knuckles:Dot(wish))) * amount)

local palm = forward:Cross(wish) * mirror

for number = 0, 4 do
local finger, shape = fingers[number], number == 0 and THUMB or FIST

for joint = 1, 2 do
local from, to = position(ent, finger[joint]), position(ent, finger[joint + 1])

if from and to then
local way = shape[joint]
aim(ent, finger[joint], from, to - from, forward * way[1] + palm * way[2] + wish * way[3], amount)
end
end


local tip = number > 0 and finger[3] and ent:GetBoneMatrix(finger[3])

if tip then
local way = shape[3]
aim(ent, finger[3], tip:GetTranslation(), tip:GetAngles():Forward(), forward * way[1] + palm * way[2], amount)
end
end

return (position(ent, fingers[1][1]) + position(ent, fingers[4][1])) * 0.5 - forward * ROPE_BACK + palm * ROPE_PALM
end



local function hold(ent, upper, lower, hand, fingers, target, pole, up, inward, mirror, amount, center)
limb(ent, upper, lower, hand, target, pole)

if amount < 0.02 then return end

local middle = grip(ent, hand, fingers, -up, inward, mirror, amount)

if not middle or center < 0.02 then return end

local miss = target - middle
miss:Sub(up * miss:Dot(up))
limb(ent, upper, lower, hand, position(ent, hand) + miss * (center * amount), pole)
grip(ent, hand, fingers, -up, inward, mirror, amount)
end


local function place(ent, rig, origin, right, up)
local pelvis, neck = position(ent, rig.pelvis), position(ent, rig.neck)

if not (pelvis and neck) then return end

aim(ent, rig.pelvis, pelvis, neck - pelvis, up)
local span = position(ent, rig.rThigh) - position(ent, rig.lThigh)
span:Sub(up * span:Dot(up))
rotate(ent, rig.pelvis, pelvis, up, math.deg(math.atan2(up:Dot(span:Cross(right)), span:Dot(right))))

local shift = origin - pelvis

for _, bone in ipairs(chain(ent, rig.pelvis)) do
local matrix = ent:GetBoneMatrix(bone)

if matrix then
matrix:SetTranslation(matrix:GetTranslation() + shift)
ent:SetBoneMatrix(bone, matrix)
end
end
end


local function capture(ent, rig)
local saved = {}

for _, bone in ipairs(chain(ent, rig.pelvis)) do saved[bone] = ent:GetBoneMatrix(bone) end

return saved
end


local function fade(ent, rig, saved, weight)
for _, bone in ipairs(chain(ent, rig.pelvis)) do
local matrix, before = ent:GetBoneMatrix(bone), saved[bone]

if matrix and before then
local from, to = before:GetAngles(), matrix:GetAngles()
local forward = LerpVector(weight, from:Forward(), to:Forward())
local up = LerpVector(weight, from:Up(), to:Up())

if forward:LengthSqr() > 0.01 and up:LengthSqr() > 0.01 then matrix:SetAngles(forward:AngleEx(up)) end

matrix:SetTranslation(LerpVector(weight, before:GetTranslation(), matrix:GetTranslation()))
ent:SetBoneMatrix(bone, matrix)
end
end
end

H.Rig = {of = rigOf, chain = chain, position = position, rotate = rotate, aim = aim, limb = limb, hold = hold,
place = place, capture = capture, fade = fade}


local smooth = {}

function H.RideAlong(ply)
local along = H.Along(ply)
local line = H.Line(ply)

if not line then return along end

local state = smooth[ply]

if not state or state.line ~= line then
state = {line = line, value = along, frame = -1}
smooth[ply] = state
end

if state.frame ~= FrameNumber() then
state.frame = FrameNumber()
local dt = FrameTime()
state.value = state.value + H.Speed(ply) * dt
state.value = state.value + (along - state.value) * (1 - math.exp(-10 * dt))

if math.abs(along - state.value) > 60 then state.value = along end
end

return state.value
end



function H.RideShift(ply, line, along)
local origin = H.RidePosition(line:GetAnchor(), line:GetPos(), along, H.BodyYaw(ply))
local shift = ply:GetPos() - origin
local vehicle = line:GetVehicle()
local limit = 60 + (IsValid(vehicle) and vehicle:GetVelocity():Length() * 0.25 or 0)

if shift:LengthSqr() > limit * limit then return shift end


return Vector(0, 0, line:GetGrounded() and math.max(shift.z - 2 - H.Speed(ply) * 0.03, 0) or 0)
end

hook.Add("EntityRemoved", "ParadoxMRP:HeliborneRig", function(ent) smooth[ent] = nil end)

