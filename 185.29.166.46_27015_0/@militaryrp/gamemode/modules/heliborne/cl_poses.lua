-- oink.industries
-- lua source: @militaryrp/gamemode/modules/heliborne/cl_poses.lua


local H = ParadoxMRP.Heliborne
local C = H.Config
local Rig, ease = H.Rig, H.Ease





local SLIDE = {
pel = {-16, 0, -27}, tor = {5, 0, 0}, head = {14, 0, 0}, bend = 0, gr = 1, gl = 1,
rh = {0, 0, 6}, re = {-10, 21, -12}, lh = {0, 0, -11}, le = {-12, -20, -32},
rf = {-2.5, 2.4, -51}, rk = {16, 10, -33}, rt = {0.86, -0.28, -0.42},
lf = {0.6, -2.4, -52.5}, lk = {16, -10, -34}, lt = {0.86, 0.3, -0.42},
}

local BRAKE = {
pel = {-18, 0, -29}, tor = {-5, 0, 0}, head = {26, 0, 0}, bend = 4, gr = 1, gl = 1,
rh = {0, 0, 7}, re = {-8, 22, -16}, lh = {0, 0, -7}, le = {-8, -21, -26},
rf = {-1.8, 1.8, -49.5}, rk = {18, 9, -28}, rt = {0.8, -0.45, -0.4},
lf = {2.2, -1.2, -47}, lk = {18, -10, -28}, lt = {0.8, 0.5, -0.3},
}
local FAST = {
pel = {-14.5, 0, -27}, tor = {0, 0, 0}, head = {24, 0, 0}, bend = 0, gr = 1, gl = 1,
rh = {0, 0, 6}, re = {-10, 22, -8}, lh = {0, 0, -8}, le = {-10, -21, -20},
rf = {-1.5, 3.2, -56.5}, rk = {16, 12, -38}, rt = {0.8, -0.1, -0.6},
lf = {1.5, -3.2, -57.5}, lk = {16, -12, -38}, lt = {0.8, 0.1, -0.6},
}

local REACH = {
pel = {-15, 0, -27}, tor = {2, 0, 0}, head = {26, 0, 0}, bend = 0, gr = 1, gl = 1,
rh = {0, 0, 6}, re = {-10, 21, -12}, lh = {0, 0, -8}, le = {-10, -20, -24},
rf = {-10, 7.5, -58.5}, rk = {14, 13, -38}, rt = {0.95, 0.22, -0.2},
lf = {-4, -8, -58}, lk = {16, -13, -38}, lt = {0.95, -0.22, -0.2},
}

local LANDED = {
pel = {-4, 0, 27}, tor = {24, 0, 0}, head = {-14, 0, 0}, bend = 6, gr = 0.4, gl = 0.4,
rf = {-9, 7, 4}, rk = {14, 12, 18}, rt = {0.86, 0.22, -0.5},
lf = {5, -8, 4}, lk = {24, -12, 20}, lt = {0.82, -0.2, -0.55},
}

local LAND_HANDS = {rh = {13, 8, 36}, re = {-8, 20, 26}, lh = {13, -7, 33}, le = {-8, -20, 26}}

local function copy(pose)
local result = {}

for key, value in pairs(pose) do result[key] = istable(value) and {value[1], value[2], value[3]} or value end

return result
end


local HEIGHTS = {pel = true, rh = true, lh = true, re = true, le = true, rf = true, lf = true, rk = true, lk = true}

local function mix(pose, other, weight, lift, back)
if weight <= 0 then return end

for key, value in pairs(other) do
local own = pose[key]

if istable(value) then
local up = lift and HEIGHTS[key] and lift or 0
local ahead = back and HEIGHTS[key] and back or 0
own[1] = own[1] + (value[1] + ahead - own[1]) * weight
own[2] = own[2] + (value[2] - own[2]) * weight
own[3] = own[3] + (value[3] + up - own[3]) * weight
else
pose[key] = own + (value - own) * weight
end
end
end


local function apply(ent, rig, pose, root, forward, right, up, center)
local function at(point) return root + forward * point[1] + right * point[2] + up * point[3] end
local function way(point) return forward * point[1] + right * point[2] + up * point[3] end

