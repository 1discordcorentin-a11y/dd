-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_blackboard/cl_init.lua
include("shared.lua")

function ENT:Draw()
	Aeris.Academy:DrawBoard(self)
end

function ENT:DrawTranslucent()
	Aeris.Academy:DrawProjection(self)
end

function ENT:OnRemove(bFullUpdate)
	if bFullUpdate then return end

	local tCanvas = Aeris.Academy:GetCanvas(self)
	if tCanvas then tCanvas:Destroy() end
end

