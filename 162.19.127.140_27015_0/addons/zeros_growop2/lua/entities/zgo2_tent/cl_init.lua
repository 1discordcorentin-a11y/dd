-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_tent/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

function ENT:Initialize()
	zgo2.Tent.Initialize(self)
end

function ENT:Draw()
	self:DrawModel()
	zgo2.Tent.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

function ENT:Think()
	zgo2.Tent.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

