-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_seed/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")

function ENT:Initialize()
    zgo2.Seed.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

function ENT:Think()
	zgo2.Seed.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

function ENT:Draw()
	self:DrawModel()
	zgo2.Seed.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

