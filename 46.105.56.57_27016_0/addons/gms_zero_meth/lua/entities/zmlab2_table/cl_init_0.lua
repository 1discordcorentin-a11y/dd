-- oink.industries
-- lua source: addons/gms_zero_meth/lua/entities/zmlab2_table/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:Initialize()
	zmlab2.Table.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Draw()
	self:DrawModel()
	zmlab2.Table.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Think()
	zmlab2.Table.Think(self)
	-- SUNSET PERF 22/12/2026 : de loin, 4 fois par seconde suffisent
	self:SetNextClientThink(CurTime() + (zmlab2.ThinkProche(self, 1500) and 0 or 0.25))

	return true
end

function ENT:OnRemove()
	zmlab2.Table.OnRemove(self)
end

