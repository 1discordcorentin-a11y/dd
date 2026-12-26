-- oink.industries
-- lua source: addons/courrier_militaire/lua/entities/courrier_boite_all/cl_init.lua
--[[ ENTITÉ — Boîte aux lettres · Wehrmacht (client) : enseigne 3D2D partagée ]]--

include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	if COURRIER and COURRIER.DessinerEnseigneBoite then COURRIER.DessinerEnseigneBoite(self) end
end

