-- oink.industries
-- lua source: @militaryrp/gamemode/modules/gestures/cl_gestures_rig.lua

local Gestures = ParadoxMRP.Gestures
local PosesData = Gestures._posesData

if Gestures._restoreAllRig then
Gestures._restoreAllRig()
end

local BODY_BONE_NAMES = PosesData.bodyBoneNames
local FINGER_BONE_NAMES = PosesData.fingerBoneNames
local ALL_BONE_NAMES = PosesData.allBoneNames
local ATTENTION = PosesData.attention
local AT_EASE = PosesData.atEase
local SALUTE_FR = PosesData.salute
local SALUTE_PROFILES = PosesData.saluteProfiles
local RU_PROFILE_SET = PosesData.ruProfileSet
local AT_EASE_CLEARANCE = PosesData.atEaseClearance
local AT_EASE_ARM_SWAY = PosesData.atEaseArmSway
local AT_EASE_SWAY_NAMES = PosesData.atEaseSwayNames
local AT_EASE_SWAY_COUNT = #AT_EASE_ARM_SWAY
local applyAttentionLegs = PosesData.applyAttentionLegs
local NEUTRAL_POSE = PosesData.neutral

local AT_EASE_SWAY_SET = {}
local SCRATCH_AT_EASE = {}

for name, ang in pairs(AT_EASE) do
SCRATCH_AT_EASE[name] = ang
end

for i = 1, #AT_EASE_SWAY_NAMES do
local name = AT_EASE_SWAY_NAMES[i]
local ang = AT_EASE[name]
AT_EASE_SWAY_SET[name] = true
SCRATCH_AT_EASE[name] = {p = ang.p, y = ang.y, r = ang.r}
end

local CONFIG = {
FINGER_OFF_SQR = 1200 * 1200,
FINGER_ON_SQR = 1100 * 1100,
BODY_OFF_SQR = 2500 * 2500,
BODY_ON_SQR = 2300 * 2300,
RESTORE_TOLERANCE = 0.05,
PROFILE_BLEND_TIME = 0.15,
FR_HEADGEAR_GROUP = 3,
}

local FR_INFANTRY_HEADGEAR = {
[6] = "KEPI",
[14] = "HELMET",
[15] = "HELMET",
[26] = "HELMET",
}

local RU_MARNAL_HEADGEAR = {
[0] = "RU_HELMET",
[1] = "RU_CAP",
[2] = "RU_CAP",
[3] = "RU_HELMET",
[4] = "RU_CAP",
[6] = "RU_HEAVY",
[7] = "RU_HEAVY",
[8] = "RU_CAP",
[9] = "RU_CAP",
[10] = "RU_HELMET",
[11] = "RU_HEAVY",
[12] = "RU_CAP",
[13] = "RU_CAP",
[14] = "RU_HEAVY",
[15] = "RU_HELMET",
}

local SCRATCH_ANG = Angle(0, 0, 0)

Gestures._activeByPly = Gestures._activeByPly or {}
Gestures._pendingByUserID = Gestures._pendingByUserID or {}
Gestures._leftoverByPly = Gestures._leftoverByPly or {}

local activeByPly = Gestures._activeByPly
local pendingByUserID = Gestures._pendingByUserID
local leftoverByPly = Gestures._leftoverByPly
local modelCache = {}
local playerStates = {}

local function isAttentionLegsPose(poseID)
return poseID == Gestures.ATTENTION or poseID == Gestures.SALUTE_FR
end

local function onBuildBonePositions(ent, numBones)
if not IsValid(ent) then return end

local state = playerStates[ent]

if not state or state.culled or state.legWeight <= 0.001 then return end

if ent:GetModel() ~= state.model or ent:GetBoneCount() ~= state.boneCount or numBones ~= state.boneCount then
return
end

local bones = modelCache[state.model]

if not bones or not bones.legs then return end

applyAttentionLegs(ent, bones.legs, bones.legProfile, state.legWeight)
end

local function attachLegCallback(ply, state, bones)
if state.legCallbackID ~= nil or not bones or not bones.legs then return end

state.legCallbackID = ply:AddCallback("BuildBonePositions", onBuildBonePositions)
end

local function detachLegCallback(ply, state)
if state.legCallbackID == nil then return end

if IsValid(ply) then
ply:RemoveCallback("BuildBonePositions", state.legCallbackID)
end

state.legCallbackID = nil
end

