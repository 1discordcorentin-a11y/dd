-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_dessin.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

-- ============================================================================
--  ARK_MEDICAL — LE DESSIN DES GESTES (client, partage)
--
--  Ce que les gestes medicaux dessinent en commun : la palette, les couleurs
--  de brouillon en anneau (aucune allocation au dessin), les primitives
--  (disques, traits, quadrilateres, arcs, taches douces), les particules, et
--  LE BRAS DU PATIENT vu en gros plan — un cylindre ombre dans la couleur de
--  peau de son personnage, ses veines (cephalique, basilique, mediane du
--  coude), l'artere qu'on sent battre, le grain de la peau.
--
--  Ne en ecrivant la prise de sang, sorti ici pour la transfusion et les
--  gestes qui suivront. Un geste qui veut le bras pose sur sa table de jeu G :
--  U (echelle), ax0/ax1/ay (ou s'etend le bras), et g (le garrot, pour la
--  chair qui se creuse sous la bande) ; puis appelle D.Bras.Nouveau(G, fbl).
-- ============================================================================

ARK_MED_DESSIN = ARK_MED_DESSIN or {}
local D = ARK_MED_DESSIN

local RNDX = include("rndx.lua")
local IsValid, LocalPlayer = IsValid, LocalPlayer
local floor, max, min, sqrt, abs, exp = math.floor, math.max, math.min, math.sqrt, math.abs, math.exp
local sin, cos, atan2, pi, clamp, rad = math.sin, math.cos, math.atan2, math.pi, math.Clamp, math.rad
local TAU = pi * 2

-- ── Palette ─────────────────────────────────────────────────────────────────
local COL = {
    texte  = Color(232, 240, 242), dim     = Color(132, 156, 164),
    accent = Color(62, 205, 210),  vert    = Color(96, 214, 130),
    ambre  = Color(238, 178, 62),  rouge   = Color(232, 84, 84),
    noir   = Color(0, 0, 0),       blanc   = Color(255, 255, 255),
    fond   = Color(6, 14, 20),     panneau = Color(8, 20, 28),
    bord   = Color(34, 78, 86),    drap    = Color(30, 70, 78),
    drap2  = Color(22, 54, 62),    lampe   = Color(255, 236, 210),
    veine  = Color(64, 92, 150),   sang    = Color(132, 12, 20),
    sang2  = Color(178, 22, 30),   artere  = Color(214, 34, 44),
    hemat  = Color(92, 40, 110),   iode    = Color(150, 78, 26),
    iode2  = Color(196, 120, 52),  latex   = Color(150, 192, 232),
    acier  = Color(196, 204, 212), acier2  = Color(96, 104, 112),
    verre  = Color(206, 234, 240), plast   = Color(232, 236, 240),
    caout  = Color(70, 128, 206),  caout2  = Color(44, 88, 160),
    derme  = Color(214, 150, 140), graisse = Color(236, 214, 150),
    coton  = Color(244, 244, 238), pansem  = Color(226, 196, 160),
    feutre = Color(120, 60, 170),
}

-- ── Couleurs de brouillon (anneau : aucune allocation au dessin) ────────────
local ANNEAU, ia = {}, 0
for i = 1, 64 do ANNEAU[i] = Color(0, 0, 0, 255) end
local function CA(col, a)
    ia = ia % 64 + 1
    local c = ANNEAU[ia]
    c.r, c.g, c.b, c.a = col.r, col.g, col.b, a or col.a or 255
    return c
end
local function CM(a, b, t, alpha)
    ia = ia % 64 + 1
    local c = ANNEAU[ia]
    t = clamp(t, 0, 1)
    c.r = a.r + (b.r - a.r) * t
    c.g = a.g + (b.g - a.g) * t
    c.b = a.b + (b.b - a.b) * t
    c.a = alpha or 255
    return c
end

local function OutCubic(t) t = clamp(t, 0, 1) local u = 1 - t return 1 - u * u * u end

-- ── Primitives ──────────────────────────────────────────────────────────────
local function Rond(x, y, r, col)
    if r < 0.5 then return end
    RNDX.DrawCircle(x, y, r * 2, col)
