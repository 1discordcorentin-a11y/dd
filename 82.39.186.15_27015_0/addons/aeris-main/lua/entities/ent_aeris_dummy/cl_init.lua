-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_dummy/cl_init.lua
include("shared.lua")

local CFG = Aeris.Dummy.Config
local BODY_BONE = 1

function ENT:StartSway(attacker)
	local direction = self:GetPos() - attacker:GetPos()
	direction.z = 0

	self.swayAxis = self:WorldToLocalAngles(direction:Angle()):Forward()
	self.swayAt = CurTime()
end

function ENT:Think()
	if not self.swayAt then return end

	local sway = CFG.Sway
	local progress = (CurTime() - self.swayAt) / sway.Duration
	if progress >= 1 then
		self.swayAt = nil
		self:ManipulateBoneAngles(BODY_BONE, angle_zero)

		return
	end

	local tilt = math.sin(progress * sway.Swings * math.pi) * (1 - progress) ^ 2 * sway.Angle
	self:ManipulateBoneAngles(BODY_BONE, Angle(self.swayAxis.y * tilt, 0, self.swayAxis.x * tilt))
end

function ENT:Draw()
	self:DrawModel()
end

