-- oink.industries
-- lua source: @militaryrp/gamemode/modules/medical/sh_medical.lua

Paradox.RegisterCharacterVar("medicalBandages", Paradox.Types.SHORT, {
nullable = true,
globalShareOnSelect = false,
sendPermanently = false,
saveSQL = {date = "20261217"},
})

local M = {NORMAL = 0, DOWNED = 1, ARREST = 2}
ParadoxMRP.Medical = M
MarnalMedical = M

M.Config = {
DownedHealth = 10, FatalHitHealth = 5, DownedTimeout = 120,
RespawnUnlockSeconds = 30, ArrestTimeout = 120, ReviveInitialChance = 0.8, ReviveHealth = 20,
SoldierBandages = 3, MedicBandages = 10, SoldierHealCap = 50, MedicHealCap = 80,

BandageHeal = 25, MedkitHeal = 40, MedkitSeconds = 6, HospitalSeconds = 5,
DownedSelfBandageSeconds = 15, AssistedBandageSeconds = 3, MedicCareSeconds = 2, MedkitCareSeconds = 3, CareGlideSeconds = 0.3,
DefibChargeSeconds = 3, DefibUseSeconds = 2.6, CPRSeconds = 10, CPRGrace = 10, CPRChance = 0.01, TreatmentDistance = 100, TreatmentMoveTolerance = 18,
CrawlSpeed = 20, BackwardSpeed = 24, GroundHullHeight = 30, GroundEyeHeight = 23,

AssistedLiftSeconds = 4, MedicLiftSeconds = 2.5,

DragReach = 90, DragBreakDistance = 130, DragSpeed = 60, DragHold = 20, DragLift = 31,
DragBlockedSeconds = 0.6,

SuicideHoldSeconds = 2.5, SuicideRaiseSeconds = 1.4,
}
local C = M.Config
local medicJobs = {medecinrcm = true, medecin348rfm = true, medic = true}

function M.State(ply)
return IsValid(ply) and ply:GetNW2Int("MarnalMedical.State", 0) or M.NORMAL
end

function M.IsDown(ply) return M.State(ply) == M.DOWNED end
function M.IsArrest(ply) return M.State(ply) == M.ARREST end
function M.IsDragging(ply)
return IsValid(ply) and IsValid(ply:GetNW2Entity("MarnalMedical.DragBody"))
end
function M.IsBusy(ply)
if SERVER then return M.Actions and M.Actions[ply] ~= nil end
return IsValid(ply) and ply:GetNW2String("MarnalMedical.Action", "") ~= ""
end


function M.WalkingCare(ply)
if M.State(ply) ~= M.NORMAL then return false end
local kind = ply:GetNW2String("MarnalMedical.Action", "")
return (kind == "bandage" or kind == "kit") and ply:GetNW2String("MarnalMedical.Motion", "") == ""
end


function M.CareGlide(ply)
local seconds = ply:GetNW2Float("MarnalMedical.GlideTime", C.CareGlideSeconds)
local x = math.Clamp((CurTime() - ply:GetNW2Float("MarnalMedical.GlideStart", 0)) / seconds, 0, 1)
return x * x * (3 - 2 * x)
end


function M.CareYaw(ply)
local from, to = ply:GetNW2Float("MarnalMedical.CareFromYaw", 0), ply:GetNW2Float("MarnalMedical.CareYaw", 0)
return math.NormalizeAngle(from + math.AngleDifference(to, from) * M.CareGlide(ply))
end


function M.CarePitch(ply)
return Lerp(M.CareGlide(ply), ply:GetNW2Float("MarnalMedical.CareFromPitch", 0), ply:GetNW2Float("MarnalMedical.CarePitch", 25))
end


function M.OfferArm(ply)
local now, last = CurTime(), ply:GetNW2Float("MarnalMedical.CareUntil", 0)
local first = ply:GetNW2Float("MarnalMedical.OfferStart", 0)
if first <= 0 or last <= now or first >= last or M.State(ply) ~= M.NORMAL then return end
return math.Clamp((now - first) / (last - first), 0, 0.999)
end


function M.IsTreated(ply)
return ply:GetNW2Float("MarnalMedical.CareUntil", 0) > CurTime()
end

function M.BlockCharacterChange(ply)
return M.State(ply) ~= M.NORMAL or M.IsBusy(ply) or M.IsDragging(ply) or (SERVER and M.IsPending(ply)) or false
end


function M.CorpsePatient(ent)
if not IsValid(ent) then return end
if SERVER then return IsValid(ent.MarnalMedicalOwner) and ent.MarnalMedicalOwner or nil end
local patient = ent:GetNW2Entity("MarnalMedical.Patient")
return IsValid(patient) and patient or nil
end

local AIM_BONES = {"ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Head1"}
local aimTrace = {mask = MASK_SHOT}
local sightTrace = {mask = MASK_SOLID_BRUSHONLY}


local function aimedDepth(body, eye, aim, last, limit)
local found

for _, name in ipairs(AIM_BONES) do
local bone = body:LookupBone(name)
local pos = bone and body:GetBonePosition(bone)
local depth = pos and (pos - eye):Dot(aim)

if depth and depth > 0 and depth <= limit and (not found or depth < found)
and util.DistanceToLine(eye, last, pos) <= 14 then
sightTrace.start, sightTrace.endpos = eye, pos
if not util.TraceLine(sightTrace).Hit then found = depth end
end
end

return found
end



function M.AimedCorpse(ply, reach)
local eye, aim = ply:EyePos(), ply:GetAimVector()
aimTrace.start, aimTrace.endpos, aimTrace.filter = eye, eye + aim * reach, ply
local tr = util.TraceLine(aimTrace)
local patient = M.CorpsePatient(tr.Entity)

if patient and M.IsArrest(patient) then return tr.Entity, patient end

local limit, last = tr.Fraction * reach + 8, eye + aim * reach
local best, bestPatient, nearest

for _, other in player.Iterator() do
local body = other ~= ply and M.IsArrest(other) and other:GetNW2Entity("MarnalMedical.Corpse")
local depth = IsValid(body) and aimedDepth(body, eye, aim, last, limit)

if depth and (not nearest or depth < nearest) then best, bestPatient, nearest = body, other, depth end
end

return best, bestPatient
end


function M.AimedDowned(ply)
local eye = ply:EyePos()
aimTrace.start, aimTrace.endpos, aimTrace.filter = eye, eye + ply:GetAimVector() * (C.TreatmentDistance + 20), ply
local target = util.TraceLine(aimTrace).Entity

if not IsValid(target) or not target:IsPlayer() or not M.IsDown(target) or not target:Alive() then return end
if ply:GetPos():DistToSqr(target:GetPos()) > C.TreatmentDistance ^ 2 then return end

return target
end


function M.UseTarget(ply)
if M.State(ply) ~= M.NORMAL or M.IsBusy(ply) or ply:InVehicle() or not ply:Alive() then return end
if M.IsDragging(ply) then return "release" end

if ply:KeyDown(IN_SPEED) then
local body, patient = M.AimedCorpse(ply, C.TreatmentDistance)
if body then return "cpr", body, patient end
end
local item = ply:GetActiveWeapon()
if IsValid(item) and M.Classes and item:GetClass() == M.Classes.defib and item:GetOwner() == ply
and M.IsMedic(ply) then
local charged = item:GetNW2Float("MarnalMedical.ChargedAt", 0)
if charged > 0 and charged <= CurTime() then
local body, patient = M.AimedCorpse(ply, C.TreatmentDistance)
if IsValid(body) and IsValid(patient) then return "defib", body, patient end
end
end

local downed = M.AimedDowned(ply)
if downed then return "lift", downed end

local body, patient = M.AimedCorpse(ply, C.DragReach)
if body then return "drag", body, patient end
end

function M.Faction(ply)
local char = IsValid(ply) and ply:GetChar()
return char and char:GetFaction()
end



function M.FieldKitKey(job) return "MarnalMedical.FieldKit." .. job.command end

function M.FieldKitHolder(job)
local id = job.medicOption and GetGlobalInt(M.FieldKitKey(job), 0) or 0
local holder = id > 0 and Player(id)
return IsValid(holder) and holder:Team() == job.team and holder or nil
end

function M.HasFieldKit(ply, job) return M.FieldKitHolder(job) == ply end

function M.CarriesFieldKit(ply)
local job = Paradox.JobsByTeam[ply:Team()]
return job ~= nil and M.HasFieldKit(ply, job)
end

function M.IsMedic(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end
local job, char = Paradox.JobsByTeam[ply:Team()], ply:GetChar()
if not char or not job or job.id ~= char:GetJob() or job.faction ~= char:GetFaction() then return false end
if not medicJobs[job.command] and not job.medic and not M.HasFieldKit(ply, job) then return false end
return not SERVER or not ParadoxMRP.JobDenial(ply, job)
end

function M.Bandages(ply)
local char = IsValid(ply) and ply:GetChar()
return char and char:GetMedicalBandages()
end

function M.BaseBandageLimit(ply) return M.IsMedic(ply) and C.MedicBandages or C.SoldierBandages end
function M.BandageLimit(ply)
local base = M.BaseBandageLimit(ply)
local mult = ParadoxMRP.Balance and ParadoxMRP.Balance.GetBandageMultiplier(ply) or 1

return math.max(base, math.floor(base * mult + 0.5))
end
function M.HealCap(actor, patient, kind)
local maxHealth = patient:GetMaxHealth()

local own = actor == patient and kind == "bandage"
local cap = M.IsMedic(actor) and not own and C.MedicHealCap or C.SoldierHealCap

if kind == "bandage" and ParadoxMRP.Balance then
local bonusFrac = ParadoxMRP.Balance.GetBandageHealCapBonus(patient)

if bonusFrac > 0 then
cap = cap + math.floor(math.max(0, maxHealth - cap) * bonusFrac + 0.5)
end
end

return math.min(maxHealth, cap)
end

function M.Chance(elapsed)
return C.ReviveInitialChance * math.Clamp(1 - elapsed / C.ArrestTimeout, 0, 1)
end

local DEFAULT_HOSPITAL_MODEL = "models/Humans/Group03m/male_07.mdl"
local HOSPITAL_HULL_MIN = Vector(-16, -16, 0)
local HOSPITAL_HULL_MAX = Vector(16, 16, 72)

local function resolveHospitalModel(candidate)
if isstring(candidate) and candidate ~= "" and candidate ~= "models/error.mdl"
and util.IsValidModel(candidate) then
return candidate
end

return DEFAULT_HOSPITAL_MODEL
end

local function applyHospitalModel(ent, model)
util.PrecacheModel(model)
ent:SetModel(model)
ent:SetMoveType(MOVETYPE_NONE)
ent:SetSolid(SOLID_BBOX)
ent:SetCollisionBounds(HOSPITAL_HULL_MIN, HOSPITAL_HULL_MAX)

local idle = ent:SelectWeightedSequence(ACT_IDLE)

if idle < 0 then
idle = ent:LookupSequence("idle_all_01")
end

if idle >= 0 then
ent:ResetSequence(idle)
end
end

M.HospitalClasses = {
marnal_medical_hospital = "",
marnal_medical_hospital_france = "france",
marnal_medical_hospital_russie = "russie",
}
for class, faction in pairs(M.HospitalClasses) do
local npc = {
Type = "anim", Base = "base_anim", PrintName = "Hôpital",
Spawnable = false, AutomaticFrameAdvance = true,
}
if SERVER then
function npc:Initialize()
local model = resolveHospitalModel(self:GetModel())
applyHospitalModel(self, model)
self:SetUseType(SIMPLE_USE)
self:SetNW2String("MarnalMedical.Faction", faction)
end

function npc:ParadoxGetPersistenceData()
return {model = self:GetModel()}
end

function npc:ParadoxApplyPersistenceData(custom)
if not istable(custom) then return end

if isstring(custom.model) and custom.model ~= "" and util.IsValidModel(custom.model) then
applyHospitalModel(self, custom.model)
end
end

function npc:Use(ply)
if IsValid(ply) and ply:IsPlayer() then M.BeginTreatment(ply, ply, "hospital", nil, self) end
end
else
function npc:Draw() self:DrawModel() end
end
scripted_ents.Register(npc, class)
end

hook.Add("SetupMove", "ParadoxMRP:Medical", function(ply, mv)
local state = M.State(ply)
if M.WalkingCare(ply) then return end
if state == M.ARREST or M.IsBusy(ply) or M.IsTreated(ply) or (state == M.DOWNED and CurTime() < ply:GetNW2Float("MarnalMedical.FallUntil", 0)) then
mv:SetForwardSpeed(0)
mv:SetSideSpeed(0)
mv:SetUpSpeed(0)
mv:SetMaxSpeed(0)
mv:SetMaxClientSpeed(0)
elseif state == M.DOWNED then
local speed = mv:GetForwardSpeed() < 0 and C.BackwardSpeed or C.CrawlSpeed
mv:SetMaxSpeed(speed)
mv:SetMaxClientSpeed(speed)
mv:SetUpSpeed(0)
elseif M.IsDragging(ply) then
mv:SetMaxSpeed(C.DragSpeed)
mv:SetMaxClientSpeed(C.DragSpeed)
end
end)

hook.Add("StartCommand", "ParadoxMRP:Medical", function(ply, cmd)
local state = M.State(ply)

if M.WalkingCare(ply) then

cmd:RemoveKey(IN_SPEED)
cmd:RemoveKey(IN_JUMP)
cmd:RemoveKey(IN_ATTACK)
cmd:RemoveKey(IN_ATTACK2)
cmd:RemoveKey(IN_USE)
elseif state == M.ARREST or M.IsBusy(ply) or M.IsTreated(ply) then
local action = SERVER and M.Actions and M.Actions[ply]
if (action and action.kind == "cpr") or ply:GetNW2String("MarnalMedical.Action", "") == "cpr" then
cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bor(IN_USE, IN_SPEED)))
else
cmd:ClearButtons()
end
cmd:ClearMovement()

if ply:GetNW2Bool("MarnalMedical.CareFixed", false) then
local view = cmd:GetViewAngles()
view.y = M.CareYaw(ply)
if M.CareGlide(ply) < 1 then view.x = M.CarePitch(ply) end
cmd:SetViewAngles(view)
end
elseif state == M.DOWNED then

if SERVER then
local use = cmd:KeyDown(IN_USE)
if use and not ply.mrpDownedUseHeld and M.DownedUse then M.DownedUse(ply) end
ply.mrpDownedUseHeld = use
end

cmd:RemoveKey(IN_JUMP)
cmd:RemoveKey(IN_SPEED)
cmd:RemoveKey(IN_DUCK)
cmd:RemoveKey(IN_USE)
elseif M.IsDragging(ply) then

cmd:RemoveKey(IN_JUMP)
cmd:RemoveKey(IN_SPEED)
cmd:RemoveKey(IN_ATTACK)
cmd:RemoveKey(IN_ATTACK2)
end
end)



local function noCorpseCollision(other)
if other:IsPlayer() or other:IsVehicle() or other.LVS then return true end
local class = other:GetClass()
return class:sub(1, 4) == "lvs_" or M.CorpsePatient(other) ~= nil
end

