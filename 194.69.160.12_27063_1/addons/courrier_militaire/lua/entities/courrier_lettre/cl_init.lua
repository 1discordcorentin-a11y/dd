-- oink.industries
-- lua source: addons/courrier_militaire/lua/entities/courrier_lettre/cl_init.lua
--[[ ENTITÉ — Lettre physique (client) : rendu + invite « E pour lire » ]]--

include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

-- Étiquette qui fait face au joueur (type, objet, « [ E ] pour lire »), dessinée avec LimuleLib v3
-- (lua/courrier_militaire/cl_etiquettes.lua).
function ENT:DrawTranslucent()
	if COURRIER and COURRIER.DessinerEtiquetteLettre then COURRIER.DessinerEtiquetteLettre(self) end
end

