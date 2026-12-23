-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_log/cl_init.lua
include("shared.lua")

local FW = ForestWorks

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles

	if self:GetSplit() then
		pos, angles = FW.Visual.Split(self:GetDropFrom(), self:GetPos(), self:GetAngles(), self:GetDropAt())
	else

		local hidden, placed = FW.Carry.Placing(self:GetFWOwner(), self:GetDropAt(), self:GetPos(), self:GetAngles(), nil, "log")
		if hidden then return end


		local from, held = self:GetDropFrom(), nil

		if self:GetDropAt() > 0 and CurTime() - self:GetDropAt() < 0.8 then from, held = FW.Visual.CarryStart(self:GetFWOwner(), from) end

		if placed then
			pos, angles = self:GetPos(), self:GetAngles()
		else
			pos, angles = FW.Visual.Arrival(from, self:GetPos(), self:GetAngles(), self:GetDropAt(), nil, held)
		end
	end

	FW.Visual.Draw(visual, pos, angles, { species = self:GetSpecies() })
end

function ENT:DrawTranslucent()
end

