-- oink.industries
-- lua source: addons/lp_scelles/lua/lp_scelles/sh_scelles.lua
--[[-------------------------------------------------------------------------
    lp_scelles : partagé (droits, constantes réseau)
---------------------------------------------------------------------------]]
LPScelles.MAX = 60
LPScelles.OP = { DEPOSER = 1, DEPOSER_MAIN = 2, RETIRER = 3, DETRUIRE = 4, FERMER = 5 }

-- dépôt : tout agent des forces de l'ordre en service (police, commissaire, RAID)
function LPScelles.PeutDeposer(ply)
    return IsValid(ply) and LPPolice ~= nil and LPPolice.EstAgent ~= nil and LPPolice.EstAgent(ply)
end

-- retrait et destruction : Police judiciaire en service seulement
function LPScelles.PeutRetirer(ply)
    return IsValid(ply) and LPPolice ~= nil and LPPolice.EstPJ ~= nil and LPPolice.EstPJ(ply)
end

function LPScelles.Cases()
    return math.Clamp(LPScelles.Config.Cases or 60, 1, LPScelles.MAX)
end