local pitch, roll, twist = math.rad(pose.tor[1]), math.rad(pose.tor[2]), math.rad(pose.tor[3])
local back = up * math.cos(pitch) + forward * math.sin(pitch) + right * math.sin(roll)
back:Normalize()
local side = right * math.cos(twist) - forward * math.sin(twist)
side:Sub(back * side:Dot(back))
side:Normalize()
Rig.place(ent, rig, at(pose.pel), side, back)

if rig.spine then Rig.rotate(ent, rig.spine, Rig.position(ent, rig.spine), side, -pose.bend) end

if rig.neck then
local pivot = Rig.position(ent, rig.neck)
Rig.rotate(ent, rig.neck, pivot, up, -pose.head[2])
Rig.rotate(ent, rig.neck, pivot, side, -pose.head[1])
Rig.rotate(ent, rig.neck, pivot, back:Cross(side), pose.head[3])
end

for sign, keys in pairs({[1] = {"r", "R"}, [-1] = {"l", "L"}}) do
local s = keys[1]
local thigh, calf, foot, toe = rig[s .. "Thigh"], rig[s .. "Calf"], rig[s .. "Foot"], rig[s .. "Toe"]
Rig.limb(ent, thigh, calf, foot, at(pose[s .. "f"]), at(pose[s .. "k"]))

local ankle, tip = Rig.position(ent, foot), Rig.position(ent, toe)

if ankle and tip then Rig.aim(ent, foot, ankle, tip - ankle, way(pose[s .. "t"])) end

Rig.hold(ent, rig[s .. "Upper"], rig[s .. "Fore"], rig[s .. "Hand"], rig.fingers[keys[2]],
at(pose[s .. "h"]), at(pose[s .. "e"]), up, way({1, -0.35 * sign, 0.45}), sign, pose["g" .. s], center)
end
end



local function ropePose(state, ground)
local pose = copy(SLIDE)
mix(pose, FAST, state.fast)
mix(pose, BRAKE, state.brake * (1 - state.reach))
mix(pose, REACH, state.reach)


local time, phase = CurTime(), state.phase
local sliding = math.min(state.speed / C.slideSpeed, 1)
local breath = math.sin(time * 1.9 + phase)
local buzz = math.sin(time * 47 + phase) * 0.12 * sliding
pose.pel[1] = pose.pel[1] + state.lean * 0.32
pose.pel[2] = pose.pel[2] + state.roll * 0.32 + math.sin(time * 1.3 + phase) * 0.7 * sliding
pose.pel[3] = pose.pel[3] + state.drop
pose.tor[1] = pose.tor[1] - state.lean * 0.7 + breath * 0.9
pose.tor[2] = pose.tor[2] - state.roll * 0.7 + math.sin(time * 1.3 + phase + 0.6) * 2.2 * sliding
pose.rf[1], pose.lf[1] = pose.rf[1] + buzz, pose.lf[1] - buzz
pose.rk[2] = pose.rk[2] + math.sin(time * 2.3 + phase) * 1.4 * sliding
pose.lk[2] = pose.lk[2] + math.sin(time * 2.1 + phase + 1) * 1.4 * sliding


if ground then
pose.rf[3] = math.max(pose.rf[3], ground + 4)
pose.lf[3] = math.max(pose.lf[3], ground + 4)
end

return pose
end


local function landingPose(state, forwardShift, height)
local progress = state.progress or 0
local pose = state.last and copy(state.last) or copy(REACH)
local from = {rh = pose.rh, lh = pose.lh, re = pose.re, le = pose.le}
pose.rh, pose.lh, pose.re, pose.le = nil, nil, nil, nil
mix(pose, LANDED, ease(progress / 0.26), height, forwardShift)


local hands = ease(progress / 0.3)
mix(from, LAND_HANDS, hands, height, forwardShift)
table.Merge(pose, from)
pose.rh[1], pose.lh[1] = pose.rh[1] + math.sin(hands * math.pi) * 4, pose.lh[1] + math.sin(hands * math.pi) * 4


