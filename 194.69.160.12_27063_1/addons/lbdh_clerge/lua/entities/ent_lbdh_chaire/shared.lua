-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_chaire/shared.lua
-- Classe historique « chaire » gardée : c'est désormais le missel d'autel,
-- posé sur l'autel ou la chaire de l'église de la carte.
ENT.Type           = "anim"
ENT.Base           = "base_gmodentity"
ENT.PrintName      = "Missel d'autel (messe)"
ENT.Author         = "LBDH"
ENT.Category       = "LBDH - Clergé"
ENT.Spawnable      = true
ENT.AdminOnly      = true
ENT.RenderGroup    = RENDERGROUP_BOTH

ENT.Echelle        = 1.7
ENT.LBDH_PorteeIndice = 120

function ENT:LBDH_Indice(ply)
    local L = LBDH_Clerge
    if not L then return nil end

    local etape = self:GetNW2String("lbdh_messe", "")
    if L.Peut(ply, "messe") then
        return etape ~= "" and ("Missel · messe en cours (" .. etape .. ")") or "Célébrer la messe"
    end
    return etape ~= "" and ("Messe en cours · " .. etape) or "Missel d'autel"
end

