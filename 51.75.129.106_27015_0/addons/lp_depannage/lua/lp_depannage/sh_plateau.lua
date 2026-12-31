-- oink.industries
-- lua source: addons/lp_depannage/lua/lp_depannage/sh_plateau.lua
--[[-------------------------------------------------------------------------
    lp_depannage : géométrie du plateau basculant (partagé), 2.0.0
    Tout est exprimé dans le repère de la dépanneuse Glide (x avant, y gauche, z haut).

    Mouvement du plateau, paramètre u de 0 (rangé) à 1 (au sol) :
      - u de 0 à PART : le plateau recule de « glisse » (aucune bascule) ;
      - u de PART à 1 : il bascule autour de « pivot » jusqu'à l'angle Theta (bord arrière posé sur « sol »).
    Un point q du plateau rangé devient : pivot + R(-θ) · (q − glisse·x − pivot).
    Serveur et client calculent u depuis le même état réseau (NW2 « LPBasc », « LPBascT » sur la dépanneuse) :
    le plateau (client) et le véhicule chargé (serveur) bougent ensemble sans message supplémentaire.

    Chemin du véhicule (treuil) : le sol (z = sol) jusqu'au bord arrière G du plateau au sol, puis la pente du plateau.
    Le véhicule y est posé par deux points de contact (avant / arrière, à 20 % de sa longueur depuis chaque bout) :
    il roule sur le sol, franchit l'arête du plateau en se cabrant, puis monte la pente — sans traverser le plateau.
---------------------------------------------------------------------------]]
local D = LPDep
local P = D.Config.Plateau
local B = D.Bascule or {}
D.Bascule = B

B.RANGE, B.DESCENTE, B.BAS, B.MONTEE = 0, 1, 2, 3
local PART = 0.45
local ARRET_AVANT = -30   -- avant du véhicule à 30 u du pied de la rampe en fin d'approche

local function lisse(k)
    k = math.Clamp(k, 0, 1)
    return k * k * (3 - 2 * k)
end
B.Lisse = lisse

-- angle de bascule (degrés) : le bord arrière du plateau reculé touche le sol. Calculé une fois par réglage.
function B.Theta(c)
    if c._theta then return c._theta end
    local x = c.arriere - c.glisse - c.pivot.x
    local z = c.haut - c.pivot.z
    local sol = c.sol or 0
    local lo, hi = 0, 40
    for _ = 1, 40 do
        local m = (lo + hi) / 2
        local r = math.rad(m)
        if c.pivot.z + z * math.cos(r) + x * math.sin(r) > sol then lo = m else hi = m end
    end
    c._theta = (lo + hi) / 2
    return c._theta
end

function B.Oublier(c) c._theta = nil end

-- progression u selon l'état réseau
function B.Progres(etat, debut, maintenant)
    if etat == B.BAS then return 1 end
    if etat ~= B.DESCENTE and etat ~= B.MONTEE then return 0 end
    local k = math.Clamp((maintenant - debut) / P.DureeBascule, 0, 1)
    return etat == B.DESCENTE and k or 1 - k
end

function B.U(cam)
    return B.Progres(cam:GetNW2Int("LPBasc", 0), cam:GetNW2Float("LPBascT", 0), CurTime())
end

function B.Parametres(c, u)
    return c.glisse * lisse(u / PART), B.Theta(c) * lisse((u - PART) / (1 - PART))
end

-- position / angle d'un point du plateau rangé, une fois le plateau à u
function B.Transformer(c, u, pos, ang)
    if u <= 0 then return pos, ang end
    local s, th = B.Parametres(c, u)
    return LocalToWorld(Vector(pos.x - s - c.pivot.x, pos.y - c.pivot.y, pos.z - c.pivot.z), ang, c.pivot, Angle(-th, 0, 0))
end

---------------------------------------------------------------- véhicule chargé
-- points de contact du véhicule (repère du véhicule) : avant, arrière, dessous
function B.Contacts(v)
    local mn, mx = v:OBBMins(), v:OBBMaxs()
    local L = mx.x - mn.x
    return mx.x - 0.2 * L, mn.x + 0.2 * L, mn.z
end

-- pose du véhicule sur le plateau rangé (repère de la dépanneuse)
function B.Repos(c, v)
    return Vector(c.centre - v:OBBCenter().x, 0, c.haut - v:OBBMins().z), Angle(0, 0, 0)
end

-- pose à partir des deux contacts Pf (avant) et Pr (arrière), dans le plan x/z de la dépanneuse
function B.PoseContacts(Pf, Pr, r, zb)
    local phi = math.deg(math.atan2(Pf.z - Pr.z, Pf.x - Pr.x))
    local ang = Angle(-phi, 0, 0)
    local o = Vector(r, 0, zb)
    o:Rotate(ang)
    return Vector(Pr.x - o.x, 0, Pr.z - o.z), ang
end

-- chemin plateau au sol (u = 1) : s < 0 au sol derrière G, s > 0 sur la pente (abscisse curviligne depuis G)
function B.Chemin(c)
    local G = B.Transformer(c, 1, Vector(c.arriere, 0, c.haut), angle_zero)
    local E = B.Transformer(c, 1, Vector(c.avant or (c.centre + 150), 0, c.haut), angle_zero)
    local dir = E - G
    dir:Normalize()
    return { G = G, dir = dir, sol = c.sol or 0 }
end

local function point(ch, s)
    if s <= 0 then return Vector(ch.G.x + s, 0, ch.sol) end
    return ch.G + ch.dir * s
end

-- pose du véhicule dont le contact avant est à l'abscisse s du chemin
function B.PoseChemin(c, v, ch, s)
    local f, r, zb = B.Contacts(v)
    local W = f - r
    local Pf = point(ch, s)
    local Pr
    if s <= 0 or s >= W then
        Pr = point(ch, s - W)
    else
        -- avant sur la pente, arrière encore au sol : cercle de rayon W autour de Pf coupé par le sol
        local h = math.min(math.abs(Pf.z - ch.sol), W)
        Pr = Vector(math.min(Pf.x - math.sqrt(W * W - h * h), ch.G.x), 0, ch.sol)
    end
    return B.PoseContacts(Pf, Pr, r, zb)
end

-- abscisses : début de rampe (véhicule au sol, aligné) et fin (pose de repos sur le plateau incliné)
function B.Abscisses(c, v)
    local f = B.Contacts(v)
    local repos = B.Repos(c, v)
    return ARRET_AVANT, (repos.x + f) - c.arriere
end

