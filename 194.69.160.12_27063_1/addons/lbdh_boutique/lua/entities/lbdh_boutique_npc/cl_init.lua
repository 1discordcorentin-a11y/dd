-- oink.industries
-- lua source: addons/lbdh_boutique/lua/entities/lbdh_boutique_npc/cl_init.lua
include("shared.lua")

--[[ PNJ de la boutique : le modèle, et son étiquette (« Boutique », « [E] Ouvrir »).
     10/11 : l'étiquette est dessinée avec LimuleLib v3 par lua/lbdh_boutique/cl_etiquette.lua (chargé par le
     chargeur de l'addon). Avant : LimuleLib.UI.Draw3D2D (v2), et un repli sur deux polices Roboto créées ici. ]]

function ENT:Draw(flags)
    self:DrawModel(flags)

    local B = LBDH_BOUTIQUE
    if B and B.Etiquette then B.Etiquette(self, flags) end
end

