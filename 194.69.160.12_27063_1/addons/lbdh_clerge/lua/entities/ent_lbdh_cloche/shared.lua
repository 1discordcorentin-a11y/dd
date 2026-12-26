-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_cloche/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_gmodentity"
ENT.PrintName      = "Cloche d'église"
ENT.Author         = "LBDH"
ENT.Category       = "LBDH - Clergé"
ENT.Spawnable      = true
ENT.AdminOnly      = true
ENT.RenderGroup    = RENDERGROUP_OPAQUE

-- Une cloche est en haut du clocher, loin de la touche E : on la sonne en la
-- regardant depuis le sol (portée de l'indice et de l'action).
ENT.LBDH_PorteeIndice = 1800

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "SonneDebut")
    self:NetworkVar("String", 0, "Motif")
end

function ENT:LBDH_Indice(ply)
    local L = LBDH_Clerge
    if not L then return nil end
    if L.Peut(ply, "cloche") or L.Config.Cloche.OuverteATous then
        return "Sonner la cloche"
    end
    return nil
end

