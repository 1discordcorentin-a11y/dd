-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/entities/zmlab2_tent/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zmlab2.Tent.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f7a6cf6b69381daa018eeb7b28304b1dbbdf2774499a979b5b0b8b66cebe9143
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 964f482cbb8fc64ecdc3b0a6315542d2c853b272ef7871b29b57ac0d581f9cbf

function ENT:Draw()
	self:DrawModel()
	zmlab2.Tent.Draw(self)
end

function ENT:Think()
	self:SetNextClientThink(CurTime())
	zmlab2.Tent.OnThink(self)

	return true
end

function ENT:OnRemove()
	zmlab2.Tent.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

