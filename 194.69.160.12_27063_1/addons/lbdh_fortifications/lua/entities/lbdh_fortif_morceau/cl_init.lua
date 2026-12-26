-- oink.industries
-- lua source: addons/lbdh_fortifications/lua/entities/lbdh_fortif_morceau/cl_init.lua
include("shared.lua")

-- Invisible : seule sa collision compte (le client la lit dans le .phy du modele
-- pour predire les deplacements du joueur).
function ENT:Draw()
end

