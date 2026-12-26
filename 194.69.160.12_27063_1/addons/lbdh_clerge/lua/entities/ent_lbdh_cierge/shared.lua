-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_cierge/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_gmodentity"
ENT.PrintName      = "Cierge"
ENT.Author         = "LBDH"
ENT.Category       = "LBDH - Clergé"
ENT.Spawnable      = true
ENT.AdminOnly      = true
ENT.RenderGroup    = RENDERGROUP_BOTH

-- Aucun cierge dans le contenu de base ni dans la collection : le corps et le
-- bougeoir sont un fût HL2 (29 × 29 × 45, origine au pied) redimensionné au
-- rendu. Le serveur, lui, n'utilise qu'une boîte de collision.
ENT.ModeleBase     = "models/props_c17/oildrum001.mdl"
ENT.Boite          = { Vector(-2.6, -2.6, 0), Vector(2.6, 2.6, 12.5) }
ENT.HauteurSocle   = 1.2
ENT.HauteurCierge  = 10.5 -- cierge neuf

ENT.LBDH_PorteeIndice = 110

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Allume")
    self:NetworkVar("Float", 0, "Debut") -- début de la combustion
    self:NetworkVar("Float", 1, "Fin")   -- extinction prévue (0 = jamais)
end

-- 1 = neuf, 0 = consumé. Un cierge fixé ne se consume pas.
function ENT:Reste()
    local debut, fin = self:GetDebut(), self:GetFin()
    if fin <= 0 or fin <= debut then return 1 end
    return math.Clamp((fin - CurTime()) / (fin - debut), 0, 1)
end

function ENT:LBDH_Indice(ply)
    local L = LBDH_Clerge
    if not self:GetAllume() then return "Allumer le cierge" end
    if L and (L.Peut(ply, "cierge") or ply:IsAdmin()) then return "Éteindre le cierge" end
    return nil
end

