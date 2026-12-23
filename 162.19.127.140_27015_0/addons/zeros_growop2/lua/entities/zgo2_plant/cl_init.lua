-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_plant/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

function ENT:Initialize()
	zgo2.Plant.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

function ENT:Draw()
	zgo2.Plant.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

function ENT:Think()
	zgo2.Plant.OnThink(self)
	self:SetNextClientThink(CurTime() + 1)
    return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

function ENT:OnRemove()
	zgo2.Plant.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

