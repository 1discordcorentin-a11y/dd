-- oink.industries
-- lua source: addons/arc9_tools/lua/weapons/weapon_new_tool_base.lua
AddCSLuaFile()
AddCSLuaFile("new_tools/sh_profiles.lua")
AddCSLuaFile("new_tools/cl_grip.lua")
AddCSLuaFile("new_tools/cl_feedback.lua")

local profiles = include("new_tools/sh_profiles.lua")
local function arc9()
    return weapons.GetStored("arc9_base")
end

SWEP.Base = "arc9_base"
SWEP.PrintName = "Tool"
SWEP.Category = "NEW TOOLS"
SWEP.IconOverride = "icon16/wrench.png"
SWEP.Spawnable = false
SWEP.NotAWeapon = true
SWEP.NotForNPCs = true
SWEP.IsNewTool = true
SWEP.Slot = 5
SWEP.Instructions = "#new_tools.instructions"

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.UseHands = false
SWEP.ViewModelFOV = 68
SWEP.ViewModelFOVBase = 68
SWEP.MirrorVMWM = false
SWEP.HoldType = "normal"
SWEP.HoldTypeSprint = false
SWEP.Ammo = ""
SWEP.ClipSize = -1
SWEP.ChamberSize = 0
SWEP.ForceDefaultClip = -1
SWEP.HasSights = false
SWEP.NoInspect = true
SWEP.NoFiremodeWhenEmpty = true
SWEP.NoTPIK = true
SWEP.RHIK = false
SWEP.NoAimAssist = true
SWEP.SuppressDefaultEvents = true
SWEP.NoDynamicKillIcon = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ShootWhileSprint = true
SWEP.CanLean = false

local phase = {stowed = 0, draw = 1, start = 2, work = 3, stop = 4, slip = 5, holster = 6, idle = 7}
local duration = {draw = 0.41, holster = 0.34, start = 0.19, stop = 0.26, slip = 0.48}
local up = Vector(0, 0, 1)
local mopHull = Vector(5.7, 5.7, 1.5)

-- The carrier supplies ARC9's switch timing. Both visible poses use the tool clock.
SWEP.Animations = {
    idle = {Source = "fists_idle_01"},
    draw = {Source = "fists_idle_01", Time = duration.draw},
    holster = {Source = "fists_idle_01", Time = duration.holster}
}

local function smooth(x)
    x = math.Clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end

local function stateLength(tool, state)
    if state == phase.holster then return math.max(tool:GetToolHolsterLength(), 0.01) end
    if state == phase.start then return tool:GetToolProfile().startTime or duration.start end
    if state == phase.draw then return duration.draw end
    if state == phase.stop then return tool:GetToolProfile().stopTime or duration.stop end
    if state == phase.slip then return duration.slip end
    return 1
end

function SWEP:GetToolMotion(now)
    local state = self:GetToolPhase()
    local elapsed = math.max(0, now - self:GetToolPhaseTime())
    local length = stateLength(self, state)
    local progress = math.min(elapsed / length, 1)
    local data = self:GetToolTransition()
    local offset, speed = data.x, 0
    local weight, visible = 0, 1

    if state == phase.stowed then
        visible = 0
    elseif state == phase.draw then
        visible = smooth(progress)
    elseif state == phase.start then
        speed = progress
        offset = offset + length * progress * progress * 0.5
        weight = smooth(progress)
    elseif state == phase.work then
        speed = 1
        offset = offset + elapsed
        weight = 1
    elseif state == phase.stop or state == phase.slip or state == phase.holster then
        speed = data.y * (1 - progress)
        offset = offset + data.y * length * progress * (1 - progress * 0.5)
        weight = self:GetToolExitWeight() * (1 - smooth(progress))
        if state == phase.holster then visible = data.z * (1 - smooth(progress)) end
    end

    return state, progress, weight, visible, offset, speed
end

function SWEP:GetToolProfile()
    return profiles[self.ToolProfile]
end

function SWEP:GetToolStroke(now, profile)
    local cycleStart = self:GetToolCycleStart()
    if cycleStart == 0 then return 0, 0, 0 end
    local elapsed = math.max(0, now - cycleStart)
    local state = self:GetToolPhase()
    if state == phase.stop or state == phase.slip or state == phase.holster then
        local sinceExit = math.max(0, now - self:GetToolPhaseTime())
        local length = stateLength(self, state)
        local coast = math.min(sinceExit, length)
        elapsed = math.max(0, elapsed - sinceExit + coast * (1 - coast / (2 * length)))
    end
    local strokes = elapsed * (profile.rate or 1.5)
    local cycle = strokes % 1
    local window = profile.pressWindow
    local rise = window and window[1] or 0.03
    local hold = window and window[2] or 0.52
    local release = window and window[3] or 0.60
    local press = smooth((cycle - rise) / (hold - rise)) * (1 - smooth((cycle - release) / (1 - release)))
    return cycle, strokes, press