hook.Add("ShouldCollide", "ParadoxMRP:MedicalCorpse", function(a, b)
if M.CorpsePatient(a) and noCorpseCollision(b) then return false end
if M.CorpsePatient(b) and noCorpseCollision(a) then return false end
end)




local SUICIDE_IN_SECONDS = 1

local function suicideSequence(ply)
local now = CurTime()
local start = ply:GetNW2Float("MarnalMedical.SuicideStart", 0)
if start <= 0 or ply:GetNW2Float("MarnalMedical.SuicideEnd", 0) <= now then return end
local elapsed = now - start
if elapsed < SUICIDE_IN_SECONDS then return "marnal_suicide_in", elapsed / SUICIDE_IN_SECONDS end
return "marnal_suicide_hold", ((elapsed - SUICIDE_IN_SECONDS) / 2) % 1
end

local function groundBandage(ply, action)
local suicide, suicideCycle = suicideSequence(ply)
if suicide then return suicide, suicideCycle end
if action ~= "bandage" then return end
local now = CurTime()
local start = ply:GetNW2Float("MarnalMedical.ActionStart", now)
local ending = ply:GetNW2Float("MarnalMedical.ActionEnd", 0)
if ending <= now then return end
local p = math.Clamp((now - start) / math.max(ending - start, 0.01), 0, 1)
if p < 0.12 then return "marnal_bandage_ground_in_bandage", p / 0.12 end
if p > 0.88 then return "marnal_bandage_ground_out_bandage", math.min((p - 0.88) / 0.12, 0.999) end
return "marnal_bandage_ground_use_bandage", ((p - 0.12) / 0.76 * 3) % 1
end


local sequenceCache = {}

local function lookupSequence(ply, name)
local model = ply:GetModel()

if not isstring(model) then return ply:LookupSequence(name) end

local byName = sequenceCache[model]

if not byName then
byName = {}
sequenceCache[model] = byName
end

local sequence = byName[name]

if sequence then return sequence end

sequence = ply:LookupSequence(name)

if SERVER or sequence >= 0 then byName[name] = sequence end

return sequence
end


function M.HasTempleSequence(ply)
return lookupSequence(ply, "marnal_suicide_in") >= 0
end





M.CareReach, M.CareTurn = 41, 35
M.CareSpots = {
cpr = {pos = Vector(14.5, 22, 0), yaw = -90},
defib = {pos = Vector(14.5, 22, 0), yaw = -90},
lift = {pos = Vector(7, -33, 0), yaw = 90},
bandage_sol = {pos = Vector(23.8, -47.7, 0), yaw = 90},
bandage_sol_gauche = {pos = Vector(23.8, 47.7, 0), yaw = -90},
}

M.SupinePose = {
["ValveBiped.Bip01_Pelvis"] = {Vector(0.00, 0.00, 6.90), Angle(-0.00, -90.00, -0.00)},
["ValveBiped.Bip01_Spine"] = {Vector(3.35, -0.00, 3.92), Angle(5.74, -0.00, 90.00)},
["ValveBiped.Bip01_Spine1"] = {Vector(7.34, -0.00, 3.52), Angle(8.42, -0.00, 90.00)},
["ValveBiped.Bip01_Spine2"] = {Vector(10.82, -0.00, 3.00), Angle(3.87, -0.00, 90.00)},
["ValveBiped.Bip01_Spine4"] = {Vector(19.75, -0.00, 2.40), Angle(-6.25, -0.00, 90.00)},
["ValveBiped.Bip01_Head1"] = {Vector(25.96, -0.14, 4.84), Angle(-19.66, -3.43, -81.52)},
["ValveBiped.Bip01_R_UpperArm"] = {Vector(17.86, 6.62, 3.67), Angle(171.82, -39.14, 21.73)},
["ValveBiped.Bip01_R_Forearm"] = {Vector(8.88, 13.92, 2.01), Angle(-173.04, -2.90, 21.43)},
["ValveBiped.Bip01_R_Hand"] = {Vector(-2.50, 14.50, 3.40), Angle(174.46, -14.04, -69.90)},
["ValveBiped.Bip01_L_UpperArm"] = {Vector(17.86, -6.62, 3.67), Angle(8.18, -140.86, -21.73)},
["ValveBiped.Bip01_L_Forearm"] = {Vector(8.88, -13.92, 2.01), Angle(-6.96, -177.10, -21.67)},
["ValveBiped.Bip01_L_Hand"] = {Vector(-2.50, -14.50, 3.40), Angle(5.54, -165.96, 69.90)},
["ValveBiped.Bip01_R_Thigh"] = {Vector(0.00, 3.89, 6.90), Angle(-3.63, 175.41, -70.70)},
["ValveBiped.Bip01_R_Calf"] = {Vector(-17.76, 5.32, 8.03), Angle(10.56, -179.59, -70.39)},
["ValveBiped.Bip01_R_Foot"] = {Vector(-34.00, 5.20, 5.00), Angle(-148.55, -20.93, 93.49)},
["ValveBiped.Bip01_L_Thigh"] = {Vector(-0.00, -3.89, 6.90), Angle(-176.58, 5.19, 70.72)},
["ValveBiped.Bip01_L_Calf"] = {Vector(-17.74, -5.50, 7.97), Angle(169.66, 0.34, 70.42)},
["ValveBiped.Bip01_L_Foot"] = {Vector(-34.00, -5.60, 5.00), Angle(-148.55, 22.93, 87.12)},
}

local motions = {
cpr = "mrp_soins_cpr", lift = "mrp_soins_relever", defib = "mrp_soins_decharge",
bandage_sol = "mrp_soins_bandage_sol", bandage_sol_gauche = "mrp_soins_bandage_sol_gauche", bandage_debout = "mrp_soins_bandage_debout",
}

local CPR_IN, CPR_OUT, CPR_LOOP, CPR_BEATS = 0.9, 0.8, 98 / 30, 6


local function cprBeat(first, last, now)
local length = last - first - CPR_IN - CPR_OUT
if length <= 0 then return 0 end
local beats = math.max(1, math.Round(length / CPR_LOOP * CPR_BEATS))
return math.Clamp((now - first - CPR_IN) / length, 0, 1) * beats
end


local LIFT_HOLD = 0.6

local ROUND_STRIDES = 1.6

local function medicalMotion(ply, state, action, dragging)
local now = CurTime()

local care = (action == "bandage" or action == "kit") and ply:GetNW2String("MarnalMedical.Motion", "") or action
local name = motions[care]
local first, last

if not name then
local offer = M.OfferArm(ply)
local seq = offer and lookupSequence(ply, "mrp_soins_patient_debout") or -1
if seq >= 0 then return seq, offer end
end

if name then
first = ply:GetNW2Float("MarnalMedical.ActionStart", 0)
last = ply:GetNW2Float("MarnalMedical.ActionEnd", 0)
else
last = ply:GetNW2Float("MarnalMedical.LiftEnd", 0)

if last > now or (state == M.DOWNED and now - last < LIFT_HOLD) then

name = "mrp_soins_se_relever"
first = ply:GetNW2Float("MarnalMedical.LiftStart", 0)
local seq = first < last and ply:GetNW2Bool("MarnalMedical.LiftAlone", false) and lookupSequence(ply, name .. "_dos") or -1
if seq < 0 and first < last then seq = lookupSequence(ply, name) end
if seq < 0 then return end
return seq, math.Clamp((now - first) / (last - first), 0, 0.999), false, true
else

return
end
end

if last <= now or first >= last then return end


if now < first and (care == "bandage_sol" or care == "bandage_sol_gauche") then
local run = lookupSequence(ply, "run_slam")
if run >= 0 then return run, M.CareGlide(ply) * ROUND_STRIDES % 1, true end
end

local cycle = math.Clamp((now - first) / (last - first), 0, 0.999)

if action == "cpr" then
if now - first < CPR_IN then
name, cycle = "mrp_soins_cpr_in", (now - first) / CPR_IN
elseif last - now < CPR_OUT then
name, cycle = "mrp_soins_cpr_out", 1 - (last - now) / CPR_OUT
else
cycle = cprBeat(first, last, now) / CPR_BEATS % 1
end
end

local seq = lookupSequence(ply, name)

if seq < 0 then return end

return seq, cycle
end



local CHARGE_GESTURE = "mrp_soins_charge"

local function chargeArms(ply)
if M.State(ply) ~= M.NORMAL or M.IsDragging(ply) or ply:GetNW2String("MarnalMedical.Action", "") ~= "" then return end
local w = ply:GetActiveWeapon()
if not IsValid(w) or w.CareKind ~= "defib" then return end
local first, last = w:GetNW2Float("MarnalMedical.ChargeStart", 0), w:GetNW2Float("MarnalMedical.ChargedAt", 0)
if last <= 0 or first >= last then return end
return math.Clamp((CurTime() - first) / (last - first), 0, 0.999)
end


local SELF_GESTURE = "mrp_soins_bandage_soi"

local function selfBandage(ply)
if not M.WalkingCare(ply) or ply:GetNW2String("MarnalMedical.Action", "") ~= "bandage" then return end
local first, last, now = ply:GetNW2Float("MarnalMedical.ActionStart", 0), ply:GetNW2Float("MarnalMedical.ActionEnd", 0), CurTime()
if first <= 0 or first >= last or now >= last then return end
return math.Clamp((now - first) / (last - first), 0, 0.999)
end

local function animationState(ply)
return M.State(ply), ply:GetNW2String("MarnalMedical.Action", ""), M.IsDragging(ply)
end

hook.Add("CalcMainActivity", "ParadoxMRP:Medical", function(ply, velocity)
local state, action, dragging = animationState(ply)
local seq = medicalMotion(ply, state, action, dragging)

if seq then

local before = not ply.mrpCarePlaying and ply:GetSequence()
if before and before ~= seq then ply.mrpBeforeSequence, ply.mrpBeforeCycle = before, ply:GetCycle() end
return ACT_MP_STAND_IDLE, seq
end

if state == M.NORMAL and action == "lift" and ply:GetNW2Float("MarnalMedical.ActionEnd", 0) > CurTime() then
return ACT_MP_CROUCH_IDLE, -1
end

if dragging then

local act = velocity:Length2DSqr() > 25 and ACT_HL2MP_WALK or ACT_HL2MP_IDLE
return act, ply:SelectWeightedSequence(act)
end

if state ~= M.DOWNED then return end

local care = groundBandage(ply, action)
local careSequence = care and lookupSequence(ply, care) or -1

if careSequence >= 0 then return ACT_MP_CROUCH_IDLE, careSequence end

local moving = velocity:Length2DSqr() > 4
local name = moving and "marnal_prone_move" or "marnal_prone_idle"

if CurTime() < ply:GetNW2Float("MarnalMedical.FallUntil", 0) then name = "marnal_wounded_fall" end

local sequence = lookupSequence(ply, name)


return moving and ACT_MP_CROUCHWALK or ACT_MP_CROUCH_IDLE, sequence >= 0 and sequence or -1
end)

local DRAG_GESTURE = "marnal_drag_grip"



local OFFER_RELEASE = 0.78

local function turnPatient(ply, state)
local offer = state == M.NORMAL and M.OfferArm(ply)
local now, turn = CurTime(), ply.mrpCareTurn
local goal = offer and offer < OFFER_RELEASE and 1 or 0

if state ~= M.NORMAL or (not turn and goal == 0) then
ply.mrpCareTurn = nil
return
end

local look = ply:EyeAngles().y

if not turn then

turn = {goal = 0, weight = 0, from = 0, start = now, time = 0, feet = ply:GetRenderAngles().y}
turn.rest = math.Clamp(math.AngleDifference(turn.feet, look), -45, 45)
turn.side = math.AngleDifference(ply:GetNW2Float("MarnalMedical.OfferYaw", look), look)
ply.mrpCareTurn = turn
end


turn.side = turn.side + math.AngleDifference(ply:GetNW2Float("MarnalMedical.OfferYaw", look), look + turn.side)

local rest = math.AngleDifference(turn.feet, look)
if math.abs(rest) > 45 or ply:GetVelocity():Length2DSqr() > 100 then rest = 0 end
turn.rest = math.Approach(turn.rest, rest, FrameTime() * 180)

if goal ~= turn.goal then
turn.goal, turn.from, turn.start = goal, turn.weight, now
turn.time = math.Clamp(math.abs(turn.side - turn.rest) / 130, 0.3, 0.9)

if goal == 1 then
local whole = ply:GetNW2Float("MarnalMedical.CareUntil", 0) - ply:GetNW2Float("MarnalMedical.OfferStart", 0)
turn.time = math.min(turn.time, whole * 0.29)
end
end

local x = math.Clamp((now - turn.start) / math.max(turn.time, 0.01), 0, 1)
turn.weight = Lerp(x * x * (3 - 2 * x), turn.from, goal)

if goal == 0 and x >= 1 then
ply.mrpCareTurn = nil
return
end

ply:SetRenderAngles(Angle(0, look + Lerp(turn.weight, turn.rest, turn.side), 0))
end

local function ease(x)
x = math.Clamp(x, 0, 1)
return x * x * (3 - 2 * x)
end



local FADE_IN, FADE_OUT = 0.22, 0.45

local function startFade(ply, sequence, cycle, seconds)
if not sequence or sequence < 0 then return end
ply.mrpFadeSequence, ply.mrpFadeCycle, ply.mrpFadeStart, ply.mrpFadeTime = sequence, cycle, CurTime(), seconds
ply.mrpFadeRun = ply.mrpCareRunning
end


local CARE_TURN = 0.3
local RUN_TURN = 480


local function feetYaw(ply, feet)
local look = ply:EyeAngles().y
if ply:GetVelocity():Length2DSqr() > 1 then return look end

for _ = 1, 4 do
local gap = math.AngleDifference(look, feet)
if math.abs(gap) <= 45 then break end
feet = feet + (gap > 0 and 45 or -45)
end

return feet
end


local function straighten(ply)
local id = ply:LookupPoseParameter("aim_yaw")
if id < 0 then return end
local low, high = ply:GetPoseParameterRange(id)
local twist = math.Remap(ply:GetPoseParameter("aim_yaw"), 0, 1, low, high)
ply:SetPoseParameter("aim_yaw", twist * (1 - ease((CurTime() - ply.mrpTurnFirst) / CARE_TURN)))
end

local function turnCare(ply, step, yaw)
if not ply.mrpTurnStep then ply.mrpTurnFirst, ply.mrpTurnFeet = CurTime(), ply:GetRenderAngles().y end
ply.mrpTurnFeet = feetYaw(ply, ply.mrpTurnFeet)
straighten(ply)

if ply.mrpTurnStep ~= step then
ply.mrpTurnStep, ply.mrpTurnStart = step, CurTime()
ply.mrpTurnGap = math.AngleDifference(ply.mrpTurnYaw or ply:GetRenderAngles().y, yaw)
end

