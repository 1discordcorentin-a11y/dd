-- oink.industries
-- lua source: addons/lp_illegal/lua/lp_illegal/sh_deal.lua
--[[-------------------------------------------------------------------------
    lp_illegal : deal de rue — partie partagée (1.6.0, 05/11/2026)
    NW2 sur le dealer : « LPDeal » (bool, four ouvert), « LPDealPos » (vector), « LPDealFin » (float, fin de l'échange),
    « LPDeal_weed » / « LPDeal_meth » (int, grammes du stock de rue, pour son HUD).
    NW2 sur le client PNJ : « LPDealVendeur » (entité), « LPDealTexte » (bulle), « LPDealPrix » (int), « LPDealEtat » (int).
    Le drapeau « policier infiltré » n'est JAMAIS envoyé aux clients (serveur seulement).
---------------------------------------------------------------------------]]
local K = LPIllegal.Config.Deal
LPIllegal.Deal = LPIllegal.Deal or {}
local DL = LPIllegal.Deal

DL.PRODUITS = { "weed", "meth" }
DL.NOMS = { weed = "Weed", meth = "Meth" }
DL.ETAT = { ALLER = 1, ATTENDRE = 2, ECHANGE = 3, PARTIR = 4 }

function DL.EstDealer(ply)
    return IsValid(ply) and ply:IsPlayer() and TEAM_DEALER ~= nil and ply:Team() == TEAM_DEALER
end

-- nuit selon l'heure de lp_meteo (sinon : jamais)
function DL.EstNuit()
    if not (LPMeteo and LPMeteo.Heure) then return false end
    local ok, h = pcall(LPMeteo.Heure)
    if not ok or not h then return false end
    local n = K.Nuit
    return h >= n.Debut or h < n.Fin
end

function DL.EnEchange(ply)
    return IsValid(ply) and ply:GetNW2Float("LPDealFin", 0) > CurTime()
end

-- pendant l'échange (3 s) : immobile, pas de saut ni de tir (même calcul client / serveur : pas d'à-coups)
hook.Add("StartCommand", "LPIllegal.DealEchange", function(ply, cmd)
    if not DL.EnEchange(ply) then return end
    cmd:ClearMovement()
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_DUCK)
end)

