-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_s/cl_destruction.lua
-- cl_destruction.lua : rendu du Katon S « Destruction suprême ».
-- Une nappe de feu continue (mur, souffle, sol) et des flammes entières au pied, au dos et au sol, envoyées en UN lot, dans un seul shader.
-- Aucun état gardé d'une image à l'autre : tout se calcule depuis t.
-- Arkaia (12/12/2026, mis en ligne sur demande de Slayn) : rien dans les passes de l'eau (entite), 2 lumieres au plus et une
-- fois par image, braises en un seul lot, braises et petites flammes du feu bas coupees de loin. Mesure hors jeu
-- (natures_lab/outils/banc_katons_rendu.py, map avec eau) : 22 000 -> 7 400 triangles par image au plus, 195 -> 2 lots,
-- 9 -> 2 appels de lumiere (0 de loin), Lua /3. Geometrie et matiere du mur inchangees.
local S = ARK_KATON_S
local B = "slayn/arkaia/arkaia_katon_s/"
local sin, cos, sqrt, min, max, abs, floor = math.sin, math.cos, math.sqrt, math.min, math.max, math.abs, math.floor
local function L01(a, b, x) local k = (x - a) / (b - a) k = k < 0 and 0 or k > 1 and 1 or k return k * k * (3 - 2 * k) end
local R = S.RENDU or {}
S.RENDU = R
local bloc = debug and debug.getinfo and debug.getinfo(1, "f")
function R.Jit(on)                                         -- compilation LuaJIT de CE fichier seulement : coupee par defaut (images lentes au milieu d'un sort)
    if jit and jit.off and bloc and bloc.func then (on and jit.on or jit.off)(bloc.func, true) end
end
R.Jit(false)
local M_DM, M_LU
function R.Materiaux()
    if not M_DM then M_DM, M_LU = Material(B .. "feu"), Material(B .. "lueur") end
    return M_DM, M_LU
end
R.Materiaux()                                             -- au chargement, jamais au premier lancer

-- ------------------------------------------------------------------ tampon unique (grilles mises bout a bout, rejouees en une bande)
local X, Y, Z, TA, TB, H, Q, G, P = {}, {}, {}, {}, {}, {}, {}, {}, {}
local GD, GU, GV, ng, nv = {}, {}, {}, 0, 0               -- grilles : debut, largeur, hauteur
for i = 1, 9000 do X[i], Y[i], Z[i], TA[i], TB[i], H[i], Q[i], G[i], P[i] = 0, 0, 0, 0, 0, 0, 0, 0, 0 end
local function Grille(nu, nw) ng = ng + 1 GD[ng], GU[ng], GV[ng] = nv, nu, nw local d = nv nv = nv + nu * nw return d end

-- ------------------------------------------------------------------ profil de la vague (dans le sens de la course) : queue au sol -> dos -> crete -> levre -> creux -> pied
-- x = xl * longueur + xh * hauteur ; points de passage lisses une fois au chargement
local NS, NP = 41, 19
local PXL, PXH, PZ, PNX, PNZ, PAL, PAH, PF, PB, PV = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
do
    local K = { { -1, 0, 0 }, { -0.62, 0, 0.13 }, { -0.34, 0, 0.36 }, { -0.14, -0.08, 0.68 }, { -0.03, 0.02, 0.93 }, { 0, 0.24, 1.0 }, { 0, 0.47, 0.90 },
                { 0, 0.52, 0.72 }, { 0, 0.36, 0.52 }, { 0, 0.24, 0.28 }, { 0, 0.34, 0.0 } }
    local n = #K
    local function cr(a, b, c, d, t) return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t) end
    for j = 1, NP do
        local q = (j - 1) / (NP - 1) * (n - 1) + 1
        local i = min(floor(q), n - 1)
        local t, a, b, c, d = q - i, K[max(i - 1, 1)], K[i], K[i + 1], K[min(i + 2, n)]
        PXL[j], PXH[j], PZ[j] = cr(a[1], b[1], c[1], d[1], t), cr(a[2], b[2], c[2], d[2], t), max(cr(a[3], b[3], c[3], d[3], t), 0)
        local v = (j - 1) / (NP - 1)
        PV[j] = L01(0, 0.34, v)
        PF[j] = L01(0, 0.22, v) * (1 - L01(0.90, 1, v))       -- bosses : rien a la queue ni au pied
        PB[j] = -0.10 + 0.24 * L01(0.30, 0.52, v) - 0.36 * L01(0.56, 0.74, v) + 0.34 * L01(0.80, 1, v)   -- crete et pied clairs, creux orange (profondeur)
    end
    for j = 1, NP do                                       -- normale et chemin (forme de reference : longueur = 1,6 hauteur)
        local a, b = max(j - 1, 1), min(j + 1, NP)
        local dx, dz = (PXL[b] - PXL[a]) * 1.6 + PXH[b] - PXH[a], PZ[b] - PZ[a]
        local l = sqrt(dx * dx + dz * dz) + 1e-6
        PNX[j], PNZ[j] = -dz / l, dx / l
        if j == 1 then PAL[j], PAH[j] = 0, 0 else
            PAL[j] = PAL[j - 1] + abs(PXL[j] - PXL[j - 1])
            PAH[j] = PAH[j - 1] + sqrt((PXH[j] - PXH[j - 1]) ^ 2 + (PZ[j] - PZ[j - 1]) ^ 2) * 0.9
        end
    end
end

-- ------------------------------------------------------------------ relief du sol : releve une fois par lancer, une rangee par image
local RX, RY = 23, 15
local function Releve(e, g, DM)
    if g.lig >= RX then return end
    local i = g.lig
    local x = DM.DMAX * 1.36 * i / (RX - 1)
    for j = 0, RY - 1 do
        local y = (j / (RY - 1) * 2 - 1) * 1600
        local px, py = g.ox + g.fx * x + g.rx * y, g.oy + g.fy * x + g.ry * y
        g.va:SetUnpacked(px, py, g.oz + 260) g.vb:SetUnpacked(px, py, g.oz - 700)
        local tr = util.TraceLine(g.tr)
        g.z[i * RY + j + 1] = tr.Hit and not tr.StartSolid and tr.HitPos.z or (i > 0 and g.z[(i - 1) * RY + j + 1]) or g.oz
    end
    g.lig = i + 1
