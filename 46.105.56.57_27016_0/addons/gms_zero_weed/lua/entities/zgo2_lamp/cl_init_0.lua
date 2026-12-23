-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_lamp/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zgo2.Lamp.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

// SUNSET PERF 22/12/2026 : RENDERGROUP_BOTH = Draw puis DrawTranslucent. Boutons et jauge dessines qu'au 2e passage ;
// les halos restent aux deux (ils s'additionnent, l'eclat ne change pas).
function ENT:Draw()
	self:DrawModel()
	if zgo2.Lamp.EmittingLight(self) then zgo2.Lamp.PixVisLight(self) end
end

function ENT:DrawTranslucent()
	self:DrawModel()
	zgo2.Lamp.OnDraw(self)
end

function ENT:Think()
	zgo2.Lamp.OnThink(self)
	// SUNSET PERF 22/12/2026 : 10 fois par seconde suffisent, avant a chaque image
	self:SetNextClientThink(CurTime() + 0.1)
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

function ENT:OnRemove()
	zgo2.Lamp.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

