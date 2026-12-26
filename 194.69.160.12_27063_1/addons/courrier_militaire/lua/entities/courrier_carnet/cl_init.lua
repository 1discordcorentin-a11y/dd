-- oink.industries
-- lua source: addons/courrier_militaire/lua/entities/courrier_carnet/cl_init.lua
--[[ ENTITÉ — Archives du courrier (client) : étiquette 3D2D ]]--

include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

-- Étiquette dessinée avec LimuleLib v3 (lua/courrier_militaire/cl_etiquettes.lua).
function ENT:DrawTranslucent()
	if COURRIER and COURRIER.DessinerEtiquetteArchives then COURRIER.DessinerEtiquetteArchives(self) end
end