ply.mrpTurnYaw = yaw + ply.mrpTurnGap * (1 - ease((CurTime() - ply.mrpTurnStart) / CARE_TURN))
ply:SetRenderAngles(Angle(0, ply.mrpTurnYaw, 0))
end

local function drawFade(ply)
local start = ply.mrpFadeStart
if not start then return end

local x = (CurTime() - start) / ply.mrpFadeTime

if x >= 1 or M.IsArrest(ply) or ply:InVehicle() or not ply:Alive() then
ply.mrpFadeStart = nil
ply:AnimResetGestureSlot(GESTURE_SLOT_VCD)
return
end


if ply.mrpFadeRun and ply.mrpCarePlaying then ply:SetPoseParameter("move_x", 1) end

ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_VCD, ply.mrpFadeSequence, ply.mrpFadeCycle, false)
ply:AnimSetGestureWeight(GESTURE_SLOT_VCD, 1 - ease(x))
end


local function turnLifted(ply, lifting)
local now, turn = CurTime(), ply.mrpLiftTurn

if lifting then
if not turn or turn.over then
turn = {feet = ply:GetRenderAngles().y, yaw = ply:GetNW2Float("MarnalMedical.LiftYaw", ply:EyeAngles().y), start = now}
ply.mrpLiftTurn = turn
end
ply:SetRenderAngles(Angle(0, turn.feet + math.AngleDifference(turn.yaw, turn.feet) * ease((now - turn.start) / 0.35), 0))
return
end

if not turn then return end

turn.over = turn.over or now
local x = (now - turn.over) / FADE_OUT

if x >= 1 or M.State(ply) ~= M.NORMAL then
ply.mrpLiftTurn = nil
return
end

turn.feet = feetYaw(ply, turn.feet)
ply:SetRenderAngles(Angle(0, turn.yaw + math.AngleDifference(turn.feet, turn.yaw) * ease(x), 0))
end

hook.Add("UpdateAnimation", "ParadoxMRP:Medical", function(ply)

local state, action, dragging = animationState(ply)



local sequence = dragging and lookupSequence(ply, DRAG_GESTURE) or -1

if sequence >= 0 then
local start = ply.mrpDragGesture or CurTime()
ply.mrpDragGesture = start
ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, sequence, 0, false)
ply:AnimSetGestureWeight(GESTURE_SLOT_CUSTOM, math.Clamp((CurTime() - start) / 0.3, 0, 1))
elseif ply.mrpDragGesture then
ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
ply.mrpDragGesture = nil
end

local charge = chargeArms(ply)
local gesture = CHARGE_GESTURE
if not charge then charge, gesture = selfBandage(ply), SELF_GESTURE end
local chargeSequence = charge and lookupSequence(ply, gesture) or -1

if chargeSequence >= 0 then
local start = ply.mrpChargeName == gesture and ply.mrpChargeGesture or CurTime()
ply.mrpChargeGesture, ply.mrpChargeName = start, gesture
ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, chargeSequence, charge, false)
ply:AnimSetGestureWeight(GESTURE_SLOT_CUSTOM, math.Clamp((CurTime() - start) / 0.2, 0, 1))
ply.mrpChargeOver, ply.mrpChargeCycle = nil, charge
elseif ply.mrpChargeGesture then

ply.mrpChargeOver = ply.mrpChargeOver or CurTime()
local x = (CurTime() - ply.mrpChargeOver) / FADE_IN
chargeSequence = lookupSequence(ply, ply.mrpChargeName)
if dragging or x >= 1 or chargeSequence < 0 or state ~= M.NORMAL then
if not dragging then ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM) end
ply.mrpChargeGesture, ply.mrpChargeOver, ply.mrpChargeName = nil, nil, nil
else
ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, chargeSequence, ply.mrpChargeCycle or 0.999, false)
ply:AnimSetGestureWeight(GESTURE_SLOT_CUSTOM, 1 - ease(x))
end
end

local motion, phase, running, lifting = medicalMotion(ply, state, action, dragging)

if CLIENT then
turnPatient(ply, state)
turnLifted(ply, lifting)
end

if motion then

if not ply.mrpCarePlaying then
startFade(ply, ply.mrpBeforeSequence, ply.mrpBeforeCycle, FADE_IN)
elseif motion ~= ply.mrpCareSequence and action ~= "cpr" then
startFade(ply, ply.mrpCareSequence, ply.mrpCareCycle, FADE_IN)
end
ply.mrpCarePlaying = true
ply.mrpCareSequence, ply.mrpCareCycle, ply.mrpCareRunning = motion, phase, running
drawFade(ply)



if CLIENT and ply:GetNW2Bool("MarnalMedical.CareFixed", false) then
local yaw = M.CareYaw(ply)

if running then

local pos, last = ply:GetPos(), ply.mrpRoundPos
if not last or pos:DistToSqr(last) > 1 then
if last then ply.mrpRoundYaw = (pos - last):Angle().y end
ply.mrpRoundPos = pos
end
local x = math.Clamp((M.CareGlide(ply) - 0.75) / 0.25, 0, 1)
yaw = LerpAngle(x, Angle(0, ply.mrpRoundYaw or yaw, 0), Angle(0, yaw, 0)).y

if ply.mrpRoundYaw then
ply.mrpRunYaw = math.ApproachAngle(ply.mrpRunYaw or yaw, yaw, RUN_TURN * FrameTime())
yaw = ply.mrpRunYaw
end
ply:SetPoseParameter("move_x", 1)
ply:SetPoseParameter("move_y", 0)
else
ply.mrpRoundPos, ply.mrpRoundYaw, ply.mrpRunYaw = nil, nil, nil
end

turnCare(ply, running and (ply.mrpRoundYaw and 2 or 1) or 3, yaw)
end

ply:SetPlaybackRate(0)
ply:SetCycle(phase)
return true
elseif ply.mrpCarePlaying then
ply.mrpCarePlaying, ply.mrpCareRunning = nil, nil

if CLIENT and ply.mrpTurnYaw then

ply.mrpLiftTurn = {feet = ply.mrpTurnFeet, yaw = ply.mrpTurnYaw, over = CurTime()}
ply.mrpTurnStep, ply.mrpTurnYaw = nil, nil
turnLifted(ply)
end

ply:SetPlaybackRate(1)
startFade(ply, ply.mrpCareSequence, ply.mrpCareCycle, FADE_OUT)
end

drawFade(ply)

if state ~= M.DOWNED then return end

local care, cycle = groundBandage(ply, action)

if care and lookupSequence(ply, care) >= 0 then
ply:SetPlaybackRate(0)
ply:SetCycle(cycle)
return true
end
end)

if CLIENT then

local SELF_TAKE, SELF_TAKE_DOWN = 0.2, 0.14

local function downBandage(ply)
if M.State(ply) ~= M.DOWNED or ply:GetNW2String("MarnalMedical.Action", "") ~= "bandage" then return false end
if ply:GetNW2String("MarnalMedical.Motion", "") ~= "" or IsValid(ply:GetNW2Entity("MarnalMedical.CarePatient")) then return false end
local first, last = ply:GetNW2Float("MarnalMedical.ActionStart", 0), ply:GetNW2Float("MarnalMedical.ActionEnd", 0)
return last > CurTime() and CurTime() - first >= (last - first) * SELF_TAKE_DOWN
end

local function handsBusy(ply)
if not IsValid(ply) then return false end

local k = ply:GetNW2String("MarnalMedical.Action", "")



if (k == "bandage" or k == "kit") and ply:GetNW2String("MarnalMedical.Motion", "") == "bandage_sol_gauche" then return true end

if ply:GetNW2Bool("MarnalMedical.LiftAlone", false) and ply:GetNW2Float("MarnalMedical.LiftEnd", 0) > CurTime() then
local w = ply:GetActiveWeapon()
if IsValid(w) and w:GetClass() == "marnal_medical_bandage" then return true end
end
if (selfBandage(ply) or 0) >= SELF_TAKE or downBandage(ply) then return true end
return k == "cpr" or k == "lift" or k == "defib" or M.IsDragging(ply) or chargeArms(ply) ~= nil or M.OfferArm(ply) ~= nil
end



local hiddenWeapons = {}

hook.Add("PrePlayerDraw", "MRP.CareWeapon", function(ply)
if not handsBusy(ply) then return end

local w = ply:GetActiveWeapon()

if IsValid(w) and not w:GetNoDraw() then
hiddenWeapons[w] = ply
w:SetNoDraw(true)
end
end)

hook.Add("Think", "MRP.CareWeapon", function()
for w, ply in pairs(hiddenWeapons) do
if not IsValid(w) then
hiddenWeapons[w] = nil
elseif not handsBusy(ply) or ply:GetActiveWeapon() ~= w then
w:SetNoDraw(false)
hiddenWeapons[w] = nil
end
end
end)


local PADS = "models/marnal/equipements/weapons/dd97b0c2/c_defibrilator.mdl"
local function wantsPads(ply)
if ply:GetNW2String("MarnalMedical.Action", "") == "defib" then return true end
return chargeArms(ply) ~= nil
end
hook.Add("PostPlayerDraw", "MRP.CarePads", function(ply)

if ply.mrpPadsDrawing then return end
if not wantsPads(ply) then
if IsValid(ply.mrpPads) then ply.mrpPads:Remove() end
ply.mrpPads = nil
return
end
local pads = ply.mrpPads
if not IsValid(pads) then
pads = ClientsideModel(PADS, RENDERGROUP_OPAQUE)
if not IsValid(pads) then return end
pads:SetNoDraw(true)
pads:SetParent(ply)
pads:AddEffects(EF_BONEMERGE)
ply.mrpPads = pads
end
ply.mrpPadsDrawing = true
pads:DrawModel()
ply.mrpPadsDrawing = nil
end)
hook.Add("EntityRemoved", "MRP.CarePads", function(ent)
if IsValid(ent.mrpPads) then ent.mrpPads:Remove() end
end)



local WRAP = {
bandage_debout = {model = "models/marnal/equipements/medical/mrp_bande_debout.mdl", roll = 0, take = 0.177, start = 0.3033, stop = 0.7067, free = 0.7533, drop = 0.770, ahead = 1},
bandage_sol = {model = "models/marnal/equipements/medical/mrp_bande_sol.mdl", roll = 1, take = 0.194, start = 0.319, stop = 0.694, free = 0.694, drop = 0.735, down = true},
bandage_sol_gauche = {model = "models/marnal/equipements/medical/mrp_bande_gauche.mdl", rollModel = "models/marnal/equipements/medical/mrp_rouleau_gauche.mdl", hand = "ValveBiped.Bip01_R_Hand", roll = 0, take = 0.194, start = 0.319, stop = 0.694, free = 0.694, drop = 0.735, down = true},
}

WRAP.soi = {
model = WRAP.bandage_debout.model, rollModel = WRAP.bandage_sol_gauche.rollModel, hand = "ValveBiped.Bip01_R_Hand", roll = 0,
take = SELF_TAKE, start = 0.33, stop = 0.808, free = 0.83, drop = 0.88, alone = true,
pace = {0, 0.0993, 0.1599, 0.2206, 0.2959, 0.3748, 0.4501, 0.5015, 0.5573, 0.626, 0.7055, 0.8071, 1},
}

WRAP.soi_sol = {
model = WRAP.bandage_debout.model, rollModel = WRAP.soi.rollModel, hand = WRAP.soi.hand, roll = 0,
take = SELF_TAKE_DOWN, start = SELF_TAKE_DOWN, stop = 0.88, free = 0.88, drop = 0.88, alone = true, down = true,
}
for name, blood in pairs({bandage_debout = "debout", bandage_sol = "sol", bandage_sol_gauche = "gauche", soi = "debout", soi_sol = "debout"}) do
WRAP[name].blood = "models/marnal/equipements/medical/mrp_sang_" .. blood .. ".mdl"
end
local ROLL_MODEL = "models/marnal/equipements/medical/mrp_rouleau.mdl"

local WRAP_STEPS, WRAP_KEEP, WRAP_FADE = 24, 35, 1.5
local BLOOD_WAIT, BLOOD_TIME, BLOOD_STAGES = 1, 29, 20
local wraps = {}



