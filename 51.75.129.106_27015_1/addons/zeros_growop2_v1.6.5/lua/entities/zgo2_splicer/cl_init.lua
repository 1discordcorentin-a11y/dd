-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_splicer/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:Initialize()
	zgo2.Splicer.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4

function ENT:Draw()
	self:DrawModel()
	zgo2.Splicer.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

function ENT:Think()
	zgo2.Splicer.OnThink(self)
end

function ENT:OnRemove()
	zgo2.Splicer.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4

