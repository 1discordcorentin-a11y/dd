-- oink.industries
-- lua source: addons/lp_masque/lua/lp_masque/sh_masque.lua
--[[-------------------------------------------------------------------------
    lp_masque : partie partagée
    États (NW2Int « LPMasque ») : 0 sans masque · 1 le met · 2 porté · 3 l'enlève
    NW2Float « LPMasqueT » : début du geste en cours (CurTime)
---------------------------------------------------------------------------]]
local M = LPMasque
local cfg = M.Config

M.AUCUN, M.MISE, M.PORTE, M.RETRAIT = 0, 1, 2, 3

function M.Etat(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Int("LPMasque", 0) or 0
end

-- masque sur le visage et protégeant (geste terminé)
function M.Porte(ply) return M.Etat(ply) == M.PORTE end
M.Protege = M.Porte

-- avancement du geste en cours (0 à 1)
function M.Avancement(ply)
    return math.Clamp((CurTime() - ply:GetNW2Float("LPMasqueT", 0)) / cfg.DureeGeste, 0, 1)
end

-- le masque est-il sur le visage ? (il passe de la main au visage à la moitié du geste)
function M.SurLeVisage(ply)
    local e = M.Etat(ply)
    if e == M.PORTE then return true end
    if e == M.MISE then return M.Avancement(ply) >= 0.5 end
    if e == M.RETRAIT then return M.Avancement(ply) < 0.5 end
    return false
end

-- réglage de placement pour un modèle de joueur
function M.Reglage(mdl)
    local r = cfg.Reglages[string.lower(mdl or "")]
    if CLIENT and M.ReglageLocal and M.ReglageLocal[string.lower(mdl or "")] then
        r = M.ReglageLocal[string.lower(mdl or "")]
    end
    return r or cfg.Reglages["*"]
end

-- pendant le geste : pas de tir ni de rechargement (client et serveur, sans saccade de prédiction)
local BLOQUES = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD)
hook.Add("StartCommand", "LPMasque", function(ply, cmd)
    local e = ply:GetNW2Int("LPMasque", 0)
    if e == M.MISE or e == M.RETRAIT then cmd:RemoveKey(BLOQUES) end
end)

