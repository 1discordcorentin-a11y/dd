-- oink.industries
-- lua source: addons/lbdh_workshop_npc/lua/entities/lbdh_pnj_base/cl_init.lua
include("shared.lua")

-- L'étiquette au-dessus du PNJ (icône, titre, action) est dessinée par lua/lbdh_workshop_npc/client/10_etiquette.lua
-- (LimuleLib v3). Sans la lib, l'addon n'est pas chargé : le PNJ est dessiné seul.
function ENT:Draw(flags)
    self:DrawModel(flags)
    local P = LBDH_PNJ
    if P and P.Etiquette then P.Etiquette(self, flags) end
end

