-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_seed/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")

function ENT:Initialize()
    zgo2.Seed.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

function ENT:Think()
	zgo2.Seed.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

function ENT:Draw()
	self:DrawModel()
	zgo2.Seed.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

