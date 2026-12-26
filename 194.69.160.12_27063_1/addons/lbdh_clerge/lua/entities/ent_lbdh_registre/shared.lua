-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_registre/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_gmodentity"
ENT.PrintName      = "Registre paroissial"
ENT.Author         = "LBDH"
ENT.Category       = "LBDH - Clergé"
ENT.Spawnable      = true
ENT.AdminOnly      = true
ENT.RenderGroup    = RENDERGROUP_OPAQUE

ENT.Echelle        = 1.35
ENT.LBDH_PorteeIndice = 120

function ENT:LBDH_Indice(ply)
    return "Consulter le registre paroissial"
end