local STRAND_POINTS = 8
local function strandTable(text)
local rows = {}
for line in string.gmatch(text, "[^\n]+") do
local n = string.Explode(" ", string.Trim(line))
if #n == STRAND_POINTS * 3 then
local row = {}
for k = 1, STRAND_POINTS do row[k] = Vector(tonumber(n[k * 3 - 2]), tonumber(n[k * 3 - 1]), tonumber(n[k * 3])) end
rows[#rows + 1] = row
end
end
return rows
end
WRAP.bandage_debout.arm = "ValveBiped.Bip01_L_Forearm"
WRAP.bandage_debout.strand = strandTable([[
        7.58 .1 1.99 9.88 .1 1.83 7.84 .09 2.07 9.87 .09 1.94 8.12 .08 2.61 9.98 .11 2.82 6.15 -.86 .76 3.85 -.86 .76
        7.58 .1 1.99 9.88 .1 1.83 7.74 .04 2.01 9.79 .03 1.86 7.88 -.03 2.46 9.76 -.04 2.62 6.15 -.89 .57 3.85 -.89 .57
        7.58 .1 1.99 9.88 .1 1.83 7.67 .19 2.03 9.72 .17 1.86 7.69 .34 2.51 9.6 .33 2.63 6.15 -.87 .67 3.85 -.87 .67
        7.58 .1 1.99 9.88 .1 1.83 7.63 .52 2.04 9.69 .51 1.86 7.6 1.18 2.55 9.52 1.17 2.63 6.15 -.87 .88 3.85 -.87 .88
        7.58 .1 1.99 9.88 .1 1.83 7.62 .91 1.96 9.69 .92 1.76 7.57 2.15 2.34 9.51 2.19 2.37 6.15 -.9 1.02 3.85 -.9 1.02
        7.58 .1 1.99 9.88 .1 1.83 7.62 1.28 1.71 9.69 1.31 1.48 7.57 3.08 1.71 9.52 3.18 1.67 6.15 -.95 1.16 3.85 -.95 1.16
        7.56 .59 1.86 9.86 .58 1.84 7.6 1.79 1.22 9.68 1.79 1.05 7.55 3.73 .64 9.53 3.82 .58 6.15 -1.03 1.3 3.85 -1.03 1.3
        7.53 1.21 1.65 9.83 1.12 1.53 7.58 2.2 .62 9.66 2.07 .38 7.54 3.93 -.59 9.52 3.93 -.76 6.15 -1.23 1.49 3.85 -1.23 1.49
        7.51 1.73 1.22 9.81 1.54 1.08 7.56 2.36 -.09 9.65 2.1 -.32 7.53 3.64 -1.8 9.52 3.53 -2.01 6.15 -1.61 1.63 3.85 -1.61 1.63
        7.48 2.14 .66 9.78 1.79 .56 7.54 2.33 -.77 9.63 1.9 -.95 7.53 3 -2.78 9.52 2.74 -3 6.15 -2.14 1.53 3.85 -2.14 1.53
        7.45 2.29 -.09 9.75 1.99 -.07 7.52 2.52 -1.8 9.61 1.62 -1.49 7.51 2.07 -3.52 9.5 1.78 -3.63 6.15 -2.52 1.09 3.85 -2.52 1.09
        7.42 2.56 -1.08 9.72 2.19 -.92 7.49 1.87 -2.27 9.58 1.41 -2.02 7.47 1.13 -4.13 9.47 .86 -3.94 6.15 -2.55 .56 3.85 -2.55 .56
        7.39 2.27 -2.23 9.7 1.89 -1.85 7.48 1.24 -3 9.56 .87 -2.49 7.5 -.01 -4.47 9.47 -.16 -3.94 6.15 -2.37 .21 3.85 -2.37 .21
        7.38 1.51 -2.4 9.68 1.29 -2.05 7.47 .32 -2.91 9.55 .12 -2.38 7.51 -1.24 -4.03 9.48 -1.27 -3.48 6.15 -2.16 .04 3.85 -2.16 .04
        7.35 .68 -2.56 9.65 .6 -2.26 7.46 -.56 -2.69 9.54 -.6 -2.17 7.51 -2.3 -3.27 9.49 -2.21 -2.72 6.15 -1.93 -.06 3.85 -1.93 -.06
        7.32 -.44 -2.7 9.62 -.38 -2.35 7.43 -1.59 -2.45 9.51 -1.37 -1.79 7.48 -3.18 -2.18 9.47 -2.97 -1.65 6.15 -1.61 -.07 3.85 -1.61 -.07
        7.27 -2.06 -2.21 9.57 -1.73 -1.86 7.34 -2.58 -1.41 9.43 -2.23 -1 7.33 -3.66 -.53 9.33 -3.45 -.23 6.15 -1.27 .05 3.85 -1.27 .05
        7.23 -2.73 -.82 9.53 -2.33 -.71 7.27 -2.67 .17 9.34 -2.31 .29 7.21 -3.02 1.53 9.15 -2.95 1.58 6.15 -1.02 .28 3.85 -1.02 .28
        7.18 -2.27 .82 9.48 -1.98 .71 7.21 -1.65 1.7 9.28 -1.37 1.56 7.15 -1.12 3.15 9.08 -1.12 3.08 6.15 -.87 .63 3.85 -.87 .63
        7.13 -1.19 1.92 9.43 -1.02 1.65 7.16 .01 2.33 9.23 .14 2.01 7.11 1.57 3.31 9.06 1.5 3.16 6.15 -.89 1.01 3.85 -.89 1.01
        7.08 .13 2.09 9.38 .12 1.94 7.12 1.53 1.73 9.2 1.46 1.49 7.08 3.65 1.61 9.05 3.52 1.52 6.15 -1.06 1.33 3.85 -1.06 1.33
        7.03 1.31 1.78 9.33 1.2 1.63 7.09 2.38 .68 9.17 2.17 .45 7.06 4.21 -.64 9.05 4.04 -.74 6.15 -1.35 1.55 3.85 -1.35 1.55
        6.99 2.16 1.07 9.29 1.86 .93 7.06 2.61 -.43 9.15 2.22 -.62 7.05 3.67 -2.5 9.05 3.38 -2.62 6.15 -1.84 1.63 3.85 -1.84 1.63
        6.96 2.45 .17 9.26 2.11 .15 7.04 2.5 -1.52 9.13 1.9 -1.51 7.04 2.53 -3.73 9.04 2.17 -3.82 6.15 -2.38 1.33 3.85 -2.38 1.33
        6.93 2.65 -.86 9.23 2.29 -.74 7 1.95 -2.3 9.09 1.5 -2.11 7 1.28 -4.59 9 .98 -4.37 6.15 -2.58 .78 3.85 -2.58 .78
        6.9 2.62 -2.1 9.2 2.29 -1.84 6.99 1.46 -3.19 9.07 1.11 -2.77 7.01 .06 -5.07 8.99 -.12 -4.6 6.15 -2.44 .32 3.85 -2.44 .32
        6.89 1.93 -2.38 9.19 1.79 -2.21 6.99 .56 -3.2 9.06 .39 -2.81 7.02 -1.23 -4.74 8.99 -1.27 -4.26 6.15 -2.27 .12 3.85 -2.27 .12
        6.87 1.23 -2.52 9.17 1.15 -2.36 6.97 -.23 -3.01 9.05 -.31 -2.6 7.02 -2.23 -4.09 8.99 -2.2 -3.6 6.15 -2.1 .01 3.85 -2.1 .01
        6.85 .55 -2.65 9.15 .51 -2.46 6.96 -.88 -2.76 9.04 -.89 -2.32 7.01 -2.94 -3.31 8.99 -2.84 -2.8 6.15 -1.93 -.05 3.85 -1.93 -.05
        6.83 -.19 -2.77 9.13 -.17 -2.48 6.94 -1.47 -2.5 9.03 -1.38 -2 7 -3.42 -2.5 8.99 -3.24 -1.97 6.15 -1.75 -.08 3.85 -1.75 -.08
        6.8 -1.01 -2.69 9.1 -.89 -2.39 6.92 -2.04 -2.12 9.01 -1.83 -1.63 6.98 -3.74 -1.64 8.97 -3.47 -1.13 6.15 -1.56 -.07 3.85 -1.56 -.07
        6.78 -1.88 -2.41 9.08 -1.64 -2.1 6.86 -2.58 -1.61 8.96 -2.27 -1.19 6.88 -3.87 -.71 8.88 -3.64 -.35 6.15 -1.37 -.01 3.85 -1.37 -.01
        6.76 -2.37 -1.78 9.06 -2.13 -1.6 6.83 -2.78 -.88 8.91 -2.48 -.61 6.81 -3.72 .23 8.81 -3.56 .47 6.15 -1.26 .06 3.85 -1.26 .06
        6.74 -2.72 -1.25 9.04 -2.33 -1.07 6.79 -2.89 -.27 8.88 -2.52 -.04 6.76 -3.5 1.04 8.74 -3.37 1.23 6.15 -1.15 .14 3.85 -1.15 .14
        6.72 -2.88 -.55 9.02 -2.47 -.47 6.77 -2.9 .42 8.84 -2.58 .53 6.72 -3.21 1.82 8.68 -3.2 1.95 6.15 -1.05 .24 3.85 -1.05 .24
        6.71 -2.9 -.1 9.01 -2.47 -.09 6.75 -2.87 .91 8.82 -2.61 .98 6.7 -2.99 2.42 8.65 -3.08 2.57 6.15 -1.02 .29 3.85 -1.02 .29
        6.7 -2.9 .12 9 -2.46 .1 6.75 -2.85 1.26 8.81 -2.61 1.33 6.7 -2.87 3 8.64 -2.99 3.18 6.15 -1.01 .29 3.85 -1.01 .29
        6.7 -2.83 .24 9 -2.44 .21 6.75 -2.72 1.59 8.81 -2.51 1.66 6.7 -2.63 3.64 8.64 -2.76 3.84 6.15 -1 .31 3.85 -1 .31
        6.7 -2.83 .29 9 -2.43 .25 6.75 -2.65 1.81 8.81 -2.43 1.87 6.7 -2.47 4.1 8.65 -2.57 4.3 6.15 -1 .31 3.85 -1 .31
        6.7 -2.82 .31 9 -2.42 .26 6.75 -2.63 1.89 8.82 -2.4 1.94 6.71 -2.43 4.27 8.66 -2.52 4.46 6.15 -1 .3 3.85 -1 .3
        6.7 -2.83 .29 9 -2.43 .25 6.75 -2.65 1.89 8.82 -2.41 1.94 6.71 -2.47 4.31 8.67 -2.54 4.49 6.15 -1.01 .29 3.85 -1.01 .29
        6.7 -2.83 .27 9 -2.44 .23 6.75 -2.67 1.87 8.83 -2.43 1.92 6.71 -2.51 4.29 8.68 -2.57 4.46 6.15 -1.02 .29 3.85 -1.02 .29
    ]])

WRAP.bandage_sol.arm = "ValveBiped.Bip01_R_UpperArm"
WRAP.bandage_sol.strand = strandTable([[
        5.17 2.76 1.04 7.37 2.76 1.04 5.18 3.3 -.2 7.38 3.3 -.2 5.21 4.02 -1.59 7.41 4.02 -1.59 3.26 -.91 -.29 3.79 -1.84 1.62
        5.2 2.85 .73 7.4 2.85 .73 5.22 3.26 -.56 7.42 3.26 -.56 5.24 3.81 -2 7.44 3.81 -2 3.31 -.85 -.27 3.87 -1.8 1.64
        5.24 2.92 .04 7.44 2.92 .04 5.25 3 -1.3 7.46 3 -1.3 5.27 3.2 -2.83 7.47 3.2 -2.83 3.46 -.76 -.26 4.05 -1.71 1.64
        5.28 2.79 -.86 7.47 2.79 -.86 5.29 2.39 -2.18 7.49 2.39 -2.18 5.31 2.05 -3.71 7.51 2.05 -3.71 3.7 -.68 -.29 4.31 -1.62 1.6
        5.31 2.41 -1.71 7.51 2.41 -1.71 5.33 1.49 -2.85 7.53 1.49 -2.85 5.35 .53 -4.2 7.55 .53 -4.2 3.96 -.66 -.37 4.62 -1.59 1.51
        5.35 1.74 -2.32 7.55 1.74 -2.32 5.37 .45 -3.12 7.57 .45 -3.12 5.38 -.95 -4.11 7.58 -.95 -4.11 4.18 -.71 -.49 4.88 -1.62 1.39
        5.38 1.17 -2.56 7.58 1.17 -2.56 5.4 -.25 -3.08 7.6 -.25 -3.08 5.42 -1.83 -3.78 7.62 -1.83 -3.78 4.29 -.77 -.58 5.02 -1.67 1.29
        5.42 1.01 -2.57 7.62 1.01 -2.57 5.44 -.43 -3.05 7.64 -.43 -3.05 5.46 -2.03 -3.68 7.66 -2.03 -3.68 4.3 -.79 -.6 5.06 -1.68 1.26
        5.46 1.38 -2.53 7.66 1.38 -2.53 5.47 -.01 -3.14 7.67 -.01 -3.14 5.49 -1.54 -3.92 7.69 -1.54 -3.92 4.21 -.75 -.56 5 -1.63 1.29
        5.5 2.01 -2.18 7.7 2.01 -2.18 5.51 .83 -3.09 7.71 .83 -3.09 5.53 -.43 -4.19 7.73 -.43 -4.19 4.02 -.69 -.46 4.85 -1.56 1.38
        5.53 2.56 -1.55 7.73 2.56 -1.55 5.55 1.81 -2.73 7.75 1.81 -2.73 5.57 1.04 -4.13 7.76 1.04 -4.13 3.76 -.68 -.34 4.61 -1.54 1.5
        5.57 2.95 -.63 7.77 2.95 -.63 5.58 2.7 -1.97 7.78 2.7 -1.97 5.6 2.53 -3.52 7.8 2.53 -3.52 3.48 -.75 -.24 4.35 -1.6 1.59
        5.61 3.06 .34 7.8 3.06 .34 5.62 3.26 -1.02 7.82 3.26 -1.02 5.64 3.59 -2.54 7.84 3.59 -2.54 3.25 -.87 -.18 4.14 -1.72 1.64
        5.64 2.93 .98 7.84 2.93 .98 5.66 3.42 -.29 7.86 3.42 -.29 5.67 4.08 -1.71 7.88 4.08 -1.71 3.12 -.97 -.16 4.02 -1.83 1.65
        5.68 2.92 1.05 7.88 2.92 1.05 5.69 3.43 -.23 7.89 3.43 -.23 5.71 4.12 -1.63 7.91 4.12 -1.63 3.1 -.98 -.15 4.02 -1.84 1.66
        5.71 3.04 .6 7.91 3.04 .6 5.73 3.35 -.74 7.93 3.35 -.74 5.75 3.82 -2.23 7.95 3.82 -2.23 3.19 -.9 -.15 4.12 -1.77 1.65
        5.75 3.07 -.29 7.95 3.07 -.29 5.77 2.98 -1.65 7.97 2.98 -1.65 5.78 2.99 -3.2 7.98 2.99 -3.2 3.38 -.78 -.17 4.32 -1.66 1.61
        5.79 2.78 -1.21 7.99 2.78 -1.21 5.8 2.2 -2.49 8 2.2 -2.49 5.82 1.64 -3.98 8.02 1.64 -3.98 3.64 -.68 -.25 4.59 -1.58 1.52
        5.82 2.25 -2.03 8.02 2.25 -2.03 5.84 1.21 -3.06 8.04 1.21 -3.06 5.86 .11 -4.29 8.06 .11 -4.29 3.89 -.67 -.37 4.85 -1.58 1.39
        5.86 1.48 -2.57 8.06 1.48 -2.57 5.88 .18 -3.27 8.08 .18 -3.27 5.89 -1.24 -4.16 8.1 -1.24 -4.16 4.09 -.71 -.49 5.05 -1.63 1.25
        5.9 .87 -2.71 8.1 .87 -2.71 5.91 -.49 -3.21 8.11 -.49 -3.21 5.93 -2 -3.87 8.13 -2 -3.87 4.18 -.75 -.57 5.15 -1.69 1.17
        5.93 .82 -2.71 8.13 .82 -2.71 5.95 -.54 -3.2 8.15 -.54 -3.2 5.97 -2.05 -3.84 8.17 -2.05 -3.84 4.19 -.75 -.56 5.16 -1.7 1.17
        5.97 1.48 -2.59 8.17 1.48 -2.59 5.99 .17 -3.3 8.19 .17 -3.3 6 -1.26 -4.18 8.2 -1.26 -4.18 4.1 -.7 -.47 5.05 -1.66 1.26
        6.01 2.3 -2.03 8.21 2.3 -2.03 6.02 1.25 -3.08 8.22 1.25 -3.08 6.04 .14 -4.35 8.24 .14 -4.35 3.9 -.65 -.33 4.84 -1.61 1.4
        6.04 2.87 -1.23 8.24 2.87 -1.23 6.06 2.29 -2.52 8.26 2.29 -2.52 6.08 1.75 -4.02 8.28 1.75 -4.02 3.64 -.66 -.2 4.57 -1.64 1.54
        6.08 3.22 -.28 8.28 3.22 -.28 6.1 3.12 -1.63 8.3 3.12 -1.63 6.11 3.12 -3.18 8.31 3.12 -3.18 3.39 -.76 -.12 4.3 -1.74 1.63
        6.12 3.21 .65 8.32 3.21 .65 6.13 3.5 -.69 8.33 3.5 -.69 6.15 3.94 -2.2 8.35 3.94 -2.2 3.21 -.87 -.09 4.09 -1.87 1.66
        6.15 3.09 1.13 8.35 3.09 1.13 6.17 3.59 -.17 8.37 3.59 -.17 6.19 4.25 -1.6 8.39 4.25 -1.6 3.13 -.94 -.09 3.99 -1.96 1.66
        6.19 3.12 1.05 8.39 3.12 1.05 6.21 3.58 -.26 8.41 3.58 -.26 6.22 4.21 -1.7 8.42 4.21 -1.7 3.15 -.92 -.09 3.98 -1.96 1.66
        6.23 3.26 .43 8.43 3.26 .43 6.24 3.46 -.94 8.44 3.46 -.94 6.26 3.79 -2.49 8.46 3.79 -2.49 3.28 -.82 -.09 4.09 -1.87 1.66
        6.26 3.19 -.59 8.46 3.19 -.59 6.28 2.94 -1.98 8.48 2.94 -1.98 6.3 2.77 -3.58 8.5 2.77 -3.58 3.51 -.69 -.12 4.31 -1.76 1.63
        6.3 2.73 -1.64 8.5 2.73 -1.64 6.32 1.95 -2.85 8.52 1.95 -2.85 6.33 1.17 -4.29 8.53 1.17 -4.29 3.8 -.62 -.19 4.59 -1.71 1.55
        6.34 2.03 -2.33 8.54 2.03 -2.33 6.35 .85 -3.25 8.55 .85 -3.25 6.37 -.41 -4.37 8.57 -.41 -4.37 4.06 -.62 -.3 4.84 -1.72 1.43
        6.37 1.21 -2.72 8.57 1.21 -2.72 6.39 -.14 -3.33 8.59 -.14 -3.33 6.41 -1.61 -4.11 8.61 -1.61 -4.11 4.22 -.67 -.41 5.01 -1.77 1.33
        6.41 .81 -2.82 8.61 .81 -2.82 6.43 -.58 -3.28 8.63 -.58 -3.28 6.44 -2.13 -3.91 8.64 -2.13 -3.91 4.29 -.7 -.46 5.08 -1.8 1.27
        6.45 .98 -2.79 8.65 .98 -2.79 6.46 -.39 -3.32 8.66 -.39 -3.32 6.48 -1.91 -4.01 8.68 -1.91 -4.01 4.25 -.69 -.44 5.05 -1.78 1.29
        6.48 1.7 -2.57 8.68 1.7 -2.57 6.5 .42 -3.35 8.7 .42 -3.35 6.52 -.97 -4.32 8.72 -.97 -4.32 4.11 -.64 -.35 4.93 -1.73 1.38
        6.52 2.54 -1.92 8.72 2.54 -1.92 6.54 1.56 -3.07 8.74 1.56 -3.07 6.55 .54 -4.43 8.75 .54 -4.43 3.87 -.62 -.23 4.71 -1.68 1.5
        6.56 3.24 -1.08 8.76 3.24 -1.08 6.57 2.72 -2.43 8.77 2.72 -2.43 6.59 2.25 -4 8.79 2.25 -4 3.58 -.67 -.14 4.43 -1.72 1.6
        6.59 3.47 -.02 8.79 3.47 -.02 6.61 3.43 -1.42 8.81 3.43 -1.42 6.63 3.51 -3 8.83 3.51 -3 3.32 -.8 -.1 4.19 -1.81 1.65
        6.63 3.42 .71 8.83 3.42 .71 6.64 3.7 -.64 8.85 3.7 -.64 6.66 4.14 -2.14 8.86 4.14 -2.14 3.16 -.92 -.09 4.05 -1.89 1.66
        6.67 3.36 .98 8.87 3.36 .98 6.68 3.77 -.33 8.88 3.77 -.33 6.69 4.34 -1.78 8.89 4.34 -1.78 3.09 -.98 -.1 4.01 -1.92 1.66
    ]])

WRAP.bandage_sol_gauche.arm = "ValveBiped.Bip01_L_UpperArm"
WRAP.bandage_sol_gauche.strand = strandTable([[
        5.17 2.87 .79 7.37 2.87 .79 5.18 2.49 2.15 7.38 2.49 2.15 5.21 2.15 3.72 7.41 2.15 3.72 3.19 -.86 -.06 4.03 -2.14 -1.64
        5.2 2.79 1.08 7.4 2.79 1.08 5.22 2.25 2.38 7.42 2.25 2.38 5.23 1.74 3.9 7.43 1.74 3.9 3.27 -.8 -.08 4.1 -2.1 -1.65
        5.24 2.49 1.66 7.44 2.49 1.66 5.25 1.65 2.8 7.45 1.65 2.8 5.27 .77 4.16 7.47 .77 4.16 3.44 -.69 -.09 4.26 -2.02 -1.64
        5.27 1.87 2.26 7.47 1.87 2.26 5.29 .66 3.09 7.49 .66 3.09 5.31 -.66 4.12 7.51 -.66 4.12 3.7 -.6 -.05 4.52 -1.94 -1.59
        5.31 .82 2.57 7.51 .82 2.57 5.33 -.62 2.97 7.53 -.62 2.97 5.34 -2.22 3.51 7.54 -2.22 3.51 3.99 -.56 .06 4.8 -1.92 -1.47
        5.35 -.35 2.39 7.55 -.35 2.39 5.36 -1.78 2.37 7.56 -1.78 2.37 5.38 -3.41 2.43 7.58 -3.41 2.43 4.22 -.59 .2 5.03 -1.96 -1.32
        5.38 -1.04 2.04 7.58 -1.04 2.04 5.4 -2.36 1.79 7.6 -2.36 1.79 5.42 -3.9 1.58 7.62 -3.9 1.58 4.34 -.64 .31 5.15 -2.02 -1.21
        5.42 -1.16 1.97 7.62 -1.16 1.97 5.44 -2.47 1.66 7.64 -2.47 1.66 5.45 -4 1.38 7.65 -4 1.38 4.36 -.65 .33 5.18 -2.03 -1.18
        5.46 -.84 2.17 7.66 -.84 2.17 5.47 -2.19 2 7.67 -2.19 2 5.49 -3.77 1.88 7.69 -3.77 1.88 4.3 -.62 .26 5.12 -2 -1.24
        5.49 .05 2.57 7.69 .05 2.57 5.51 -1.38 2.67 7.71 -1.38 2.67 5.53 -3.01 2.87 7.73 -3.01 2.87 4.14 -.57 .13 4.97 -1.96 -1.36
        5.53 1.23 2.6 7.73 1.23 2.6 5.55 -.16 3.12 7.75 -.16 3.12 5.56 -1.71 3.81 7.76 -1.71 3.81 3.9 -.56 -.02 4.73 -1.95 -1.51
        5.57 2.13 2.14 7.77 2.13 2.14 5.58 1.03 3.1 7.78 1.03 3.1 5.6 -.16 4.26 7.8 -.16 4.26 3.62 -.62 -.12 4.46 -2.01 -1.61
        5.6 2.68 1.46 7.8 2.68 1.46 5.62 1.96 2.7 7.82 1.96 2.71 5.64 1.24 4.17 7.84 1.24 4.17 3.38 -.73 -.16 4.23 -2.11 -1.64
        5.64 2.93 .92 7.84 2.93 .92 5.66 2.5 2.27 7.86 2.5 2.27 5.67 2.11 3.84 7.87 2.11 3.84 3.24 -.82 -.16 4.09 -2.2 -1.64
        5.68 2.95 .87 7.88 2.95 .87 5.69 2.55 2.23 7.89 2.55 2.23 5.71 2.19 3.81 7.91 2.19 3.81 3.22 -.83 -.16 4.08 -2.21 -1.63
        5.71 2.81 1.27 7.91 2.81 1.27 5.73 2.19 2.56 7.93 2.19 2.56 5.75 1.59 4.07 7.95 1.59 4.08 3.32 -.76 -.16 4.18 -2.14 -1.64
        5.75 2.39 1.91 7.95 2.39 1.91 5.77 1.4 2.99 7.97 1.4 2.99 5.78 .37 4.29 7.98 .37 4.29 3.53 -.65 -.15 4.38 -2.04 -1.62
        5.79 1.51 2.57 7.99 1.51 2.57 5.8 .21 3.24 8 .21 3.24 5.82 -1.2 4.09 8.02 -1.2 4.09 3.79 -.57 -.07 4.65 -1.96 -1.54
        5.82 .18 2.65 8.02 .18 2.65 5.84 -1.18 2.9 8.04 -1.18 2.91 5.86 -2.72 3.28 8.06 -2.72 3.28 4.05 -.56 .07 4.91 -1.95 -1.41
        5.86 -.7 2.39 8.06 -.7 2.39 5.88 -2.07 2.29 8.08 -2.07 2.29 5.89 -3.66 2.26 8.09 -3.66 2.26 4.24 -.6 .21 5.09 -1.98 -1.26
        5.9 -1.33 2.29 8.1 -1.33 2.29 5.91 -2.61 1.93 8.11 -2.61 1.93 5.93 -4.1 1.59 8.13 -4.1 1.59 4.33 -.64 .31 5.19 -2.02 -1.17
        5.93 -1.38 2.29 8.13 -1.38 2.29 5.95 -2.64 1.9 8.15 -2.64 1.9 5.97 -4.13 1.55 8.17 -4.13 1.55 4.33 -.64 .32 5.19 -2.02 -1.16
        5.97 -.74 2.4 8.17 -.74 2.4 5.99 -2.12 2.28 8.19 -2.12 2.28 6 -3.72 2.23 8.2 -3.72 2.23 4.23 -.6 .23 5.1 -1.97 -1.26
        6.01 .19 2.68 8.21 .19 2.68 6.02 -1.2 2.94 8.22 -1.2 2.94 6.04 -2.76 3.32 8.24 -2.76 3.32 4.03 -.56 .08 4.91 -1.93 -1.41
        6.04 1.51 2.62 8.24 1.51 2.62 6.06 .21 3.29 8.26 .21 3.29 6.08 -1.21 4.15 8.28 -1.21 4.15 3.77 -.58 -.06 4.65 -1.94 -1.54
        6.08 2.42 1.96 8.28 2.42 1.97 6.1 1.43 3.04 8.3 1.43 3.04 6.11 .38 4.34 8.31 .38 4.34 3.5 -.67 -.14 4.38 -2.02 -1.62
        6.12 2.87 1.35 8.32 2.87 1.35 6.13 2.23 2.64 8.33 2.23 2.64 6.15 1.6 4.15 8.35 1.6 4.15 3.3 -.78 -.16 4.19 -2.13 -1.64
        6.15 3.07 .98 8.35 3.07 .98 6.17 2.62 2.34 8.37 2.62 2.34 6.19 2.21 3.92 8.39 2.21 3.92 3.2 -.85 -.15 4.1 -2.2 -1.64
        6.19 3.04 1.05 8.39 3.04 1.05 6.21 2.56 2.39 8.41 2.56 2.4 6.22 2.12 3.96 8.42 2.12 3.96 3.21 -.84 -.16 4.11 -2.19 -1.64
        6.23 2.79 1.51 8.43 2.79 1.51 6.24 2.06 2.77 8.44 2.06 2.77 6.26 1.33 4.26 8.46 1.33 4.26 3.33 -.75 -.17 4.24 -2.11 -1.64
        6.26 2.22 2.19 8.46 2.22 2.19 6.28 1.09 3.2 8.48 1.09 3.2 6.3 -.11 4.42 8.5 -.11 4.42 3.56 -.64 -.13 4.47 -2 -1.6
        6.3 1 2.78 8.5 1 2.78 6.32 -.35 3.3 8.52 -.35 3.3 6.33 -1.85 3.98 8.53 -1.85 3.98 3.84 -.57 -.03 4.75 -1.93 -1.5
        6.34 -.18 2.66 8.54 -.18 2.66 6.35 -1.58 2.76 8.55 -1.58 2.76 6.37 -3.18 2.97 8.57 -3.18 2.97 4.07 -.57 .11 4.99 -1.93 -1.35
        6.37 -1.02 2.41 8.57 -1.02 2.41 6.39 -2.37 2.18 8.59 -2.37 2.18 6.4 -3.93 2.01 8.6 -3.93 2.01 4.22 -.6 .24 5.14 -1.97 -1.21
        6.41 -1.44 2.35 8.61 -1.44 2.35 6.43 -2.72 1.95 8.63 -2.72 1.95 6.44 -4.21 1.57 8.64 -4.21 1.57 4.28 -.63 .31 5.2 -2 -1.15
        6.45 -1.25 2.38 8.65 -1.25 2.38 6.46 -2.57 2.06 8.66 -2.57 2.06 6.48 -4.1 1.78 8.68 -4.1 1.78 4.25 -.62 .28 5.18 -1.98 -1.18
        6.48 -.54 2.58 8.68 -.54 2.58 6.5 -1.94 2.54 8.7 -1.94 2.54 6.52 -3.55 2.58 8.72 -3.55 2.58 4.13 -.58 .18 5.07 -1.93 -1.29
        6.52 .53 2.86 8.72 .53 2.86 6.54 -.87 3.21 8.74 -.87 3.22 6.55 -2.44 3.71 8.75 -2.44 3.71 3.91 -.56 .03 4.86 -1.9 -1.44
        6.56 1.9 2.5 8.76 1.9 2.5 6.57 .63 3.35 8.77 .63 3.35 6.59 -.74 4.4 8.79 -.74 4.4 3.63 -.62 -.09 4.59 -1.93 -1.57
        6.59 2.72 1.89 8.79 2.72 1.89 6.61 1.81 3.05 8.81 1.81 3.05 6.63 .86 4.43 8.83 .86 4.43 3.38 -.73 -.14 4.35 -2.02 -1.63
        6.63 3.14 1.36 8.83 3.14 1.36 6.64 2.51 2.66 8.84 2.51 2.67 6.66 1.9 4.18 8.86 1.9 4.18 3.21 -.84 -.14 4.2 -2.1 -1.64
        6.67 3.26 1.08 8.87 3.26 1.08 6.68 2.76 2.44 8.88 2.76 2.44 6.69 2.29 4.02 8.89 2.29 4.02 3.14 -.89 -.12 4.15 -2.12 -1.64
    ]])

WRAP.soi.arm = "ValveBiped.Bip01_L_Forearm"
WRAP.soi.strand = strandTable([[
        7.58 .1 1.99 9.88 .1 1.83 7.84 .1 2.33 9.94 .08 2.07 8.13 .1 3.1 10.14 .09 2.88 3.41 -.87 -.75 3.1 -2.82 .42
        7.58 .1 1.99 9.88 .1 1.83 7.76 .1 2.3 9.85 .09 2.04 7.92 .12 3.01 9.93 .11 2.8 3.41 -.86 -.73 3.11 -2.81 .45
        7.58 .1 1.99 9.88 .1 1.83 7.69 .2 2.3 9.79 .18 2.04 7.76 .35 3 9.76 .34 2.79 3.46 -.82 -.71 3.1 -2.72 .54
        7.58 .1 1.99 9.88 .1 1.83 7.67 .53 2.31 9.77 .52 2.06 7.71 1.18 3.03 9.71 1.17 2.83 3.63 -.78 -.8 3.14 -2.35 .81
        7.58 .1 1.99 9.88 .1 1.83 7.68 .93 2.22 9.78 .92 1.97 7.73 2.19 2.79 9.74 2.18 2.59 3.88 -1.04 -1.25 3.47 -1.47 .97
        7.58 .1 1.99 9.88 .1 1.83 7.76 1.31 1.95 9.86 1.3 1.7 7.93 3.14 2.12 9.93 3.13 1.93 4.09 -1.53 -1.56 3.48 -.97 .59
        7.56 .59 1.86 9.86 .58 1.84 7.98 1.88 1.44 10.07 1.83 1.29 8.5 3.88 1.01 10.51 3.84 .88 3.95 -1.94 -1.63 3.74 -.7 .3
        7.53 1.21 1.65 9.83 1.12 1.53 8.45 2.34 .8 10.54 2.19 .61 9.71 4.15 -.29 11.72 4.04 -.44 4.03 -2.5 -1.54 4.26 -.58 -.3
        7.5 1.74 1.21 9.8 1.54 1.08 9.05 2.54 .05 11.14 2.29 -.12 11.25 3.91 -1.57 13.26 3.73 -1.7 4.51 -2.95 -1.19 4.69 -.74 -.58
        7.48 2.14 .66 9.78 1.79 .55 9.43 2.53 -.73 11.52 2.16 -.84 12.23 3.33 -2.73 14.24 3.07 -2.81 4.93 -3.13 -.52 4.97 -.86 -.18
        7.45 2.29 -.09 9.75 1.99 -.07 9.28 2.25 -1.44 11.37 1.91 -1.42 11.9 2.41 -3.47 13.91 2.17 -3.46 4.59 -3.29 .18 4.91 -1.04 .49
        7.42 2.56 -1.07 9.72 2.19 -.92 8.79 2.05 -2.3 10.89 1.68 -2.15 10.73 1.48 -4.23 12.74 1.23 -4.12 3.6 -3.22 .38 4.48 -1.16 .9
        7.39 2.25 -2.24 9.7 1.87 -1.86 8.21 1.41 -3.1 10.31 1.06 -2.74 9.34 .31 -4.53 11.34 .09 -4.3 2.9 -2.74 .08 4.18 -.97 .79
        7.38 1.49 -2.4 9.68 1.27 -2.06 7.79 .47 -3.04 9.88 .25 -2.69 8.29 -.96 -4.16 10.29 -1.1 -3.93 2.73 -2.29 -.54 4.07 -.92 .74
        7.35 .69 -2.56 9.65 .61 -2.26 7.52 -.46 -2.86 9.62 -.54 -2.54 7.67 -2.12 -3.49 9.67 -2.18 -3.27 3.02 -1.91 -1.14 3.71 -1.23 .95
        7.32 -.48 -2.7 9.62 -.41 -2.35 7.42 -1.54 -2.51 9.51 -1.47 -2.15 7.46 -3.16 -2.41 9.47 -3.12 -2.17 3.55 -1.2 -1.26 3.12 -2.01 .85
        7.27 -2.05 -2.22 9.57 -1.72 -1.87 7.36 -2.75 -1.6 9.45 -2.44 -1.26 7.38 -3.94 -.8 9.38 -3.75 -.59 3.72 -.73 -.76 3 -2.42 .62
        7.23 -2.75 -.78 9.53 -2.35 -.66 7.31 -2.97 .12 9.4 -2.58 .23 7.32 -3.5 1.42 9.33 -3.25 1.49 3.56 -.72 -.58 3.06 -2.68 .52
        7.18 -2.28 .81 9.48 -1.98 .7 7.26 -1.97 1.79 9.36 -1.66 1.68 7.28 -1.67 3.32 9.28 -1.46 3.25 3.46 -.78 -.6 3.09 -2.79 .45
        7.12 -1.17 1.93 9.43 -1 1.66 7.21 -.18 2.56 9.3 -.01 2.28 7.23 1.21 3.66 9.24 1.32 3.48 3.66 -.78 -.81 3.21 -2.25 .9
        7.08 .14 2.09 9.38 .13 1.94 7.31 1.5 2.02 9.4 1.49 1.82 7.54 3.56 2.08 9.55 3.55 1.93 4.07 -1.63 -1.59 3.54 -.9 .53
        7.03 1.33 1.77 9.33 1.22 1.62 7.95 2.48 .94 10.05 2.34 .75 9.23 4.29 -.19 11.23 4.2 -.32 4.05 -2.5 -1.55 4.28 -.58 -.3
        6.99 2.18 1.05 9.29 1.88 .91 8.76 2.81 -.24 10.85 2.5 -.39 11.29 3.89 -2.12 13.3 3.7 -2.21 4.77 -3.12 -.81 4.87 -.83 -.54
        6.96 2.45 .17 9.26 2.1 .15 8.86 2.57 -1.34 10.95 2.23 -1.36 11.59 2.9 -3.59 13.59 2.69 -3.61 4.76 -3.22 .18 4.96 -.93 .21
        6.93 2.65 -.86 9.23 2.29 -.74 8.34 2.21 -2.35 10.44 1.87 -2.24 10.35 1.69 -4.64 12.36 1.48 -4.57 3.73 -3.2 .5 4.56 -1.07 .79
        6.9 2.62 -2.13 9.2 2.35 -1.92 7.76 1.72 -3.3 9.85 1.46 -3.09 8.93 .47 -5.13 10.94 .32 -5.01 2.95 -2.77 .19 4.21 -.92 .74
        6.89 1.93 -2.38 9.19 1.8 -2.21 7.33 .77 -3.36 9.43 .62 -3.17 7.89 -.89 -4.93 9.9 -.99 -4.82 2.72 -2.36 -.38 4.12 -.91 .73
        6.87 1.23 -2.52 9.17 1.15 -2.36 7.11 -.06 -3.2 9.2 -.16 -3.01 7.36 -1.95 -4.34 9.36 -2.01 -4.22 2.85 -2.05 -.91 3.93 -1.04 .86
        6.85 .55 -2.65 9.15 .51 -2.46 6.99 -.79 -2.99 9.08 -.83 -2.77 7.08 -2.76 -3.61 9.09 -2.79 -3.48 3.16 -1.77 -1.26 3.48 -1.51 1
        6.83 -.19 -2.77 9.13 -.17 -2.48 6.93 -1.45 -2.75 9.02 -1.43 -2.46 6.97 -3.36 -2.83 8.98 -3.34 -2.66 3.5 -1.32 -1.31 3.13 -1.98 .86
        6.8 -1.01 -2.69 9.1 -.89 -2.39 6.89 -2.11 -2.36 8.99 -2 -2.07 6.92 -3.81 -1.96 8.93 -3.74 -1.79 3.67 -.96 -1.09 3.02 -2.23 .71
        6.78 -1.87 -2.41 9.08 -1.64 -2.11 6.87 -2.75 -1.83 8.96 -2.54 -1.55 6.89 -4.13 -1.03 8.89 -4.01 -.87 3.72 -.76 -.82 3.01 -2.38 .66
        6.76 -2.37 -1.79 9.06 -2.13 -1.61 6.84 -3.04 -1.06 8.94 -2.81 -.88 6.86 -4.13 -.02 8.87 -4 .08 3.68 -.73 -.72 3.03 -2.48 .62
        6.74 -2.72 -1.25 9.04 -2.33 -1.07 6.83 -3.17 -.37 8.92 -2.83 -.22 6.84 -3.96 .89 8.85 -3.77 .98 3.6 -.74 -.66 3.07 -2.57 .62
        6.72 -2.88 -.58 9.02 -2.46 -.5 6.81 -3.13 .38 8.9 -2.77 .45 6.82 -3.62 1.79 8.83 -3.42 1.83 3.54 -.74 -.59 3.09 -2.67 .57
        6.71 -2.9 -.15 9.01 -2.47 -.13 6.8 -3.01 .9 8.89 -2.64 .92 6.81 -3.29 2.48 8.82 -3.09 2.49 3.51 -.74 -.56 3.08 -2.75 .47
        6.7 -2.9 .11 9 -2.46 .09 6.79 -2.92 1.31 8.88 -2.54 1.29 6.81 -3.04 3.12 8.81 -2.84 3.11 3.48 -.76 -.58 3.07 -2.8 .4
        6.7 -2.84 .23 9 -2.44 .2 6.79 -2.79 1.61 8.88 -2.44 1.58 6.81 -2.81 3.7 8.81 -2.62 3.68 3.46 -.79 -.63 3.06 -2.82 .36
        6.7 -2.83 .29 9 -2.43 .25 6.79 -2.71 1.85 8.88 -2.36 1.81 6.81 -2.62 4.2 8.81 -2.44 4.18 3.45 -.81 -.68 3.06 -2.84 .34
        6.7 -2.83 .29 9 -2.43 .25 6.79 -2.7 1.9 8.88 -2.36 1.86 6.81 -2.6 4.31 8.81 -2.42 4.29 3.45 -.82 -.69 3.06 -2.84 .33
        6.7 -2.83 .28 9 -2.43 .24 6.79 -2.71 1.91 8.88 -2.37 1.87 6.8 -2.62 4.35 8.81 -2.44 4.33 3.45 -.82 -.7 3.06 -2.84 .33
        6.7 -2.83 .27 9 -2.44 .23 6.79 -2.72 1.91 8.88 -2.38 1.88 6.8 -2.64 4.38 8.81 -2.47 4.37 3.45 -.82 -.7 3.06 -2.85 .32
    ]])
WRAP.soi_sol.arm = WRAP.soi.arm
local VIEW_STRAND = strandTable([[
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.21 -1.24 1.93 8.3 -1.16 1.84 6.21 -1.19 2.39 8.21 -1.15 2.34 .34 .79 .6 2.23 -.2 1.45
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.21 -1.24 1.93 8.3 -1.16 1.84 6.21 -1.19 2.39 8.21 -1.15 2.34 .34 .79 .6 2.23 -.2 1.45
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.22 -1.47 1.93 8.31 -1.4 1.83 6.23 -1.78 2.38 8.24 -1.74 2.33 -.59 -.32 .62 .71 -1.94 1.61
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.18 -1.34 2.15 8.28 -1.27 2.06 6.15 -1.44 2.95 8.16 -1.41 2.9 -.53 -.07 .66 .54 -2.03 1.19
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.18 -1.27 2.3 8.27 -1.2 2.2 6.14 -1.28 3.3 8.15 -1.24 3.25 -.52 -.09 .57 .66 -2.05 .77
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.21 -1.22 2.36 8.3 -1.15 2.27 6.21 -1.14 3.46 8.22 -1.11 3.41 -.45 -.11 .37 .83 -2.02 .56
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.27 -1.12 2.35 8.36 -1.05 2.26 6.37 -.89 3.44 8.37 -.86 3.39 -.36 -.1 .22 .89 -2 .52
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.36 -.98 2.3 8.46 -.91 2.21 6.6 -.54 3.31 8.6 -.5 3.26 -.3 -.06 .15 .86 -2.01 .53
        6.13 -1.31 1.67 8.43 -1.26 1.61 6.48 -.81 2.22 8.57 -.74 2.13 6.88 -.12 3.12 8.89 -.08 3.08 -.29 -.02 .17 .79 -2.01 .54
        6.16 -.83 1.98 8.46 -.8 1.9 6.62 -.26 2.36 8.71 -.22 2.25 7.19 .55 3.01 9.2 .57 2.95 -.36 .01 .3 .69 -2.02 .59
        6.18 -.31 2.09 8.48 -.3 1.98 6.73 .32 2.32 8.83 .34 2.19 7.45 1.26 2.75 9.46 1.27 2.68 -.46 .02 .53 .6 -2.02 .64
        6.2 .18 2.19 8.5 .17 2.05 6.81 .89 2.27 8.9 .88 2.1 7.6 1.96 2.45 9.61 1.96 2.36 -.53 .01 .82 .54 -2.02 .71
        6.22 .57 2.24 8.52 .52 2.04 6.82 1.35 2.17 8.92 1.3 1.97 7.62 2.54 2.14 9.62 2.52 2.03 -.54 -.01 1.12 .51 -2.02 .74
        6.23 .84 2.25 8.53 .75 2 6.78 1.68 2.05 8.88 1.59 1.82 7.5 2.96 1.85 9.51 2.92 1.73 -.5 -.03 1.39 .47 -2 .72
        6.24 1.02 2.2 8.54 .9 1.94 6.71 1.89 1.92 8.8 1.78 1.68 7.3 3.24 1.58 9.3 3.18 1.45 -.37 -.01 1.67 .38 -1.99 .76
        6.25 1.17 2.14 8.54 1.02 1.88 6.63 2.04 1.77 8.72 1.91 1.53 7.09 3.4 1.31 9.09 3.34 1.19 -.12 .06 1.95 .27 -1.96 .93
        6.25 1.34 2.04 8.55 1.19 1.81 6.57 2.18 1.6 8.67 2.04 1.39 6.95 3.49 1.03 8.95 3.42 .91 .3 .2 2.15 .2 -1.91 1.24
        6.26 1.53 1.84 8.56 1.41 1.7 6.57 2.29 1.35 8.67 2.17 1.21 6.93 3.49 .7 8.93 3.42 .62 .85 .38 2.15 .33 -1.81 1.66
        6.28 1.78 1.52 8.58 1.71 1.46 6.62 2.4 1.01 8.71 2.3 .92 7.02 3.39 .28 9.02 3.34 .24 1.4 .51 1.86 .74 -1.69 1.99
        6.31 2.15 .97 8.61 2.14 .96 6.68 2.56 .46 8.78 2.49 .43 7.13 3.22 -.28 9.14 3.18 -.3 1.79 .56 1.29 1.34 -1.59 1.97
        6.35 2.39 .03 8.65 2.49 .03 6.73 2.55 -.41 8.82 2.56 -.41 7.19 2.86 -1.06 9.2 2.87 -1.06 1.84 .46 .53 1.79 -1.6 1.53
        6.4 2.06 -1.06 8.7 2.25 -1.16 6.74 2.07 -1.39 8.84 2.15 -1.43 7.15 2.13 -1.91 9.15 2.18 -1.93 1.45 .18 -.2 1.77 -1.79 .93
        6.43 1.65 -1.79 8.73 1.71 -1.86 6.73 1.51 -2.09 8.82 1.51 -2.09 7.06 1.36 -2.58 9.06 1.36 -2.58 .89 -.3 -.74 1.45 -2.14 .51
        6.47 .88 -2.27 8.77 .91 -2.34 6.72 .65 -2.5 8.81 .65 -2.49 6.98 .32 -2.9 8.98 .32 -2.9 .16 -.74 -.66 .97 -2.34 .79
        6.5 .1 -2.37 8.8 .11 -2.55 6.71 -.18 -2.53 8.8 -.18 -2.59 6.91 -.59 -2.83 8.91 -.59 -2.87 -.23 -.98 -.24 .91 -2.22 1.32
        6.53 -.54 -2.35 8.83 -.58 -2.5 6.69 -.86 -2.41 8.79 -.87 -2.46 6.83 -1.34 -2.57 8.84 -1.35 -2.6 -.45 -1.13 .19 1.03 -2 1.73
        6.55 -1.2 -2.25 8.85 -1.24 -2.32 6.67 -1.52 -2.19 8.77 -1.52 -2.19 6.75 -2.03 -2.16 8.75 -2.03 -2.16 -.67 -1.28 .63 1.03 -1.91 2.05
        6.59 -1.85 -1.63 8.89 -1.95 -1.72 6.67 -2.13 -1.49 8.76 -2.16 -1.51 6.68 -2.61 -1.32 8.69 -2.62 -1.33 -.93 -1.46 1.08 .91 -2.01 2.35
        6.64 -2.23 -.41 8.94 -2.27 -.42 6.69 -2.43 -.2 8.79 -2.4 -.2 6.66 -2.81 .1 8.67 -2.79 .1 -1.08 -1.29 1.61 .87 -1.87 2.7
        6.69 -2.07 .57 8.99 -2.09 .57 6.73 -2.13 .91 8.82 -2.09 .89 6.68 -2.31 1.43 8.69 -2.29 1.42 -.93 -.66 1.91 1.08 -1.35 2.81
    ]])
local STRAND_MAT = CreateMaterial("mrp_care_strand", "UnlitGeneric", {["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$nocull"] = "1"})
local STRAND_SOURCE = "marnal/equipements/bandage/b3e9d7af/item_bandage_lod0"
local STRAND_UP = Vector(0, 0, 1)
local strandPoints, strandReady = {}, false
local STRAND_REACH = 60 ^ 2
for k = 1, STRAND_POINTS do strandPoints[k] = Vector() end

local function boneMatrix(ent, name)
local bone = ent:LookupBone(name)
return bone and ent:GetBoneMatrix(bone)
end


local function drawStrand(STRAND, x, armMatrix, handMatrix)

if not armMatrix or not handMatrix or armMatrix:GetTranslation():DistToSqr(handMatrix:GetTranslation()) > STRAND_REACH then return end
if not strandReady then
local texture = Material(STRAND_SOURCE):GetTexture("$basetexture")
if texture then STRAND_MAT:SetTexture("$basetexture", texture) end
strandReady = true
end
local at = 1 + x * (#STRAND - 1)
local i = math.min(math.floor(at), #STRAND - 1)
local a, b = STRAND[i], STRAND[i + 1]
for k = 1, STRAND_POINTS do
strandPoints[k] = (k > STRAND_POINTS - 2 and handMatrix or armMatrix) * LerpVector(at - i, a[k], b[k])
end
local light = render.ComputeLighting(strandPoints[5], STRAND_UP) + render.ComputeDynamicLighting(strandPoints[5], STRAND_UP)
local red, green, blue = math.min(light.x, 1) * 255, math.min(light.y, 1) * 255, math.min(light.z, 1) * 255
render.SetMaterial(STRAND_MAT)
mesh.Begin(MATERIAL_QUADS, STRAND_POINTS / 2 - 1)
for q = 1, STRAND_POINTS - 3, 2 do
local u0, u1 = 0.03 + q * 0.05, 0.13 + q * 0.05
mesh.Position(strandPoints[q]) mesh.TexCoord(0, u0, 0.3) mesh.Color(red, green, blue, 255) mesh.AdvanceVertex()
mesh.Position(strandPoints[q + 1]) mesh.TexCoord(0, u0, 0.03) mesh.Color(red, green, blue, 255) mesh.AdvanceVertex()
mesh.Position(strandPoints[q + 3]) mesh.TexCoord(0, u1, 0.03) mesh.Color(red, green, blue, 255) mesh.AdvanceVertex()
mesh.Position(strandPoints[q + 2]) mesh.TexCoord(0, u1, 0.3) mesh.Color(red, green, blue, 255) mesh.AdvanceVertex()
end
mesh.End()
end


local LOOSE_ROLL, LOOSE_AT, LOOSE_HALF, LOOSE_RADIUS = Vector(3.26, -1.83, -0.18), 7.7, 1.1, 2.5
local loose = {}
for k = 1, STRAND_POINTS do loose[k] = Vector() end
local LOOSE_STRAND = {loose, loose}

local function looseStrand(armMatrix, handMatrix)
if not armMatrix or not handMatrix then return end
local roll = armMatrix:GetInverseTR() * (handMatrix * LOOSE_ROLL)
local far = math.sqrt(roll.y * roll.y + roll.z * roll.z)
if far < LOOSE_RADIUS * 1.1 then return end
local turn = math.atan2(roll.z, roll.y) + math.acos(LOOSE_RADIUS / far)
local y, z = math.cos(turn) * LOOSE_RADIUS, math.sin(turn) * LOOSE_RADIUS
for k = 0, STRAND_POINTS / 2 - 1 do
local x = k / (STRAND_POINTS / 2 - 1)
local along = Lerp(x, LOOSE_AT, roll.x)
loose[k * 2 + 1]:SetUnpacked(along - LOOSE_HALF, Lerp(x, y, roll.y), Lerp(x, z, roll.z))
loose[k * 2 + 2]:SetUnpacked(along + LOOSE_HALF, Lerp(x, y, roll.y), Lerp(x, z, roll.z))
end
drawStrand(LOOSE_STRAND, 0, armMatrix, armMatrix)
end


local function placedPart(model)
local ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
if not IsValid(ent) then return end
ent:SetNoDraw(true)
ent:AddCallback("BuildBonePositions", function(self)
if self.mrpMatrix then self:SetBoneMatrix(0, self.mrpMatrix) end
end)
return ent
end

local function placePart(ent, matrix)
ent.mrpMatrix = matrix
ent:SetPos(matrix:GetTranslation())
ent:SetAngles(matrix:GetAngles())
ent:InvalidateBoneCache()
ent:SetupBones()
end



local SLEEVES = {
["ValveBiped.Bip01_L_Forearm"] = {
{"tenue_ru/", 0.97, 1.17, -0.08, 0.01, "ValveBiped.Bip01_L_Ulna"},
{"tenue_trfr/officier/", 1, 1.03, 0.04, 0.2, "ValveBiped.Bip01_L_Ulna"},
{"/fr_pilot_", 1.08, 1.05, -0.21, 0.44},
{"/fr_tank_", 1.08, 1.05, -0.21, 0.44},
{"/pilot-1", 1.08, 1.05, -0.21, 0.44},
{"/tankcrew-1", 1.08, 1.05, -0.21, 0.44},
{"/fr_alpin_", 1.02, 1, 0.13, 0.06},
{"/fr_ce_", 1.02, 1, 0.13, 0.06},
{"/fr_da_", 1.02, 1, 0.13, 0.06},
{"gendarmerie/gp/", 1.02, 1, 0.13, 0.06},
{"tenue_de/de_female/", 1.02, 1.07, -0.09, 0.38, "ValveBiped.Bip01_L_Ulna"},
{"tenue_de/", 1.23, 1.23, 0.12, 0.08, "ValveBiped.Bip01_L_Ulna"},
{"gign/", 1.32, 1.56, -0.2, 0.02, "ValveBiped.Bip01_L_Wrist"},
{"/ceremonie_mat", 1.04, 1.08, -0.09, 0.17},
{"/infanterie_mat", 1.04, 1, 0.27, 0.11},
},
["ValveBiped.Bip01_R_UpperArm"] = {
{"tenue_ru/", 1.08, 1.03, -0.24, 0.15, "ValveBiped.Bip01_R_Bicep"},
{"/fr_pilot_", 1.12, 1.14, -0.28, -0.48},
{"/fr_tank_", 1.12, 1.14, -0.28, -0.48},
{"/pilot-1", 1.12, 1.14, -0.28, -0.48},
{"/tankcrew-1", 1.12, 1.14, -0.28, -0.48},
{"/fr_alpin_", 1.08, 1.06, 0.16, -0.42},
{"/fr_ce_", 1.08, 1.06, 0.16, -0.42},
{"/fr_da_", 1.08, 1.06, 0.16, -0.42},
{"gendarmerie/gp/", 1.08, 1.06, 0.16, -0.42},
{"forces_speciales_fr/", 1.18, 1.04, 0.59, 0.4},
{"tenue_de/de_female/", 1.08, 1.03, 0.44, 0.16},
{"tenue_de/", 1.15, 1.15, -0.07, 0.33},
{"gign/", 1.18, 1.16, -0.11, 0.01},
{"/ceremonie_mat", 1.02, 1, -0.01, 0.04},
{"/infanterie_mat", 1.17, 1.13, -0.14, 0.32},
},
["ValveBiped.Bip01_L_UpperArm"] = {
{"tenue_ru/ru_press/", 0.97, 0.98, -0.09, -0.39, "ValveBiped.Bip01_L_Bicep", -0.5},
{"tenue_ru/", 1.02, 1.11, -0.2, -0.3, "ValveBiped.Bip01_L_UpperArm", -1.2},
{"tenue_trfr/officier/", 1.02, 1.05, -0.03, 0.08},
{"/fr_pilot_", 1.1, 1.19, -0.1, 0.41},
{"/fr_tank_", 1.1, 1.19, -0.1, 0.41},
{"/pilot-1", 1.1, 1.19, -0.1, 0.41},
{"/tankcrew-1", 1.1, 1.19, -0.1, 0.41},
{"/fr_alpin_", 1.07, 1.09, -0.04, 0.3},
{"/fr_ce_", 1.07, 1.09, -0.04, 0.3},
{"/fr_da_", 1.07, 1.09, -0.04, 0.3},
{"gendarmerie/gp/", 1.07, 1.09, -0.04, 0.3},
{"forces_speciales_fr/", 1.23, 1.1, 0.75, -0.54},
{"tenue_de/de_female/", 1.04, 1.09, 0.25, 0.31},
{"tenue_de/", 1.14, 1.2, 0.14, -0.2},
{"gign/", 1.32, 1.23, -0.7, 0.23},
{"/ceremonie_mat", 1.05, 1.01, -0.26, -0.12},
{"/infanterie_mat", 1.21, 1.12, -0.31, -0.34},
},
}
local sleeveFits = {}

local function bandMatrix(owner, arm)
local matrix, model = boneMatrix(owner, arm), owner:GetModel() or ""
if not matrix then return end
local fits = sleeveFits[arm] or {}
sleeveFits[arm] = fits
if fits[model] == nil then
fits[model] = false
for _, sleeve in ipairs(SLEEVES[arm] or {}) do
if string.find(model, sleeve[1], 1, true) then
fits[model] = {scale = Vector(1, sleeve[2], sleeve[3]), shift = Vector(sleeve[7] or 0, sleeve[4], sleeve[5]), twist = sleeve[6]}
break
end
end
end
local fit = fits[model]
if not fit then return matrix end
local twist = fit.twist and boneMatrix(owner, fit.twist)
local place = matrix:GetTranslation()
matrix = Matrix(twist or matrix)
matrix:SetTranslation(place)
matrix:Translate(fit.shift)
matrix:Scale(fit.scale)
return matrix
end

local function merged(model, parent)
local ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
if not IsValid(ent) then return end
ent:SetNoDraw(true)
ent:SetParent(parent)
ent:AddEffects(EF_BONEMERGE)
return ent
end

local function dropParts(wrap)
if not wrap then return end
for _, part in ipairs({"band", "roll", "stain"}) do
if IsValid(wrap[part]) then wrap[part]:Remove() end
end
dropParts(wrap.before)
wrap.before = nil
end

local function dropWrap(owner)
dropParts(wraps[owner])
wraps[owner] = nil
end


local function paceAt(pace, x)
local at = 1 + math.Clamp(x, 0, 1) * (#pace - 1)
local i = math.min(math.floor(at), #pace - 1)
return Lerp(at - i, pace[i], pace[i + 1])
end


local function updateWrap(actor)
local kind = actor:GetNW2String("MarnalMedical.Action", "")
if kind ~= "bandage" and kind ~= "kit" then return end
local def = WRAP[actor:GetNW2String("MarnalMedical.Motion", "")]
local patient = actor:GetNW2Entity("MarnalMedical.CarePatient")
if not def and kind == "bandage" and actor:GetNW2String("MarnalMedical.Motion", "") == "" and not IsValid(patient) then
def, patient = M.State(actor) == M.DOWNED and WRAP.soi_sol or WRAP.soi, actor
end
if not def or not IsValid(patient) then return end
local first, last = actor:GetNW2Float("MarnalMedical.ActionStart", 0), actor:GetNW2Float("MarnalMedical.ActionEnd", 0)
if last <= first or last < CurTime() then return end
local p = math.Clamp((CurTime() - first) / (last - first), 0, 1)
local wrap = wraps[patient]

if wrap and wrap.start == first and wrap.def.alone and def.alone then def = wrap.def end
if not wrap or wrap.start ~= first or wrap.def ~= def then

local before = wrap and wrap.step > WRAP_STEPS and wrap or nil
if before and p < def.take then return end
if before then
dropParts(before.before)
if IsValid(before.roll) then before.roll:Remove() end
before.before, before.keep = nil, CurTime() + WRAP_KEEP
else
dropWrap(patient)
end
if p < def.take then return end
wrap = {start = first, before = before, def = def, actor = actor, band = placedPart(def.model), roll = def.roll and merged(def.rollModel or ROLL_MODEL, actor)}
wrap.renewed = before and before.def.arm == WRAP.soi.arm
if IsValid(wrap.roll) then wrap.roll:SetBodygroup(0, def.roll) end
wraps[patient] = wrap
end
if def.pace then
local u = paceAt(def.pace, (p - def.start) / (def.free - def.start))
wrap.step = p >= def.stop and WRAP_STEPS + 1 or p >= def.start and math.min(math.floor(u * 1.1155 * WRAP_STEPS) + 1, WRAP_STEPS) or 0
wrap.strand = p >= def.start and p < def.free and u or nil
else
wrap.step = p >= def.stop and WRAP_STEPS + 1 or math.floor(math.max(0, p - def.start) / (def.stop - def.start) * WRAP_STEPS) + (p >= def.start and def.ahead or 0)

wrap.strand = def.free and (def.down or M.OfferArm(patient)) and p >= def.start and p < def.free and (p - def.start) / (def.free - def.start) or nil
end
wrap.rolling = p < def.drop
if p >= def.stop and not wrap.done then
wrap.done = CurTime()
dropParts(wrap.before)
wrap.before = nil
end
wrap.keep = CurTime() + (wrap.done and WRAP_KEEP or 0.1)
end


local function heldWrap(wrap)
return wrap and (wrap.step > WRAP_STEPS or IsValid(wrap.actor) and wrap.actor:GetNW2Float("MarnalMedical.ActionEnd", 0) > CurTime())
end


local function wrapBlend(wrap)
return wrap.done and math.Clamp((wrap.keep - CurTime()) / WRAP_FADE, 0, 1) or 1
end


local bloodStages = {}

local function bloodAt(wrap)
return wrap.done and math.Clamp((CurTime() - wrap.done - BLOOD_WAIT) / BLOOD_TIME, 0, 1) or 0
end

local function drawBlood(ent, x, blend)
if not bloodStages[1] then
for k = 1, BLOOD_STAGES do bloodStages[k] = Material(string.format("marnal/equipements/bandage/sang/mrp_sang_%02d", k)) end
end
local at = x * BLOOD_STAGES
local k = math.floor(at)
if k >= 1 then
render.MaterialOverride(bloodStages[k])
render.SetBlend(blend)
ent:DrawModel()
end
if k < BLOOD_STAGES and at > k then
render.MaterialOverride(bloodStages[k + 1])
render.SetBlend(blend * (at - k))
ent:DrawModel()
end
render.MaterialOverride()
end


local function drawBand(wrap, owner, stain)
local matrix = IsValid(wrap.band) and wrap.step > 0 and bandMatrix(owner, wrap.def.arm)
if not matrix then return end
local base, blood = render.GetBlend(), bloodAt(wrap)
local blend = base * wrapBlend(wrap)
wrap.band:SetBodygroup(0, wrap.step)
placePart(wrap.band, matrix)
render.SetBlend(blend)
wrap.band:DrawModel()
if blood > 0 and stain > 0 then
if not IsValid(wrap.stain) then wrap.stain = placedPart(wrap.def.blood) end
if IsValid(wrap.stain) then
placePart(wrap.stain, matrix)
drawBlood(wrap.stain, blood, blend * stain)
end
end
render.SetBlend(base)
end

hook.Add("PostPlayerDraw", "MRP.CareWrap", function(ply)
if ply.mrpWrapDrawing then return end
local own, patient = wraps[ply], ply:GetNW2Entity("MarnalMedical.CarePatient")
if not IsValid(patient) then patient = ply end
local given = wraps[patient]
if not own and not given then return end
ply.mrpWrapDrawing = true
if heldWrap(own) then

if own.before then drawBand(own.before, ply, 1 - own.step / WRAP_STEPS) end
drawBand(own, ply, 1)
end
if given and given.actor == ply and given.rolling and IsValid(given.roll) and ply:GetNW2Float("MarnalMedical.ActionEnd", 0) > CurTime() then
given.roll:DrawModel()

if given.strand and (patient ~= LocalPlayer() or patient:ShouldDrawLocalPlayer()) then
local arm, hand = bandMatrix(patient, given.def.arm), boneMatrix(ply, given.def.hand or "ValveBiped.Bip01_L_Hand")
if given.def.strand then drawStrand(given.def.strand, given.strand, arm, hand) else looseStrand(arm, hand) end
end
end
ply.mrpWrapDrawing = nil
end)

hook.Add("Think", "MRP.CareWrap", function()
for _, ply in player.Iterator() do
if not ply:IsDormant() then updateWrap(ply) end
end
for patient, wrap in pairs(wraps) do
if not IsValid(patient) or not patient:Alive() or not IsValid(wrap.actor) and wrap.rolling or wrap.keep < CurTime() then dropWrap(patient) end
end
end)


local VIEW_ARM = "ValveBiped.Bip01_L_Forearm"

local VIEW_SCALES = {{"forces_speciales_fr/c_arms", 1.1}, {"c_arms_female", 0.93}, {"tenue_ru/ru/", 0.95}}
local viewParts, viewScale, viewHands = {}, 1, nil

local function viewPart(name)
if not IsValid(viewParts[name]) then viewParts[name] = placedPart("models/marnal/equipements/medical/" .. name .. ".mdl") end
return IsValid(viewParts[name]) and viewParts[name] or nil
end


local function viewStep(wrap, ply, vm, weapon)
if not wrap.def.alone or wrap.viewDone then return wrap.step end
local running = ply:GetNW2Float("MarnalMedical.ActionEnd", 0) > CurTime() and IsValid(weapon) and weapon.CareKind == "bandage"
local name = running and vm:GetSequenceName(vm:GetSequence()) or ""
if name == "use_bandage" then
local cycle = vm:GetCycle()
if cycle < (wrap.viewCycle or 0) - 0.3 then wrap.viewFull = true end
wrap.viewCycle = cycle
return wrap.viewFull and WRAP_STEPS + 1 or math.min(math.floor(cycle * WRAP_STEPS) + 1, WRAP_STEPS), cycle
end
if running and name == "in_bandage" then return 0 end
if wrap.viewCycle and (running or wrap.done) then wrap.viewDone = wrap.done ~= nil return WRAP_STEPS + 1 end
return wrap.done and WRAP_STEPS + 1 or 0
end

hook.Add("PostDrawPlayerHands", "MRP.CareWrap", function(hands, vm, ply, weapon)
local wrap = wraps[ply]
if not heldWrap(wrap) or wrap.def.arm ~= VIEW_ARM or not IsValid(hands) or not IsValid(vm) then return end
local step, strand = viewStep(wrap, ply, vm, weapon)
local shown, stained = wrap, 1
if step <= WRAP_STEPS and wrap.renewed then
shown, stained, step = wrap.before or wrap, 1 - step / WRAP_STEPS, WRAP_STEPS + 1
end
if step <= 0 then return end
local arm = boneMatrix(hands, VIEW_ARM)
local band = arm and viewPart("mrp_bande_vue")
if not band then return end
local model = hands:GetModel()
if model ~= viewHands then
viewHands, viewScale = model, 1
for _, scale in ipairs(VIEW_SCALES) do
if model and string.find(model, scale[1], 1, true) then viewScale = scale[2] break end
end
end
local viewMatrix = Matrix(arm)
viewMatrix:Scale(Vector(1, viewScale, viewScale))
local base, blood = render.GetBlend(), bloodAt(shown)
local blend = base * wrapBlend(shown)
band:SetBodygroup(0, step)
placePart(band, viewMatrix)
render.SetBlend(blend)
band:DrawModel()
if blood > 0 and stained > 0 and step > WRAP_STEPS then
local stain = viewPart("mrp_sang_vue")
if stain then
placePart(stain, viewMatrix)
drawBlood(stain, blood, blend * stained)
end
end
render.SetBlend(base)
if strand then drawStrand(VIEW_STRAND, strand, viewMatrix, boneMatrix(vm, "bone_bint")) end
end)



local VIEW_RAISE = {
in_bandage = {0, 0.1, 3, 5.9, 6.1, 9.2, 18.1, 28.4, 22.9},
use_bandage = {23.3, 26.9, 29.9, 31.5, 33.5, 34.3, 31.7, 26.6, 25.3},
out_bandage = {26.4, 30.4, 33.7, 34.4, 31.6, 24.8, 15.7, 7.6, 2.5},
}
local viewRaise = 0

hook.Add("CalcViewModelView", "MRP.CareWrap", function(weapon, vm, _, _, pos, ang)
local ply, wanted = LocalPlayer(), 0
local wrap = wraps[ply]
if wrap and wrap.def.alone and IsValid(weapon) and weapon.CareKind == "bandage" and IsValid(vm) and ply:GetNW2Float("MarnalMedical.ActionEnd", 0) > CurTime() - 1 then
local raise = VIEW_RAISE[vm:GetSequenceName(vm:GetSequence())]
if raise then
local x = math.Clamp(vm:GetCycle(), 0, 1) * (#raise - 1)
local i = math.min(math.floor(x), #raise - 2)
wanted = Lerp(x - i, raise[i + 1], raise[i + 2])
end
end
viewRaise = math.Approach(viewRaise, wanted, FrameTime() * 120)
if viewRaise <= 0 then return end
local raised = Angle(ang)
raised:RotateAroundAxis(ang:Right(), viewRaise)
return pos, raised
end)



local SHOCK_AT = 0.4429
local BONE = "ValveBiped.Bip01_"
local jolts = {
Pelvis = {lift = 0.25, next = "Spine"}, Spine = {lift = 0.95, next = "Spine1"}, Spine1 = {lift = 2, next = "Spine2"},
Spine2 = {lift = 2.75, next = "Spine4"}, Spine4 = {lift = 2.35, next = "Neck1"}, Neck1 = {lift = 1.55, next = "Head1"}, Head1 = {lift = 0.3},
}
for _, side in ipairs({"R_", "L_"}) do
jolts[side .. "Clavicle"] = {lift = 2.2, next = side .. "UpperArm"}
jolts[side .. "UpperArm"] = {lift = 1.9, next = side .. "Forearm", late = 0.02}
jolts[side .. "Forearm"] = {lift = 1.15, next = side .. "Hand", late = 0.02}
jolts[side .. "Hand"] = {lift = 0, late = 0.02}
jolts[side .. "Thigh"] = {lift = 0.25, next = side .. "Calf", late = 0.02}
jolts[side .. "Calf"] = {lift = 0.7, next = side .. "Foot", late = 0.02}
jolts[side .. "Foot"] = {lift = 0, late = 0.02}
end

local function jolt(t)
if t <= 0 then return 0 end
if t < 0.045 then return t / 0.045 * (2 - t / 0.045) end
if t < 0.26 then return 1 - ((t - 0.045) / 0.215) ^ 2 end
if t < 0.42 then return 0.13 * math.sin(math.pi * (t - 0.26) / 0.16) end
return 0
end


local function joltBones(body, moves)
local list, chain = {}, {}
for name, data in pairs(moves) do
local index = body:LookupBone(BONE .. name)
if index then chain[index] = {name = name, data = data, index = index, follow = data.next and body:LookupBone(BONE .. data.next)} end
end
for index = 0, body:GetBoneCount() - 1 do
local up = index
while up and up >= 0 and not chain[up] do up = body:GetBoneParent(up) end
if up and chain[up] then list[#list + 1] = {index = index, driver = chain[up]} end
end
return list, chain
end



local PRESS_DEPTH, PRESS_REST, PRESS_TOP = 1.6, 0.6, 13
local presses = {
Pelvis = {press = 0}, Spine = {press = 0.3}, Spine1 = {press = 0.9}, Spine2 = {press = 1.2}, Spine4 = {press = 0.95},
Neck1 = {press = 0.1}, Head1 = {press = 0},
}
for _, side in ipairs({"R_", "L_"}) do
presses[side .. "Clavicle"] = {press = 0.4}
presses[side .. "UpperArm"] = {press = 0.12}
presses[side .. "Forearm"] = {press = 0}
presses[side .. "Thigh"] = {press = 0}
end

local function smoother(x)
x = math.Clamp(x, 0, 1)
return x * x * x * (x * (6 * x - 15) + 10)
end


local function pressDepth(actor)
local first, last, now = actor:GetNW2Float("MarnalMedical.ActionStart", 0), actor:GetNW2Float("MarnalMedical.ActionEnd", 0), CurTime()
local t = now - first
if t <= 0 or now >= last then return 0 end
local depth = PRESS_REST * math.min(ease((t - 0.72) / 0.18), 1 - ease((now - last + CPR_OUT) / 0.2))
if t < CPR_IN or last - now < CPR_OUT then return depth end
local u = cprBeat(first, last, now) % 1
return depth + PRESS_DEPTH * (u < 0.42 and smoother(u / 0.42) or 1 - smoother((u - 0.42) / 0.5))
end

local pressed = {}

local function pressBody(body, actor)
local list, chain = joltBones(body, presses)
local pelvis = body:LookupBone(BONE .. "Pelvis")
local before = body.RenderOverride
local state = {actor = actor, before = before}

local function flatten(ent)
local depth = pelvis and not state.over and IsValid(state.actor) and pressDepth(state.actor) or 0
if depth <= 0.01 then return end
ent:SetupBones()
local matrix = ent:GetBoneMatrix(pelvis)
if not matrix then return end
local ground = matrix:GetTranslation().z - M.SupinePose[BONE .. "Pelvis"][1].z
for _, bone in pairs(chain) do
local size = 1 - depth * bone.data.press / PRESS_TOP
bone.delta = nil
if size < 1 then
bone.delta = Matrix()
bone.delta:SetField(3, 3, size)
bone.delta:SetField(3, 4, ground * (1 - size))
end
end
for _, bone in ipairs(list) do
local current = bone.driver.delta and ent:GetBoneMatrix(bone.index)
if current then ent:SetBoneMatrix(bone.index, bone.driver.delta * current) end
end
end

state.draw = function(ent, flags)
flatten(ent)
if before then before(ent, flags) else ent:DrawModel(flags) end
end
body.RenderOverride = state.draw
pressed[body] = state
end

hook.Add("Think", "MRP.CarePress", function()
for _, actor in player.Iterator() do
if actor:GetNW2String("MarnalMedical.Action", "") == "cpr" then
local patient = actor:GetNW2Entity("MarnalMedical.CarePatient")
local body = IsValid(patient) and patient:GetNW2Entity("MarnalMedical.Corpse")
if IsValid(body) and not pressed[body] then pressBody(body, actor) end
end
end
for body, state in pairs(pressed) do
if not IsValid(body) or not IsValid(state.actor) or state.actor:GetNW2String("MarnalMedical.Action", "") ~= "cpr" then
state.over = true
if IsValid(body) and body.RenderOverride == state.draw then body.RenderOverride = state.before end
pressed[body] = nil
end
end
end)

net.Receive("MarnalMedical.ShockPose", function()
local body, actor = net.ReadEntity(), net.ReadEntity()
local finish, duration = net.ReadFloat(), net.ReadFloat()
if not IsValid(body) or not IsValid(actor) or duration <= 0 or finish <= CurTime() then return end
local shock = finish - duration * (1 - SHOCK_AT)
local list, chain = joltBones(body, jolts)

local function lift(ent)
local t = CurTime() - shock
if t <= 0 or t > 0.5 then return end
if not IsValid(actor) or actor:GetNW2String("MarnalMedical.Action", "") ~= "defib" then return end
if math.abs(actor:GetNW2Float("MarnalMedical.ActionEnd", 0) - finish) > 0.01 then return end
ent:SetupBones()

for _, bone in pairs(chain) do
local matrix = ent:GetBoneMatrix(bone.index)
bone.delta = nil
if matrix then
local pos, up = matrix:GetTranslation(), bone.data.lift * jolt(t - (bone.data.late or 0))
local turn = Angle()
local after = bone.follow and ent:GetBoneMatrix(bone.follow)
if after then
local to = after:GetTranslation() - pos
local other = jolts[bone.data.next]
local bent = to + vector_up * (other.lift * jolt(t - (other.late or 0)) - up)
local axis = to:Cross(bent)
local size = axis:Length()
if size > 0.001 then
turn:RotateAroundAxis(axis / size, math.deg(math.atan2(size, to:Dot(bent))))
end
end

local arm = Vector(pos)
arm:Rotate(turn)
local delta = Matrix()
delta:SetAngles(turn)
delta:SetTranslation(pos + vector_up * up - arm)
bone.delta = delta
end
end
for _, bone in ipairs(list) do
local matrix = bone.driver.delta and ent:GetBoneMatrix(bone.index)
if matrix then ent:SetBoneMatrix(bone.index, bone.driver.delta * matrix) end
end
end


local before = body.RenderOverride
local function draw(ent, flags)
lift(ent)
if before then before(ent, flags) else ent:DrawModel(flags) end
end
body.RenderOverride = draw
timer.Simple(shock - CurTime() + 0.6, function()
if IsValid(body) and body.RenderOverride == draw then body.RenderOverride = before end
end)
end)
end

