-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lfs_grdn_sa341f/cl_init.lua
include("shared.lua")
function ENT:OnFrame()
	MarnalConvert.Frame(self)
end

function ENT:OnRemoved()
	MarnalConvert.RemoveVisuals(self)
end

MarnalHeliHUD.Install(ENT)

