-- oink.industries
-- lua source: addons/aeris-main/lua/entities/egg_projectile/cl_init.lua
include("shared.lua")

function ENT:Think()
	if not self:GetFlying() then
		self:SetNextClientThink(CurTime() + 0.05)

		return true
	end

	local flDuration = math.max(self:GetThrowDuration(), 0.01)
	local flElapsed = CurTime() - self:GetThrowTime()
	local flT = math.Clamp(flElapsed / flDuration, 0, 1)
	local flSpin = flElapsed * self:GetSpinSpeed()

	self:SetPos(self:CalcArcPosition(flT))
	self:SetAngles(self:CalcArcAngles(flT, flSpin))
	self:SetNextClientThink(CurTime())

	return true
end

function ENT:Draw()
	self:DrawModel()
end

