-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_plank_bundle/cl_init.lua
include("shared.lua")

local FW = ForestWorks


function ENT:VisualKey()
	local def = FW.Items[self:GetItemID()]

	return def and def.kind == "plank_refined" and "PlankRefined" or self.ModelKey
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local def = FW.Items[self:GetItemID()]
	local pos, angles = self:GetPos(), self:GetAngles()
	local hidden, placed = FW.Carry.Placing(self:GetFWOwner(), self:GetDropAt(), pos, angles, nil, "bundle")

	if hidden then return end
	if not placed then pos, angles = FW.Visual.Arrival(self:GetDropFrom(), pos, angles, self:GetDropAt(), 0.5) end

	FW.Visual.Draw(visual, pos, angles, { species = def and def.species })

	if def and def.kind == "plank_refined" then FW.Visual.BundleStraps(pos, angles, def.species, self:GetQuality()) end
end

function ENT:DrawTranslucent()
end