local function lookupValidBone(ply, name, count)
local id = ply:LookupBone(name)

if id ~= nil and id >= 0 and id < count then
return id
end

return -1
end

local function resolveLegBones(ply, count)
local pelvis = lookupValidBone(ply, "ValveBiped.Bip01_Pelvis", count)
local lThigh = lookupValidBone(ply, "ValveBiped.Bip01_L_Thigh", count)
local lCalf = lookupValidBone(ply, "ValveBiped.Bip01_L_Calf", count)
local lFoot = lookupValidBone(ply, "ValveBiped.Bip01_L_Foot", count)
local rThigh = lookupValidBone(ply, "ValveBiped.Bip01_R_Thigh", count)
local rCalf = lookupValidBone(ply, "ValveBiped.Bip01_R_Calf", count)
local rFoot = lookupValidBone(ply, "ValveBiped.Bip01_R_Foot", count)

if pelvis < 0 or lThigh < 0 or lCalf < 0 or lFoot < 0 or rThigh < 0 or rCalf < 0 or rFoot < 0 then
return nil
end

return {
pelvis = pelvis,
lThigh = lThigh,
lCalf = lCalf,
lFoot = lFoot,
rThigh = rThigh,
rCalf = rCalf,
rFoot = rFoot,
lToe = lookupValidBone(ply, "ValveBiped.Bip01_L_Toe0", count),
rToe = lookupValidBone(ply, "ValveBiped.Bip01_R_Toe0", count),
}
end

local function smoothStep(t)
t = math.Clamp(t, 0, 1)

return t * t * (3 - 2 * t)
end

local function smootherStep(t)
t = math.Clamp(t, 0, 1)

return t * t * t * (t * (t * 6 - 15) + 10)
end

local function lerpAngleUnpacked(t, p0, y0, r0, p1, y1, r1)
return p0 + math.NormalizeAngle(p1 - p0) * t,
y0 + math.NormalizeAngle(y1 - y0) * t,
r0 + math.NormalizeAngle(r1 - r0) * t
end

local function resolveAtEaseTable(ply, bones)
if not bones or bones.idleSeqID < 0 or not ply.GetSequence or ply:GetSequence() ~= bones.idleSeqID then
return AT_EASE
end

local cycle = (ply:GetCycle() or 0) % 1
local scaled = cycle * AT_EASE_SWAY_COUNT
local idx0 = math.floor(scaled)
local frac = scaled - idx0
local k0 = (idx0 % AT_EASE_SWAY_COUNT) + 1
local k1 = (k0 % AT_EASE_SWAY_COUNT) + 1
local f0 = AT_EASE_ARM_SWAY[k0]
local f1 = AT_EASE_ARM_SWAY[k1]

for i = 1, #AT_EASE_SWAY_NAMES do
local name = AT_EASE_SWAY_NAMES[i]
local a0 = f0[name]
local a1 = f1[name]
local dst = SCRATCH_AT_EASE[name]
dst.p, dst.y, dst.r = lerpAngleUnpacked(frac, a0.p, a0.y, a0.r, a1.p, a1.y, a1.r)
end

return SCRATCH_AT_EASE
end

local function resolveTargetTable(poseID, saluteProfile, ply, bones)
if poseID == Gestures.ATTENTION then return ATTENTION end

if poseID == Gestures.AT_EASE then
return resolveAtEaseTable(ply, bones)
end

if poseID == Gestures.SALUTE_FR then
return SALUTE_PROFILES[saluteProfile] or SALUTE_FR
end

return NEUTRAL_POSE
end

local function isRussianFaction(ply)
if ply.GetChar then
local char = ply:GetChar()
local facID = char and char.GetFaction and char:GetFaction() or nil

if isstring(facID) and facID ~= "" then
return facID == "russie"
end
end

local job = Paradox and Paradox.JobsByTeam and Paradox.JobsByTeam[ply:Team()]

return job ~= nil and job.faction == "russie"
end

local function getHeadgearProfile(ply, bones)
if isRussianFaction(ply) then
if bones.ruHatGroup >= 0 then
return RU_MARNAL_HEADGEAR[ply:GetBodygroup(bones.ruHatGroup)] or "RU_BASE"
end

return "RU_BASE"
end

if bones.prevotalHatGroup >= 0 then
return ply:GetBodygroup(bones.prevotalHatGroup) == 1 and "KEPI" or "BERET"
end

