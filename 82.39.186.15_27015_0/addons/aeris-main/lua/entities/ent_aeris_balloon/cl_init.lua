-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_balloon/cl_init.lua
include("shared.lua")

local BOUNDS_MINS, BOUNDS_MAXS = Vector(-210, -210, -10), Vector(210, 210, 460)
local SWAY_ROLL, SWAY_PITCH = 1.1, 0.8
local DOCKED_SWAY = 0.35

function ENT:Initialize()
	self:SetRenderBounds(BOUNDS_MINS, BOUNDS_MAXS)
	self.sway = 0
	self.carrier = {cycle = 0, rate = Aeris.Balloon.Config.Carrier.Rates.dock, lean = 0}
end

function ENT:Think()
	local isFlying = self:GetState() == Aeris.Balloon.States.FLYING
	self.sway = math.Approach(self.sway, isFlying and 1 or DOCKED_SWAY, FrameTime() * 0.3)
	Aeris.Balloon.UpdateCarrier(self)
	Aeris.Balloon.UpdateSounds(self)
end

function ENT:Draw()
	local time = CurTime()
	local ang = self:GetAngles()
	ang.p = math.sin(time * 0.7) * SWAY_PITCH * self.sway
	ang.r = math.sin(time * 0.9) * SWAY_ROLL * self.sway
	self:SetRenderAngles(ang)

	local alpha = Aeris.Balloon.GetVisibility(self)
	if alpha <= 0 then return end

	render.SetBlend(alpha)
	self:DrawModel()
	Aeris.Balloon.DrawCarrier(self, ang)
	render.SetBlend(1)
end

function ENT:OnRemove()
	Aeris.Balloon.StopSounds(self)
	Aeris.Balloon.RemoveCarrier(self)
end

