-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/entities/realistic_woodcutter_axemodel/cl_init.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:Draw()
	if LocalPlayer():GetNWBool("axebuyed") == true then
		self:DrawModel()  
	end  
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4