if bones.isFrenchInfantry then
local bg = ply:GetBodygroup(CONFIG.FR_HEADGEAR_GROUP)

return FR_INFANTRY_HEADGEAR[bg] or "BERET"
end

return "BERET"
end

local function getGestureBones(ply)
local model = ply:GetModel()
local count = ply:GetBoneCount()

if not isstring(model) or model == "" or not count or count <= 0 then return nil end

local cached = modelCache[model]

if cached and cached.count == count then
return cached
end

local body = {}
local fingers = {}
local atEaseArmBones = {}

for i = 1, #BODY_BONE_NAMES do
local name = BODY_BONE_NAMES[i]
local id = ply:LookupBone("ValveBiped.Bip01_" .. name)

if id ~= nil and id >= 0 and id < count then
local boneEntry = {id = id, name = name}
body[#body + 1] = boneEntry

if AT_EASE_SWAY_SET[name] then
atEaseArmBones[#atEaseArmBones + 1] = boneEntry
end
end
end


if #body == 0 then return nil end

for i = 1, #FINGER_BONE_NAMES do
local name = FINGER_BONE_NAMES[i]
local id = ply:LookupBone("ValveBiped.Bip01_" .. name)

if id ~= nil and id >= 0 and id < count then
fingers[#fingers + 1] = {id = id, name = name}
end
end

local lowerModel = string.lower(model)
local ranks = ParadoxMRP.Ranks
local isPrevotal = ranks and ranks.IsPrevotalModel and ranks.IsPrevotalModel(model) or false
local prevotalHatGroup = -1

if isPrevotal and ply.FindBodygroupByName then
prevotalHatGroup = ply:FindBodygroupByName("Kepi, calot et casques") or -1
end

local isRussianMarnal = string.find(lowerModel, "models/marnal/tenue_ru/", 1, true) ~= nil
local ruHatGroup = -1

if isRussianMarnal and ply.FindBodygroupByName then
ruHatGroup = ply:FindBodygroupByName("hat ") or -1

if ruHatGroup < 0 then
ruHatGroup = ply:FindBodygroupByName("hat") or -1
end
end

local idleSeqID = ply.LookupSequence and (ply:LookupSequence("idle_all_01") or -1) or -1

local entry = {
count = count,
body = body,
fingers = fingers,
atEaseArmBones = atEaseArmBones,
idleSeqID = idleSeqID,
legs = resolveLegBones(ply, count),
legProfile = isRussianMarnal and "RU" or "FR",
isFrenchInfantry = string.find(lowerModel, "models/marnal/tenue_trfr/infanterie/fr_ce_", 1, true) ~= nil,
prevotalHatGroup = prevotalHatGroup,
ruHatGroup = ruHatGroup,
}

modelCache[model] = entry

return entry
end

local function canApplyGesture(ply)
if not IsValid(ply) or not ply:Alive() then return false end

if ply:IsDormant() or ply:InVehicle() then return false end

if not Gestures.HasHandsEquipped(ply) then return false end

if ply:GetNW2Bool("ParadoxMRP:RadioTx") then return false end

local radio = ParadoxMRP.Radio

if radio and radio.InHand and radio.InHand(ply) then return false end

local detention = ParadoxMRP.Detention

if detention then
if detention.IsKnockedOut and detention.IsKnockedOut(ply) then return false end

if detention.IsCuffed and detention.IsCuffed(ply) then return false end

if detention.IsJailed and detention.IsJailed(ply) then return false end

if detention.IsSurrendering and detention.IsSurrendering(ply) then return false end
end

local medical = ParadoxMRP.Medical

if medical then
if medical.State and medical.State(ply) ~= medical.NORMAL then return false end

if medical.IsBusy and medical.IsBusy(ply) then return false end
end

return true
end

local function anglesClose(cur, refP, refY, refR)
local tol = CONFIG.RESTORE_TOLERANCE

return math.abs(math.NormalizeAngle(cur.p - refP)) <= tol
and math.abs(math.NormalizeAngle(cur.y - refY)) <= tol
and math.abs(math.NormalizeAngle(cur.r - refR)) <= tol
end



local function currentBoneCount(ply)
return IsValid(ply) and ply:GetBoneCount() or nil
end


local function flushLeftover(ply)
local leftover = leftoverByPly[ply]

if not leftover then return end

local count = currentBoneCount(ply)

if not count then return end

for boneID, last in pairs(leftover) do
if boneID < count then
if anglesClose(ply:GetManipulateBoneAngles(boneID), last.p, last.y, last.r) then
ply:ManipulateBoneAngles(boneID, angle_zero)
end

leftover[boneID] = nil
end
end

if next(leftover) == nil then
leftoverByPly[ply] = nil
end
end

local function restoreSingleBone(ply, state, boneID, boneName, count)
local last = state.lastApplied[boneName]
local lastP = last and last.p or 0
local lastY = last and last.y or 0
local lastR = last and last.r or 0

state.owned[boneID] = nil

if last then
last.p, last.y, last.r = 0, 0, 0
end

if not count then return end

if boneID >= count then
leftoverByPly[ply] = leftoverByPly[ply] or {}
leftoverByPly[ply][boneID] = {p = lastP, y = lastY, r = lastR}

return
end

local cur = ply:GetManipulateBoneAngles(boneID)

if anglesClose(cur, lastP, lastY, lastR) then
ply:ManipulateBoneAngles(boneID, angle_zero)
end
end

local function restoreBoneList(ply, state, boneList)
local count = currentBoneCount(ply)

for i = 1, #boneList do
local entry = boneList[i]

if state.owned[entry.id] then
restoreSingleBone(ply, state, entry.id, entry.name, count)
end
end
end

local function restoreAllOwned(ply, state)
detachLegCallback(ply, state)
state.legWeight = 0
state.sourceLegWeight = 0

local count = currentBoneCount(ply)

for boneID, boneName in pairs(state.owned) do
restoreSingleBone(ply, state, boneID, boneName, count)
end
end

local function createPlayerState(model, boneCount)
local sourceAngles = {}
local lastApplied = {}

for i = 1, #ALL_BONE_NAMES do
local name = ALL_BONE_NAMES[i]
sourceAngles[name] = {p = 0, y = 0, r = 0}
lastApplied[name] = {p = 0, y = 0, r = 0}
end

return {
model = model,
boneCount = boneCount,
requestedPose = Gestures.NONE,
effectivePose = Gestures.NONE,
behindBack = false,
saluteProfile = "BERET",
stageCount = 0,
stageIndex = 1,
stageStartedAt = 0,
stages = {
{target = Gestures.NONE, duration = 0.25, smoother = false, waypoint = nil, split = 0.5},
{target = Gestures.NONE, duration = 0.25, smoother = false, waypoint = nil, split = 0.5},
},
settled = true,
culled = false,
fingersEnabled = true,
sourceLegWeight = 0,
legWeight = 0,
legCallbackID = nil,
sourceAngles = sourceAngles,
lastApplied = lastApplied,
owned = {},
}
end

local function snapshotSourceAngles(state)
local src = state.sourceAngles
local last = state.lastApplied

for i = 1, #ALL_BONE_NAMES do
local name = ALL_BONE_NAMES[i]
local s = src[name]
local l = last[name]
s.p, s.y, s.r = l.p, l.y, l.r
end

state.sourceLegWeight = state.legWeight
end

local function setStage(stage, target, duration, smoother, waypoint, split)
stage.target = target
stage.duration = duration
stage.smoother = smoother
stage.waypoint = waypoint
stage.split = split or 0.5
end

local function planTransition(state, targetPose, now)
snapshotSourceAngles(state)

local fromPose = state.effectivePose
local fromBehind = state.behindBack
local s1 = state.stages[1]
local s2 = state.stages[2]

state.requestedPose = targetPose
state.stageIndex = 1
state.stageStartedAt = now
state.settled = false

if targetPose == Gestures.AT_EASE then
if fromBehind then
setStage(s1, Gestures.AT_EASE, 0.22, true, nil, 0.5)
state.stageCount = 1
elseif fromPose == Gestures.SALUTE_FR then
setStage(s1, Gestures.ATTENTION, 0.23, false, nil, 0.5)
setStage(s2, Gestures.AT_EASE, 0.32, true, AT_EASE_CLEARANCE, 0.15 / 0.32)
state.stageCount = 2
else
local dur = fromPose == Gestures.NONE and 0.38 or 0.36
setStage(s1, Gestures.AT_EASE, dur, true, AT_EASE_CLEARANCE, 0.5)
state.stageCount = 1
end

return
end

if fromBehind then
if targetPose == Gestures.SALUTE_FR then
setStage(s1, Gestures.ATTENTION, 0.32, true, AT_EASE_CLEARANCE, 0.17 / 0.32)
setStage(s2, Gestures.SALUTE_FR, 0.21, false, nil, 0.5)
state.stageCount = 2
else
setStage(s1, targetPose, 0.32, true, AT_EASE_CLEARANCE, 0.5)
state.stageCount = 1
end

return
end

state.stageCount = 1

if fromPose == Gestures.NONE and targetPose == Gestures.ATTENTION then
setStage(s1, Gestures.ATTENTION, 0.28, false, nil, 0.5)
elseif fromPose == Gestures.NONE and targetPose == Gestures.SALUTE_FR then
setStage(s1, Gestures.SALUTE_FR, 0.28, false, nil, 0.5)
else
setStage(s1, targetPose, 0.25, false, nil, 0.5)
end
end

local function updateBehindBackState(state, stage, eased)
if stage.target == Gestures.AT_EASE then
if stage.waypoint == AT_EASE_CLEARANCE then
state.behindBack = eased > stage.split
else
state.behindBack = true
end
elseif stage.waypoint == AT_EASE_CLEARANCE then
state.behindBack = eased <= stage.split
else
state.behindBack = false
end
end

local function writeBoneList(ply, state, boneList, targetTable, waypoint, split, u)
local srcAll = state.sourceAngles
local lastAll = state.lastApplied
local owned = state.owned

for i = 1, #boneList do
local entry = boneList[i]
local name = entry.name
local src = srcAll[name]
local dest = targetTable[name]
local dP = dest and dest.p or 0
local dY = dest and dest.y or 0
local dR = dest and dest.r or 0
local mid = waypoint and waypoint[name] or nil
local p, y, r

if mid then
if u <= split then
local segU = split > 0 and (u / split) or 1
p, y, r = lerpAngleUnpacked(segU, src.p, src.y, src.r, mid.p, mid.y, mid.r)
else
local denom = 1 - split
local segU = denom > 0 and ((u - split) / denom) or 1
p, y, r = lerpAngleUnpacked(segU, mid.p, mid.y, mid.r, dP, dY, dR)
end
else
p, y, r = lerpAngleUnpacked(u, src.p, src.y, src.r, dP, dY, dR)
end

SCRATCH_ANG.p = p
SCRATCH_ANG.y = y
SCRATCH_ANG.r = r
ply:ManipulateBoneAngles(entry.id, SCRATCH_ANG)

local last = lastAll[name]
last.p, last.y, last.r = p, y, r
owned[entry.id] = name
end
end

local function applyExactBoneList(ply, state, boneList, targetTable)
local lastAll = state.lastApplied
local owned = state.owned

for i = 1, #boneList do
local entry = boneList[i]
local name = entry.name
local dest = targetTable[name]
local dP = dest and dest.p or 0
local dY = dest and dest.y or 0
local dR = dest and dest.r or 0

SCRATCH_ANG.p = dP
SCRATCH_ANG.y = dY
SCRATCH_ANG.r = dR
ply:ManipulateBoneAngles(entry.id, SCRATCH_ANG)

local last = lastAll[name]
last.p, last.y, last.r = dP, dY, dR
owned[entry.id] = name
end
end

local function resetStateForNewModel(state, model, boneCount)
table.Empty(state.owned)

local src = state.sourceAngles
local last = state.lastApplied

for i = 1, #ALL_BONE_NAMES do
local name = ALL_BONE_NAMES[i]
src[name].p, src[name].y, src[name].r = 0, 0, 0
last[name].p, last[name].y, last[name].r = 0, 0, 0
end

state.model = model
state.boneCount = boneCount
state.requestedPose = Gestures.NONE
state.effectivePose = Gestures.NONE
state.behindBack = false
state.sourceLegWeight = 0
state.legWeight = 0
state.settled = false
end

local function updateDistanceLOD(ply, state, bones)
if ply == LocalPlayer() then
state.culled = false
state.fingersEnabled = true

return false, false
end

local distSqr = EyePos():DistToSqr(ply:GetPos())

if not state.culled and distSqr > CONFIG.BODY_OFF_SQR then
restoreAllOwned(ply, state)
state.culled = true

return true, false
end

if state.culled then
if distSqr >= CONFIG.BODY_ON_SQR then
return true, false
end

state.culled = false
state.fingersEnabled = distSqr <= CONFIG.FINGER_ON_SQR

return false, true
end

if state.fingersEnabled and distSqr > CONFIG.FINGER_OFF_SQR then
restoreBoneList(ply, state, bones.fingers)
state.fingersEnabled = false
elseif not state.fingersEnabled and distSqr < CONFIG.FINGER_ON_SQR then
state.fingersEnabled = true

return false, true
end

return false, false
end

hook.Add("UpdateAnimation", "ParadoxMRP:GesturesRig", function(ply)
local activePose = activeByPly[ply] or Gestures.NONE
local state = playerStates[ply]

flushLeftover(ply)

if activePose == Gestures.NONE and not state then return end

if not canApplyGesture(ply) then
if state then
restoreAllOwned(ply, state)
playerStates[ply] = nil
end

return
end

local bones = getGestureBones(ply)

if not bones then return end

local model = ply:GetModel()
local now = CurTime()

if not state then
state = createPlayerState(model, bones.count)
playerStates[ply] = state
elseif state.model ~= model or state.boneCount ~= bones.count then

restoreAllOwned(ply, state)

if activePose == Gestures.NONE then
playerStates[ply] = nil

return
end

resetStateForNewModel(state, model, bones.count)
end

local culled, lodRestored = updateDistanceLOD(ply, state, bones)

if culled then
if activePose == Gestures.NONE then
playerStates[ply] = nil
end

return
end

local saluteProfile = activePose == Gestures.SALUTE_FR and getHeadgearProfile(ply, bones) or state.saluteProfile

if state.requestedPose ~= activePose then
state.saluteProfile = saluteProfile
planTransition(state, activePose, now)
elseif activePose == Gestures.SALUTE_FR and state.saluteProfile ~= saluteProfile then
local previousProfile = state.saluteProfile
state.saluteProfile = saluteProfile

if state.settled then
if RU_PROFILE_SET[previousProfile] and RU_PROFILE_SET[saluteProfile] then
local targetTable = resolveTargetTable(Gestures.SALUTE_FR, saluteProfile, ply, bones)
applyExactBoneList(ply, state, bones.body, targetTable)

if state.fingersEnabled then
applyExactBoneList(ply, state, bones.fingers, targetTable)
end
else
snapshotSourceAngles(state)
setStage(state.stages[1], Gestures.SALUTE_FR, CONFIG.PROFILE_BLEND_TIME, false, nil, 0.5)
state.stageCount = 1
state.stageIndex = 1
state.stageStartedAt = now
state.settled = false
end
end
end

if state.settled then
if lodRestored and activePose ~= Gestures.NONE then
local targetTable = resolveTargetTable(activePose, state.saluteProfile, ply, bones)
applyExactBoneList(ply, state, bones.body, targetTable)

if state.fingersEnabled then
applyExactBoneList(ply, state, bones.fingers, targetTable)
end

state.legWeight = isAttentionLegsPose(activePose) and 1 or 0

if state.legWeight > 0.001 then
attachLegCallback(ply, state, bones)
else
detachLegCallback(ply, state)
end
elseif activePose == Gestures.AT_EASE
and bones.idleSeqID >= 0
and ply.GetSequence
and ply:GetSequence() == bones.idleSeqID then
applyExactBoneList(ply, state, bones.atEaseArmBones, resolveAtEaseTable(ply, bones))
end

return
end

local stage = state.stages[state.stageIndex]
local rawT = stage.duration > 0 and math.Clamp((now - state.stageStartedAt) / stage.duration, 0, 1) or 1
local eased = stage.smoother and smootherStep(rawT) or smoothStep(rawT)
local targetTable = resolveTargetTable(stage.target, state.saluteProfile, ply, bones)
local targetLeg = isAttentionLegsPose(stage.target) and 1 or 0

state.legWeight = state.sourceLegWeight + (targetLeg - state.sourceLegWeight) * eased

if state.legWeight > 0.001 then
attachLegCallback(ply, state, bones)
end

updateBehindBackState(state, stage, eased)
writeBoneList(ply, state, bones.body, targetTable, stage.waypoint, stage.split, eased)

if state.fingersEnabled then
writeBoneList(ply, state, bones.fingers, targetTable, nil, 0.5, eased)
end

if rawT >= 1 then
state.effectivePose = stage.target
state.behindBack = stage.target == Gestures.AT_EASE
state.legWeight = targetLeg

if state.stageIndex < state.stageCount then
snapshotSourceAngles(state)
state.stageIndex = state.stageIndex + 1
state.stageStartedAt = now
elseif state.requestedPose == Gestures.NONE then
restoreAllOwned(ply, state)
playerStates[ply] = nil
else
state.settled = true

if state.legWeight <= 0.001 then
detachLegCallback(ply, state)
end
end
end
end)

local function reconcilePending(ent)
if not IsValid(ent) or not ent:IsPlayer() then return end

local userID = ent:UserID()
local pendingPose = pendingByUserID[userID]

if pendingPose then
activeByPly[ent] = pendingPose
pendingByUserID[userID] = nil
end
end

net.Receive(Gestures.NET_SYNC, function()
local action = net.ReadUInt(Gestures.SyncActionBits)

if action == Gestures.SyncAction.DENY then
if Gestures.OnLocalPoseDenied then
Gestures.OnLocalPoseDenied()
end

return
end

if action == Gestures.SyncAction.UPDATE then
local userID = net.ReadUInt(Gestures.UserIDBits)
local poseID = net.ReadUInt(Gestures.PoseBits)

if not Gestures.IsValidPose(poseID) then return end

local ply = Player(userID)

if IsValid(ply) then
local previous = activeByPly[ply] or Gestures.NONE
activeByPly[ply] = poseID ~= Gestures.NONE and poseID or nil
pendingByUserID[userID] = nil

if ply == LocalPlayer() and Gestures.OnLocalPoseSynced then
Gestures.OnLocalPoseSynced(poseID, previous)
end
else
pendingByUserID[userID] = poseID ~= Gestures.NONE and poseID or nil
end

return
end

if action ~= Gestures.SyncAction.SNAPSHOT then return end

table.Empty(activeByPly)
table.Empty(pendingByUserID)

local count = net.ReadUInt(Gestures.SyncCountBits)

for _ = 1, count do
local userID = net.ReadUInt(Gestures.UserIDBits)
local poseID = net.ReadUInt(Gestures.PoseBits)

if Gestures.IsValidPose(poseID) and poseID ~= Gestures.NONE then
local ply = Player(userID)

if IsValid(ply) then
activeByPly[ply] = poseID
else
pendingByUserID[userID] = poseID
end
end
end
end)

hook.Add("NotifyShouldTransmit", "ParadoxMRP:GesturesPVS", function(ent, transmitting)
if not IsValid(ent) or not ent:IsPlayer() then return end

if not transmitting then
local state = playerStates[ent]

if state then
restoreAllOwned(ent, state)
playerStates[ent] = nil
end
else
reconcilePending(ent)
end
end)

hook.Add("OnEntityCreated", "ParadoxMRP:GesturesReconcile", function(ent)
if not IsValid(ent) or not ent:IsPlayer() then return end

if next(pendingByUserID) == nil then return end

timer.Simple(0, function()
reconcilePending(ent)
end)
end)

hook.Add("EntityRemoved", "ParadoxMRP:GesturesCleanup", function(ent, fullUpdate)
local state = playerStates[ent]

if state then
restoreAllOwned(ent, state)
playerStates[ent] = nil
end

if not fullUpdate then
leftoverByPly[ent] = nil
activeByPly[ent] = nil
end
end)

gameevent.Listen("player_disconnect")
hook.Add("player_disconnect", "ParadoxMRP:GesturesDisconnect", function(data)
if not istable(data) or not isnumber(data.userid) then return end

pendingByUserID[data.userid] = nil

local ply = Player(data.userid)

if IsValid(ply) then
local state = playerStates[ply]

if state then
restoreAllOwned(ply, state)
playerStates[ply] = nil
end

activeByPly[ply] = nil
end
end)

local function restoreAllRig(clearSync)
for ply, state in pairs(playerStates) do
restoreAllOwned(ply, state)
end

table.Empty(playerStates)

if clearSync then
table.Empty(activeByPly)
table.Empty(pendingByUserID)
end
end

Gestures._restoreAllRig = function()
restoreAllRig(false)
end

hook.Add("PreCleanupMap", "ParadoxMRP:GesturesCleanupMap", function()
restoreAllRig(true)
end)

hook.Add("ShutDown", "ParadoxMRP:GesturesShutdown", function()
restoreAllRig(true)
end)

hook.Add("OnReloaded", "ParadoxMRP:GesturesReload", function()
restoreAllRig(false)
end)

