-- oink.industries
-- lua source: addons/lp_pipi/lua/lp_pipi/sh_pipi.lua
--[[-------------------------------------------------------------------------
    lp_pipi : réglages et calculs partagés
    - Trajectoire du jet (LPPipi.Arc) : même calcul côté serveur (impacts, flaques, victimes) et client (affichage).
    - Vessie : calcul paresseux (aucune minuterie) : valeur + heure de la dernière mise à jour, remplissage linéaire.
    États (NW2Int « LPPipi » du joueur) : 0 rien, 1 braguette qui s'ouvre, 2 jet, 3 fin (gouttes, braguette qui se ferme).
---------------------------------------------------------------------------]]
local P = LPPipi
P.ETAT = { RIEN = 0, OUVRE = 1, JET = 2, FIN = 3 }

P.Config = {
    Arme       = "lp_pipi",
    Vessie     = { Max = 100, Debit = 11, Remplissage = 100 / 240 },  -- % ; % par seconde de jet ; % par seconde (pleine en 4 min)
    Minimum    = 8,          -- % de vessie pour commencer
    Ouverture  = 0.86,       -- s : braguette (durée du son « Fermeture éclair 2 », La Sonothèque)
    Fin        = 1.4,        -- s : gouttes (0,5 s) puis braguette qui se ferme (0,8 s)
    -- trajectoire
    Hauteur    = 37, HauteurAccroupi = 21, Avant = 6,
    Vitesse    = 235,        -- u/s au départ
    Gravite    = 540,        -- u/s²
    Pas        = 0.034, Points = 30,
    InclinaisonMax = 32,     -- ° : on ne vise pas plus haut
    -- effets
    Flaque     = 0.45,       -- s entre deux flaques au sol
    Victime    = 5,          -- s entre deux notifications pour une même victime
    Distance   = 1800,       -- affichage chez les autres joueurs
}
local cfg = P.Config

game.AddDecal("LPPipiFlaque", "lp_pipi/flaque")

---------------------------------------------------------------- vessie
function P.Vessie(ply)
    local v, t = ply:GetNW2Float("LPVessie", cfg.Vessie.Max), ply:GetNW2Float("LPVessieT", 0)
    if ply:GetNW2Int("LPPipi", 0) == P.ETAT.JET then return v end
    return math.min(cfg.Vessie.Max, v + math.max(0, CurTime() - t) * cfg.Vessie.Remplissage)
end

---------------------------------------------------------------- trajectoire
-- → points (table de Vector), trace d'impact (ou nil)
local vecG = Vector(0, 0, 0)
function P.Arc(ply, nmax)
    local fwd = ply:GetAimVector()
    local plat = Vector(fwd.x, fwd.y, 0)
    plat:Normalize()
    local h = ply:Crouching() and cfg.HauteurAccroupi or cfg.Hauteur
    local depart = ply:GetPos() + Vector(0, 0, h) + plat * cfg.Avant
    local ang = fwd:Angle()
    ang.p = math.max(ang.p, -cfg.InclinaisonMax)        -- pitch négatif = vers le haut
    local vit = ang:Forward() * cfg.Vitesse + plat * 25
    local pts = { depart }
    local p = depart
    vecG.z = -cfg.Gravite * cfg.Pas
    for _ = 1, nmax or cfg.Points do
        local suivant = p + vit * cfg.Pas
        local tr = util.TraceLine({ start = p, endpos = suivant, filter = ply, mask = MASK_SHOT })
        if tr.Hit then
            pts[#pts + 1] = tr.HitPos
            return pts, tr
        end
        pts[#pts + 1] = suivant
        p = suivant
        vit = vit + vecG
    end
    return pts, nil
end

function P.PeutFaire(ply)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end
    if LPInv and LPInv.Entrave and LPInv.Entrave(ply) then return false end
    return true
end