end

function SWEP:GetMopPose(owner, profile, weight, cycle, stowed, slip)
    local aim = owner:EyeAngles()
    local facing = Angle(0, aim.y, 0)
    local forward, right = facing:Forward(), facing:Right()
    local feet = owner:GetPos()
    local floorStart = feet + up * 13
    local swing = cycle * math.pi * 2
    local sweep = math.sin(swing)
    local stroke = (1 - math.cos(swing)) * 0.5
    local crouch = smooth((58 - (owner:GetShootPos().z - feet.z)) / 24)
    local upright = (1 - smooth((aim.p - 6) / 34)) * (1 - crouch)
    local lookDown = smooth((aim.p - 42) / 39)
    local lowReach = smooth((aim.p - 65) / 22)
    local lowCleaning = crouch * smooth((aim.p - 40) / 22)
    local forwardReach = (1 - crouch) * smooth((aim.p - 18) / 39)
    local strokeLength = profile.stroke * (1 - crouch * 0.20 - lowReach * 0.14 - upright * 0.22)
    local lead = math.max(16.5, 23 - crouch * 5 - lowReach * 2.75 - lowCleaning * 6.2 + 13.5 * forwardReach
        + weight * (2.1 + stroke * strokeLength) - stowed * 2)
    -- Keep the mop head beside the direct line between the eyes and the upper grip.
    local lateral = -6.0 * (1 - upright * 0.45) + weight * sweep * profile.sway
    local head = floorStart + forward * lead + right * lateral
    local filter = {owner, self}
    local wall = util.TraceHull({start = floorStart, endpos = head, mins = -mopHull, maxs = mopHull,
        filter = filter, mask = MASK_SOLID})
    if wall.Hit and not wall.StartSolid and wall.HitNormal.z < 0.60 then
        head = wall.HitPos + wall.HitNormal * 0.55
    end
    local floor = util.TraceLine({start = head, endpos = head - up * 35, filter = filter, mask = MASK_SOLID})
    local entity = floor.Entity
    local grounded = owner:OnGround()
    local contact = grounded and floor.Hit and not floor.StartSolid and not floor.HitSky and floor.HitNormal.z >= 0.60
        and not (IsValid(entity) and (entity:IsPlayer() or entity:IsNPC() or entity:IsNextBot()))
    local normal = contact and floor.HitNormal or up
    head = contact and floor.HitPos or head - up * (grounded and 8 or 3)

    local lowered = lookDown * (1.8 + lowReach * 4.4 + crouch * (2.1 + lowReach * 3.2))
        + lowCleaning * 6.1
    local gripShift = Vector(0, 0, -9.5 * crouch - stowed * 6.5 - lowered)
    local shaftLength = profile.right.center.z + gripShift.z - profile.tip.z
    local height = 44.7 - crouch * 15.5 - 12.2 * forwardReach - stowed * 5.8 - weight * (0.5 + stroke * 2.0) - lowered
    local shaftFront = 9.2 + lookDown * 2.0 - 5.2 * forwardReach - crouch * 2.6 - lowCleaning * 4.5
    local headFront = (head - feet):Dot(forward)
    local side = 7.8 - lateral * 0.44 - lowCleaning * 2.8 + stowed * 7.0 + math.max(0, shaftFront - headFront) * 0.56
    local pull = math.sqrt(math.max(shaftLength ^ 2 - height ^ 2 - side ^ 2, 1))
    -- As the player looks ahead, hold the shaft more upright so its top stays
    -- in view. Keep the contact point on the floor throughout the stroke.
    local topFront = shaftFront + upright * 11.5
    local ratio = math.Clamp((headFront - topFront) / (profile.shaftTop - profile.tip.z), 0, 0.85)
    pull = math.min(pull, math.sqrt((height ^ 2 + side ^ 2) / (1 - ratio ^ 2)) * ratio)
    local shaft = (-forward * pull + right * side + up * height):GetNormalized()
    local angle = (forward - shaft * forward:Dot(shaft)):GetNormalized():AngleEx(shaft)
    -- The lowest strands are spread across the head. Allow for that footprint on
    -- tilted floors and during a forward stroke so it does not cut into the floor.
    local pitch = normal:Dot(angle:Forward()) * 5.65
    local roll = normal:Dot(angle:Right()) * 4.35
    local clearance = math.sqrt(pitch * pitch + roll * roll)
    local tip = head + normal * (0.4 + clearance * 0.76 + (1 - weight) * 3.35 + stowed * 4.2 + slip * 3.0)
    local direction = (forward * (math.sin(swing) * strokeLength * 0.5)
        + right * (math.cos(swing) * profile.sway))
    if wall.Hit and not wall.StartSolid and direction:Dot(wall.HitNormal) < 0 then
        direction = direction - wall.HitNormal * direction:Dot(wall.HitNormal)
    end
    return {pos = LocalToWorld(-profile.tip, angle_zero, tip, angle), ang = angle, tip = tip,
        wallNormal = wall.Hit and not wall.StartSolid and wall.HitNormal.z < 0.60 and wall.HitNormal or nil,
        gripShift = gripShift, contact = contact and floor or nil, velocity = direction, facing = facing}
