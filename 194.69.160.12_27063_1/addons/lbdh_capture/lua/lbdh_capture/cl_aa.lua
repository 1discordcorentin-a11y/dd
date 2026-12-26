-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_aa.lua
--[[ LBDH Capture - client : formes 2D anticrénelées.

     GMod n'adoucit rien en 2D : surface.DrawPoly et les rectangles tournés
     remplissent leurs pixels en tout ou rien, un cercle ou une diagonale sort
     en escalier. Chaque forme est ici un maillage dont les bords portent une
     frange d'un pixel qui passe de l'opaque au transparent ; la carte
     graphique interpole l'alpha entre les sommets (méthode NanoVG / Skia,
     déjà utilisée par la roue de la guitare).

     Les triangles s'accumulent dans un tampon et partent en un seul maillage
     à la fin de la forme, ou d'un lot (AA.Lot) quand on en dessine beaucoup.
     AA.Decalage : origine d'un panneau VGUI (les maillages sont en
     coordonnées d'écran, contrairement à surface.*).

     Coût (30/09) : aucune table ni fermeture créée par forme ou par segment
     (tables de travail réutilisées), cos/sin d'un tour complet gardés par
     nombre de segments. Mêmes sommets, au bit près (banc LuaJIT du 30/09). ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local AA = C.AA or {}
C.AA = AA

local MAT = CreateMaterial("lbdh_capture_aa_1", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$translucent"] = "1", ["$ignorez"] = "1", ["$nocull"] = "1",
})

local FR = 1 -- largeur de la frange, en pixels
local sqrt, cos, sin, rad, min, max, abs = math.sqrt, math.cos, math.sin, math.rad, math.min, math.max, math.abs
local P = Vector()
-- Méthode lue une fois : P:SetUnpacked repassait par l'__index du vecteur à
-- chaque sommet.
local P_SetUnpacked = P.SetUnpacked
local mesh_Position, mesh_Color, mesh_Advance = mesh.Position, mesh.Color, mesh.AdvanceVertex

local buf, nv, lot = {}, 0, 0
local ox, oy = 0, 0

function AA.Decalage(x, y) ox, oy = x or 0, y or 0 end

local function V(x, y, r, g, b, a)
    buf[nv + 1], buf[nv + 2], buf[nv + 3], buf[nv + 4], buf[nv + 5], buf[nv + 6] = x + ox, y + oy, r, g, b, a
    nv = nv + 6
end

local function Tri(x1, y1, a1, x2, y2, a2, x3, y3, a3, r, g, b)
    V(x1, y1, r, g, b, a1) V(x2, y2, r, g, b, a2) V(x3, y3, r, g, b, a3)
end

local function Quad(x1, y1, a1, x2, y2, a2, x3, y3, a3, x4, y4, a4, r, g, b)
    Tri(x1, y1, a1, x2, y2, a2, x3, y3, a3, r, g, b)
    Tri(x1, y1, a1, x3, y3, a3, x4, y4, a4, r, g, b)
end

-- Envoie le tampon (un maillage par tranche de 10 000 triangles).
function AA.Vider()
    local n = nv / 6
    if n < 3 then nv = 0 return end
    render.SetMaterial(MAT)
    local i = 0
    while i < n do
        local cnt = min(n - i, 30000)
        mesh.Begin(MATERIAL_TRIANGLES, cnt / 3)
        for k = i, i + cnt - 1 do
            local o = k * 6
            P_SetUnpacked(P, buf[o + 1], buf[o + 2], 0)
            mesh_Position(P)
            mesh_Color(buf[o + 3], buf[o + 4], buf[o + 5], buf[o + 6])
            mesh_Advance()
        end
        mesh.End()
        i = i + cnt
    end
    nv = 0
end

local function Fin() if lot == 0 then AA.Vider() end end

-- Plusieurs formes en un seul maillage.
function AA.Lot(fn, ...)
    lot = lot + 1
    local ok, err = pcall(fn, ...)
    lot = lot - 1
    if lot == 0 then AA.Vider() end
    if not ok then error(err, 2) end
end

local function RGBA(col, a) return col.r, col.g, col.b, a or col.a or 255 end