end

local function Cercle(x, y, r, ep, col)
    if r < 0.5 then return end
    RNDX.DrawCircleOutlined(x, y, r * 2, col, ep)
end

local function Boite(x, y, w, h, r, col)
    if w < 0.5 or h < 0.5 then return end
    RNDX.Draw(r, x, y, w, h, col)
end

local function Trait(x1, y1, x2, y2, ep, col)
    local dx, dy = x2 - x1, y2 - y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawTexturedRectRotated((x1 + x2) * 0.5, (y1 + y2) * 0.5, l, ep,
        -math.deg(atan2(dy, dx)))
end

local QUAD = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
--- Quadrilatere plein, remis dans le sens horaire a l'ecran.
local function Quad(x1, y1, x2, y2, x3, y3, x4, y4, col)
    if (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1) < 0 then
        x2, y2, x4, y4 = x4, y4, x2, y2
    end
    QUAD[1].x, QUAD[1].y = x1, y1
    QUAD[2].x, QUAD[2].y = x2, y2
    QUAD[3].x, QUAD[3].y = x3, y3
    QUAD[4].x, QUAD[4].y = x4, y4
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(QUAD)
end

local TRI = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Tri(x1, y1, x2, y2, x3, y3, col)
    if (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1) < 0 then x2, y2, x3, y3 = x3, y3, x2, y2 end
    TRI[1].x, TRI[1].y = x1, y1
    TRI[2].x, TRI[2].y = x2, y2
    TRI[3].x, TRI[3].y = x3, y3
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(TRI)
end

--- Arc d'anneau de a0 a a1 (radians, sens horaire a l'ecran).
local function Arc(cx, cy, r, ep, a0, a1, col)
    if a1 <= a0 then return end
    local n = max(2, math.ceil((a1 - a0) / TAU * 64))
    local ri = r - ep
    for i = 0, n - 1 do
        local t0 = a0 + (a1 - a0) * (i / n)
        local t1 = a0 + (a1 - a0) * ((i + 1) / n)
        local c0, s0, c1, s1 = cos(t0), sin(t0), cos(t1), sin(t1)
        Quad(cx + c0 * r, cy + s0 * r, cx + c1 * r, cy + s1 * r,
            cx + c1 * ri, cy + s1 * ri, cx + c0 * ri, cy + s0 * ri, col)
    end
end

--- Tache douce : disques concentriques de plus en plus clairs.
local function Tache(x, y, r, col, a)
    if r < 1 then return end
    for k = 5, 1, -1 do
        Rond(x, y, r * (0.45 + k * 0.11), CA(col, a * (0.28 + (5 - k) * 0.18)))
    end
end

