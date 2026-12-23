-- oink.industries
-- lua source: addons/deceive/lua/entities/sent_disguise_drawer/cl_init.lua
include("shared.lua")

-- Affiche le modèle de l'armoire sur le client.
function ENT:Draw()
	self:DrawModel()
end

