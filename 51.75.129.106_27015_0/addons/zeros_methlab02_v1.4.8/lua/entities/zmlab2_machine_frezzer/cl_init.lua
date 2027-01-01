-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/entities/zmlab2_machine_frezzer/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 33f56521df377004301dcf7ac8ae3e37aa9274160667e64d185445c32a432b7e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

function ENT:Initialize()
	zmlab2.Frezzer.Initialize(self)
end

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 503159e145157bd5c16a1b221b564f22d13a5e325631046adf4473facaec61d4

function ENT:Draw()
	self:DrawModel()
	zmlab2.Frezzer.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 964f482cbb8fc64ecdc3b0a6315542d2c853b272ef7871b29b57ac0d581f9cbf

function ENT:Think()
    zmlab2.Frezzer.Think(self)
	self:SetNextClientThink(CurTime())
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:OnRemove()
    zmlab2.Frezzer.OnRemove(self)
end