-- Alpha des bords : 0 dehors, 1 dedans (rangées d'anneau, trait, flou).
local BORD = { 0, 1, 1, 0 }

--[[ Couronne : rangées de rayons R[k] (alpha × A[k]) sur l'arc a1..a2 en
     degrés (0 = droite, sens horaire à l'écran). `bouts` : frange aux deux
     extrémités d'un arc incomplet. ]]

-- cos/sin des colonnes d'un tour complet (0 à 360°), gardés par nombre de
-- segments : disques et anneaux reviennent à chaque image avec les mêmes.
local tourC, tourS = {}, {}
-- Colonnes de la couronne en cours (cos, sin, bout -1 / 0 / 1) et sommets de
-- deux colonnes voisines : tables de travail réutilisées.
local colC, colS, colB = {}, {}, {}
local X1, Y1, M1, X2, Y2, M2 = {}, {}, {}, {}, {}, {}

-- Sommets de la colonne c sur chaque rangée.
local function Colonne(c, X, Y, M, cx, cy, R, A, nR, a1, a2)
    local bout = colB[c]
    for k = 1, nR do
        local rr = R[k]
        if bout ~= 0 then
            local t = rad(bout < 0 and a1 or a2) + bout * FR / max(rr, 1)
            X[k], Y[k], M[k] = cx + cos(t) * rr, cy + sin(t) * rr, 0
        else
            X[k], Y[k], M[k] = cx + colC[c] * rr, cy + colS[c] * rr, A[k]
        end
    end
end

local function Couronne(cx, cy, R, A, a1, a2, col, alpha, bouts)
    local r, g, b, a = RGBA(col, alpha)
    if a <= 0 then return end
    local plein = (a2 - a1) >= 359.99
    local nR = #R
    local rmax = R[nR]
    local pas = math.Clamp(math.deg(sqrt(1.2 / max(rmax, 1))), 1.5, 12)
    local n = max(1, math.ceil((a2 - a1) / pas))
    bouts = bouts and not plein
    local tc, ts
    if a1 == 0 and a2 == 360 and n == n then
        tc, ts = tourC[n], tourS[n]
        if not tc then
            tc, ts = {}, {}
            for j = 0, n do
                local t = rad(a1 + (a2 - a1) * j / n)
                tc[j], ts[j] = cos(t), sin(t)
            end
            tourC[n], tourS[n] = tc, ts
        end
    end
    local nc = 0
    if bouts then nc = 1 colB[1] = -1 end
    for j = 0, n do
        nc = nc + 1
        colB[nc] = 0
        if tc then
            colC[nc], colS[nc] = tc[j], ts[j]
        else
            local t = rad(a1 + (a2 - a1) * j / n)
            colC[nc], colS[nc] = cos(t), sin(t)
        end
    end
    if bouts then nc = nc + 1 colB[nc] = 1 end
    if nc >= 2 then
        local xa, ya, ma, xb, yb, mb = X1, Y1, M1, X2, Y2, M2
        Colonne(1, xa, ya, ma, cx, cy, R, A, nR, a1, a2)
        for c = 1, nc - 1 do
            Colonne(c + 1, xb, yb, mb, cx, cy, R, A, nR, a1, a2)
            for k = 1, nR - 1 do
                Quad(xa[k], ya[k], a * ma[k], xa[k + 1], ya[k + 1], a * ma[k + 1],
                    xb[k + 1], yb[k + 1], a * mb[k + 1], xb[k], yb[k], a * mb[k], r, g, b)
            end
            xa, ya, ma, xb, yb, mb = xb, yb, mb, xa, ya, ma
        end
    end
    Fin()
end

-- Rayons et alphas des rangées : tables de travail (Couronne ne les garde pas).
local R2, R3, R4, A2 = { 0, 0 }, { 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0 }
local A_PLEIN = { 1, 1, 0 }

function AA.Disque(cx, cy, rayon, col, a)
    if rayon <= 0 then return end
    R3[1], R3[2], R3[3] = 0, rayon, rayon + FR
    Couronne(cx, cy, R3, A_PLEIN, 0, 360, col, a)
end

-- Anneau entre r1 et r2 (bords adoucis des deux côtés).
function AA.Anneau(cx, cy, r1, r2, col, a)
    R4[1], R4[2], R4[3], R4[4] = max(0, r1 - FR), r1, r2, r2 + FR
    Couronne(cx, cy, R4, BORD, 0, 360, col, a)
end

-- Arc de couronne de d1 à d2 degrés (0 = haut si on passe d1 = -90).
function AA.Arc(cx, cy, r1, r2, d1, d2, col, a)
    if d2 <= d1 then return end
    if r1 <= 0.5 then
        R3[1], R3[2], R3[3] = 0, r2, r2 + FR
        Couronne(cx, cy, R3, A_PLEIN, d1, d2, col, a, true)
    else
        R4[1], R4[2], R4[3], R4[4] = max(0, r1 - FR), r1, r2, r2 + FR
        Couronne(cx, cy, R4, BORD, d1, d2, col, a, true)
    end
end

-- Halo radial : alpha de a_int (r1) à a_ext (r2).
function AA.Halo(cx, cy, r1, r2, col, a, a_int, a_ext)
    R2[1], R2[2] = r1, r2
    A2[1], A2[2] = a_int or 1, a_ext or 0
    Couronne(cx, cy, R2, A2, 0, 360, col, a)
end

--[[ Trait épais de (x0, y0) à (x1, y1), bouts et côtés adoucis. ]]
local T4, L4 = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }   -- à travers, le long

local function PtTrait(ii, jj, x0, y0, ux, uy, nx, ny, a)
    local s, t = L4[ii], T4[jj]
    return x0 + ux * s + nx * t, y0 + uy * s + ny * t, a * BORD[ii] * BORD[jj]
end

function AA.Trait(x0, y0, x1, y1, w, col, alpha)
    local r, g, b, a = RGBA(col, alpha)
    if a <= 0 then return end
    local dx, dy = x1 - x0, y1 - y0
    local L = sqrt(dx * dx + dy * dy)
    if L < 0.01 then return end
    local ux, uy = dx / L, dy / L
    local nx, ny = -uy, ux
    local e = max(w, 1) / 2
    -- Trait plus fin qu'un pixel : on le garde à 1 px et on baisse l'alpha.
    if w < 1 then a = a * w end
    T4[1], T4[2], T4[3], T4[4] = -e - FR, -e, e, e + FR
    L4[1], L4[2], L4[3], L4[4] = -FR, 0, L, L + FR
    for i = 1, 3 do
        for j = 1, 3 do
            local xa, ya, aa = PtTrait(i, j, x0, y0, ux, uy, nx, ny, a)
            local xb, yb, ab = PtTrait(i + 1, j, x0, y0, ux, uy, nx, ny, a)
            local xc, yc, ac = PtTrait(i + 1, j + 1, x0, y0, ux, uy, nx, ny, a)
            local xd, yd, ad = PtTrait(i, j + 1, x0, y0, ux, uy, nx, ny, a)
            if aa + ab + ac + ad > 0 then Quad(xa, ya, aa, xb, yb, ab, xc, yc, ac, xd, yd, ad, r, g, b) end
        end
    end
    Fin()
end

-- Polyligne (liste à plat x, y, x, y…), pleine ou en pointillé ; jointures rondes.
function AA.Polyligne(pts, w, col, a, tiret, blanc, ferme)
    local n = #pts / 2
    if n < 2 then return end
    lot = lot + 1
    local phase = 0
    local segs = ferme and n or n - 1
    for i = 1, segs do
        local j = i % n + 1
        local x0, y0, x1, y1 = pts[i * 2 - 1], pts[i * 2], pts[j * 2 - 1], pts[j * 2]
        if not tiret then
            AA.Trait(x0, y0, x1, y1, w, col, a)
            if w >= 2.5 and (i < segs or ferme) then AA.Disque(x1, y1, w / 2, col, a) end
        else
            local dx, dy = x1 - x0, y1 - y0
            local len = sqrt(dx * dx + dy * dy)
            local t = 0
            local cycle = tiret + blanc
            if not (cycle > 0) or not (len > 0) then
                if len > 0 then AA.Trait(x0, y0, x1, y1, w, col, a) end
            else
                -- Boucle sans fin trouvée le 05/10 (carte M, écrans hors 1080p) :
                -- avec des tirets non entiers (7,11 px en 768p), `phase % cycle`
                -- finit par tomber un epsilon sous `tiret` ; l'avance t + 1e-15
                -- ne change plus t, et le jeu figeait pour toujours dans Paint.
                -- Chaque pas avance d'au moins un dixième de pixel, et le nombre
                -- de pas est plafonné quoi qu'il arrive.
                local pas = 0
                while t < len and pas < 4096 do
                    pas = pas + 1
                    local pos = phase % cycle
                    local reste
                    if pos < tiret then
                        reste = max(tiret - pos, 0.1)
                        local f = min(len, t + reste)
                        AA.Trait(x0 + dx * t / len, y0 + dy * t / len, x0 + dx * f / len, y0 + dy * f / len, w, col, a)
                        phase = phase + (f - t)
                        t = f
                    else
                        reste = max(cycle - pos, 0.1)
                        local f = min(len, t + reste)
                        phase = phase + (f - t)
                        t = f
                    end
                end
            end
        end
    end
    lot = lot - 1
    Fin()
end

--[[ Polygone « étoilé » depuis (cx, cy) (convexe, étoile, croix…) : éventail
     depuis le centre, frange le long du contour (liste à plat). ]]
local EX, EY = {}, {}   -- sommets extérieurs de la frange (tables de travail)
function AA.PolyCentre(cx, cy, pts, col, alpha)
    local r, g, b, a = RGBA(col, alpha)
    if a <= 0 then return end
    local n = #pts / 2
    if n < 3 then return end
    -- Sens du contour : les normales extérieures en dépendent.
    local aire = 0
    for i = 1, n do
        local j = i % n + 1
        aire = aire + pts[i * 2 - 1] * pts[j * 2] - pts[j * 2 - 1] * pts[i * 2]
    end
    local sgn = aire >= 0 and 1 or -1
    local ex, ey = EX, EY
    for i = 1, n do
        local ip = (i - 2) % n + 1
        local inx = i % n + 1
        local x, y = pts[i * 2 - 1], pts[i * 2]
        local ax, ay = x - pts[ip * 2 - 1], y - pts[ip * 2]
        local bx, by = pts[inx * 2 - 1] - x, pts[inx * 2] - y
        local la, lb = max(sqrt(ax * ax + ay * ay), 1e-6), max(sqrt(bx * bx + by * by), 1e-6)
        -- Normales extérieures des deux arêtes, moyennées (onglet limité).
        local n1x, n1y = ay / la * sgn, -ax / la * sgn
        local n2x, n2y = by / lb * sgn, -bx / lb * sgn
        local mx, my = n1x + n2x, n1y + n2y
        local ml = sqrt(mx * mx + my * my)
        if ml < 1e-6 then mx, my, ml = n1x, n1y, 1 end
        mx, my = mx / ml, my / ml
        local cosd = mx * n1x + my * n1y
        local k = FR / max(cosd, 0.5)
        ex[i], ey[i] = x + mx * k, y + my * k
    end
    for i = 1, n do
        local j = i % n + 1
        local x1, y1, x2, y2 = pts[i * 2 - 1], pts[i * 2], pts[j * 2 - 1], pts[j * 2]
        Tri(cx, cy, a, x1, y1, a, x2, y2, a, r, g, b)
        Quad(x1, y1, a, ex[i], ey[i], 0, ex[j], ey[j], 0, x2, y2, a, r, g, b)
    end
    Fin()
end

function AA.PolyConvexe(pts, col, a)
    local n = #pts / 2
    local cx, cy = 0, 0
    for i = 1, n do cx, cy = cx + pts[i * 2 - 1], cy + pts[i * 2] end
    AA.PolyCentre(cx / n, cy / n, pts, col, a)
end

-- Coin arrondi (six points de d à d + 90°), ou le coin seul si ra est minuscule.
local function Coin(pts, cx, cy, d, ra)
    if ra <= 0.5 then pts[#pts + 1] = cx pts[#pts + 1] = cy return end
    for k = 0, 5 do
        local t = rad(d + k * 18)
        pts[#pts + 1] = cx + cos(t) * ra
        pts[#pts + 1] = cy + sin(t) * ra
    end
end

-- Rectangle aux coins arrondis (rayon ra), bords adoucis.
function AA.RectArrondi(x, y, w, h, ra, col, a)
    ra = math.Clamp(ra or 0, 0, min(w, h) / 2)
    local pts = {}
    Coin(pts, x + w - ra, y + ra, -90, ra)
    Coin(pts, x + w - ra, y + h - ra, 0, ra)
    Coin(pts, x + ra, y + h - ra, 90, ra)
    Coin(pts, x + ra, y + ra, 180, ra)
    AA.PolyCentre(x + w / 2, y + h / 2, pts, col, a)
end

-- Rectangle à bord flou (halo) : opaque au centre, alpha nul à `flou` px du bord.
local XF, YF = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }
function AA.RectFlou(x, y, w, h, flou, col, alpha)
    local r, g, b, a = RGBA(col, alpha)
    if a <= 0 then return end
    local X, Y, M = XF, YF, BORD
    X[1], X[2], X[3], X[4] = x - flou, x, x + w, x + w + flou
    Y[1], Y[2], Y[3], Y[4] = y - flou, y, y + h, y + h + flou
    for i = 1, 3 do
        for j = 1, 3 do
            local m1, m2, m3, m4 = M[i] * M[j], M[i + 1] * M[j], M[i + 1] * M[j + 1], M[i] * M[j + 1]
            if m1 + m2 + m3 + m4 > 0 then
                Quad(X[i], Y[j], a * m1, X[i + 1], Y[j], a * m2, X[i + 1], Y[j + 1], a * m3, X[i], Y[j + 1], a * m4, r, g, b)
            end
        end
    end
    Fin()
end

-- Bande horizontale : opaque au centre, fondue à gauche et à droite sur `fondu`
-- px. Un seul maillage à couleurs de sommets : pas de raccord entre textures de
-- dégradé (vgui/gradient-* laissaient une ligne claire à la jonction).
function AA.BandeFondue(x, y, w, h, fondu, col, alpha)
    local r, g, b, a = RGBA(col, alpha)
    if a <= 0 then return end
    Quad(x - fondu, y, 0, x, y, a, x, y + h, a, x - fondu, y + h, 0, r, g, b)
    Quad(x, y, a, x + w, y, a, x + w, y + h, a, x, y + h, a, r, g, b)
    Quad(x + w, y, a, x + w + fondu, y, 0, x + w + fondu, y + h, 0, x + w, y + h, a, r, g, b)
    Fin()
end

-- Reflet : bande verticale dont l'alpha monte de 0 à `a` puis redescend
-- (pic en `centre`, demi-largeur `demi`), coupée net aux bords x .. x + w.
local function Rampe(xa, xb, aa, ab, xc0, xc1, y, h, r, g, b)
    local x0, x1 = math.max(xa, xc0), math.min(xb, xc1)
    if x1 <= x0 then return end
    local function A(xx) return aa + (ab - aa) * (xx - xa) / (xb - xa) end
    local a0, a1 = A(x0), A(x1)
    Quad(x0, y, a0, x1, y, a1, x1, y + h, a1, x0, y + h, a0, r, g, b)
end
function AA.Reflet(x, y, w, h, centre, demi, col, alpha)
    local r, g, b, a = RGBA(col, alpha)
    if a <= 0 or w <= 0 or demi <= 0 then return end
    Rampe(centre - demi, centre, 0, a, x, x + w, y, h, r, g, b)
    Rampe(centre, centre + demi, a, 0, x, x + w, y, h, r, g, b)
    Fin()
end

-- Étoile à cinq branches, pointe en haut (angles fixes : cos/sin calculés une fois).
local ETOILE, ETOILE_C, ETOILE_S = {}, {}, {}
for i = 0, 9 do
    local t = rad(-90 + i * 36)
    ETOILE_C[i], ETOILE_S[i] = cos(t), sin(t)
end
function AA.Etoile(cx, cy, rayon, col, a, creux)
    local pts = ETOILE
    creux = creux or 0.42
    for i = 0, 9 do
        local rr = (i % 2 == 0) and rayon or rayon * creux
        pts[i * 2 + 1] = cx + ETOILE_C[i] * rr
        pts[i * 2 + 2] = cy + ETOILE_S[i] * rr
    end
    AA.PolyCentre(cx, cy, pts, col, a)
end

-- Croix droite (branches de largeur `ep`, longueur totale `L`), d'un seul tenant.
local CROIX = {}
function AA.Croix(cx, cy, L, ep, col, a)
    local l, e = L / 2, ep / 2
    local p = CROIX
    p[1], p[2], p[3], p[4], p[5], p[6] = cx - e, cy - l, cx + e, cy - l, cx + e, cy - e
    p[7], p[8], p[9], p[10], p[11], p[12] = cx + l, cy - e, cx + l, cy + e, cx + e, cy + e
    p[13], p[14], p[15], p[16], p[17], p[18] = cx + e, cy + l, cx - e, cy + l, cx - e, cy + e
    p[19], p[20], p[21], p[22], p[23], p[24] = cx - l, cy + e, cx - l, cy - e, cx - e, cy - e
    AA.PolyCentre(cx, cy, p, col, a)
end

-- Cadenas : corps arrondi, anse haute (demi-anneau + deux montants) bien
-- détachée du corps, lisible même à 8 px.
function AA.Cadenas(x, y, s, col, a)
    local bw, bh = s, s * 0.66
    local by = y
    AA.RectArrondi(x - bw / 2, by, bw, bh, s * 0.12, col, a)
    local ep = max(1.3, s * 0.14)
    local ra = s * 0.32
    local haut = by - s * 0.22
    lot = lot + 1
    AA.Arc(x, haut, ra - ep, ra, -180, 0, col, a)
    AA.Trait(x - ra + ep / 2, haut, x - ra + ep / 2, by + 0.5, ep, col, a)
    AA.Trait(x + ra - ep / 2, haut, x + ra - ep / 2, by + 0.5, ep, col, a)
    lot = lot - 1
    Fin()
end