end

function SWEP:SetupDataTables()
    arc9().SetupDataTables(self)
    self:NetworkVar("Int", "ToolPhase")
    self:NetworkVar("Float", "ToolPhaseTime")
    self:NetworkVar("Float", "ToolHolsterLength")
    self:NetworkVar("Float", "ToolCycleStart")
    self:NetworkVar("Float", "ToolExitWeight")
    self:NetworkVar("Vector", "ToolTransition")
    self:NetworkVar("Vector", "ToolContactPoint")
    self:NetworkVar("Vector", "ToolContactNormal")
    self:NetworkVar("Int", "ToolContactMaterial")
    self:SetNoPresets(true)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:DoPrimaryAttack() end
function SWEP:NPC_PrimaryAttack() end
function SWEP:MeleeAttack() end
function SWEP:MeleeAttackShoot() end
function SWEP:CalcView() end
function SWEP:DrawHUD() end
function SWEP:DoTPIK() end

function SWEP:CanOperate(owner)
    if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() or owner:GetActiveWeapon() ~= self
        or owner:InVehicle() or owner:IsPlayingTaunt() or owner.ARC9_HoldingProp then return false end
    return true
end

function SWEP:SetToolState(state, now, holsterLength)
    local _, _, weight, visible, rotor, speed = self:GetToolMotion(now)
    local profile = self:GetToolProfile()
    self:SetToolTransition(Vector(profile.spin and rotor % (1 / profile.spin) or 0, speed, visible))
    self:SetToolExitWeight(weight)
    if holsterLength then self:SetToolHolsterLength(holsterLength) end
    self:SetToolPhaseTime(now)
    self:SetToolPhase(state)
end

function SWEP:SetToolContact(trace)
    if not trace or not trace.Hit then
        self:SetToolContactNormal(vector_origin)
        return
    end
    self:SetToolContactPoint(trace.HitPos)
    self:SetToolContactMaterial(trace.MatType or 0)
    self:SetToolContactNormal(trace.HitNormal)
end

function SWEP:ResetTool()
    self:SetToolContact()
    self:SetToolPhase(phase.stowed)
    self:SetToolPhaseTime(CurTime())
    self:SetToolCycleStart(0)
    self:SetToolExitWeight(0)
    self:SetToolHolsterLength(0)
    self:SetToolTransition(vector_origin)
    self.ToolNextCheck = nil
    self.ToolLostContact = nil
    self.ToolHolsterEnd = nil
end

function SWEP:Deploy()
    local profile = self:GetToolProfile()
    if not profile or not arc9().Deploy(self) then return false end
    if SERVER or self:GetOwner() == LocalPlayer() then
        self:ResetTool()
        self:SetToolState(phase.draw, CurTime())
    end
    return true
end

function SWEP:Holster(nextWeapon)
    local result = arc9().Holster(self, nextWeapon)
    if SERVER or self:GetOwner() == LocalPlayer() then
        if result then
            self:ResetTool()
        elseif self:GetHolsterTime() > CurTime() and self:GetToolPhase() ~= phase.holster then
            local now = CurTime()
            self.ToolHolsterEnd = self:GetHolsterTime()
            self:SetToolContact()
            self:SetToolState(phase.holster, now, self.ToolHolsterEnd - now)
        end
    end
    return result
end

