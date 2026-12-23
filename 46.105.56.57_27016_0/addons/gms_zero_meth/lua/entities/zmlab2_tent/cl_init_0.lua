-- oink.industries
-- lua source: addons/gms_zero_meth/lua/entities/zmlab2_tent/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zmlab2.Tent.Initialize(self)
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	zmlab2.Tent.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

function ENT:Think()
	zmlab2.Tent.OnThink(self)
	-- SUNSET PERF 22/12/2026 : chaque image seulement pendant l'apercu ou la construction, sinon 4 a 10 fois par seconde
	local delai = 0.25
	if zmlab2.ThinkProche(self, 2000) then
		local etat = self:GetBuildState()
		delai = (etat == 0 or etat == 1) and 0 or 0.1
	end
	self:SetNextClientThink(CurTime() + delai)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:OnRemove()
	zmlab2.Tent.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

