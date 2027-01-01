-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/sh_coffre.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : coffre de la banque (partagé) — 1.6.0
    Un coffre par personnage (conteneur « coffre:<id du personnage> » de la table lp_inventaires),
    10 cases, 15 VIP, 20 VIP+. Cases au-delà du statut actuel (VIP expiré) : on peut seulement les vider.
---------------------------------------------------------------------------]]
local cfg = LPInv.Config

LPInv.MAX_COFFRE = 20
LPInv.ACCES_COFFRES = "lp_mod_coffres"   -- 1.6.1 : page « Banque d'armes » du panneau staff (F6)
-- actions (réseau : UInt3)
LPInv.OPC = { DEPOSER = 1, RETIRER = 2, DEPOSER_MAIN = 3, FERMER = 4 }

function LPInv.NiveauVIP(ply) return IsValid(ply) and ply:GetNW2Int("LP_VIP_Niveau", 0) or 0 end

function LPInv.CasesCoffre(ply)
    local c, n = cfg.Coffre, LPInv.NiveauVIP(ply)
    local v = (n >= 2 and c.CasesVIPPlus) or (n >= 1 and c.CasesVIP) or c.Cases
    return math.Clamp(v, 1, LPInv.MAX_COFFRE)
end

-- ce que demande une case verrouillée (affichage)
function LPInv.StatutCaseCoffre(k)
    local c = cfg.Coffre
    if k <= c.Cases then return nil end
    if k <= c.CasesVIP then return "VIP" end
    return "VIP+"
end

