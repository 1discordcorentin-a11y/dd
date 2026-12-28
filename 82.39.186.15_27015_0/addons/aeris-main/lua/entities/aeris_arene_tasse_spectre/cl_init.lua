-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_arene_tasse_spectre/cl_init.lua
include("shared.lua")

local CUP_CLASS = "aeris_arene_tasse_spectre"
local CAMERA_BACK = 260
local CAMERA_UP = 140
local CAMERA_HULL = Vector(4, 4, 4)
local SPIN_SPEED = 180
local DRIVEN_FLAG = "AerisAreneSpectreDriven"

function ENT:Draw()
	local now = CurTime()
	local elapsed = now - (self.LastSpinTime or now)
	self.LastSpinTime = now
	if self:GetNWBool(DRIVEN_FLAG) then self.SpinYaw = ((self.SpinYaw or 0) + elapsed * SPIN_SPEED) % 360 end
	local spin = Matrix()
	spin:Rotate(Angle(0, self.SpinYaw or 0, 0))
	self:EnableMatrix("RenderMultiply", spin)
	self:DrawModel()
end

hook.Add("CalcVehicleView", "aeris/arenes/spectre/teacup-camera", function(vehicle, ply, view)
	local cup = vehicle:GetParent()
	if not IsValid(cup) or cup:GetClass() ~= CUP_CLASS then return end
	local target = cup:GetPos() + Vector(0, 0, CAMERA_UP * 0.5)
	local wanted = target - view.angles:Forward() * CAMERA_BACK + Vector(0, 0, CAMERA_UP * 0.5)
	local trace = util.TraceHull({
		start = target,
		endpos = wanted,
		mins = -CAMERA_HULL,
		maxs = CAMERA_HULL,
		filter = {cup, vehicle, ply},
		mask = MASK_SOLID,
	})
	view.origin = trace.HitPos
	view.drawviewer = true

	return view
end)

