-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_merydianlfs_bo105_gunpod/cl_init.lua
include("shared.lua")
function ENT:OnFrame()
	MarnalConvert.Frame(self)
end

function ENT:OnRemoved()
	MarnalConvert.RemoveVisuals(self)
end

MarnalHeliHUD.Install(ENT)