function SWEP:OnDrop()
    self:ResetTool()
    arc9().OnDrop(self)
end

function SWEP:OwnerChanged()
    if SERVER then self:ResetTool() end
    if CLIENT then
        self:ReleaseToolModels()
        arc9().OwnerChanged(self)
    end
end

function SWEP:ClientHolster()
    arc9().ClientHolster(self)
    if CLIENT then self:ReleaseToolModels() end
end

function SWEP:OnRemove()
    if CLIENT then self:ReleaseToolModels() end
    arc9().OnRemove(self)
end

function SWEP:TraceToolAim(owner, profile)
    local direction = owner:GetAimVector()
    local start = owner:GetShootPos()
    local filter = {owner, self}
    if profile.contact ~= "floor" then
        return util.TraceLine({start = start, endpos = start + direction * profile.range, filter = filter, mask = MASK_SOLID}), direction
    end

    local now = CurTime()
    local _, _, weight, visible = self:GetToolMotion(now)
    local cycle = self:GetToolStroke(now, profile)
    return self:GetMopPose(owner, profile, weight, cycle, 1 - visible, 0).contact, direction
end

function SWEP:GetToolContact(owner, profile)
    local trace = self:TraceToolAim(owner, profile)
    if not trace or trace.HitSky or not trace.Hit then return profile.freeAir == true end
    if trace.StartSolid then return profile.contact ~= "floor" end
    local ent = trace.Entity
    if IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then return profile.freeAir == true end
    return true, trace
end

function SWEP:EndToolStroke(state, now)
    self:SetToolContact()
    self.ToolLostContact = nil
    self:SetToolState(state, now)
end

function SWEP:PrimaryAttack()
    if CLIENT then return end
    local state, now = self:GetToolPhase(), CurTime()
    if state ~= phase.idle or self:GetHolsterTime() ~= 0 or self:GetAnimLockTime() > now
        or not self:CanOperate(self:GetOwner()) then return end

    local profile = self:GetToolProfile()
    if not profile then return end
    self:SetToolCycleStart(0)
    self:SetToolState(phase.start, now)
    self.ToolNextCheck = now + stateLength(self, phase.start)
end

function SWEP:Think()
    arc9().Think(self)
    if CLIENT then return end

    local state, now = self:GetToolPhase(), CurTime()
    if state == phase.idle or state == phase.stowed then return end
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:Alive() or owner:GetActiveWeapon() ~= self then
        self:ResetTool()
        return
    end
    if state == phase.holster then
        if now > (self.ToolHolsterEnd or self:GetHolsterTime()) + 0.15 then
            self:SetHolsterTime(0)
            self:SetHolster_Entity(NULL)
            self:SetToolState(phase.draw, now)
            self.ToolHolsterEnd = nil
        end
        return
    end
    local elapsed = now - self:GetToolPhaseTime()
    if state == phase.draw or state == phase.stop then
        if elapsed >= stateLength(self, state) then self:SetToolState(phase.idle, now) end
        return
    end

    local profile = self:GetToolProfile()
    if not self:CanOperate(owner) or not owner:KeyDown(IN_ATTACK) then
        self:EndToolStroke(phase.stop, now)
        return
    end
    if state == phase.slip and elapsed < duration.slip then return end
    if now < (self.ToolNextCheck or 0) then return end
    self.ToolNextCheck = now + 0.06

    local accepted, trace = self:GetToolContact(owner, profile)
    if state == phase.slip then
        if accepted then
            self:SetToolCycleStart(0)
            self:SetToolState(phase.start, now)
            self.ToolNextCheck = now + stateLength(self, phase.start)
        end
        return
    end
    if not accepted then
        self:SetToolContact()
        self.ToolLostContact = self.ToolLostContact or now
        if state == phase.work and now - self.ToolLostContact < 0.13 then return end
        self:EndToolStroke(phase.slip, now)
        return
    end

    self.ToolLostContact = nil
    self:SetToolContact(trace)
    if state == phase.start then
        self:SetToolCycleStart(now)
        self:SetToolState(phase.work, now)
    end
end

if SERVER then
    hook.Add("PlayerDeath", "NewTools.StopOnDeath", function(ply)
        for _, wep in ipairs(ply:GetWeapons()) do
            if IsValid(wep) and wep.IsNewTool then wep:ResetTool() end
        end
    end)
end

if CLIENT then
    include("new_tools/cl_feedback.lua")(SWEP, phase)
    include("new_tools/cl_grip.lua")(SWEP, phase, smooth)
end

