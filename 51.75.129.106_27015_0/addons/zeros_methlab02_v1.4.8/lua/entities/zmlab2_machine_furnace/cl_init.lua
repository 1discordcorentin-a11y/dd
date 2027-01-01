-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/entities/zmlab2_machine_furnace/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 33f56521df377004301dcf7ac8ae3e37aa9274160667e64d185445c32a432b7e

function ENT:Initialize()
	zmlab2.Furnace.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 964f482cbb8fc64ecdc3b0a6315542d2c853b272ef7871b29b57ac0d581f9cbf

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	zmlab2.Furnace.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

function ENT:OnRemove()
	zmlab2.Furnace.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 503159e145157bd5c16a1b221b564f22d13a5e325631046adf4473facaec61d4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f7a6cf6b69381daa018eeb7b28304b1dbbdf2774499a979b5b0b8b66cebe9143

