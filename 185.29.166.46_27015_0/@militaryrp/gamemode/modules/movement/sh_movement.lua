-- oink.industries
-- lua source: @militaryrp/gamemode/modules/movement/sh_movement.lua
local SETTINGS = ParadoxMRP.Settings
local MOVE = SETTINGS and SETTINGS.movement

assert(istable(MOVE), "ParadoxMRP.Settings.movement manquant")
assert(isnumber(MOVE.sprintAccelTime) and MOVE.sprintAccelTime > 0, "sprintAccelTime invalide")
assert(isnumber(MOVE.sprintDecelTime) and MOVE.sprintDecelTime > 0, "sprintDecelTime invalide")
assert(isnumber(MOVE.sprintMaxMultiplier) and MOVE.sprintMaxMultiplier >= 1, "sprintMaxMultiplier invalide")

local weaponWalkMult = MOVE.weaponHeldWalkMultiplier
local weaponSprintMult = MOVE.weaponHeldSprintMultiplier

assert(
isnumber(weaponWalkMult) and weaponWalkMult > 0 and weaponWalkMult <= 1,
"weaponHeldWalkMultiplier invalide"
)
assert(
isnumber(weaponSprintMult) and weaponSprintMult > 0 and weaponSprintMult <= 1,
"weaponHeldSprintMultiplier invalide"
)

local BASE_WALK_SPEED = SETTINGS.walkSpeed
local BASE_MAX_SPRINT_SPEED = SETTINGS.runSpeed * MOVE.sprintMaxMultiplier
local SPRINT_ACCEL_TIME = MOVE.sprintAccelTime
local SPRINT_DECEL_TIME = MOVE.sprintDecelTime
local ADS_THRESHOLD = MOVE.adsThreshold
local MAX_SIDE_RATIO = MOVE.maxSideRatio
local MIN_MOVE_SPEED_SQR = MOVE.minMoveSpeed * MOVE.minMoveSpeed
local SLOW_WALK_SPEED = MOVE.slowWalkSpeed
local CROUCHED_WALK_SPEED = MOVE.crouchedWalkSpeed
local DUCK_SPEED = MOVE.duckSpeed
local UN_DUCK_SPEED = MOVE.unDuckSpeed
local LADDER_CLIMB_SPEED = MOVE.ladderClimbSpeed
local CUFFED_WALK_SPEED = MOVE.cuffedWalkSpeed
local CUFFED_RUN_SPEED = MOVE.cuffedRunSpeed
local WEAPON_HELD_WALK_MULT = weaponWalkMult
local WEAPON_HELD_SPRINT_MULT = weaponSprintMult
local TICK_INTERVAL = engine.TickInterval()
local MIN_SPEED = 1

local EXTRA_COMBAT_WEAPONS = {
weapon_pistol = true,
weapon_357 = true,
weapon_smg1 = true,
weapon_ar2 = true,
weapon_shotgun = true,
weapon_crossbow = true,
weapon_rpg = true,
weapon_frag = true,
weapon_slam = true,
}

local DT_SPRINT_BASE = 28
local DT_SPRINT_START_TICK = 28
local DT_SPRINT_ACTIVE = 28

local floor, min, max, abs = math.floor, math.min, math.max, math.abs
local curTime = CurTime
local isValid = IsValid

local function getPredictedTick()
return floor(curTime() / TICK_INTERVAL + 0.5)
end

local function easeSmooth(progress)
return progress * progress * (3 - 2 * progress)
end

local function computeProgress(ply, nowTick)
local base = ply:GetDTFloat(DT_SPRINT_BASE)
local startTick = ply:GetDTInt(DT_SPRINT_START_TICK)
local active = ply:GetDTBool(DT_SPRINT_ACTIVE)

if startTick < 0 or nowTick < startTick then
return 0, active
end

local elapsed = (nowTick - startTick) * TICK_INTERVAL

if active then
return min(1, base + elapsed / SPRINT_ACCEL_TIME), true
end

return max(0, base - elapsed / SPRINT_DECEL_TIME), false
end

local function resetSprintState(ply)
local active = ply:GetDTBool(DT_SPRINT_ACTIVE)
local base = ply:GetDTFloat(DT_SPRINT_BASE)
local startTick = ply:GetDTInt(DT_SPRINT_START_TICK)

if base ~= 0 then ply:SetDTFloat(DT_SPRINT_BASE, 0) end
if startTick ~= -1 then ply:SetDTInt(DT_SPRINT_START_TICK, -1) end
if active then ply:SetDTBool(DT_SPRINT_ACTIVE, false) end
end

local function setSprintTransition(ply, progress, nowTick, nextActive)
ply:SetDTFloat(DT_SPRINT_BASE, progress)
ply:SetDTInt(DT_SPRINT_START_TICK, nowTick)
ply:SetDTBool(DT_SPRINT_ACTIVE, nextActive)
end