end
local function Init(e, DM)
    local p0, f, r = DM.Repere(e)
    local g = { ox = p0.x, oy = p0.y, oz = p0.z, fx = f.x, fy = f.y, rx = r.x, ry = r.y, lig = 0, z = {}, va = Vector(), vb = Vector(), gr = ((e.GetGraine and e:GetGraine()) or 7) % 97 }
    g.tr = { start = g.va, endpos = g.vb, mask = MASK_SOLID_BRUSHONLY }
    for i = 1, RX * RY do g.z[i] = p0.z end
    e.DMG_ = g
    return g
end
local ZT, ZK = nil, 1
local function Sol(x, y)                                   -- bilineaire dans le releve
    local u, v = x / ZK, (y / 1600 + 1) * 0.5 * (RY - 1)
    u = u < 0 and 0 or u > RX - 1.001 and RX - 1.001 or u
    v = v < 0 and 0 or v > RY - 1.001 and RY - 1.001 or v
    local i, j = floor(u), floor(v)
    local a, b, k = u - i, v - j, i * RY + j + 1
    return (ZT[k] * (1 - b) + ZT[k + 1] * b) * (1 - a) + (ZT[k + RY] * (1 - b) + ZT[k + RY + 1] * b) * a
end

-- ------------------------------------------------------------------ VAGUE : une seule surface, d'un bord a l'autre et de la queue au pied
local ELV = 5                                             -- hauteur de la nappe au-dessus du sol (croit avec la distance) ; tablier et flaques se posent juste au-dessus
local CNX, CNY = {}, {}                                   -- normale de l'arc vers l'exterieur : la vague deferle vers l'avant ET vers les cotes (couronne evasee du jeu)
local CW, CH, CD, CE, CT = {}, {}, {}, {}, {}             -- par colonne : y, hauteur, position du front, chaleur du bord, longueur d'arc
local TH = 1.36                                           -- l'arc s'ouvre a +- 78 degres (couronne du jeu), colonnes a pas egal LE LONG de l'arc : rien ne s'etire aux ailes
local dVague = 0
local function Colonnes(t, DM, gr)
    local d, W, Hm = DM.Front(t), 0, 0
    W = DM.Larg(d) * (0.20 + 0.80 * L01(0.03, 0.42, t))      -- nee dans le souffle, puis elle s'ouvre
    Hm = DM.Haut(d) * L01(0.02, 0.30, t) * (1 - 0.58 * L01(DM.T_FRONT, DM.T_FRONT + 1.80, t))
    for i = 1, NS do
        local a = ((i - 1) / (NS - 1) * 2 - 1) * TH
        local s = sin(a) / sin(TH)
        local y = s * W
        CW[i], CT[i] = y, a * W * 0.86
        CD[i] = d - 0.55 * (1 - cos(a)) * W + 26 * sin(y * 0.0062 + gr) + 7 * sin(y * 0.014 - t * 2.1)
        local en, ro = 1 - 0.92 * L01(0.46, 1, abs(a) / TH), cos(a / TH * 1.5)
        CH[i] = Hm * (ro + (en - ro) * L01(0.12, 0.55, t)) * (1 + 0.13 * sin(y * 0.0052 + gr * 1.7 + t * 1.3) + 0.09 * sin(y * 0.0127 - t * 2.3 + gr))
        CE[i] = 1 - L01(0.74, 1.0, abs(a) / TH) * 1.15
        local nx, ny = cos(a) / sin(TH), 0.55 * sin(a)
        local l = 1 / sqrt(nx * nx + ny * ny)
        CNX[i], CNY[i] = nx * l, ny * l
    end
    return d, W, Hm
