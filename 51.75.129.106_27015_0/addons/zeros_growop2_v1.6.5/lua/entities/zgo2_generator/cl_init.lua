-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_generator/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

function ENT:Initialize()
	zgo2.Generator.Initialize(self)
end

function ENT:Draw()
	self:DrawModel()
	zgo2.Generator.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:Think()
	zgo2.Generator.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

function ENT:OnRemove()
	zgo2.Generator.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