local rise = ease((progress - 0.34) / 0.5)
pose.pel[3] = pose.pel[3] + rise * 9
pose.tor[1] = pose.tor[1] * (1 - rise * 0.6)
pose.rh[3], pose.lh[3] = pose.rh[3] - rise * 6, pose.lh[3] - rise * 5

return pose, 1 - ease((progress - 0.38) / 0.6)
end



local HIDDEN = Vector(0.001, 0.001, 0.001)
local eyes = {}

local function buildRider(ent, state)
local rig, line = Rig.of(ent), state.line
local root, forward, right, up = H.Frame(ent, state)
local feet = ent:GetPos() - root
local ground = feet:Dot(up)
local pose, weight

if state.release then
pose, weight = landingPose(state, feet:Dot(forward), ground)
else
pose, weight = ropePose(state, line:GetGrounded() and (line:GetPos() - root):Dot(up) or nil), 1
state.last = pose
end


if ent == LocalPlayer() and H.FirstPersonBody then
pose.tor[1] = pose.tor[1] > 0 and pose.tor[1] * 0.25 or pose.tor[1]
pose.bend = pose.bend * 0.3
end

local saved = weight < 1 and Rig.capture(ent, rig)
local center = 1 - ease((state.progress or 0) / 0.2)
apply(ent, rig, pose, root, forward, right, up, center)

if saved then Rig.fade(ent, rig, saved, weight) end

if ent ~= LocalPlayer() then return end

local head = Rig.position(ent, rig.head)

if head then
head:Sub(root)
eyes.forward, eyes.right, eyes.up = head:Dot(forward), head:Dot(right), head:Dot(up)
eyes.frame, eyes.line = FrameNumber(), line
end


if not H.FirstPersonBody or not rig.head then return end


local chest = Rig.position(ent, rig.spine)

for _, bone in ipairs(Rig.chain(ent, rig.head)) do
local matrix = ent:GetBoneMatrix(bone)

if matrix then
if chest then matrix:SetTranslation(chest) end

matrix:Scale(HIDDEN)
ent:SetBoneMatrix(bone, matrix)
end
end
end


function H.RiderEye(ply, state)
local root, forward, right, up = H.Frame(ply, state)

if eyes.line ~= state.line or not eyes.frame or FrameNumber() - eyes.frame > 3 then
return root - forward * 8
end

local rate = 1 - math.exp(-20 * FrameTime())
local fresh = eyes.sLine ~= state.line
eyes.sLine = state.line

for _, axis in ipairs({"forward", "right", "up"}) do
local key = "s" .. axis
eyes[key] = fresh and eyes[axis] or eyes[key] + (eyes[axis] - eyes[key]) * rate
end


local ahead = math.min(eyes.sforward + 3.2, -12.5)

return root + forward * ahead + right * eyes.sright + up * (eyes.sup + 4)
end

local function build(ent)
local state = H.Motion(ent)

if state then buildRider(ent, state) end
end

local posed = {}

hook.Add("PrePlayerDraw", "ParadoxMRP:Heliborne", function(ply)
if not H.Motion(ply) then return end

if not posed[ply] then
posed[ply] = true
ply.mrpHeliRig = ply:AddCallback("BuildBonePositions", build)
end

ply:InvalidateBoneCache()
ply:SetupBones()
end, HOOK_HIGH)


hook.Add("PreRender", "ParadoxMRP:HeliborneRig", function()
for ply in pairs(posed) do
if IsValid(ply) and not H.Motion(ply) then
posed[ply] = nil
ply:RemoveCallback("BuildBonePositions", ply.mrpHeliRig)
ply.mrpHeliRig = nil
ply:InvalidateBoneCache()
end
end
end)

hook.Add("UpdateAnimation", "ParadoxMRP:Heliborne", function(ply)
if not H.Line(ply) then return end

ply:SetPoseParameter("aim_yaw", 0)
ply:SetPoseParameter("aim_pitch", 0)
ply:SetPoseParameter("head_yaw",
math.Clamp(math.AngleDifference(ply:EyeAngles().y, H.BodyYaw(ply)), -60, 60))
end)

hook.Add("EntityRemoved", "ParadoxMRP:Heliborne", function(ent) posed[ent] = nil end)

