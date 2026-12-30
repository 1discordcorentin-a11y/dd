-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_3_pyramide.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN, rang S : Pyramide du Roi (client). Le serveur (sakin_pyramide.lua) annonce, le client
-- dessine. La collision est faite par les pieces ent_sakin_gradin. La pierre est un maillage fixe, construit une fois puis deplace par matrice : elle monte du sol
-- sans recalcul par image.
if not SAKIN_OR then return end
local OR = SAKIN_OR
local M = OR.M
local sin, cos, floor, min, max, abs, sqrt = math.sin, math.cos, math.floor, math.min, math.max, math.abs, math.sqrt
local Rand, clamp = math.Rand, math.Clamp
local TAU = math.pi * 2

local PY = SAKIN.PYRAMIDE                 -- formes et temps, partages avec le serveur
SAKIN_PYRAMIDE = SAKIN_PYRAMIDE or {}

-- lumiere fixe (repere de la pyramide) : de face, un peu a gauche, d'en haut
local LX, LY, LZ = -0.42, -0.62, 0.66

-- tirage stable : la meme pyramide chez tout le monde
local graine = 7
local function R(a, b)
    graine = (graine * 16807) % 2147483647
    return a + (b - a) * (graine / 2147483647)
end

local LISTE
-- Rend la main si la tranche est finie ; la liste et le tirage en cours restent a cette forme.
local function Souffler()
    local l, g = LISTE, graine
    OR.Souffler()
    LISTE, graine = l, g
