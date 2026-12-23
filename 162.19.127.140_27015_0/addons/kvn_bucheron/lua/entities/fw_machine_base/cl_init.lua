-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_machine_base/cl_init.lua
include("shared.lua")

local FW = ForestWorks

function ENT:Draw()
	local visual = self:GetVisual()
	if visual then FW.Visual.Draw(visual, self:GetPos(), self:GetAngles(), { spinning = self:GetWorking() }) end
end

function ENT:StatusLine(workingKey, hintKey)
	local blocked = self:GetBlocked()
	if blocked == self.BLOCK_FUEL then return FW.L("panel_no_fuel") end
	if blocked == self.BLOCK_POWER or not self:GetPowered() then return FW.L("panel_no_power") end
	if self:GetWorking() then return FW.L(workingKey) .. " · " .. FW.L("panel_queue", self:GetQueueCount()) end

	return FW.L(hintKey)
end