local function applySpeed(mv, speed)
mv:SetMaxSpeed(speed)
mv:SetMaxClientSpeed(speed)
end

local function evaluateSprintConditions(ply, mv, wep, wepClass, walkTarget)
if mv:KeyDown(IN_WALK) then
return false, true, min(walkTarget, ply:GetSlowWalkSpeed())
end

if ply:Crouching() or mv:KeyDown(IN_DUCK) then
return false, true, walkTarget
end

if wepClass == "gmod_camera" then
return false, true, walkTarget
end

if wepClass and wep.IsTFAWeapon and wep.GetIronSightsProgress ~= nil
and wep:GetIronSightsProgress() > ADS_THRESHOLD then
return false, true, walkTarget
end

local fwd = mv:GetForwardSpeed()
local side = mv:GetSideSpeed()

if fwd <= 0 or abs(side) > fwd * MAX_SIDE_RATIO then
return false, true, walkTarget
end

if not mv:KeyDown(IN_SPEED) or not ply:OnGround() then
return false, false, walkTarget
end

if mv:GetVelocity():Length2DSqr() < MIN_MOVE_SPEED_SQR then
return false, true, walkTarget
end

return true, false, walkTarget
end

if SERVER then
hook.Add("PlayerLoadout", "ParadoxMRP:MovementBaseSpeeds", function(ply)
ply:SetSlowWalkSpeed(SLOW_WALK_SPEED)
ply:SetCrouchedWalkSpeed(CROUCHED_WALK_SPEED)
ply:SetDuckSpeed(DUCK_SPEED)
ply:SetUnDuckSpeed(UN_DUCK_SPEED)
ply:SetLadderClimbSpeed(LADDER_CLIMB_SPEED)

local detention = ParadoxMRP.Detention

if detention and detention.IsCuffed and detention.IsCuffed(ply) then return end

ply:SetWalkSpeed(BASE_WALK_SPEED)
ply:SetRunSpeed(BASE_MAX_SPRINT_SPEED)
end, HOOK_HIGH)

hook.Add("PlayerSpawn", "ParadoxMRP:MovementReset", function(_, ply)
ply:SetDTFloat(DT_SPRINT_BASE, 0)
ply:SetDTInt(DT_SPRINT_START_TICK, -1)
ply:SetDTBool(DT_SPRINT_ACTIVE, false)
end, POST_HOOK)
end

hook.Add("SetupMove", "ParadoxMRP:Movement", function(ply, mv)
if not ply:Alive()
or ply:InVehicle()
or ply:GetMoveType() ~= MOVETYPE_WALK
or ply:WaterLevel() >= 2 then
resetSprintState(ply)

return
end

local medical = ParadoxMRP.Medical

if medical and (medical.State(ply) ~= medical.NORMAL or medical.IsBusy(ply)) then
resetSprintState(ply)

return
end

local detention = ParadoxMRP.Detention

if detention and detention.IsKnockedOut and detention.IsKnockedOut(ply) then
resetSprintState(ply)

return
end

local walkTarget = max(MIN_SPEED, ply:GetWalkSpeed())
local maxSprintTarget = max(walkTarget, ply:GetRunSpeed())

if detention and detention.IsCuffed and detention.IsCuffed(ply) then
resetSprintState(ply)

local cuffCap = mv:KeyDown(IN_SPEED)
and min(maxSprintTarget, CUFFED_RUN_SPEED)
or min(walkTarget, CUFFED_WALK_SPEED)

if mv:KeyDown(IN_WALK) then
cuffCap = min(cuffCap, ply:GetSlowWalkSpeed(), CUFFED_WALK_SPEED)
end

applySpeed(mv, cuffCap)

return
end

local nowTick = getPredictedTick()
local wep = ply:GetActiveWeapon()
local wepClass = isValid(wep) and wep:GetClass()
local effectiveWalk = walkTarget
local effectiveMaxSprint = maxSprintTarget

if wepClass and (wep.IsTFAWeapon == true or EXTRA_COMBAT_WEAPONS[wepClass]) then
effectiveWalk = max(MIN_SPEED, walkTarget * WEAPON_HELD_WALK_MULT)
effectiveMaxSprint = max(effectiveWalk, maxSprintTarget * WEAPON_HELD_SPRINT_MULT)
end

local canRamp, hardCap, capSpeed = evaluateSprintConditions(ply, mv, wep, wepClass, effectiveWalk)

if hardCap then
resetSprintState(ply)
applySpeed(mv, capSpeed)

return
end

local progress, active = computeProgress(ply, nowTick)

if not canRamp and progress <= 0 then
resetSprintState(ply)
elseif canRamp ~= active then
setSprintTransition(ply, progress, nowTick, canRamp)
end

local targetSpeed = effectiveWalk + (effectiveMaxSprint - effectiveWalk) * easeSmooth(progress)
applySpeed(mv, targetSpeed)
end, HOOK_HIGH)

