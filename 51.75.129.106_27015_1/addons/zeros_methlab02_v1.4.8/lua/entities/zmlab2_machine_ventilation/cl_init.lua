-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/entities/zmlab2_machine_ventilation/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f7a6cf6b69381daa018eeb7b28304b1dbbdf2774499a979b5b0b8b66cebe9143
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 503159e145157bd5c16a1b221b564f22d13a5e325631046adf4473facaec61d4

function ENT:Initialize()
	zmlab2.Ventilation.Initialize(self)
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	zmlab2.Ventilation.Draw(self)
end

function ENT:Think()
	zmlab2.Ventilation.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 964f482cbb8fc64ecdc3b0a6315542d2c853b272ef7871b29b57ac0d581f9cbf

function ENT:OnRemove()
	zmlab2.Ventilation.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