end
-- TRANCHE : +-1 = surface vue de face, 0 = vue par la tranche (SIGNEE : elle doit s'annuler entre deux sommets). Le shader ronge la matiere vers 0 : le contour est fait de langues, jamais l'arete du maillage
local function Tranche(o, nu, nw, cx, cy, cz)
    for j = 1, nw do
        local jl, jh = (j > 1 and -nu or 0), (j < nw and nu or 0)
        for i = 1, nu do
            local k = o + (j - 1) * nu + i
            local a, b, c, d = i < nu and k + 1 or k, i > 1 and k - 1 or k, k + jh, k + jl
            local ux, uy, uz, vx, vy, vz = X[a] - X[b], Y[a] - Y[b], Z[a] - Z[b], X[c] - X[d], Y[c] - Y[d], Z[c] - Z[d]
            local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
            local ex, ey, ez = cx - X[k], cy - Y[k], cz - Z[k]
            P[k] = (nx * ex + ny * ey + nz * ez) / sqrt((nx * nx + ny * ny + nz * nz) * (ex * ex + ey * ey + ez * ez) + 1)
        end
    end
end
local CP = {}
local function Vague(t, DM, gr, Hm)
    local tb = Grille(NS, 4)                                -- tablier : feu au sol attache au pied du mur, aucune fente d'herbe entre les deux
    local o = Grille(NS, NP)
    dVague = o
    local q0 = DM.Queue(t)
    local mort = min(1, max(0, (t - DM.T_FRONT - 0.35) / 1.6))      -- le mur se consume du HAUT vers le bas : ses flammes rapetissent puis rejoignent celles du sol (avant : ecrase en etages)
    local nais = L01(0.05, 0.11, t)                         -- pleine matiere tout de suite (la vague nait petite, pas en morceaux)
    local coule = t * 2.3
    local pl = 1 - L01(0.30, 0.60, t)                      -- au depart, le pied reste plein : aucune herbe sous le mur
    local serre = 0.92 - 0.56 * L01(0.30, 0.95, t)        -- tant que le souffle dure, la queue converge vers la bouche
    local d = DM.Front(t)
    local qx = max(q0, d - 1250)
    for j = 1, NP do CP[j] = (PAL[j] * (d - qx) + PAH[j] * max(Hm, 120)) / 430 end      -- chemin commun a toutes les colonnes : sinon la matiere se cisaille en rayures
    for i = 1, NS do
        local y, h, dl, ce, ta = CW[i], CH[i], CD[i], CE[i], CT[i] / 430
        local nx, ny = CNX[i], CNY[i]
        local tx, ty = min(max(qx - (d - dl) * 0.45 + 40 * sin(y * 0.009 + 2), 120), max(dl - 50, 60)) - dl, -y * serre      -- vecteur front -> queue (la queue se resserre vers l'axe du souffle)
        local chaud = 0.98 * ce * nais
        local yb, k = y * 0.0105, o + i
        local ai = L01(0.42, 0.68, abs(i - (NS + 1) / 2) / ((NS - 1) / 2)) * L01(0.30, 0.50, t)      -- ailes : la queue de la nappe laisse la place au rideau de flammes
        for j = 1, NP do
            local path = CP[j]
            local b = (sin(yb * 0.8 + path * 2.6 - coule * 2.2 + gr) + 0.32 * sin(yb * 1.6 - path * 4.1 + coule * 3.1)) * h * 0.066 * PF[j]      -- pente < 0,6 : au-dela la surface se replie et un pli coupe le dessin a la verticale
            local av, ar = PXH[j] * h + PNX[j] * b, -PXL[j]
            local x, yy = dl + ar * tx + nx * av, y + ar * ty + ny * av
            X[k], Y[k] = x, yy
            local zh = max(PZ[j] * h + PNZ[j] * b, 0)
            Z[k] = Sol(x, yy) + (j > 9 and ELV + 4 or -8) + zh      -- face posee SUR la nappe : plus bas, des bouts depassaient sous sa ligne
            TA[k], TB[k] = ta * (1 - serre * ar), path - coule
            H[k] = (chaud - 2.8 * L01(0, 1, mort * 2.1 - 0.80 * (1 - min(PZ[j], 1)) + 0.06 * sin(yb * 1.3 + gr))) * (0.36 + 0.64 * PV[j]) * (1 - ai * (1 - PV[j] * PV[j] * PV[j])) * (j == 1 and -0.6 or j == 2 and 0.5 or 0.48 + 0.52 * min(1, zh / 75 + pl))      -- pied ronge : il leche l'herbe au lieu d'une ligne lisse
            Q[k], G[k], P[k] = PB[j], 0, 0
            k = k + NS
        end
    end
    local kp = o + (NP - 1) * NS
    for j = 0, 3 do
        local av, hh = j == 0 and -150 - 260 * pl or j == 1 and 20 or j == 2 and 130 or 250, j == 0 and 1 or j == 1 and 1 or j == 2 and 0.66 or 0
        for i = 1, NS do
            local k, b, ce = tb + j * NS + i, kp + i, max(CE[i], 0)
            local la = max(ce, 0.55)
            la = la * min(1, d / 800)
            local x, y = max(X[b] + CNX[i] * av * la, 70), Y[b] + CNY[i] * av * la      -- jamais derriere la bouche
            X[k], Y[k], Z[k] = x, y, Sol(x, y) + ELV + 3
            TA[k], TB[k], H[k], Q[k], G[k], P[k] = y / 520, x / 520, hh * min(1, ce * 1.6) * L01(0.08, 0.22, t) * (1 - mort * mort), 0.45, 2, 1
        end
    end
end
-- FRANGES : rubans CONTINUS d'un bord a l'autre, pied noye dans la vague (rang du profil, hauteur, penche vers l'avant, phase)
local FRG = { { 11, 1.00, 0.50, 0.00, 1 }, { 9, 0.82, 0.32, 0.37, 1 },     -- crete
              { 14, 0.50, 0.62, 0.55, 1, 1, 5 }, { 16, 0.50, 0.50, 0.83, 1, 1, 7 }, { 18, 0.46, 0.50, 0.11, 1, 1, 7 }, { 19, 0.40, 0.45, 0.46, 1, 1, 5 } }      -- 6e, 7e : pas et nombre de rangees suivies. Pas de 1 : toutes les rangees suivent la MEME ligne, sinon leurs cordes se croisent dans le creux   -- face avant : langues etagees jusqu'au pied
local function Flamme(x, y, z, l, h, cx, cy, num, pa, age, genre, pb)      -- un quadrilatere debout face a la camera, pose sur son pied : aucun pli ni le sol ne le coupe
    local o, ex, ey = Grille(2, 2), cx - x, cy - y
    local k = l * 0.5 / sqrt(ex * ex + ey * ey + 1)
    local tx, ty = -ey * k, ex * k
    for m = 1, 4 do
        local c, u = o + m, (m == 1 or m == 3) and -1 or 1
        X[c], Y[c], Z[c] = x + tx * u, y + ty * u, m > 2 and z + h or z
        TA[c], TB[c], H[c], Q[c], G[c], P[c] = num + 0.5 + 0.495 * u, pa, age, m > 2 and 1 or 0, genre, pb
    end
end
local function Franges(t, DM, gr, Hm, cx, cy, cz)
    local ctm = abs(CT[1]) + 1
    local ecr = 190 * L01(DM.T_FRONT - 0.05, DM.T_FRONT + 0.45, t) * (1 - L01(DM.T_FRONT + 1.05, DM.T_FRONT + 1.95, t))      -- la crete garde ses langues pendant qu'elle s'ecrase
    local d, W = CD[(NS + 1) / 2], abs(CW[1])
    local dos, devant = abs(cy) < W * 0.9 and cx < min(CD[1], CD[NS]) - 80, abs(cy) < W * 0.9 and cx > d + CH[(NS + 1) / 2] * 0.6      -- camera franchement derriere (le joueur) ou devant le mur
    for f = 1, #FRG do
        local F = FRG[f]
        local fr = F[1] > 13 and f + 2 or f                     -- rang de face (decalages inchanges)
        if not (dos and F[1] > 13 or devant and F[1] < 8) then                 -- l'autre cote est cache par le mur : rien a envoyer
        local nj = F[7] or 3
        local o, k0 = Grille(NS, nj), dVague + (F[1] - 1) * NS
        local ech = 1 / (F[2] * 4 * max(Hm, 300))
        for i = 1, NS do
            local y, b = CW[i], k0 + i
            local ht = (CH[i] + ecr * max(CE[i], 0)) * F[2] * (F[5] < 0.5 and 1 - L01(0.30, 0.66, abs(CT[i]) / ctm) or 1) * (1 + 0.22 * sin(y * 0.0083 + t * 3.1 + f * 2) + 0.14 * sin(y * 0.021 - t * 4.7 + f))
            local hb = L01(0.34, 0.80, H[b])                        -- la langue meurt AVANT la nappe qui la porte : rien ne reste en l'air
            if F[1] < 13 then hb = hb * (1 - L01(0.52, 0.74, abs(i - (NS + 1) / 2) / ((NS - 1) / 2)) * L01(0.30, 0.50, t)) end      -- pas de langues de crete aux ailes : vues de cote, ce sont des lames
            ht = ht * hb
            local x0, y0, z0, nx, ny, p, ta, up = X[b], Y[b], Z[b], CNX[i], CNY[i], F[3] + 0.16 * sin(y * 0.006 + t * 2.6 + f), CT[i] * ech + f * 0.31 + gr, F[5]
            local face, dr = F[1] > 11, F[6] or 0
            for j = 0, nj - 1 do
                local v, k = j / (nj - 1), o + j * NS + i
                local av = ht * p * (v * (0.4 + 0.6 * v) - 0.05)
                if face then                               -- FACE : le ruban suit la surface (rangees au-dessus) sans jamais la transpercer : aucune coupe droite
                    local c = dVague + (F[1] - 1 - j * dr) * NS + i
                    local de = ((fr - 4) * 17 + 8 + CH[i] * 0.05 * v * v) * max(CE[i], 0)      -- rangees etagees, les basses devant : elles ne se croisent plus
                    X[k], Y[k], Z[k] = X[c] + nx * de, Y[c] + ny * de, Z[c]
                else
                X[k], Y[k], Z[k] = x0 + nx * av, y0 + ny * av + ht * 0.10 * v * sin(y * 0.011 + t * 2 + f), z0 + ht * (v - 0.37) * up + (1 - up) * 10
                end
                if F[1] >= 16 then TA[k], TB[k], H[k], Q[k], G[k] = (CT[i] + 46 * sin(CT[i] * 0.0041 + f * 2.1) + 30 * sin(CT[i] * 0.0097 + f)) / (max(Hm, 260) * 0.046 * F[6] * (nj - 1)) + f * 3.3, f, L01(0.30, 0.82, H[k0 - NS * 2 + i]), v, 1.6      -- face : grandes flammes Katon
                else TA[k], TB[k], H[k], Q[k], G[k] = ta, F[4], hb > 0.08 and 0.80 + 0.20 * hb or -2, v, 1 end
            end
        end
        Tranche(o, NS, nj, cx, cy, cz)
        end
    end
    if not devant then                                     -- DOS : flammes entieres qui montent de la nappe, pied fondu dedans, du haut (loin) vers le bas ; avant : rubans, devenus des fils vus de cote
        for r = 1, 4 do
            local j = 11 - r * 2
            local kb = dVague + (j - 1) * NS
            for i = 3 + r % 2, NS - 2, 2 do
                local b, a, c = kb + i, (i * 0.618034 + r * 0.37) % 1, (i * 0.754878 + r * 0.53) % 1
                local h = CH[i] * (0.62 - 0.05 * r) * (0.65 + 0.55 * a) * max(CE[i], 0) * L01(0.40, 0.80, H[b] / (0.36 + 0.64 * PV[j])) * L01(0.16, 0.40, t)
                if h > 45 and abs(i - (NS + 1) / 2) < (NS - 1) * 0.24 then
                    local la = (c - 0.5) * (CT[4] - CT[3]) * 1.6
                    Flamme(X[b] - CNX[i] * 12 - CNY[i] * la, Y[b] - CNY[i] * 12 + CNX[i] * la, Z[b] - h * 0.10, h * 0.62, h, cx, cy, 3000 + r * 60 + i, 0, 1, 6, 0)
                end
            end
        end
    end
    local fa = L01(0.22, 0.45, t) * (1 - L01(DM.T_FRONT + 0.55, DM.T_FRONT + 1.5, t))
    if not devant and fa > 0 then                          -- AILES : rideau de flammes entieres posees au sol, de la queue au pied : ferme la coque, dont on voyait l'interieur en lames et en fils
        for c = 1, 3 do
            for sg = 0, 1 do
                local i = sg == 0 and 12 - c * 3 or NS - 11 + c * 3       -- de l'interieur vers le bord
                local hi = CH[sg == 0 and i + 4 or i - 4]
                for j = 2, 11 do
                    local b, a, q = dVague + (j - 1) * NS + i, (j * 0.618034 + c * 0.37 + sg * 0.21) % 1, (j * 0.754878 + c * 0.53) % 1
                    local x, y = X[b] + (q - 0.5) * 90, Y[b] + (a - 0.5) * 70
                    local h = min(120 + hi * min(PZ[j], 1) * 0.6, 290) * (0.70 + 0.45 * a) * fa * L01(150, 600, x)
                    if h > 45 and (j > 8 or abs(y) < DM.Larg(x) * 0.88 * (0.22 + 0.78 * L01(60, 1200, x))) then Flamme(x, y, Sol(x, y) + ELV + 4.5, h * 0.58, h, cx, cy, 4000 + c * 40 + sg * 20 + j, 0, 1, 5, 0) end
                end
            end
        end
    end
    if dos then return end
    local k0 = dVague + (NP - 1) * NS
    local fp = L01(0.02, 0.12, t) * (1 - L01(DM.T_FRONT + 1.15, DM.T_FRONT + 1.95, t))      -- les flammes du pied survivent a la nappe et passent le relais au feu du sol
    for q = 0, 1 do                                        -- flammes entieres serrees DEVANT le pied, face a la camera : jamais une plaque, de face comme de cote ; la rangee basse devant
        for i = 3, NS - 2 do
            local b, a, c = k0 + i, (i * 0.618034 + q * 0.5) % 1, (i * 0.754878 + q * 0.31) % 1
            local ce = max(CE[i], 0)
            local de, la = (80 + 45 * q + 34 * a) * ce, (c - 0.5 + q * 0.5) * (CT[4] - CT[3])
            local x, y = X[b] + CNX[i] * de - CNY[i] * la, Y[b] + CNY[i] * de + CNX[i] * la
            local h = min(CH[i] * 0.7 + 60, 330) * (q == 0 and 0.50 + 0.50 * c or 0.26 + 0.26 * a) * ce * fp
            if h > 42 and ce > 0.55 then Flamme(x, y, Sol(x, y) + ELV + 4.5, h * 0.60, h, cx, cy, 2000 + q * 60 + i, 0, 1, 5, 0) end
        end
    end
end
-- SOUFFLE : grosse masse crachee qui enveloppe le lanceur, herissee de franges couchees par la vitesse, puis defaite quand la vague est partie
local NA, NB = 31, 13
local CA, SA = {}, {}
for i = 1, NA do local a = (i - 1) / (NA - 1) * 6.2831853 - 1.5707963 CA[i], SA[i] = cos(a), sin(a) end
local FRS = { { 3, 0.70, 0.1 }, { 5, 0.78, 0.5 }, { 7, 0.74, 0.8 }, { 9, 0.66, 0.3 }, { 11, 0.60, 0.6 } }      -- essai couche le long du cone : tunnel a base plate vu de dos, abandonne
local function Souffle(t, g, bx, by, bz, gr, d, cx, cy, cz)
    local o = Grille(NA, NB)
    local ou = 1 - (1 - min(t / 0.36, 1)) ^ 2
    local pa = L01(0.33, 0.66, t)                           -- la queue quitte la bouche et file dans le dos du mur, qui l'avale en avancant
    local x0, lon, ra = bx + 2 + (d - 640 - bx) * pa, max(30 + 620 * ou, (d - 40) * (1 - L01(0.12, 0.26, t))), (10 + 178 * ou * ou) * (1 - 0.30 * pa)      -- part etroit de la bouche et s'evase loin devant
    local ch = L01(0, 0.05, t) * (0.90 - 0.9 * L01(0.70, 0.92, t))
    for j = 1, NB do
        local v = (j - 1) / (NB - 1)
        local r = ra * max(sin(3.14159 * v ^ 0.82), 0) ^ 0.62 * (0.10 + 1.05 * L01(0, 0.62, v))
        for i = 1, NA do
            local k = o + (j - 1) * NA + i
            local lo = 1 + 0.08 * sin(v * 6 - t * 17 + 2 * CA[i] + gr) + 0.06 * sin(3 * SA[i] + v * 8 - t * 23)
            X[k], Y[k] = x0 + lon * v, by + CA[i] * r * lo
            Z[k] = max(bz + 40 * pa + SA[i] * r * lo * 0.94, Sol(X[k], Y[k]) + 2)
            TA[k], TB[k], H[k], Q[k], G[k], P[k] = (Y[k] - by) / 300 + 0.3, (Z[k] + X[k] * 0.8) / 300 - t * 2.6, ch, -0.06 + 0.12 * v, 0, 0
        end
    end
    for f = 1, #FRS do
        local F = FRS[f]
        local q, b = Grille(NA, 3), o + (F[1] - 1) * NA
        local ht = ra * F[2]
        for i = 1, NA do
            for n = 0, 2 do
                local v, k = n * 0.5, q + n * NA + i
                X[k], Y[k], Z[k] = X[b + i] - ht * v * 1.05, Y[b + i] + CA[i] * ht * (0.44 * v - 0.14), max(Z[b + i] + SA[i] * ht * (0.44 * v - 0.14), Sol(X[b + i], Y[b + i]) + 2)
                TA[k], TB[k], H[k], Q[k], G[k], P[k] = (i - 1) / (NA - 1) * 1.0810811 + f * 0.3, F[3], (0.25 + ch * 0.86) * min(1, min(i - 1, NA - i) * 0.22 + 0.30), v, 1, 1      -- jonction du tour en bas, rongee : jamais une ligne
            end
        end
    end
    for f = 1, #FRS do Tranche(o + NA * NB + (f - 1) * NA * 3, NA, 3, cx, cy, cz) end      -- vues de cote, les collerettes se dechirent au lieu de montrer leur arete
    return o
end
-- SOL : toute la bande balayee en une seule nappe (braise, puis trace roussie continue)
local SX, SY = 21, 19
local function NappeSol(t, DM, gr, cz, cd)
    ELV = 3 + min(cd, 5000) * 0.0009
    local o = Grille(SY, SX)
    for j = 1, SX do
        local xr = 110 + (DM.DMAX + 1000) * (j - 1) / (SX - 1)          -- jusqu'ou le front s'ecrase : aucun vide entre le mur et le sol en feu
        local W, age = DM.Larg(xr) * 1.10 * (0.22 + 0.78 * L01(60, 1200, xr)), t - DM.TPasse(xr) + 0.31 * L01(700, 1600, xr) * L01(0.30, 0.80, t) - 0.12 * (1 - L01(100, 900, xr))      -- deborde devant le pied du mur (qui penche de ~250 u)
            - max(xr - DM.DMAX, 0) * 0.0009
        age = min(age, t - 0.04)                               -- rien au sol avant que le souffle l'ait touche
        local bx = L01(0, 0.10, (j - 1) / (SX - 1)) * (1 - L01(0.90, 1, (j - 1) / (SX - 1)))
        for i = 1, SY do
            local s, k = (i - 1) / (SY - 1) * 2 - 1, o + (j - 1) * SY + i
            local y = s * W
            local x = max(xr - DM.Arc(s) * W, -40)
            X[k], Y[k] = x, y
            Z[k] = Sol(x, y) + ELV
            TA[k], TB[k], H[k], Q[k], G[k], P[k] = y / 520, x / 520, (1 - s * s * s * s) * bx, age, 2, 0
        end
    end
end
-- FEU BAS derriere le front : rubans continus qui serpentent (vus de partout), nes au passage, enfonces dans le sol en s'eteignant
local NT, PAS = 13, 118
local function FeuBas(t, DM, gr, cx, cy, mmax)             -- Arkaia : mmax = 0 de loin (la grande flamme de chaque touffe seule)
    for q = 1, NT do
        local r = cx < DM.DMAX * 0.5 and NT + 1 - q or q           -- la rangee la plus lointaine d'abord
        local x0 = 300 + (DM.DMAX + 270) * (r - 1) / (NT - 1)
        local age0 = t - DM.TPasse(x0) - max(x0 - DM.DMAX, 0) * 0.0010
        if age0 > 0.05 and age0 < DM.T_SOL + 0.9 then
            local W = DM.Larg(x0) * 0.95 * (0.22 + 0.78 * L01(60, 1200, x0))
            local n = floor(W * 2 / PAS / 3)                       -- touffes de trois : une grande au milieu, deux petites serrees contre elle
            for i = 0, n do
                local a, b = (i * 0.618034 + r * 0.371) % 1, (i * 0.754878 + r * 0.569) % 1
                local s = ((i + 0.5 + 0.8 * (a - 0.5)) / (n + 1)) * 2 - 1
                local y = s * W
                local x = x0 - DM.Arc(s) * W + 240 * (b - 0.5)
                local fin = DM.T_SOL * (0.56 + 0.10 * sin(y * 0.0037 + x * 0.0021 + gr) + 0.10 * sin(y * 0.0083 - x * 0.0047))      -- s'eteint par larges zones
                local v = L01(0.06, 0.40, age0) * (1 - L01(fin, fin + 0.9, age0)) * (1 - s * s * s * s) * L01(330, 900, x)
                if v > 0.12 then
                    local h = (225 + 130 * a * b + 60 * sin(y * 0.0093 + r * 1.3)) * v
                    local ex, ey = cx - x, cy - y
                    local l = 1 / sqrt(ex * ex + ey * ey + 1)
                    ex, ey = ex * l, ey * l
                    for m = 0, mmax do
                        local c, hm = m == 0 and 0 or m == 1 and -0.11 - 0.07 * b or 0.10 + 0.08 * a, m == 0 and h or h * (0.46 + 0.26 * (m == 1 and a or b))      -- les deux petites couvrent la racine de la grande
                        local px, py = x - ey * c * h + ex * m * 8, y + ex * c * h + ey * m * 8
                        Flamme(px, py, Sol(px, py) + ELV + 4.5, hm * (m == 0 and 0.50 or 0.60), hm, cx, cy, r * 60 + i * 3 + m, x / 520, age0, 3, y / 520)
                    end
                end
            end
        end
    end
end
-- VICTIMES : un anneau de feu continu autour du corps
local function FeuCorps(e, g, t, DM, cx, cy, cz)
    local L = e.DMBR
    if not L then return end
    local now = CurTime()
    for id, fin in pairs(L) do
        local v = Entity(id)
        if now > fin or not IsValid(v) then L[id] = nil
        else
            local c = v:GetPos()
            local dx, dy = c.x - g.ox, c.y - g.oy
            local x, y = dx * g.fx + dy * g.fy, dx * g.rx + dy * g.ry
            local k1 = max(0, min(1, (fin - now - 0.55) / 0.8))      -- s'eteint pendant qu'elle se releve
            local couche = L01(0.5, 1.2, DM.BRULE_T + 0.4 - (fin - now))      -- debout au contact, couchee (en arriere) ensuite
            local yw = math.rad(v:EyeAngles().y)
            local wx, wy = cos(yw), sin(yw)
            local ax, ay = wx * g.fx + wy * g.fy, wx * g.rx + wy * g.ry
            local dep = 4 * couche - 34 * L01(0.05, 0.30, DM.BRULE_T + 0.4 - (fin - now)) * (1 - couche)      -- l'anim recule d'un pas, puis le corps tombe centre sur le joueur (mesure sur dm7 et dm11)
            x, y = x + ax * dep, y + ay * dep
            -- flammes entieres autour du corps : derriere (hautes) et devant (a mi-corps), posees a des profondeurs differentes ; tirage propre a chaque victime
            local ex, ey = cx - x, cy - y
            local le = sqrt(ex * ex + ey * ey) + 1
            ex, ey = ex / le, ey / le
            for q = 0, 13 do
                local a, b = (q * 0.618034 + id * 0.271) % 1, (q * 0.754878 + id * 0.433) % 1
                local av = q < 5 and -8 - 16 * b or q < 11 and 7 + 15 * b or 26 + 50 * b                                          -- profondeur vers la camera
                local al, la = (a * 2 - 1) * (10 + 32 * couche), (b * 2 - 1) * 13                        -- le long du corps couche, en travers
                local px, py = x + ax * al - ay * la + ex * av, y + ay * al + ax * la + ey * av
                local h = (q < 5 and 150 + 60 * b - 45 * couche or q < 11 and 104 + 40 * a - 24 * couche or 44 + 26 * a) * k1
                Flamme(px, py, max(c.z, Sol(px, py) + ELV) + 1.5 + (q > 4 and q < 11 and 5 * a * k1 or 0), h * (q < 11 and 0.50 or 0.72), h, cx, cy, 600 + id % 64 * 15 + q, 0, 1, 5, 0)
            end
        end
    end
end

-- ------------------------------------------------------------------ envoi : une seule bande de triangles (grilles recousues par des triangles nuls)
local V = Vector()
local PO, TC, AV = mesh.Position, mesh.TexCoord, mesh.AdvanceVertex
local function Som(k, ox, oy, fx, fy, rx, ry)
    local x, y = X[k], Y[k]
    V:SetUnpacked(ox + fx * x + rx * y, oy + fy * x + ry * y, Z[k])
    PO(V) TC(0, TA[k], TB[k]) TC(1, H[k], Q[k]) TC(2, G[k], P[k]) AV()
end
local function Envoyer(g)
    local n = 0
    for a = 1, ng do n = n + (GV[a] - 1) * (GU[a] * 2 + 2) end
    if n < 3 then return 0 end
    local ox, oy, fx, fy, rx, ry = g.ox, g.oy, g.fx, g.fy, g.rx, g.ry
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, n - 2)
    for a = 1, ng do
        local d, u = GD[a], GU[a]
        for j = 0, GV[a] - 2 do
            local b = d + j * u
            Som(b + 1, ox, oy, fx, fy, rx, ry)
            for i = 1, u do
                Som(b + i, ox, oy, fx, fy, rx, ry)
                Som(b + u + i, ox, oy, fx, fy, rx, ry)
            end
            Som(b + u + u, ox, oy, fx, fy, rx, ry)
        end
    end
    mesh.End()
    return n
end
-- braises : position entierement calculee depuis t (aucune particule gardee)
-- Arkaia (12/12/2026) : un seul lot de quads face a la camera (avant : 64 render.DrawSprite, un lot chacun)
local NBR = 64
local BX, BY, BZ, BK, BA = {}, {}, {}, {}, {}
local rad = math.rad
local MPC, MCO = mesh.Position, mesh.Color
local function Coin(x, y, z, u, v, a)
    V:SetUnpacked(x, y, z)
    MPC(V) TC(0, u, v) MCO(255, 176, 84, a) AV()
end
local function Braises(g, t, DM)
    if t >= DM.T_FRONT + DM.T_SOL + 2 then return end
    local n = 0
    for i = 1, NBR do
        local a, b, c = (i * 0.6180340) % 1, (i * 0.7548777) % 1, (i * 0.5698403) % 1
        local x = 200 + (DM.DMAX - 250) * a
        local tv = t - DM.TPasse(x) - c * 1.2
        if tv > 0 then
            local vie = 1.1 + b
            local u = (tv % vie) / vie
            local y = (b * 2 - 1) * DM.Larg(x) * 0.9
            local al = 255 * (1 - u) * min(1, u * 9)
            if al >= 1 then
                n = n + 1
                BX[n] = g.ox + g.fx * (x + 60 * u) + g.rx * (y + 30 * sin(tv * 3 + i))
                BY[n] = g.oy + g.fy * (x + 60 * u) + g.ry * (y + 30 * sin(tv * 3 + i))
                BZ[n], BK[n], BA[n] = Sol(x, y) + 20 + 300 * u, (7 + 6 * c) * 0.5, al
            end
        end
    end
    if n == 0 then return end
    local an = EyeAngles()                                 -- droite et haut de la vue, sans creer de vecteur
    local p, w, r = rad(an.p), rad(an.y), rad(an.r)
    local sp, cp, sw, cw, sr, cr = sin(p), cos(p), sin(w), cos(w), sin(r), cos(r)
    local rx, ry, rz = -sr * sp * cw + cr * sw, -sr * sp * sw - cr * cw, -sr * cp
    local ux, uy, uz = cr * sp * cw + sr * sw, cr * sp * sw - sr * cw, cr * cp
    render.SetMaterial(M_LU)
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 1, n do
        local x, y, z, k, a = BX[i], BY[i], BZ[i], BK[i], BA[i]
        local ax, ay, az, bx, by, bz = rx * k, ry * k, rz * k, ux * k, uy * k, uz * k
        Coin(x - ax + bx, y - ay + by, z - az + bz, 0, 0, a)
        Coin(x + ax + bx, y + ay + by, z + az + bz, 1, 0, a)
        Coin(x + ax - bx, y + ay - by, z + az - bz, 1, 1, a)
        Coin(x - ax - bx, y - ay - by, z - az - bz, 0, 1, a)
    end
    mesh.End()
end

-- ------------------------------------------------------------------ lumiere, ciel, secousse
local vL = Vector()
local function Lum(id, g, x, y, z, rr, k)
    if k <= 0.01 or not DynamicLight then return end
    local dl = DynamicLight(id)
    if not dl then return end
    vL:SetUnpacked(g.ox + g.fx * x + g.rx * y, g.oy + g.fy * x + g.ry * y, z)
    dl.pos, dl.r, dl.g, dl.b, dl.brightness, dl.Decay, dl.Size, dl.DieTime = vL, 255, 128, 40, k, 3000, rr, CurTime() + 0.15
end
-- Arkaia (12/12/2026) : une fois par image, 2 lumieres au plus (le front n'en a plus qu'une, au milieu : avant, deux a +-W/2,
-- 3 en meme temps avec le sol), aucune au-dela de LUM_LOIN. Secousse : pres du depart du sort (avant : distance a vL, encore
-- au point (0, 0, 0) du monde au premier passage, la lumiere n'etant pas encore posee).
local LUM_LOIN = 5000
local function Ambiance(e, g, t, DM, cam, op, dist)
    local f = FrameNumber()
    if e.ArkAmbiance == f then return end
    e.ArkAmbiance = f
    if dist < LUM_LOIN then
        local id = e:EntIndex() * 8 + 4000
        if t < DM.T_FRONT + 1.0 then
            local d, k = DM.Front(t), 1 - L01(DM.T_FRONT, DM.T_FRONT + 1.0, t)
            local W = DM.Larg(d)
            Lum(id, g, d - 150, 0, g.oz + 190, min(3000, 500 + W * 1.8), 5.0 * k * L01(0, 0.2, t))
        end
        Lum(id + 2, g, DM.DMAX * 0.5, 0, g.oz + 200, 2800, 2.4 * L01(0.4, 1.2, t) * (1 - L01(DM.T_SOL + 0.5, DM.T_FIN - 1, t)))
    end
    do
        local env = L01(0.02, 0.55, t) * (1 - L01(DM.T_SOL - 0.2, DM.T_FIN - 0.2, t))
        local po = L01(DM.T_FRONT - 0.4, DM.T_FRONT, t) * (1 - L01(DM.T_FRONT + 0.2, DM.T_FRONT + 1.2, t))
        local v = 1
        if ARK_VUE then
            -- vue dégagée : le point de la langue de feu le plus près de moi dit si je suis dedans
            local moi = LocalPlayer():GetPos()
            local k = math.Clamp((moi.x - g.ox) * g.fx + (moi.y - g.oy) * g.fy, 0, DM.DMAX)
            v = ARK_VUE.Facteur(e:GetLanceur(), Vector(g.ox + g.fx * k, g.oy + g.fy * k, g.oz))
        end
        S.Teinter((0.80 * env + 0.15 * po) * op * v, (0.62 * env + 0.12 * po) * op * v)
    end
    if not g.sec then
        g.sec = true
        local dx, dy, dz = cam.x - g.ox, cam.y - g.oy, cam.z - g.oz
        if dx * dx + dy * dy + dz * dz < 3000 * 3000 then S.Secouer(4.5, 1.5) end
    end
end

-- Arkaia (12/12/2026) : coupures par distance de la camera a la zone du sort. Braises (7 a 13 u) : invisibles au-dela.
-- Feu bas : de loin, la grande flamme de chaque touffe seule (ses deux petites ne couvrent que sa racine).
local BRAISES_LOIN, BAS_LOIN = 3000, 4500

local os = {}                                              -- os de la tete, par modele
local function Bouche(e, g)
    local p = e:GetLanceur()
    if IsValid(p) and p.LookupBone then
        local m = p:GetModel()
        local b = os[m]
        if b == nil then b = p:LookupBone("ValveBiped.Bip01_Head1") or false os[m] = b end
        local q = b and p:GetBoneMatrix(b)
        if q then
            local c = q:GetTranslation()
            local dx, dy = c.x - g.ox, c.y - g.oy
            return dx * g.fx + dy * g.fy + 14, dx * g.rx + dy * g.ry, c.z - 4
        end
    end
    return 16, 0, g.oz + 62
end

function S.Dessiner(e, t, cam, op)                         -- op : opacite (1, ou fondu de l'arret anticipe)
    local DM = S.DM
    local g = e.DMG_ or Init(e, DM)
    Releve(e, g, DM)
    if t < 0 or t > DM.T_FIN then return end
    ZT, ZK = g.z, DM.DMAX * 1.36 / (RX - 1)
    ng, nv = 0, 0
    local gr = g.gr * 0.13
    local dx, dy = cam.x - g.ox, cam.y - g.oy
    local cx, cy = dx * g.fx + dy * g.fy, dx * g.rx + dy * g.ry
    local ex = max(0, -cx, cx - DM.DMAX)
    local dist = sqrt(ex * ex + max(0, abs(cy) - 1400) ^ 2) + abs(cam.z - g.oz)      -- camera -> zone du sort
    NappeSol(t, DM, gr, cam.z, dist)
    if t < DM.T_FRONT + 1.95 then
        local _, _, Hm = Colonnes(t, DM, gr)
        Vague(t, DM, gr, Hm)
        Tranche(dVague, NS, NP, cx, cy, cam.z)
        if t > 0.13 then Franges(t, DM, gr, Hm, cx, cy, cam.z) end
    end
    FeuBas(t, DM, gr, cx, cy, dist < BAS_LOIN and 2 or 0)  -- apres le mur : un pied fondu ecrit la profondeur et masquerait ce qui est dessine derriere lui ensuite
    FeuCorps(e, g, t, DM, cx, cy, cam.z)
    if t < 0.92 then
        local bx, by, bz = Bouche(e, g)
        local o = Souffle(t, g, bx, by, bz, gr, (DM.Front(t)), cx, cy, cam.z)
        Tranche(o, NA, NB, cx, cy, cam.z)
        local fi = 0.62 * L01(0.42, 0.66, t)                   -- filet vu dans l'axe (camera du joueur) : plein, pas evide en anneau
        if fi > 0 then for k = o + 1, o + NA * NB do if abs(P[k]) < fi then P[k] = fi end end end
    end
    M_DM:SetFloat("$c0_x", (CurTime() % 600) * 1) M_DM:SetFloat("$c0_y", gr) M_DM:SetFloat("$c0_z", op)
    render.SetMaterial(M_DM)
    render.OverrideDepthEnable(true, true)                 -- pas $writedepth : il force la comparaison a « toujours »
    R.sommets = Envoyer(g)
    render.OverrideDepthEnable(false, false)
    if dist < BRAISES_LOIN then Braises(g, t, DM) end
    if DynamicLight then Ambiance(e, g, t, DM, cam, op, dist) end
end

