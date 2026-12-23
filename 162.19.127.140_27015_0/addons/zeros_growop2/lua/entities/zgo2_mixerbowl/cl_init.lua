-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_mixerbowl/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

function ENT:Initialize()
	zgo2.MixerBowl.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

function ENT:Draw()
	self:DrawModel()
	zgo2.MixerBowl.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

function ENT:Think()
	zgo2.MixerBowl.Think(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

