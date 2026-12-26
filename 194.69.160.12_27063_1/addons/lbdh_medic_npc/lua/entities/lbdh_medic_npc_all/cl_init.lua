-- oink.industries
-- lua source: addons/lbdh_medic_npc/lua/entities/lbdh_medic_npc_all/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    -- Rendu commun aux deux PNJ : lua/lbdh_medic_npc/cl_panneau.lua
    if LBDH_MEDIC and LBDH_MEDIC.DessinerPanneau then
        LBDH_MEDIC.DessinerPanneau(self)
    end
end