local function Son(chemin, hauteur, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(chemin, 60, hauteur or 100, vol or 0.5, CHAN_STATIC) end
end

local function Dist(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    return sqrt(dx * dx + dy * dy)
end

local function Txt(G, cle, val, fmt)
    local c = G.txt[cle]
    if c and c.v == val then return c.s end
    if not c then c = {} G.txt[cle] = c end
    c.v, c.s = val, string.format(fmt, val)
    return c.s
end

-- ── Particules (reserve preallouee par partie) ──────────────────────────────
local P_SANG, P_ETINC, P_POUSS = 1, 2, 3

local function Emettre(G, x, y, vx, vy, duree, taille, genre)
    local res = G.parts
    res.i = res.i % #res + 1
    local q = res[res.i]
    q.x, q.y, q.vx, q.vy = x, y, vx, vy
    q.vie, q.duree, q.taille, q.genre = duree, duree, taille, genre
end

local function Gerbe(G, x, y, n, genre, force, taille)
    for _ = 1, n do
        local a = math.Rand(0, TAU)
        local v = math.Rand(0.3, 1) * force
        Emettre(G, x, y, cos(a) * v, sin(a) * v, math.Rand(0.5, 1.1), taille * math.Rand(0.6, 1.2), genre)
    end
end

-- ── Le bras ─────────────────────────────────────────────────────────────────
--  Repere du bras : u de 0 (epaule, a gauche) a 1 (poignet, a droite), v de -1
--  (bord du haut, cote du pouce) a +1 (bord du bas). Le pli du coude est a 0,45.
local NSEG, NBANDE = 40, 12
local U_GARROT, U_PLI = 0.16, 0.452

local FORME = { { 0, 1.02 }, { 0.18, 1.08 }, { 0.32, 0.98 }, { 0.45, 0.86 },
    { 0.58, 0.93 }, { 0.75, 0.84 }, { 1, 0.70 } }

local function Forme(u)
    if u <= 0 then return FORME[1][2] end
    for i = 2, #FORME do
        local a, b = FORME[i - 1], FORME[i]
        if u <= b[1] then
            local t = (u - a[1]) / (b[1] - a[1])
            t = (1 - cos(t * pi)) * 0.5
            return a[2] + (b[2] - a[2]) * t
        end
    end
    return FORME[#FORME][2]
end

local function BrasX(G, u) return G.ax0 + u * (G.ax1 - G.ax0) end
local function BrasY(G, u) return G.ay + sin(u * pi) * 12 * G.U - u * 10 * G.U end
local function BrasT(G, u) return 150 * G.U * Forme(u) end
local function Point(G, u, v) return BrasX(G, u), BrasY(G, u) + v * BrasT(G, u) end

--- Le garrot serre le bras : la chair se creuse sous la bande.
local function Pince(G, u)
    local t = G.g.tension
    if t <= 0 then return 0 end
    local d = (u - U_GARROT) / 0.025
    return t * 0.10 * exp(-d * d)
end

-- Les veines du pli du coude (u, v). La mediane relie la cephalique a la
-- basilique : c'est elle qu'on pique d'ordinaire — la plus grosse, la mieux
-- tenue. La basilique passe au-dessus de l'artere.
local VEINES = {
    { id = "cephalique", nom = "VEINE CÉPHALIQUE", qual = 0.82, roule = 0.55, rpx = 7.5,
      zc = 3.6, rl = 1.25,
      ctrl = { { 0.22, -0.62 }, { 0.33, -0.58 }, { 0.45, -0.55 }, { 0.57, -0.50 },
               { 0.70, -0.46 }, { 0.85, -0.42 }, { 1.02, -0.40 } } },
    { id = "basilique", nom = "VEINE BASILIQUE", qual = 0.62, roule = 0.75, rpx = 8.5,
      zc = 4.9, rl = 1.45, artere = true,
      ctrl = { { 0.22, 0.64 }, { 0.33, 0.60 }, { 0.41, 0.56 }, { 0.50, 0.58 },
               { 0.62, 0.55 }, { 0.78, 0.50 }, { 1.02, 0.46 } } },
    { id = "mediane", nom = "VEINE MÉDIANE DU COUDE", qual = 1.0, roule = 0.3, rpx = 9.5,
      zc = 4.4, rl = 1.55 },
}
local DECOR = { { 0.56, 0.22 }, { 0.68, 0.16 }, { 0.82, 0.11 }, { 1.02, 0.07 } }
local ARTERE = { { 0.27, 0.37 }, { 0.37, 0.35 }, { 0.46, 0.31 }, { 0.57, 0.34 } }
local NPTS = 40

local function CR(a, b, c, d, t)
    local t2, t3 = t * t, t * t * t
    return 0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3)
end

local function Courbe(ctrl, n)
    local out, m = {}, #ctrl
    for i = 0, n - 1 do
        local f = i / (n - 1) * (m - 1)
        local k = min(m - 1, floor(f) + 1)
        local t = f - (k - 1)
        local p0, p1 = ctrl[max(1, k - 1)], ctrl[k]
        local p2, p3 = ctrl[min(m, k + 1)], ctrl[min(m, k + 2)]
        out[i + 1] = { u = CR(p0[1], p1[1], p2[1], p3[1], t), v = CR(p0[2], p1[2], p2[2], p3[2], t) }
    end
    return out
end

--- v d'un trace de controle a l'abscisse u (lineaire par morceaux).
local function VDe(ctrl, u)
    for i = 2, #ctrl do
        local a, b = ctrl[i - 1], ctrl[i]
        if u <= b[1] then
            local t = (u - a[1]) / max(1e-6, b[1] - a[1])
            return a[2] + (b[2] - a[2]) * clamp(t, 0, 1)
        end
    end
    return ctrl[#ctrl][2]
end

local function Ecran(G, pts)
    for _, q in ipairs(pts) do q.x, q.y = Point(G, q.u, q.v) end
    return pts
end

--- Point le plus proche d'un trace ecran : distance, indice.
local function Proche(pts, x, y)
    local best, bi = math.huge, 1
    for i = 1, #pts do
        local q = pts[i]
        local dx, dy = q.x - x, q.y - y
        local d = dx * dx + dy * dy
        if d < best then best, bi = d, i end
    end
    return sqrt(best), bi
end

-- ── Le patient ──────────────────────────────────────────────────────────────
local PEAU_DEFAUT = Color(196, 146, 122)

--- La couleur de peau du patient (celle de son personnage), sinon une teinte
--- par defaut. La couleur de joueur d'un personnage EST sa peau ; une couleur
--- qui n'en a pas l'air (bleue, blanche) n'est pas prise.
local function PeauDe(ent)
    if not (IsValid(ent) and ent.GetPlayerColor) then return nil end
    local v = ent:GetPlayerColor()
    if not v then return nil end
    local r, g, b = v.x or v[1], v.y or v[2], v.z or v[3]
    if not (r and g and b) then return nil end
    if r < 0.08 or r > 1.01 or g > r + 0.03 or b > g + 0.03 then return nil end
    return Color(floor(r * 255), floor(g * 255), floor(b * 255))
end

local function Teintes(G, peau)
    G.peau = peau
    G.peauSombre = Color(peau.r * 0.50, peau.g * 0.46, peau.b * 0.44)
    G.peauClaire = Color(min(255, peau.r * 1.10 + 8), min(255, peau.g * 1.08 + 8), min(255, peau.b * 1.06 + 8))
    G.poil = Color(peau.r * 0.35, peau.g * 0.30, peau.b * 0.28)
    G.bandes = G.bandes or {}
    for k = 1, NBANDE do
        local c = G.bandes[k] or Color(0, 0, 0)
        local t = G.ombrage[k] / 1.05
        local a, b = G.peauSombre, G.peauClaire
        c.r, c.g, c.b, c.a = a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 255
        G.bandes[k] = c
    end
    -- une peau foncee montre peu ses veines : il faudra les sentir
    local lum = (0.299 * peau.r + 0.587 * peau.g + 0.114 * peau.b) / 255
    G.visPeau = clamp((lum - 0.12) / 0.70, 0.18, 1)
end


--- Le bras d'un patient, pose une fois sur la table de jeu G (ombrage, teinte
--- par defaut, veines legerement differentes a chaque geste, grain, poils).
--- `fbl` : facteur des veines (0,75 pour un patient exsangue, veines plates).
local function NouveauBras(G, fbl)
    local U = G.U
    fbl = fbl or 1
    -- ombrage du bras : un cylindre eclaire d'en haut a gauche
    G.ombrage, G.reflet = {}, {}
    local lx, ly = -0.42, 1
    local ln = sqrt(lx * lx + ly * ly)
    lx, ly = lx / ln, ly / ln
    for k = 1, NBANDE do
        local v = -1 + (k - 0.5) * 2 / NBANDE
        local nx, ny = v, sqrt(max(0, 1 - v * v))
        local d = max(0, nx * lx + ny * ly)
        G.ombrage[k] = 0.18 + 0.87 * d
        G.reflet[k] = max(0, d - 0.86) * 260
    end
    Teintes(G, PEAU_DEFAUT)

    -- les veines de ce patient : legerement differentes a chaque fois
    local ceph, basil
    G.veines = {}
    for i, def in ipairs(VEINES) do
        local ctrl
        if def.ctrl then
            ctrl = {}
            for j, c in ipairs(def.ctrl) do
                ctrl[j] = { c[1] + (j > 1 and math.Rand(-0.012, 0.012) or 0), c[2] + math.Rand(-0.04, 0.04) }
            end
            if def.id == "cephalique" then ceph = ctrl else basil = ctrl end
        else
            ctrl = { { 0.555, VDe(ceph, 0.555) + 0.01 },
                     { 0.52 + math.Rand(-0.01, 0.01), -0.22 + math.Rand(-0.03, 0.03) },
                     { 0.48 + math.Rand(-0.01, 0.01), 0.05 + math.Rand(-0.03, 0.03) },
                     { 0.445 + math.Rand(-0.01, 0.01), 0.32 + math.Rand(-0.03, 0.03) },
                     { 0.405, VDe(basil, 0.405) - 0.01 } }
        end
        local j = math.Rand(0.9, 1.1)
        G.veines[i] = {
            id = def.id, nom = def.nom, qual = def.qual, roule = def.roule,
            r = def.rpx * U * j * fbl, zc = def.zc * math.Rand(0.92, 1.08),
            rl = def.rl * j * fbl, artere = def.artere,
            pts = Ecran(G, Courbe(ctrl, NPTS)),
        }
    end
    G.decor = Ecran(G, Courbe(DECOR, 24))
    G.artere = Ecran(G, Courbe(ARTERE, 24))

    -- grain de peau et poils, poses une fois
    G.grain, G.poils = {}, {}
    for k = 1, 240 do
        local u, v = math.Rand(0, 1), math.Rand(-0.95, 0.95)
        local x, y = Point(G, u, v)
        G.grain[k] = { x = x, y = y, s = math.Rand(0.8, 2.2) * U, clair = math.random() < 0.4,
            a = math.Rand(8, 22) }
    end
    for k = 1, 70 do
        local u = math.random() < 0.5 and math.Rand(0.02, 0.34) or math.Rand(0.58, 0.98)
        local v = math.Rand(-0.9, 0.9)
        local x, y = Point(G, u, v)
        local a = math.Rand(-0.5, 0.5)
        local l = math.Rand(5, 10) * U
        G.poils[k] = { x1 = x, y1 = y, x2 = x + cos(a) * l, y2 = y + sin(a) * l }
    end

end

local MAT_LUEUR
local function Lueur(x, y, r, col)
    MAT_LUEUR = MAT_LUEUR or Material("sprites/light_glow02_add")
    surface.SetMaterial(MAT_LUEUR)
    surface.SetDrawColor(col)
    surface.DrawTexturedRect(x - r, y - r, r * 2, r * 2)
end

-- tableaux de geometrie du bras, recalcules a chaque image (prealloues)
local BX, BY, BT = {}, {}, {}

local function DessinerBras(p, G, sx, sy)
    local U = G.U
    for i = 0, NSEG do
        local u = i / NSEG
        BX[i] = BrasX(G, u) + sx
        BY[i] = BrasY(G, u) + sy
        BT[i] = BrasT(G, u) * (1 - Pince(G, u))
    end
    -- ombre portee du bras sur le drap
    for i = 0, NSEG - 1, 2 do
        local x0, x1 = BX[i], BX[min(NSEG, i + 2)]
        Quad(x0, BY[i] + BT[i] * 0.7 + 14 * U, x1, BY[min(NSEG, i + 2)] + BT[min(NSEG, i + 2)] * 0.7 + 14 * U,
            x1, BY[min(NSEG, i + 2)] + BT[min(NSEG, i + 2)] + 34 * U, x0, BY[i] + BT[i] + 34 * U, CA(COL.noir, 70))
    end
    -- la peau : un cylindre ombre bande par bande
    for i = 0, NSEG - 1 do
        local xa, xb = BX[i], BX[i + 1]
        local ya, yb, ta, tb = BY[i], BY[i + 1], BT[i], BT[i + 1]
        for k = 1, NBANDE do
            local v0 = -1 + (k - 1) * 2 / NBANDE
            local v1 = -1 + k * 2 / NBANDE
            Quad(xa, ya + v0 * ta, xb, yb + v0 * tb, xb, yb + v1 * tb, xa, ya + v1 * ta, G.bandes[k])
        end
    end
    -- le reflet de la lampe
    for k = 1, NBANDE do
        local a = G.reflet[k]
        if a > 1 then
            local v0 = -1 + (k - 1) * 2 / NBANDE
            local v1 = -1 + k * 2 / NBANDE
            for i = 6, NSEG - 6 do
                local xa, xb = BX[i], BX[i + 1]
                local f = sin((i / NSEG) * pi)
                Quad(xa, BY[i] + v0 * BT[i], xb, BY[i + 1] + v0 * BT[i + 1], xb, BY[i + 1] + v1 * BT[i + 1],
                    xa, BY[i] + v1 * BT[i], CA(COL.lampe, a * f * 0.5))
            end
        end
    end
    -- grain, poils
    for k = 1, #G.grain do
        local q = G.grain[k]
        surface.SetDrawColor(q.clair and CA(G.peauClaire, q.a) or CA(G.peauSombre, q.a))
        surface.DrawRect(q.x + sx, q.y + sy, q.s, q.s)
    end
    for k = 1, #G.poils do
        local q = G.poils[k]
        Trait(q.x1 + sx, q.y1 + sy, q.x2 + sx, q.y2 + sy, max(1, 1.1 * U), CA(G.poil, 40))
    end
    -- le pli du coude
    local px, py
    for k = -8, 8 do
        local v = k / 10
        local x, y = Point(G, U_PLI + 0.012 * v * v, v)
        x, y = x + sx, y + sy
        if px then
            Trait(px, py, x, y, 4 * U, CA(G.peauSombre, 70))
            Trait(px + 3 * U, py, x + 3 * U, y, 2 * U, CA(G.peauClaire, 50))
        end
        px, py = x, y
    end
    -- contours
    for i = 0, NSEG - 1 do
        Trait(BX[i], BY[i] - BT[i], BX[i + 1], BY[i + 1] - BT[i + 1], 2.4 * U, CA(G.peauSombre, 120))
        Trait(BX[i], BY[i] + BT[i], BX[i + 1], BY[i + 1] + BT[i + 1], 2.4 * U, CA(G.peauSombre, 150))
    end
end

local function DessinerTrace(G, pts, sx, sy, ep, col)
    for i = 2, #pts do
        local a, b = pts[i - 1], pts[i]
        Trait(a.x + sx, a.y + sy, b.x + sx, b.y + sy, ep, col)
    end
end

local function DessinerVeines(p, G, sx, sy)
    local U = G.U
    -- le geste dit ou en sont les veines : gonflees (0..1) et celle qui roule
    local sw = G.gonflement or 1
    local fb = G.plates and 0.55 or 1
    local vis = G.visPeau * fb * (0.35 + 0.65 * sw)
    local roule = G.veineRoule
    for _, v in ipairs(G.veines) do
        local ox = roule == v and 9 * U or 0
        local ep = v.r * 2 * (0.75 + 0.35 * sw)
        DessinerTrace(G, v.pts, sx + ox, sy, ep * 1.6, CM(G.peau, COL.veine, 0.35, 40 * vis))
        DessinerTrace(G, v.pts, sx + ox, sy, ep, CM(G.peau, COL.veine, 0.55, 95 * vis))
        -- le relief d'une veine gonflee : un liseré de lumiere au-dessus
        if sw > 0.3 then
            DessinerTrace(G, v.pts, sx + ox, sy - ep * 0.35, max(1, ep * 0.18), CA(G.peauClaire, 70 * sw * G.visPeau))
        end
    end
    DessinerTrace(G, G.decor, sx, sy, 7 * U, CM(G.peau, COL.veine, 0.5, 45 * vis))
end

-- ── Le membre en gros plan (extraction, attelle, platre, desinfection) ──────
--  Un avant-bras ou une jambe couche en travers de l'ecran : u de 0 (coude ou
--  genou, a gauche) a 1 (poignet ou cheville), v de -1 (bord du haut) a +1.
--  Une fracture le coude au foyer : G.theta (radians) autour de u = G.uf.
local PROFILS_MEMBRE = {
    bras  = { { 0, 1.0 }, { 0.35, 0.94 }, { 0.75, 0.80 }, { 1, 0.70 } },
    jambe = { { 0, 0.96 }, { 0.28, 1.08 }, { 0.7, 0.78 }, { 1, 0.62 } },
}
local NSEG_M = 36

local function ProfilMembre(G, u)
    local P = G.profil
    if u <= 0 then return P[1][2] end
    for i = 2, #P do
        local a, b = P[i - 1], P[i]
        if u <= b[1] then
            local t = (u - a[1]) / (b[1] - a[1])
            t = (1 - cos(t * pi)) * 0.5
            return a[2] + (b[2] - a[2]) * t
        end
    end
    return P[#P][2]
end
local function DemiMembre(G, u) return G.L.e * ProfilMembre(G, clamp(u, 0, 1)) end

--- L'angle pris a l'abscisse u : progressif autour du foyer.
local function AngleMembre(G, u)
    if G.theta == 0 then return 0 end
    local t = clamp((u - G.uf + 0.05) / 0.1, 0, 1)
    return G.theta * t * t * (3 - 2 * t)
end

local function PointMembre(G, u, v)
    local L = G.L
    local x, y = L.x0 + u * L.len, L.yc + v * DemiMembre(G, u)
    local a = AngleMembre(G, u)
    if a ~= 0 then
        local fx = L.x0 + G.uf * L.len
        local c, s = cos(a), sin(a)
        local dx, dy = x - fx, y - L.yc
        return fx + dx * c - dy * s, L.yc + dx * s + dy * c
    end
    return x, y
end

--- (u, v) d'un point d'ecran, membre redresse. Pas de bornes : a l'appelant.
local function RepereMembre(G, x, y)
    local L = G.L
    if G.theta ~= 0 then
        local fx = L.x0 + G.uf * L.len
        if x > fx then
            local c, s = cos(-G.theta), sin(-G.theta)
            local dx, dy = x - fx, y - L.yc
            x, y = fx + dx * c - dy * s, L.yc + dx * s + dy * c
        end
    end
    local u = (x - L.x0) / L.len
    return u, (y - L.yc) / DemiMembre(G, u)
end

--- Pose le membre sur la table de jeu G : sa geometrie, l'ombrage de la
--- lampe, la teinte par defaut (le geste lit ensuite la peau du patient), le
--- grain et les poils.
local function NouveauMembre(G, membre, x0, len, yc, e)
    local U = G.U
    G.membre = PROFILS_MEMBRE[membre] and membre or "bras"
    G.profil = PROFILS_MEMBRE[G.membre]
    G.L = { x0 = x0, len = len, yc = yc, e = e }
    G.theta, G.uf = G.theta or 0, G.uf or 0.5
    G.ombrage, G.reflet = {}, {}
    local lx, ly = -0.42, 1
    local ln = sqrt(lx * lx + ly * ly)
    lx, ly = lx / ln, ly / ln
    for k = 1, NBANDE do
        local v = -1 + (k - 0.5) * 2 / NBANDE
        local nx, ny = v, sqrt(max(0, 1 - v * v))
        local d = max(0, nx * lx + ny * ly)
        G.ombrage[k] = 0.18 + 0.87 * d
        G.reflet[k] = max(0, d - 0.86) * 260
    end
    Teintes(G, PEAU_DEFAUT)
    G.grain, G.poils = {}, {}
    for k = 1, 220 do
        G.grain[k] = { u = math.Rand(0, 1), v = math.Rand(-0.95, 0.95), s = math.Rand(0.8, 2.2) * U,
            clair = math.random() < 0.4, a = math.Rand(8, 22) }
    end
    for k = 1, 70 do
        G.poils[k] = { u = math.Rand(0.02, 0.98), v = math.Rand(-0.9, 0.9), a = math.Rand(-0.5, 0.5),
            l = math.Rand(5, 10) * U }
    end
end

--- La peau, bande par bande, le reflet, le grain, les poils, les contours.
local function DessinerMembre(G, sx, sy)
    local U, L = G.U, G.L
    Boite(L.x0 - 10 * U + sx, L.yc - L.e * 0.4 + sy, L.len + 20 * U, L.e * 1.6 + 40 * U, 60 * U, CA(COL.noir, 70))
    for i = 0, NSEG_M - 1 do
        local u0, u1 = i / NSEG_M, (i + 1) / NSEG_M
        for k = 1, NBANDE do
            local v0 = -1 + (k - 1) * 2 / NBANDE
            local v1 = -1 + k * 2 / NBANDE
            local ax, ay = PointMembre(G, u0, v0)
            local bx, by = PointMembre(G, u1, v0)
            local cx, cy = PointMembre(G, u1, v1)
            local dx, dy = PointMembre(G, u0, v1)
            Quad(ax + sx, ay + sy, bx + sx, by + sy, cx + sx, cy + sy, dx + sx, dy + sy, G.bandes[k])
            local a = G.reflet[k]
            if a > 1 and i >= 4 and i < NSEG_M - 4 then
                Quad(ax + sx, ay + sy, bx + sx, by + sy, cx + sx, cy + sy, dx + sx, dy + sy,
                    CA(COL.lampe, a * sin(u0 * pi) * 0.5))
            end
        end
    end
    for k = 1, #G.grain do
        local q = G.grain[k]
        local x, y = PointMembre(G, q.u, q.v)
        surface.SetDrawColor(q.clair and CA(G.peauClaire, q.a) or CA(G.peauSombre, q.a))
        surface.DrawRect(x + sx, y + sy, q.s, q.s)
    end
    for k = 1, #G.poils do
        local q = G.poils[k]
        local x, y = PointMembre(G, q.u, q.v)
        Trait(x + sx, y + sy, x + cos(q.a) * q.l + sx, y + sin(q.a) * q.l + sy, max(1, 1.1 * U), CA(G.poil, 40))
    end
    for i = 0, NSEG_M - 1 do
        local u0, u1 = i / NSEG_M, (i + 1) / NSEG_M
        local ax, ay = PointMembre(G, u0, -1)
        local bx, by = PointMembre(G, u1, -1)
        Trait(ax + sx, ay + sy, bx + sx, by + sy, 2.4 * U, CA(G.peauSombre, 120))
        ax, ay = PointMembre(G, u0, 1)
        bx, by = PointMembre(G, u1, 1)
        Trait(ax + sx, ay + sy, bx + sx, by + sy, 2.4 * U, CA(G.peauSombre, 150))
    end
end

-- ── Exports ─────────────────────────────────────────────────────────────────
D.RNDX = RNDX
D.COL = COL
D.CA, D.CM, D.OutCubic = CA, CM, OutCubic
D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Tri, D.Arc, D.Tache = Rond, Cercle, Boite, Trait, Quad, Tri, Arc, Tache
D.Son, D.Dist, D.Txt, D.Lueur = Son, Dist, Txt, Lueur
D.P_SANG, D.P_ETINC, D.P_POUSS = P_SANG, P_ETINC, P_POUSS
D.Emettre, D.Gerbe = Emettre, Gerbe

D.Bras = {
    NSEG = NSEG, NBANDE = NBANDE, U_GARROT = U_GARROT, U_PLI = U_PLI, NPTS = NPTS,
    Forme = Forme, X = BrasX, Y = BrasY, T = BrasT, Point = Point, Pince = Pince,
    Courbe = Courbe, Ecran = Ecran, Proche = Proche,
    PeauDe = PeauDe, Teintes = Teintes, PEAU_DEFAUT = PEAU_DEFAUT,
    Nouveau = NouveauBras,
    Dessiner = DessinerBras,
    DessinerTrace = DessinerTrace,
    DessinerVeines = DessinerVeines,
}

D.Membre = {
    PROFILS = PROFILS_MEMBRE, NSEG = NSEG_M,
    Nouveau = NouveauMembre, Demi = DemiMembre, Angle = AngleMembre,
    Point = PointMembre, Repere = RepereMembre, Dessiner = DessinerMembre,
}

