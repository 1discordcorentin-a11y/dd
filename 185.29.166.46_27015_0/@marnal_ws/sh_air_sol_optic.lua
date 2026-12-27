-- oink.industries
-- lua source: @marnal_ws/sh_air_sol_optic.lua
local Optic = {}
Optic.__index = Optic

function Optic.New(vehicle, pivotBone, fallback, eyeOffset)
return setmetatable({
vehicle = vehicle,
pivotBone = pivotBone,
fallback = fallback,
eyeOffset = eyeOffset,
}, Optic)
end

function Optic:Update(controller, driver, eyeAngles)
driver = driver or controller:GetDriver()
if IsValid(driver) and not driver:lvsKeyDown("FREELOOK") then
self.angles = eyeAngles or controller:GetAimVector():Angle()
end
end

function Optic:View()
local vehicle = self.vehicle
local angles = self.angles or vehicle:GetAngles()
local bone = vehicle:LookupBone(self.pivotBone)
local matrix = bone and vehicle:GetBoneMatrix(bone)
local pivot = matrix and matrix:GetTranslation() or vehicle:LocalToWorld(self.fallback)
return {Pos = pivot + angles:Forward() * self.eyeOffset, Ang = angles}
end

function Optic:CalcView(controller, driver, pos, angles, fov, pod)
self:Update(controller, driver, angles)
local zoom = driver:lvsKeyDown("ZOOM")
if pod:GetThirdPersonMode() and not zoom then
return self.vehicle:LVSCalcView(driver, pos, angles, fov, pod)
end

local view = self:View()
local zoomFov = self.zoomFov or 45
if zoom then
local zoomIn = driver:KeyDown(IN_FORWARD) and 1 or 0
local zoomOut = driver:KeyDown(IN_BACK) and 1 or 0
zoomFov = math.Clamp(zoomFov + (zoomOut - zoomIn) * FrameTime() * 120, 10, 75)
self.zoomFov = zoomFov
end
return {origin = view.Pos, angles = view.Ang, fov = zoom and zoomFov or fov, drawviewer = false}
end

function Optic:Trace()
local view = self:View()
return util.TraceLine({
start = view.Pos,
endpos = view.Pos + view.Ang:Forward() * 500000,
filter = self.vehicle:GetCrosshairFilterEnts(),
})
end

function Optic:Guide(missile)
missile.GetTargetPos = function(projectile)
if IsValid(self.vehicle) then return self:Trace().HitPos end
return projectile:GetPos() + projectile:GetForward() * 500000
end
missile:SetTurnSpeed(1)
missile:SetTarget(self.vehicle)
end

return Optic

