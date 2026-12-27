-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_generator/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function ENT:Initialize()
	zgo2.Generator.Initialize(self)
end

// SUNSET PERF 22/12/2026 : RENDERGROUP_BOTH = Draw puis DrawTranslucent. L'affichage n'est dessine qu'au 2e passage.
function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:DrawModel()
	zgo2.Generator.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function ENT:Think()
	zgo2.Generator.OnThink(self)

	// SUNSET PERF 22/12/2026 : a chaque image seulement s'il vibre pres du joueur (150 u et fondu de 3 s : VibrationSystem
	// de zclib), sinon 10 fois par seconde
	local t = self:GetTable()
	if (t.ExaustEffect or CurTime() < (t.VibrationChange or 0) + 3.2) and zclib.util.InDistance(self:GetPos(), LocalPlayer():GetPos(), 150) then return end
	self:SetNextClientThink(CurTime() + 0.1)
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function ENT:OnRemove()
	zgo2.Generator.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

