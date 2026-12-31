-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_pj.lua
--[[-------------------------------------------------------------------------
    lp_police : Police judiciaire (partagé) — 1.18.0 (16/12)

    Spécialité « pj » de la police (Config.Specialites.pj) :
      - accessible à partir de Brigadier-chef (gradeMin) ;
      - affectée / retirée par les officiers PN (Lieutenant stagiaire et plus, commissaires) et par le Chef PJ ;
      - page « Enquêtes » de la tablette : toute la PJ et les officiers PN (1.18.1) ;
      - écrou réservé aux PJ dès qu'un PJ est en service (Config.PJ.EcrouReserve).
    Tout est lu dans les variables réseau posées par le serveur (LPPol_Spes, LPPol_GradeNum, LPPol_Chef) :
    mêmes réponses côté client et côté serveur.
---------------------------------------------------------------------------]]
local cfg = LPPolice.Config
local PJ = LPPolice.PJ or {}
LPPolice.PJ = PJ

-- officier de la Police nationale en service : police Lieutenant stagiaire et plus, ou commissaire (pas le RAID)
function LPPolice.EstOfficierPN(ply)
    if not LPPolice.EstAgent(ply) then return false end
    local c = LPPolice.Corps(ply)
    if c == "commissaire" then return true end
    return c == "police" and ply:GetNW2Int("LPPol_GradeNum", 0) >= (cfg.RangOfficier or 8)
end

-- membre de la PJ en service (spécialité + grade minimum)
function LPPolice.EstPJ(ply)
    if not LPPolice.EstAgent(ply) or LPPolice.Corps(ply) ~= "police" then return false end
    local def = cfg.Specialites.pj
    if not def then return false end
    if ply:GetNW2Int("LPPol_GradeNum", 0) < (def.gradeMin or 1) then return false end
    return LPPolice.Specialites(ply).pj == true
end

function LPPolice.EstChefPJ(ply)
    return LPPolice.EstPJ(ply) and ply:GetNW2String("LPPol_Chef", "") == "pj"
end

-- page « Enquêtes » : tous les membres de la PJ en service et les officiers PN
-- (1.18.1, 16/12 : ouverte à toute la PJ ; avant : officiers PN et Chef PJ seulement)
function LPPolice.AccesEnquetes(ply)
    return LPPolice.EstOfficierPN(ply) or LPPolice.EstPJ(ply)
end

-- nombre de PJ en service
function PJ.EnService()
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        if LPPolice.EstPJ(p) then n = n + 1 end
    end
    return n
end

-- l'écrou est-il refusé à cet agent ? (un PJ est en service et l'agent n'est pas PJ)
function PJ.EcrouBloque(agent)
    local c = cfg.PJ
    if not c or not c.EcrouReserve then return false end
    if LPPolice.EstPJ(agent) then return false end
    return PJ.EnService() > 0
end

function PJ.Numero(id) return "PJ-" .. string.format("%04d", tonumber(id) or 0) end