end
-- LISTE : { x, y, z, nx, ny, nz, u, v, l } par sommet
local function Quad(a, b, c, d, nx, ny, nz, cs, sn, ton)
    local wx, wy = nx * cs - ny * sn, nx * sn + ny * cs
    local e = clamp((wx * LX + wy * LY + nz * LZ) * 1.5, -1, 1)
    for _, p in ipairs({ a, c, b, a, d, c }) do
        local x, y, z = p[1] * cs - p[2] * sn, p[1] * sn + p[2] * cs, p[3]
        -- le pied de chaque gradin est plus sombre, le haut accroche la lumiere
        local pied = clamp((z % PY.h) / PY.h, 0, 1)
        if nz > 0.5 then pied = 0.75 end
        local l = clamp((0.60 + 0.33 * e) * (0.72 + 0.28 * pied) * ton, 0.03, 0.97)
        local u, v
        if nz > 0.5 then u, v = x / 150, y / 150 else u, v = (p[2] + p[1]) / 150, z / 150 end
        LISTE[#LISTE + 1] = { x, y, z, wx, wy, nz, u, v, l }
    end
end

-- Une face tournee du cote de sa normale, dans quelque ordre que soient ses coins.
local function Face(a, b, c, d, nx, ny, nz, cs, sn, ton)
    local ux, uy, uz, vx, vy, vz = c[1] - a[1], c[2] - a[2], c[3] - a[3], d[1] - b[1], d[2] - b[2], d[3] - b[3]
    if (uy * vz - uz * vy) * nx + (uz * vx - ux * vz) * ny + (ux * vy - uy * vx) * nz < 0 then b, d = d, b end
    Quad(a, b, c, d, nx, ny, nz, cs, sn, ton)
end

-- un bloc taille, aretes abattues. Repere d'un cote : r = vers le dehors, t = le long du mur.
local function Bloc(r0, r1, t0, t1, z0, z1, b, cs, sn, ton, simple)
    Souffler()
    local q = 0.7071
    Quad({ r1, t0 + b, z0 }, { r1, t1 - b, z0 }, { r1, t1 - b, z1 - b }, { r1, t0 + b, z1 - b }, 1, 0, 0, cs, sn, ton)
    Quad({ r1 - b, t0 + b, z1 }, { r1 - b, t1 - b, z1 }, { r0, t1 - b, z1 }, { r0, t0 + b, z1 }, 0, 0, 1, cs, sn, ton)
    Quad({ r1, t0 + b, z1 - b }, { r1, t1 - b, z1 - b }, { r1 - b, t1 - b, z1 }, { r1 - b, t0 + b, z1 }, q, 0, q, cs, sn, min(1.25, ton * 1.2))
    Quad({ r1 - b, t0, z0 }, { r1, t0 + b, z0 }, { r1, t0 + b, z1 - b }, { r1 - b, t0, z1 - b }, q, -q, 0, cs, sn, ton * 0.8)
    Quad({ r1, t1 - b, z0 }, { r1 - b, t1, z0 }, { r1 - b, t1, z1 - b }, { r1, t1 - b, z1 - b }, q, q, 0, cs, sn, ton * 0.8)
    Quad({ r0, t0, z0 }, { r1 - b, t0, z0 }, { r1 - b, t0, z1 - b }, { r0, t0, z1 - b }, 0, -1, 0, cs, sn, ton * 0.62)
    Quad({ r1 - b, t1, z0 }, { r0, t1, z0 }, { r0, t1, z1 - b }, { r1 - b, t1, z1 - b }, 0, 1, 0, cs, sn, ton * 0.62)
    if simple then return end
    -- ferme de partout : du sommet, on voit aussi le dos et les flancs des blocs
    local k = 0.577
    Quad({ r0, t0, z1 - b }, { r1 - b, t0, z1 - b }, { r1 - b, t0 + b, z1 }, { r0, t0 + b, z1 }, 0, -q, q, cs, sn, ton)
    Quad({ r1 - b, t1, z1 - b }, { r0, t1, z1 - b }, { r0, t1 - b, z1 }, { r1 - b, t1 - b, z1 }, 0, q, q, cs, sn, ton)
    Quad({ r0, t1, z0 }, { r0, t0, z0 }, { r0, t0, z1 - b }, { r0, t1, z1 - b }, -1, 0, 0, cs, sn, ton * 0.8)
    Quad({ r0, t1, z1 - b }, { r0, t0, z1 - b }, { r0, t0 + b, z1 }, { r0, t1 - b, z1 }, -1, 0, 0, cs, sn, ton * 0.8)
    Quad({ r1 - b, t0, z1 - b }, { r1, t0 + b, z1 - b }, { r1 - b, t0 + b, z1 }, { r1 - b, t0, z1 - b }, k, -k, k, cs, sn, ton)
    Quad({ r1, t1 - b, z1 - b }, { r1 - b, t1, z1 - b }, { r1 - b, t1 - b, z1 }, { r1, t1 - b, z1 - b }, k, k, k, cs, sn, ton)
end

-- Une surface de sable : fn(i, j) rend r, t, z (repere d'un cote). i monte vers l'interieur, j court le long du mur.
local function Drap(ni, nj, fn, cs, sn, ton)
    local G = {}
    for i = 0, ni do
        G[i] = {}
        for j = 0, nj do G[i][j] = { fn(i / ni, j / nj) } end
    end
    local function Nor(i, j)
        local a, b = G[max(i - 1, 0)][j], G[min(i + 1, ni)][j]
        local c, d = G[i][max(j - 1, 0)], G[i][min(j + 1, nj)]
        local ux, uy, uz, vx, vy, vz = d[1] - c[1], d[2] - c[2], d[3] - c[3], b[1] - a[1], b[2] - a[2], b[3] - a[3]
        local x, y, z = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
        local l = sqrt(x * x + y * y + z * z) + 1e-6
        return x / l, y / l, z / l
    end
    local V = {}
    for i = 0, ni do
        Souffler()
        V[i] = {}
        for j = 0, nj do
            local q, nx, ny, nz = G[i][j], Nor(i, j)
            local wx, wy = nx * cs - ny * sn, nx * sn + ny * cs
            local e = clamp((wx * LX + wy * LY + nz * LZ) * 1.6, -1, 1)
            V[i][j] = { q[1] * cs - q[2] * sn, q[1] * sn + q[2] * cs, q[3], wx, wy, nz, q[2] / 110, (q[1] + q[3]) / 110,
                clamp((0.66 + 0.36 * e) * ton, 0.03, 0.97) }
        end
    end
    for i = 0, ni - 1 do
        Souffler()
        for j = 0, nj - 1 do
            local a, b, c, d = V[i][j], V[i][j + 1], V[i + 1][j + 1], V[i + 1][j]
            for _, s in ipairs({ a, c, b, a, d, c }) do LISTE[#LISTE + 1] = s end
        end
    end
end

-- Le sable qui a coule sur les gradins : large et bombe, il s'evase en bas et remplit les marches.
local function Coulee(tc, g1, larg, cs, sn, bas)
    local ph, haut = R(0, TAU), PY.h * g1 + bas
    Drap(3 * (g1 + floor(bas / PY.h)) + 3, 10, function(u, w)
        local z = -6 - bas + (haut + 4) * u
        -- premiere et derniere colonnes : le flanc plonge dans les marches, le bord reste une ligne nette
        local flanc = w < 0.05 or w > 0.95
        local x = max(-1, min(1, (w * 10 - 5) / 4))
        local lw = larg * (0.4 + 1.1 * (1 - u) ^ 2) * (1 + 0.16 * sin(u * 11 + ph)) * (1 - 0.8 * max(0, (u - 0.6) / 0.4) ^ 1.6)
        local bord = PY.base - PY.retrait * (z / PY.h - 1)      -- la ligne des aretes des gradins
        local bombe = 3 + 11 * (1 - x * x) - 18 * max(0, u - 0.86) / 0.14 - (flanc and PY.retrait + 34 * (1 - u) ^ 4 or 0)
        return bord + bombe + 3 * sin(z * 0.045 + ph) + 34 * (1 - u) ^ 4, tc + x * lw + 14 * sin(u * 5 + ph), z
    end, cs, sn, 0.98)
end

-- Les gradins g0 a g1, escaliers compris.
local function Gradins(g0, g1)
    for cote = 0, 3 do
        local cs, sn = cos(cote * TAU / 4), sin(cote * TAU / 4)
        for g = g0, g1 do
            local hb, z0, z1 = PY.base - PY.retrait * g, PY.h * g, PY.h * (g + 1)
            local r0 = hb - PY.retrait - 14
            -- les blocs du gradin, de part et d'autre de l'escalier
            for s = -1, 1, 2 do
                local t, fin = PY.esc + 26, hb
                while t < fin - 1 do
                    local L = R(92, 158)
                    if fin - t - L < 60 then L = fin - t end
                    local a, b = s * t, s * (t + L)
                    if a > b then a, b = b, a end
                    Bloc(r0, hb + R(-5, 6), a, b, z0 - 2, z1 + R(-3, 4), R(4, 8), cs, sn, R(0.88, 1.1))
                    t = t + L
                end
                -- le bord de l'escalier : un pilier plus haut que la marche
                local a, b = s * PY.esc, s * (PY.esc + 28)
                if a > b then a, b = b, a end
                Bloc(r0, hb + PY.retrait * 0.72, a, b, z0 - 2, z1 + 20, 7, cs, sn, R(0.98, 1.1))
            end
            for m = 0, 3 do                 -- quatre marches de 15 u par gradin
                local r1 = PY.pied - PY.retrait * g - m * PY.retrait / 4
                Bloc(r1 - 40, r1, -PY.esc, PY.esc, z0 + m * 15 - 2, z0 + (m + 1) * 15, 2, cs, sn, R(0.95, 1.06), true)
            end
        end
    end
end

-- Une dalle sous chaque gradin, pour qu'aucun jour ne reste entre les blocs.
local function Coeur(g0, g1)
    for g = g0, g1 do
        local d, z = PY.base - PY.retrait * g - 9, PY.h * (g + 1) - 9
        Quad({ -d, -d, z }, { d, -d, z }, { d, d, z }, { -d, d, z }, 0, 0, 1, 1, 0, 0.55)
        for cote = 0, 3 do
            local cs, sn = cos(cote * TAU / 4), sin(cote * TAU / 4)
            Quad({ d, -d, z - PY.h }, { d, d, z - PY.h }, { d, d, z }, { d, -d, z }, 1, 0, 0, cs, sn, 0.5)
        end
    end
end

-- Le sable : coulees sur les gradins ; talus au pied des murs si le terrain est plat.
local function Sable(bas, talus)
    for cote = 0, 3 do
        local cs, sn = cos(cote * TAU / 4), sin(cote * TAU / 4)
        for s = -1, 1, 2 do
            Coulee(s * R(215, 300), floor(R(5, 7.9)), R(50, 72), cs, sn, bas)
            Coulee(s * R(470, 590), floor(R(2, 4.9)), R(58, 88), cs, sn, bas)
            if talus then
                local ph = R(0, TAU)
                Drap(4, 16, function(u, w)
                    local tt = PY.esc + 34 + (PY.base + 60 - PY.esc - 34) * w
                    -- le talus meurt a ses deux bouts : jamais une tranche ouverte
                    local b = (0.55 + 0.3 * sin(tt * 0.013 + ph) + 0.18 * sin(tt * 0.037 + ph * 2)) * OR.Lisse(min(w, 1 - w) / 0.14)
                    local r = PY.base - 6 + 120 * (1 - u) * b
                    return r, s * (s > 0 and tt or (PY.esc + PY.base + 94 - tt)), -5 + 62 * b * u ^ 1.6
                end, cs, sn, 1.08)
            end
        end
    end
end

-- Sous le dernier gradin cache, un mur droit : il ferme les pentes les plus fortes.
local function Mur()
    local hb, bas = PY.base + PY.prof * PY.retrait, -PY.prof * PY.h
    for cote = 0, 3 do
        local cs, sn = cos(cote * TAU / 4), sin(cote * TAU / 4)
        for rang = 1, PY.mur / PY.h do
            local t = -hb
            while t < hb - 1 do
                local L = R(150, 240)
                if hb - t - L < 100 then L = hb - t end
                Bloc(hb - 60, hb + R(-4, 5), t, t + L, bas - rang * PY.h - 2, bas - (rang - 1) * PY.h, R(4, 8), cs, sn, R(0.86, 1.06))
                t = t + L
            end
        end
    end
end

local function Liste(fn)
    LISTE, graine = {}, 7
    fn()
    local l = LISTE
    LISTE = nil
    return l
end

-- Quatre morceaux : le corps, le sable du terrain plat, puis ce qui rattrape la pente (trois gradins, trois autres et le mur).
local MORCEAUX = {
    corps = function()
        Gradins(0, PY.n - 1)
        Coeur(0, PY.n - 1)
        local d = PY.base - PY.retrait * (PY.n - 1)
        Quad({ -d, -d, PY.haut }, { d, -d, PY.haut }, { d, d, PY.haut }, { -d, d, PY.haut }, 0, 0, 1, 1, 0, 1)
    end,
    plat = function() Sable(0, true) end,
    pente = function()
        Gradins(-3, -1)
        Coeur(-3, -1)
        Sable(PY.prof * PY.h, false)
    end,
    -- le tas qui ensevelit un joueur jusqu'a la taille
    tas = function()
        Drap(9, 26, function(u, w)
            local a = w * TAU
            local r = 74 * (1 - u) ^ 0.62 * (1 + 0.12 * sin(a * 3 + 1) + 0.07 * sin(a * 7))
            return cos(a) * r, sin(a) * r, -8 + 54 * u ^ 0.8 * (1 + 0.1 * sin(a * 5))
        end, 1, 0, 1)
    end,
    fond = function()
        Gradins(-PY.prof, -4)
        Coeur(-PY.prof, -4)
        Mur()
    end,
}

-- quatre maillages : la rampe, le grain, les plaques, le contour. mesh.BuildFromTriangles : 65 535 sommets au plus.
-- Par paquets : un seul gros envoi couterait 20 ms d'un coup, et ses tables autant au ramasse-miettes.
local PAQUET = 6000                         -- multiple de 3
local function Suite()
    local l = {}
    return { Draw = function() for i = 1, #l do l[i]:Draw() end end }, l
end
local function Envoyer(l, t)
    Souffler()
    local m = Mesh()
    m:BuildFromTriangles(t)
    l[#l + 1] = m
end

local MAILLES
-- `ombre` (0 a 1) releve le cote sombre d'une forme qui tourne : sa couleur ne change plus avec l'angle. L'encre reste noire.
local function Morceau(fn, ombre)
    ombre = ombre or 0
    local l = Liste(fn)
    -- le trait suit la normale moyenne de chaque coin : une coque fermee, sans bandes ouvertes aux aretes
    local coins, cles = {}, {}
    for i = 1, #l do
        if i % 128 == 0 then Souffler() end
        local s = l[i]
        local cle = floor(s[1] + 0.5) .. ":" .. floor(s[2] + 0.5) .. ":" .. floor(s[3] + 0.5)
        cles[i] = cle
        coins[cle] = (coins[cle] or Vector()) + Vector(s[4], s[5], s[6])
    end
    for _, n in pairs(coins) do n:Normalize() end
    local r, lr, lg, lc = { n = #l / 3 }
    r.rampe, lr = Suite()
    r.grain, lg = Suite()
    r.contour, lc = Suite()
    for a = 1, #l, PAQUET do
        local rampe, grain, contour = {}, {}, {}
        for i = a, min(#l, a + PAQUET - 1) do
            if i % 128 == 0 then Souffler() end
            local s, k = l[i], i - a + 1
            local p, n = Vector(s[1], s[2], s[3]), Vector(s[4], s[5], s[6])
            rampe[k] = { pos = p, normal = n, u = s[9] < 0.06 and s[9] or s[9] + ombre * (1 - s[9]) ^ 2, v = 0.5 }
            grain[k] = { pos = p, normal = n, u = s[7], v = s[8] }
            contour[k] = { pos = p + coins[cles[i]] * 2.2, normal = n, u = 0, v = 0 }
        end
        Envoyer(lr, rampe)
        Envoyer(lg, grain)
        Envoyer(lc, contour)
    end
    return r
end

-- Pour les autres formes fixes du kit (cl_sakin_5_sablier.lua, cl_sakin_9_roi.lua).
SAKIN_PYRAMIDE.Outils = { Drap = Drap, Morceau = Morceau, Quad = Quad, Face = Face, Bloc = Bloc }

local FORME = OR.Forme("pyramide", function()
    local m = {}
    for nom, fn in pairs(MORCEAUX) do m[nom] = Morceau(fn) end
    m.L0, m.L1, m.L2 = { m.corps, m.plat }, { m.corps, m.pente }, { m.corps, m.pente, m.fond }
    MAILLES = m
end)
local function Mailles()
    if not MAILLES then OR.Finir(FORME) end
    return MAILLES
end
SAKIN_PYRAMIDE.Mailles = Mailles

local MAT = Matrix()
--- Dessine la pyramide sortie du sol a la hauteur k (0..1). Le sol cache ce qui n'est pas encore monte.
function SAKIN_PYRAMIDE.Dessiner(pos, yaw, k, det, enfoui, prof)
    if not M.orFixe then return end                       -- texture du kit absente chez ce joueur : rien, plutot qu'une matrice jamais rendue
    local m = Mailles()
    local l = prof == 0 and m.L0 or prof <= 3 and m.L1 or m.L2
    MAT:Identity()
    MAT:Translate(Vector(pos.x, pos.y, pos.z - (1 - k) * enfoui))
    MAT:Rotate(Angle(0, yaw, 0))
    cam.PushModelMatrix(MAT)
    render.SetMaterial(M.orFixe) for i = 1, #l do l[i].rampe:Draw() end
    if det == 1 then
        if M.grain then render.SetMaterial(M.grain) for i = 1, #l do l[i].grain:Draw() end end
        if M.plaques2 then render.SetMaterial(M.plaques2) for i = 1, #l do l[i].grain:Draw() end end
    end
    render.SetMaterial(OR.matContour)
    render.CullMode(MATERIAL_CULLMODE_CW) for i = 1, #l do l[i].contour:Draw() end render.CullMode(MATERIAL_CULLMODE_CCW)
    cam.PopModelMatrix()
end

local function DessinerTas(x, y, z, yaw, det)
    if not M.orFixe then return end                       -- texture du kit absente chez ce joueur : rien, plutot qu'une matrice jamais rendue
    local m = Mailles().tas
    MAT:Identity()
    MAT:Translate(Vector(x, y, z))
    MAT:Rotate(Angle(0, yaw, 0))
    cam.PushModelMatrix(MAT)
    render.SetMaterial(M.orFixe) m.rampe:Draw()
    if det < 3 and M.grain then render.SetMaterial(M.grain) m.grain:Draw() end
    if det == 1 and M.plaques2 then render.SetMaterial(M.plaques2) m.grain:Draw() end
    render.SetMaterial(OR.matContour)
    render.CullMode(MATERIAL_CULLMODE_CW) m.contour:Draw() render.CullMode(MATERIAL_CULLMODE_CCW)
    cam.PopModelMatrix()
end

-- ── les quatre temps : le sol s'ensable, elle monte, elle tient, elle s'ecroule ─────────────────
local Lisse, Sortie, Acc, Bouffee, GrainMat, Motte, Une = OR.Lisse, OR.Sortie, OR.Acc, OR.BouffeeDoree, OR.GrainMat, OR.Motte, OR.Une
local Grille, Rendre, Normales, Points = OR.Grille, OR.Rendre, OR.Normales, OR.Points
local PYRS = {}                             -- [id] = pyramide en cours
--- La pyramide en cours sous ce numero, pour cl_sakin_9_roi.lua.
function SAKIN_PYRAMIDE.De(id) return PYRS[id] end
local pT, vT = Vector(), Vector()
local AV_NI, AV_NJ = 10, 81                 -- le front de l'avalanche : profil, tour

local function Hauteur(p, now)
    if p.chute then return p.k0 * (1 - Lisse((now - p.chute) / PY.chute) ^ 1.4) end
    return PY.Montee(PY.Temps(now - p.t0, p.vite))
end

local function Fermer(id, p)
    PYRS[id] = nil
    OR.RendreNappe(p.nappe)
    if p.onde then Rendre(p.onde.g) p.onde = nil end
    if p.bras then Rendre(p.bras.g) p.bras = nil end
    if p.em then p.em:Finish() end
end

-- un point du contour carre : position et direction vers le dehors
local function Contour(p, r)
    local cote, w = math.random(0, 3), Rand(-1, 1)
    local a = p.a + cote * TAU / 4
    local ca, sa = cos(a), sin(a)
    return p.x + ca * r - sa * r * w, p.y + sa * r + ca * r * w, ca, sa
end

-- Le front : un carre qui s'arrondit en s'eloignant du pied. Rend x, y et la direction du dehors.
local function Front(p, th, d)
    local ct, st = cos(th), sin(th)
    local bx, by = clamp(ct * p.r0 * 1.45, -p.r0, p.r0) + ct * d, clamp(st * p.r0 * 1.45, -p.r0, p.r0) + st * d
    local ca, sa = cos(p.a), sin(p.a)
    return p.x + bx * ca - by * sa, p.y + bx * sa + by * ca, ct * ca - st * sa, ct * sa + st * ca
end

local function MajOnde(p, now)
    local o = p.onde
    local age = now - p.chute
    local k = age / (PY.onde + 0.35)
    if k >= 1 then Rendre(o.g) p.onde = nil return end
    local d = p.portee * (1 - (1 - min(1, age / PY.onde)) ^ 2)
    local h = PY.vague * 0.88 * min(1, age * 4) * (1 - max(0, k - 0.35) / 0.65) ^ 0.8
    o.d, o.h = d, h
    -- le front passe sur nous, ou tout pres : la poussiere devant les yeux
    local oeil = EyePos()
    if abs(oeil.z - p.z) < 420 and abs(math.Distance(oeil.x, oeil.y, p.x, p.y) - PY.base - d) < 260 and Une(p, "nuage") then OR.Ecran("sakin_poussiere", 0.8) end
    local w = 230 + d * 0.2
    local P, U, V = o.g.P, o.g.U, o.g.V
    for j = 0, AV_NJ - 1 do
        local th = j / (AV_NJ - 1) * TAU
        local c1, c2 = abs(sin(th * 7 + 0.7 * sin(th * 3) + age * 1.1)), abs(sin(th * 13 - age * 1.5 + 1.3))
        local bos = 0.52 + 0.5 * (1 - c1) ^ 1.6 + 0.28 * (1 - c2) ^ 2
        for i = 0, AV_NI - 1 do
            local s = i / (AV_NI - 1)
            local prof = s < 0.66 and Lisse(s / 0.66) ^ 1.25 or ((1 - s) / 0.34) ^ 0.55
            local x, y = Front(p, th, d + (s - 0.66) * w + prof * prof * h * bos * 0.4)
            local kk = i * AV_NJ + j + 1
            P[kk]:SetUnpacked(x, y, OR.SolNappe(p.nappe, x, y) - 4 + h * bos * prof)
            U[kk], V[kk] = th * 11, s * 1.6 - age
        end
    end
    Normales(o.g, true, nil, nil, nil, true)          -- la crete surplombe : ne pas retourner les faces
end

local function Sons(p, now, t)
    if t > 0 and t < 1 and Une(p, "s0") then OR.Son(p.vite > 1 and "combo_tombeau" or "pyramide_gronde", p.centre) end
    if t > PY.annonce and t < PY.annonce + 1 and Une(p, "s1") then
        OR.Son("pyramide_blocs", p.centre, p.vite > 1 and 122 or 100)
        util.ScreenShake(p.centre, 5, 9, PY.monte, 2600)
    end
    if t > PY.annonce + PY.monte and t < PY.annonce + PY.monte + 1 and Une(p, "s2") then
        OR.Son("pyramide_pose", p.centre)
        util.ScreenShake(p.centre, 9, 12, 0.5, 2600)
    end
    if p.chute and Une(p, "s3") then
        OR.Son(p.avalanche and "pyramide_avalanche" or "pyramide_chute", p.centre)
        util.ScreenShake(p.centre, p.avalanche and 11 or 5, 10, 1.4, 3000)
    end
end

-- ════════════════════════════════════════════════════════════════════════
--  LE BRAS DE SABLE : il sort de la pierre, se cabre, frappe ; en l'air, il attrape et ramene au sol
-- ════════════════════════════════════════════════════════════════════════
local BR, BNI, BNJ, OUBLI = PY.BRAS, 26, 11, 0.7
local bA, bB, bD = Vector(), Vector(), Vector()

local function Milieu(e, v)
    v:Set(e:GetPos())
    v.z = v.z + 40
    return v
end

local function MajBras(p, now, dt, dens)
    local b = p.bras
    local ta, e = b.t0 + BR.annonce, b.e
    if not b.fin and now > b.frappe + 0.4 then b.genre = 0 b.fin = now end            -- le resultat ne nous est pas parvenu
    if b.fin and now - b.fin > OUBLI then Rendre(b.g) p.bras = nil return end
    b.meurt = b.fin and Lisse((now - b.fin) / OUBLI) or 0
    -- ou va la main
    local k1 = Lisse((now - b.t0) / BR.annonce)
    bA:SetUnpacked(b.ox - b.dx * 90, b.oy - b.dy * 90, b.oz + 210 * k1)
    if b.genre == 2 and not b.fin then
        if IsValid(e) and not e:IsDormant() then b.cible:Set(Milieu(e, bB)) end
        if not IsValid(e) or e:OnGround() or now > b.pris + BR.tireMax then
            b.fin = now
            OR.Son("pyramide_frappe", b.cible)
            util.ScreenShake(b.cible, 5, 12, 0.4, 700)
            OR.SolPoussiere(b.cible.z - 40)
            for i = 0, floor(16 * dens) do
                local a = i / 16 * TAU
                Bouffee(b.cible.x + cos(a) * 30, b.cible.y + sin(a) * 30, b.cible.z - 20, cos(a) * 240, sin(a) * 240, Rand(10, 60), Rand(0.8, 1.4), Rand(34, 50), Rand(120, 190), Rand(0.95, 1.1), Rand(150, 200), 1.8, 8)
            end
        end
    elseif not b.fin and not b.but and IsValid(e) and not e:IsDormant() then
        b.cible:Set(Milieu(e, bB))
    elseif b.but and not b.genre then
        -- verrouille : il file droit sur le point fige, sans saut
        local f = min(1, dt * 14)
        b.cible:SetUnpacked(b.cible.x + (b.but.x - b.cible.x) * f, b.cible.y + (b.but.y - b.cible.y) * f, b.cible.z + (b.but.z - b.cible.z) * f)
    end
    local k2 = clamp((now - ta) / max(0.05, b.frappe - ta), 0, 1) ^ 1.7
    local tip = b.tip
    tip:SetUnpacked(bA.x + (b.cible.x - bA.x) * k2, bA.y + (b.cible.y - bA.y) * k2, bA.z + (b.cible.z - bA.z) * k2)
    if b.fin then tip.z = max(tip.z - 130 * b.meurt * b.meurt, OR.SolNappe(p.nappe, tip.x, tip.y) + 10) end
    b.serre = b.serre + ((b.genre and b.genre > 0 and 1 or 0) - b.serre) * min(1, dt * 18)
    -- la courbe : epaule, coude en l'air, main
    local ex, ey, ez = b.ox, b.oy, b.oz
    local l = sqrt((tip.x - ex) ^ 2 + (tip.y - ey) ^ 2 + (tip.z - ez) ^ 2)
    local cx, cy, cz = (ex + tip.x) / 2, (ey + tip.y) / 2, max(ez, tip.z) + 70 + l * 0.22 * (1 - 0.6 * k2)
    local sortie = Lisse((now - b.t0) / (BR.annonce * 0.8))
    -- la main regarde la cible : la fin de la courbe
    bD:SetUnpacked(b.cible.x - cx, b.cible.y - cy, b.cible.z - cz)
    if bD:LengthSqr() < 1 then bD:SetUnpacked(b.dx, b.dy, 0) end
    bD:Normalize()
    b.dir:Set(bD)
    local rec = 150 * b.ech
    local fx, fy, fz = tip.x - bD.x * rec, tip.y - bD.y * rec, tip.z - bD.z * rec
    local P, N, U, V = b.g.P, b.g.N, b.g.U, b.g.V
    local sx, sy = -b.dy, b.dx
    local Pres = SAKIN_ROI and SAKIN_ROI.Pres and SAKIN_ROI.Pres(p)       -- chez son Roi, il s'efface pres de la camera
    b.main = Pres and Pres(tip.x - bD.x * 30 * b.ech, tip.y - bD.y * 30 * b.ech, tip.z - bD.z * 30 * b.ech, 200 * b.ech) or 1
    for i = 0, BNI - 1 do
        local s = i / (BNI - 1)
        local q = 1 - s
        local x, y, z = q * q * ex + 2 * q * s * cx + s * s * fx, q * q * ey + 2 * q * s * cy + s * s * fy, q * q * ez + 2 * q * s * cz + s * s * fz
        local tx, ty, tz = 2 * q * (cx - ex) + 2 * s * (fx - cx), 2 * q * (cy - ey) + 2 * s * (fy - cy), 2 * q * (cz - ez) + 2 * s * (fz - cz)
        local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        -- il ondule comme une coulee
        local o = 16 * sin(s * 7 - now * 6) * s * q * 4
        x, y = x + sx * o, y + sy * o
        -- repere du tube : cote horizontal, puis travers
        local ux, uy, uz = sx, sy, 0
        local d = ux * tx + uy * ty
        ux, uy, uz = ux - d * tx, uy - d * ty, -d * tz
        local ul = sqrt(ux * ux + uy * uy + uz * uz) + 1e-6
        ux, uy, uz = ux / ul, uy / ul, uz / ul
        local wx, wy, wz = ty * uz - tz * uy, tz * ux - tx * uz, tx * uy - ty * ux
        local r = (92 * q + 58 * b.ech * s) * sortie * (1 - b.meurt) * (1 + 0.09 * sin(s * 31 - now * 9))
        if i == 0 then r = r * 1.5 end
        local vu = Pres and Pres(x, y, z, r) or 1
        r = r * vu
        local n1 = vu > 0.004 and 1 or 0
        for j = 0, BNJ - 1 do
            local a = j / (BNJ - 1) * TAU
            local ca, sa = cos(a), sin(a)
            local rr = r * (1 + 0.1 * sin(a * 3 + s * 12))
            local nx, ny, nz = ux * ca + wx * sa, uy * ca + wy * sa, uz * ca + wz * sa
            local kk = i * BNJ + j + 1
            P[kk]:SetUnpacked(x + nx * rr, y + ny * rr, z + nz * rr)
            N[kk]:SetUnpacked(nx * n1, ny * n1, nz * n1)
            U[kk], V[kk] = j / (BNJ - 1) * 2, s * l / 130 - now * 1.6
        end
    end
    OR.Sens(b.g)
    -- sons et sable
    if Une(b, "s0") then OR.Son("pyramide_bras", Vector(ex, ey, ez)) end
    if now > ta and Une(b, "s1") then OR.Son("pyramide_vise", bA) end
    local n = Acc(b, "g", (b.fin and 420 or 150) * dens, dt)
    for _ = 1, n do
        local kk = math.random(1, BNI * BNJ)
        pT:Set(P[kk])
        vT:SetUnpacked(Rand(-60, 60), Rand(-60, 60), b.fin and Rand(-160, 20) or Rand(-90, 10))
        if not Pres or Pres(pT.x, pT.y, pT.z, 0) > 0.9 then GrainMat(p.em, pT, vT, Rand(0.5, 1.1), Rand(2, 6), Rand(0.4, 0.95)) end
    end
    if now < ta then
        OR.SolPoussiere(ez - 30)
        for _ = 1, Acc(b, "b", 34 * dens, dt) do
            local a = Rand(0, TAU)
            Bouffee(ex + cos(a) * 80, ey + sin(a) * 80, ez + Rand(0, 40), cos(a) * 120, sin(a) * 120, Rand(20, 90), Rand(0.7, 1.2), Rand(30, 46), Rand(100, 160), Rand(0.95, 1.1), Rand(140, 190), 1.6, 8)
        end
    end
end

local ENSEVELIS = {}                        -- [joueur] = { t0, fin, x, y, z, yaw }

local function Maj(p, now, dt, ex, ey, ez)
    local dx, dy = p.x - ex, p.y - ey
    p.d2 = max(0, sqrt(dx * dx + dy * dy) - PY.base) ^ 2 + max(0, abs(p.sol + 300 - ez) - 300) ^ 2
    p.vu = p.d2 < OR.DIST_MAX2 * 2.5 or SAKIN_ROI ~= nil and SAKIN_ROI.Frappe ~= nil and SAKIN_ROI.Frappe(p, ex, ey)
    p.k = Hauteur(p, now)
    local t = PY.Temps(now - p.t0, p.vite)
    local fin = p.chute and now - p.chute - PY.chute or 0
    if fin > 1.6 then return false end
    -- la fin n'est jamais arrivee (coupure reseau) : la pierre ne reste pas pour toujours
    if not p.chute and now > p.fin + 4 then return false end
    if not p.vu then return true end
    Sons(p, now, t)
    -- la couche de sable : elle dessine l'emprise, deborde a l'ecroulement, puis rentre dans le sol
    -- son bord est la limite de la zone ou elle agit
    local r = p.zone / 0.93 * Sortie(t / (PY.annonce + 0.5))
    if p.chute then r = r + (p.avalanche and p.portee or 160) * Sortie((now - p.chute) / 1.6) end
    OR.MajNappe(p.nappe, r, 1 - Lisse(fin / 1.5))
    if p.onde then MajOnde(p, now) end
    if p.bras then MajBras(p, now, dt, p.d2 < 2000 * 2000 and 1 or 0.5) end
    local bouge = (p.chute and fin <= 0) or (not p.chute and t < PY.annonce + PY.monte)
    if not bouge then return true end
    local force = p.chute and 1 or (t < PY.annonce and 0.4 or 0.8)
    local dens = force * (p.d2 < 2000 * 2000 and 1 or 0.55)
    -- le bord, a la hauteur du sol : il se resserre pendant la chute, l'avalanche en part
    local bord = p.r0 * (p.chute and 0.55 + 0.45 * p.k or 1)
    for _ = 1, Acc(p, "b", (p.chute and 170 or 120) * dens, dt) do
        local x, y, ca, sa = Contour(p, bord)
        local v = p.chute and Rand(320, 760) or Rand(60, 220)
        local z = OR.SolNappe(p.nappe, x, y)
        OR.SolPoussiere(z)
        Bouffee(x, y, z + Rand(25, 70), ca * v, sa * v, Rand(30, 130), Rand(1.3, 2.3), Rand(70, 110), Rand(210, 350), Rand(0.95, 1.1), Rand(170, 220), 1.5, 10)
    end
    local o = p.onde
    if o and o.h and o.h > 8 then
        for _ = 1, Acc(p, "o", 70 * dens, dt) do
            local x, y, ox, oy = Front(p, Rand(0, TAU), o.d)
            local z = OR.SolNappe(p.nappe, x, y)
            OR.SolPoussiere(z)
            Bouffee(x, y, z + o.h * Rand(0.4, 0.9), ox * Rand(160, 380), oy * Rand(160, 380), Rand(20, 90), Rand(1.0, 1.8), Rand(56, 90), Rand(170, 290), Rand(0.95, 1.1), Rand(160, 215), 1.8, 8)
        end
        for _ = 1, Acc(p, "og", 260 * dens, dt) do
            local x, y, ox, oy = Front(p, Rand(0, TAU), o.d)
            pT:SetUnpacked(x, y, OR.SolNappe(p.nappe, x, y) + o.h * Rand(0.5, 1))
            vT:SetUnpacked(ox * Rand(160, 420), oy * Rand(160, 420), Rand(120, 380))
            if math.random() < 0.2 then Motte(p.em, pT, vT, Rand(0.6, 1.1), Rand(6, 14), Rand(0.3, 0.7))
            else GrainMat(p.em, pT, vT, Rand(0.6, 1.2), Rand(3, 7), Rand(0.35, 0.9)) end
        end
    end
    for _ = 1, Acc(p, "g", 90 * dens, dt) do
        local x, y, ca, sa = Contour(p, bord)
        pT:SetUnpacked(x, y, OR.SolNappe(p.nappe, x, y) + 6)
        vT:SetUnpacked(ca * Rand(40, 260), sa * Rand(40, 260), Rand(180, 480))
        GrainMat(p.em, pT, vT, Rand(0.8, 1.6), Rand(3, 8), Rand(0.4, 0.95))
    end
    -- le sable qui tombe des gradins pendant qu'elle bouge
    if t > PY.annonce then
        for _ = 1, Acc(p, "c", (p.chute and 80 or 30) * dens, dt) do
            local g = math.random(0, PY.n - 1)
            local z = p.z + PY.h * (g + 1) - (1 - p.k) * p.enfoui
            local x, y, ca, sa = Contour(p, PY.base - PY.retrait * g)
            local sol = OR.SolNappe(p.nappe, x, y)
            if z > sol + 20 then
                OR.SolPoussiere(sol)
                Bouffee(x, y, z, ca * 70, sa * 70, Rand(-160, -60), Rand(0.9, 1.6), Rand(34, 56), Rand(120, 210), Rand(0.95, 1.1), Rand(140, 190), 1.2, 0)
            end
        end
    end
    return true
end

--- Fait naitre une pyramide a l'image, a l'heure et au lieu donnes par le serveur.
--- `sol` : hauteur du lanceur, `enfoui` : profondeur de depart, `r0` : demi-largeur visible, `prof` : gradins de rattrapage.
function SAKIN_PYRAMIDE.Lever(id, pos, yaw, t0, sol, enfoui, r0, prof, zone, fin, vite)
    zone, fin = zone or 1400, fin or t0 + 90
    if PYRS[id] then
        if PYRS[id].t0 == t0 then PYRS[id].fin = fin return end        -- elle s'eveille : seule sa duree change
        Fermer(id, PYRS[id])
    end
    local centre = Vector(pos.x, pos.y, sol)
    PYRS[id] = { id = id, sol = sol, enfoui = enfoui, r0 = r0, prof = prof, centre = centre, x = pos.x, y = pos.y, z = pos.z, pos = Vector(pos), yaw = yaw, a = yaw * TAU / 360, t0 = t0, zone = zone, fin = fin, vite = vite and PY.tombeau or 1, k = 0, k0 = 1, d2 = 0,
        portee = 500, acc = {}, faits = {}, nappe = OR.NappeDoree(centre, zone / 0.93 + 620, 40, 22, prof > 0 and 28 or 20), em = ParticleEmitter(centre, false) }
    OR.Reveiller()
end

--- L'ecroule, a l'heure donnee. `avalanche` : le front part du pied, sur `portee` unites.
function SAKIN_PYRAMIDE.Ecrouler(id, t, avalanche, portee)
    local p = PYRS[id]
    if not p or p.chute then return end
    p.k0, p.chute, p.avalanche, p.portee = Hauteur(p, t), t, avalanche, portee or p.portee
    if p.bras then p.bras.genre, p.bras.fin = p.bras.genre or 0, p.bras.fin or t end
    if avalanche then
        p.onde = { g = Grille(AV_NI, AV_NJ), d = 0, h = 0, pail = Points(AV_NI * AV_NJ, 60, 77) }
        MajOnde(p, t)
    end
end

--- Le bras part de `o` vers `e` ; il frappe a l'heure `frappe`.
function SAKIN_PYRAMIDE.Bras(id, o, e, t0, frappe)
    local p = PYRS[id]
    if not p or p.chute then return end
    if p.bras then Rendre(p.bras.g) end
    local c = IsValid(e) and Milieu(e, bB) or p.centre
    local dx, dy = c.x - o.x, c.y - o.y
    local l = sqrt(dx * dx + dy * dy) + 1e-6
    p.bras = { g = Grille(BNI, BNJ), ox = o.x, oy = o.y, oz = o.z, dx = dx / l, dy = dy / l, e = e, t0 = t0, frappe = frappe, cible = Vector(c), tip = Vector(o), dir = Vector(dx / l, dy / l, 0),
        ech = 0.85, serre = 0, meurt = 0, acc = {}, faits = {} }
end
function SAKIN_PYRAMIDE.Verrou(id, but) local p = PYRS[id] if p and p.bras then p.bras.but = but end end
function SAKIN_PYRAMIDE.Frappe(id, genre)
    local p = PYRS[id]
    local b = p and p.bras
    if not b or b.fin then return end
    b.genre, b.pris = genre, CurTime()
    if genre ~= 2 then b.fin = CurTime() end
    if genre > 0 then
        OR.Son(genre == 1 and "pyramide_frappe" or "pyramide_attrape", b.cible)
        util.ScreenShake(b.cible, 4, 12, 0.3, 600)
    end
end
--- Le sable recouvre ce joueur jusqu'a l'heure `fin`.
function SAKIN_PYRAMIDE.Ensevelir(e, fin)
    if not IsValid(e) then return end
    ENSEVELIS[e] = { t0 = CurTime(), fin = fin, yaw = Rand(0, 360) }
    OR.Son("pyramide_enseveli", e:GetPos())
    if e == LocalPlayer() then OR.Ecran("sakin_poussiere", 1, fin - CurTime() + 0.6) end
    OR.Reveiller()
end

net.Receive("Ark_Sakin_Pyramide", function()
    local ev, id = net.ReadUInt(3), net.ReadUInt(12)
    if ev == 1 then
        local pos = net.ReadVector()
        local yaw, t0 = net.ReadFloat(), net.ReadFloat()
        local sol, enfoui = net.ReadFloat(), net.ReadFloat()
        local r0, prof, zone = net.ReadUInt(11), net.ReadUInt(3), net.ReadUInt(12)
        local fin = net.ReadFloat()
        SAKIN_PYRAMIDE.Lever(id, pos, yaw, t0, sol, enfoui, r0, prof, zone, fin, net.ReadBool())
    elseif ev == 2 then
        SAKIN_PYRAMIDE.Ecrouler(id, CurTime(), false)
    elseif ev == 3 then
        local t = net.ReadFloat()
        local avalanche = net.ReadBool()
        SAKIN_PYRAMIDE.Ecrouler(id, t, avalanche, net.ReadUInt(12))
    elseif ev == 4 then
        local o, e, t0 = net.ReadVector(), net.ReadEntity(), net.ReadFloat()
        SAKIN_PYRAMIDE.Bras(id, o, e, t0, net.ReadFloat())
    elseif ev == 5 then SAKIN_PYRAMIDE.Verrou(id, net.ReadVector())
    elseif ev == 6 then SAKIN_PYRAMIDE.Frappe(id, net.ReadUInt(2))
    elseif ev == 7 then
        local e = net.ReadEntity()
        SAKIN_PYRAMIDE.Ensevelir(e, net.ReadFloat())
    end
end)

local OPT_BR = { matiere = M.orVif, contour = 1.8, lisere = 0.6, contraste = 1.6, t = 0 }
local OPT_AV = { matiere = M.orVif, contour = 1.8, lisere = 0.6, contraste = 1.6, t = 0 }
OR.Module("pyramide", {
    maj = function(now, dt, ex, ey, ez)
        for id, p in pairs(PYRS) do
            if not Maj(p, now, dt, ex, ey, ez) then Fermer(id, p) end
        end
        for e, s in pairs(ENSEVELIS) do
            if not IsValid(e) or now > s.fin + 0.6 or not e:Alive() then ENSEVELIS[e] = nil end
        end
        return next(PYRS) ~= nil or next(ENSEVELIS) ~= nil
    end,
    opaque = function()
        local eye = EyePos()
        for e, s in pairs(ENSEVELIS) do
            local d2 = IsValid(e) and not e:IsDormant() and e:GetPos():DistToSqr(eye) or 1e12
            if d2 < OR.DIST_MAX2 and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(e)) then
                local now, pos = CurTime(), e:GetPos()
                DessinerTas(pos.x, pos.y, pos.z - 62 * (1 - Lisse((now - s.t0) / 0.22) * (1 - Lisse((now - s.fin) / 0.5))), s.yaw, OR.Detail(d2))
            end
        end
        for _, p in pairs(PYRS) do
            if p.vu then
                local det = p.d2 < 2000 * 2000 and 1 or 2         -- maillages fixes : le detail ne coute presque rien
                OR.DessinerNappe(p.nappe)
                if p.k > 0.002 then
                    SAKIN_PYRAMIDE.Dessiner(p.pos, p.yaw, p.k, det, p.enfoui, p.prof)
                end
                local b = p.bras
                if b and b.meurt < 0.98 then
                    OPT_BR.t = CurTime()
                    OR.Dessiner(b.g, OPT_BR, det)
                    if SAKIN_MAIN and SAKIN_MAIN.Dessiner and (b.main or 1) > 0.03 then
                        SAKIN_MAIN.Dessiner(b.tip, b.dir, b.ech * Lisse((CurTime() - b.t0) / BR.annonce) * (1 - b.meurt) * (b.main or 1) + 0.01, b.serre, det, CurTime())
                    end
                end
                if p.onde and p.onde.h > 1 then
                    OPT_AV.t, OPT_AV.paillettes = CurTime(), p.onde.pail
                    OR.Dessiner(p.onde.g, OPT_AV, det)
                end
            end
        end
    end,
})

