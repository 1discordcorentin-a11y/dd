-- oink.industries
-- lua source: addons/deceive/lua/entities/sent_disguise_crate/cl_init.lua
include("shared.lua")

-- Affiche le modèle lorsque la caisse est disponible.
function ENT:Draw()
	if not self:GetExhausted() then self:DrawModel() end
end

