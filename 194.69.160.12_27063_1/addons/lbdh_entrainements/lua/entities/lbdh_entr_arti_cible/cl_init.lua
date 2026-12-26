-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_arti_cible/cl_init.lua
include("shared.lua")

-- Le modèle seul : un décor. L'élève ne la reçoit pas pendant son exercice (tir indirect, SetPreventTransmit).
function ENT:Draw()
    self:DrawModel()
end

