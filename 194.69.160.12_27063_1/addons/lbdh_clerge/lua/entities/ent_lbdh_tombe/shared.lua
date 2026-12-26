-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_tombe/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_gmodentity"
ENT.PrintName      = "Tombe"
ENT.Author         = "LBDH"
ENT.Category       = "LBDH - Clergé"
ENT.Spawnable      = true
ENT.AdminOnly      = true
ENT.RenderGroup    = RENDERGROUP_OPAQUE

ENT.LBDH_PorteeIndice = 120

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Defunt")
    self:NetworkVar("String", 1, "Dates")
    self:NetworkVar("String", 2, "Epitaphe")
    self:NetworkVar("Int", 0, "Style")
    self:NetworkVar("Int", 1, "Lettres") -- L.LettresTombe ; 0 = noires
    self:NetworkVar("Bool", 0, "Croix")
    self:NetworkVar("Bool", 1, "Gravee")
end

function ENT:LBDH_Indice(ply)
    local L = LBDH_Clerge
    if L and L.Peut(ply, "tombe") then
        return self:GetGravee() and "Regraver la tombe" or "Graver la tombe"
    end
    if self:GetGravee() then return "Se recueillir" end
    return nil
end

