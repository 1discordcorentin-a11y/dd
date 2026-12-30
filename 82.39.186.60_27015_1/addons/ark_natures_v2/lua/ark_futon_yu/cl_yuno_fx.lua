-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/cl_yuno_fx.lua
-- ark_futon_yu/cl_yuno_fx.lua (25/11/2026) : briques DOUCES communes aux sorts du Futon (memes recettes que le D k4) : arc, gerbe, nappe au sol, herbe, enroulement.
AddCSLuaFile()
if SERVER then return end
local S = ARK_FUTON_YU
local Y = S.Y
local L = S.Lisse
local cos, sin, min, max, pi, abs = math.cos, math.sin, math.min, math.max, math.pi, math.abs
local Z = Vector(0, 0, 1)

-- ruban doux en arc : tete a l'angle h, queue en arriere de « span » ; extremites fondues
-- 05/12 (optimisation, passe 3) : composantes des 4 Vector lues une fois par arc (avant : 12 lectures par point, 300 par arc) et
-- 25 points recycles (avant : 26 tables neuves par arc). Y.Brin ne garde pas pts. Memes expressions, memes valeurs.
local ARC = {}
for i = 1, 25 do ARC[i] = {} end
function Y.Arc(c, e1, e2, axe, r0, r1, h, span, w, cam, o)
    if span < 0.05 then return end
    local cx, cy, cz, ax, ay, az, bx, by, bz = c.x, c.y, c.z, e1.x, e1.y, e1.z, e2.x, e2.y, e2.z
    local nx, ny, nz = axe.x, axe.y, axe.z
    for i = 0, 24 do
        local u = i / 24
        local an = h - span * (1 - u)
        local r = r0 + (r1 - r0) * u
        local ca, sa = cos(an) * r, sin(an) * r
        local p = ARC[i + 1]
        p[1], p[2], p[3] = cx + ax * ca + bx * sa, cy + ay * ca + by * sa, cz + az * ca + bz * sa
        p[4], p[5], p[6], p[7], p[8] = w * min(1, span / 1.2) * max(sin(pi * u ^ 1.4), 0) ^ 0.7, L(0, 0.35, u) * L(1, 0.88, u), nx, ny, nz
    end
    Y.Brin(ARC, cam, o)
end

-- deux axes perpendiculaires a d
function Y.Base(d)
    local r = d:Cross(Z)
    if r:LengthSqr() < 1e-3 then r = Vector(1, 0, 0) end
    r:Normalize()
    return r, r:Cross(d)
end

-- gerbe de souffle blanc SUR un point : graine g ; o : n (meches), l, w, dur, nf (filets), k (taille), bas (elevation mini)
function Y.GerbePrep(g, dir, o)
    local Fh = Vector(dir.x, dir.y, 0)
    if Fh:LengthSqr() < 1e-4 then Fh = Vector(1, 0, 0) end
    Fh:Normalize()
    local Rh = Vector(Fh.y, -Fh.x, 0)
    local m, f = {}, {}
    local n, k = o.n or 10, o.k or 1
    for j = 1, n do
        local an = j / n * 2 * pi + (S.H(g, j) - 0.5) * 0.6
        local el = (o.bas or -0.25) + 1.25 * S.H(g, j + 20)
        local d = (Fh * cos(an) + Rh * sin(an)) * cos(el) + Z * sin(el)
        d:Normalize()
        local b, nn = Y.Base(d)
        m[j] = { d = d, b = b, n = nn, l = ((o.l or 62) * (1 + 1.2 * S.H(g, j + 40))) * k, w = (o.w or 7) * (1 + 1.1 * S.H(g, j + 60)) * k, c = (j % 3 == 0 and -1 or 1) * (o.tour or 1.1) * (0.5 + S.H(g, j + 80)), c2 = (S.H(g, j + 90) - 0.5) * 2.0 }
    end
    for j = 1, o.nf or 8 do
        local an = j / (o.nf or 8) * 2 * pi + S.H(g, j + 110)
        local el = -0.1 + S.H(g, j + 130)
        local d = (Fh * cos(an) + Rh * sin(an)) * cos(el) + Z * sin(el)
        d:Normalize()
        f[j] = { d = d, l = (30 + 44 * S.H(g, j + 150)) * k, v = (160 + 140 * S.H(g, j + 170)) * k }
    end
    return { m = m, f = f, k = k, dur = o.dur or 0.46, encre = o.encre }
end
-- 05/12 (optimisation, passe 4, levier F) : points et options recycles (Y.Liste / Y.Pt, une table d'options par site d'appel ; avant :
-- 13 tables de points + 1 d'options par meche, 7 par filet : ~20 Ko par gerbe et par image). Memes nombres, meme ordre.
local L_GERBE, L_GFIL = Y.Liste(), Y.Liste()
local O_GERBE = {}
function Y.Gerbe(G, c, t, cam, pr)
    local dur = G.dur
    if t < 0 or t > dur then return end
    local k1, k2 = L(-0.02, 0.10, t), L(0.22 * dur, dur, t)
    local am = (1 - L(0.35 * dur, dur, t)) * pr
    local cx, cy, cz = c.x, c.y, c.z                 -- 05/12 (passe 3) : Vector lus une fois par gerbe / par meche (avant : 13 lectures par point)
    for jm, m in ipairs(G.m) do
        local x0 = 6 * G.k + m.l * 0.75 * k2
        local lg = m.l * k1 * (1 - 0.25 * k2)
        local md, mb, mn = m.d, m.b, m.n
        local dx, dy, dz, bx, by, bz, nx, ny, nz = md.x, md.y, md.z, mb.x, mb.y, mb.z, mn.x, mn.y, mn.z
        local pts = Y.Ouvre(L_GERBE)
        for i = 0, 12 do
            local s = i / 12
            local r = x0 + lg * s
            local kp = m.c / (95 * G.k) * (0.55 + 0.6 * k2)
            if abs(kp) < 1e-4 then kp = 1e-4 end
            local av, cb = sin(kp * r) / kp, (1 - cos(kp * r)) / kp
            local cn = m.c2 * cb * 0.5
            Y.Pt(pts, cx + dx * av + bx * cb + nx * cn, cy + dy * av + by * cb + ny * cn, max(cz + dz * av + bz * cb + nz * cn, cz - 34),
                m.w * (1 - 0.35 * k2) * max(sin(pi * s ^ 0.8), 0) ^ 0.7, L(0, 0.2, s) * L(1, 0.6, s))
        end
        local q = O_GERBE
        q.a, q.ep, q.ou, q.reflet, q.halo, q.ns, q.vert = am, 0.5, t * 2 + m.c, 0.9, jm % 2 == 0 and 0.6 or 0, 7, 1
        q.encre, q.es, q.e0, q.e1 = jm % 3 == 0 and G.encre, jm % 4 == 0 and -1 or 1, 0.18, 0.9
        Y.Brin(pts, cam, q)
    end
    if false then                                    -- (retire : « trop de noir ») traits d'encre courbes qui partent avec la gerbe
        for j = 2, #G.m, 3 do
            local m = G.m[j]
            local x0 = (10 + 0.6 * m.l * k2) * 1.0
            local lg = m.l * 1.05 * k1
            local kp = m.c / (80 * G.k) * (0.6 + 0.6 * k2)
            if abs(kp) < 1e-4 then kp = 1e-4 end
            local pts = {}
            for i = 0, 12 do
                local s = i / 12
                local r = x0 + lg * s
                local av, cb = sin(kp * r) / kp, (1 - cos(kp * r)) / kp
                local off = m.w * 1.3
                pts[#pts + 1] = { c.x + m.d.x * av + m.b.x * cb + m.n.x * off, c.y + m.d.y * av + m.b.y * cb + m.n.y * off, max(c.z + m.d.z * av + m.b.z * cb + m.n.z * off, c.z - 32), (0.25 + 1.5 * G.k * max(sin(pi * s ^ 0.7), 0)) , max(sin(pi * s), 0) ^ 0.4 }
            end
            Y.Encre(pts, cam, am * G.encre)
        end
    end
    if t < 0.3 then
        for _, m in ipairs(G.f) do
            local x0 = 14 * G.k + m.v * t
            local md = m.d
            local dx, dy, dz = md.x, md.y, md.z      -- passe 4 : lus une fois par filet (memes valeurs : avant, 3 lectures par point)
            local pts = Y.Ouvre(L_GFIL)
            for i = 0, 6 do
                local s = i / 6
                local r = x0 + m.l * L(-0.02, 0.08, t) * s
                Y.Pt(pts, cx + dx * r, cy + dy * r, cz + dz * r, 0.3 + 1.1 * max(sin(pi * s), 0), max(sin(pi * s), 0) ^ 0.5)
            end
            Y.Filet(pts, cam, (1 - L(0.12, 0.3, t)) * pr)
        end
    end
end

-- nappe de vent au sol qui s'ouvre jusqu'au rayon rz (n rubans), + herbe couchee (nh filets)
function Y.Nappe(cx, cy, sol, rz, t, g, cam, pr, n, nh, w, encre)
    local u = L(0.02, 0.5, t)
    local as = (1 - L(0.3, 0.72, t)) * pr * L(0.02, 0.1, t)
    w = w or 15
    for q = 1, n do
        local r = (rz * 0.15 + rz * 0.85 * u) * (0.62 + 0.38 * q / n)
        local h = q * (2 * pi / n) + S.H(g, q) + 3.2 * u
        local pts = S.PtsListe("cl_yuno_fx:137")
        for i = 0, 24 do
            local s = i / 24
            local an = h - 2.1 * (1 - s)
            local rr = r * (0.8 + 0.2 * s)
            local ca, sa = cos(an), sin(an)
            S.Pt(pts, cx + ca * rr, cy + sa * rr, sol + 5 + 4 * (q % 3) + w * 0.6 * sin(pi * s) * (1 - u * 0.5), w * (1 + 0.27 * (q % 2)) * (1 - 0.3 * u) * max(sin(pi * s ^ 1.3), 0) ^ 0.7,
                L(0, 0.35, s) * L(1, 0.85, s), ca * 0.8, sa * 0.8, 0.6)
        end
        Y.Brin(pts, cam, { a = as * (q % 2 == 0 and 0.5 or 0.8), ou = t * 2, reflet = 0.8, halo = q % 2 == 0 and 0.5 or 0, ns = 7, vert = 1, tex = q % 2 == 1 and "yu_ruban" or nil, encre = q % 2 == 0 and encre })
    end
    if t < 0.45 then
        for j = 1, nh or 0 do
            local an = (j + S.H(g, j + 190) * 0.7) / nh * 2 * pi
            local r0 = 14 + rz * 0.8 * L(0, 0.34, t)
            local lg = rz * (0.14 + 0.2 * S.H(g, j + 210))
            local pts = S.PtsListe("cl_yuno_fx:153")
            for i = 0, 5 do
                local s = i / 5
                S.Pt(pts, cx + cos(an) * (r0 + lg * s), cy + sin(an) * (r0 + lg * s), sol + 3, 0.3 + 0.8 * max(sin(pi * s), 0), max(sin(pi * s), 0) ^ 0.6)
            end
            Y.Filet(pts, cam, 0.65 * (1 - L(0.15, 0.45, t)) * pr)
        end
    end
end

-- tourbillon doux autour d'un corps (aucune poussee : le vent s'enroule)
-- 05/12 (passe 4, levier F) : axes constants crees une fois (memes composantes float que Vector(1, 0, 0) et Vector(0, 1, +-0,22) d'avant,
-- lues seulement par Y.Arc) et table d'options recyclee (memes 10 champs).
local EN_E1, EN_E2P, EN_E2M = Vector(1, 0, 0), Vector(0, 1, 0.22), Vector(0, 1, -0.22)
local O_ENR = {}
function Y.Enroule(p, t, dur, g, n, cam, k, ouv, encre)
    local u = t / dur
    local a = L(0, 0.06, t) * (1 - L(0.45, 1, u)) * k
    for i = 1, n do
        local h = p.z - 30 + 62 * (i - 0.5) / n + 10 * u
        local r = (19 + 5 * S.H(g, i)) + (ouv or 26) * L(0, 1, u)
        local q = O_ENR
        q.a, q.ou, q.reflet, q.halo, q.ns, q.vert = a * 0.9, t * 2, 0.9, 0.5, 7, 1
        q.tex, q.encre, q.e0, q.e1 = i % 2 == 1 and "yu_ruban" or nil, i % 2 == 0 and encre, 0.25, 0.95
        Y.Arc(Vector(p.x, p.y, h), EN_E1, (i % 2) == 1 and EN_E2P or EN_E2M, Z, r * 1.15, r, i * 2.2 + g + 15 * u * (1.2 - 0.4 * u), 3.4 * L(0, 0.15, t), 5.5 * (1 - 0.4 * u) + 1.5, cam, q)
    end
end

-- TAILLE : grand coup net (croissant tres fin) trace en 0,06 s le long de l, courbe vers n, puis qui s'amincit et s'efface
-- 05/12 (passe 4, levier F) : plus de fermeture ni de tables neuves par appel (avant : 1 fermeture, 75 tables de points et 2 tables
-- d'options par coupure et par image). Trait est une fonction du fichier, ses parametres passent par TA_* ; memes expressions.
local L_TA1, L_TA2, L_TAF = Y.Liste(), Y.Liste(), Y.Liste()
local O_TA1 = { ep = 0.24, ns = 10, reflet = 1.2, halo = 0.8, vert = 1, fond = 0.3, encre = 1 }
local O_TA2 = { ep = 0.35, ns = 8, reflet = 1, halo = 0, rampe = "blanc", fond = 0.2 }
local TA_c, TA_l, TA_n, TA_LG, TA_tr, TA_ep, TA_a, TA_cam
local function TailleTrait(Lp, dec, ww, al, o)
    local c, l, n, LG, tr, ep = TA_c, TA_l, TA_n, TA_LG, TA_tr, TA_ep
    local pts = Y.Ouvre(Lp)
    for i = 0, 24 do
        local v = i / 24
        local u = v * tr
        local pf = max(sin(pi * v ^ 1.25), 0)
        local x = (u - 0.5) * LG
        local cb = LG * 0.10 * (1 - (2 * u - 1) ^ 2) - dec * pf
        Y.Pt(pts, c.x + l.x * x + n.x * cb, c.y + l.y * x + n.y * cb, c.z + l.z * x + n.z * cb, ww * ep * pf ^ 0.9 + 0.1, L(0, 0.2, v) * L(1, 0.95, v), n.x, n.y, n.z)
    end
    o.a = TA_a * al
    Y.Brin(pts, TA_cam, o)
end
function Y.Taille(c, l, n, LG, w, t, cam, pr, g)
    if t < 0 or t > 0.55 then return end
    local tr = max(L(0, 0.06, t), 0.06)
    local a = (1 - L(0.16, 0.50, t)) * pr
    if a <= 0.01 then return end
    local ep = 1 - 0.8 * L(0.08, 0.48, t)
    TA_c, TA_l, TA_n, TA_LG, TA_tr, TA_ep, TA_a, TA_cam = c, l, n, LG, tr, ep, a, cam
    O_TA1.ou = t * 4 + g
    TailleTrait(L_TA1, w * 0.8, w, 1, O_TA1)
    O_TA2.ou = t * 4
    TailleTrait(L_TA2, w * 0.45, w * 0.5, 0.9, O_TA2)
    TA_c, TA_l, TA_n, TA_cam = nil, nil, nil, nil
    local f = Y.Ouvre(L_TAF)
    for i = 0, 24 do
        local v = i / 24
        local u = v * tr
        local pf = max(sin(pi * v ^ 1.25), 0)
        local x = (u - 0.5) * LG
        local cb = LG * 0.10 * (1 - (2 * u - 1) ^ 2)
        Y.Pt(f, c.x + l.x * x + n.x * cb, c.y + l.y * x + n.y * cb, c.z + l.z * x + n.z * cb, 0.25 + 1.7 * ep * pf, pf ^ 0.4)
    end
    Y.Filet(f, cam, a)
end

-- ETOILE Yuno : aiguilles blanches breves + losanges verts qui partent (k = taille)
-- 05/12 (passe 4, levier F) : 2 Vector de travail recycles (avant : 3 n + 2 Vector neufs par appel) : SetUnpacked arrondit comme
-- Vector() ; Y.Pointe et Y.Losange lisent d et dl pendant l'appel et ne les gardent pas. Composantes de c et d lues une fois.
local ET_D, ET_DL = Vector(0, 0, 0), Vector(0, 0, 0)
function Y.Etoile(c, t, g, k, cam, pr, sol)
    if t < 0 or t > 0.75 then return end
    local n = k < 0.6 and 4 or 7
    local cx, cy, cz = c.x, c.y, c.z
    local d, dl = ET_D, ET_DL
    if t < 0.2 then
        for q = 1, n do
            local an, el = q / n * 2 * pi + S.H(g, q + 300), -0.2 + 1.1 * S.H(g, q + 310)
            d:SetUnpacked(cos(an) * cos(el), sin(an) * cos(el), sin(el))
            local dx, dy, dz = d.x, d.y, d.z
            Y.Pointe(cx + dx * 8 * k, cy + dy * 8 * k, cz + dz * 8 * k, d, (32 + 36 * L(0, 0.06, t)) * k * (1 - 0.4 * L(0.06, 0.2, t)), 1.2 + 1.5 * k, (1 - L(0.08, 0.2, t)) * pr, cam, "aig", 0.2)
        end
    end
    for q = 1, n + 1 do
        local an, el = q / (n + 1) * 2 * pi + S.H(g, q + 320) * 1.2, -0.1 + 1.0 * S.H(g, q + 330)
        d:SetUnpacked(cos(an) * cos(el), sin(an) * cos(el), sin(el))
        local dx, dy, dz = d.x, d.y, d.z
        local x = (14 + 240 * t * (1 - 0.62 * t)) * (0.45 + 0.55 * k)
        dl:SetUnpacked(dx + 0.5 * sin(t * 9 + q), dy + 0.5 * cos(t * 8 + q), dz + 0.3)
        dl:Normalize()
        Y.Losange(cx + dx * x, cy + dy * x, max(cz + dz * x + 22 * t, sol + 5), dl, (11 + 7 * S.H(g, q + 340)) * (0.6 + 0.4 * k), 2.2 + 1.1 * k ^ 0.5, (1 - L(0.3, 0.75, t)) * L(0, 0.04, t) * pr, cam)
    end
end

-- hauteur du sol sous un disque (traces une fois par lancer, au client) : renvoie H(r, an)
function Y.SolGrille(c, R)
    local NR, NA = 10, 32
    local T = {}
    for i = 0, NR do
        T[i] = {}
        for k = 0, NA - 1 do
            local an, r = k / NA * 2 * pi, R * i / NR
            local x, y = c.x + cos(an) * r, c.y + sin(an) * r
            local tr = util.TraceLine({ start = Vector(x, y, c.z + 220), endpos = Vector(x, y, c.z - 420), mask = MASK_SOLID_BRUSHONLY })
            T[i][k] = tr and tr.Hit and tr.HitPos.z or c.z
        end
    end
    return function(r, an)
        local a = (an / (2 * pi)) % 1 * NA
        local k0 = math.floor(a) % NA
        local fa = a - math.floor(a)
        local k1 = (k0 + 1) % NA
        local b = min(max(r / R, 0), 1) * NR
        local i0 = min(math.floor(b), NR - 1)
        local fb = b - i0
        local z0 = T[i0][k0] + (T[i0][k1] - T[i0][k0]) * fa
        local z1 = T[i0 + 1][k0] + (T[i0 + 1][k1] - T[i0 + 1][k0]) * fa
        return z0 + (z1 - z0) * fb
    end
end

-- NAPPE EN SPIRALE : disque maille, texture plaquee le long de spirales logarithmiques (an + q ln r = cst). o : mat, r0, r1, nr, ns, N (repetitions autour), m (le long), q (pas),
-- rot (rotation), flux (avance le long), H(r, an), relief(f) (hauteur en plus), alpha(f), col, add
local VS = Vector()
-- 05/12 (optimisation) : chaque sommet de la grille (nr + 1) x (ns + 1) est calcule UNE fois (avant : 4 fois, un par quad voisin,
-- dont 4 appels a H et 4 log), avec les memes expressions ; tableaux recycles d'un appel a l'autre (aucune allocation par image).
-- Les bandes entre deux anneaux d'alpha exactement 0 sont sautees, seulement si le VMT prouve qu'elles ne dessinent rien
-- (article_v2_kits\materials\slayn\arkaia\arkaia_futon\yu) : yu_sillon, yu_spirale (+ _b) = $translucent + $vertexalpha, donc
-- alpha 0 -> rien (mode normal) ; yu_spirale_r = $additive + $vertexalpha, donc couleur 0 -> rien (mode add). Ordre des quads garde,
-- compte de mesh.Begin exact (bandes comptees avant).
local SP_R, SP_A, SP_Z = {}, {}, {}
local SP_CR, SP_CG, SP_CB, SP_CA = {}, {}, {}, {}
local SX, SY, SZ, SU, SV = {}, {}, {}, {}, {}
local BANDE = {}
local SOC, SQ, SCO, SSI = {}, {}, {}, {}           -- 05/12 (optimisation, passe 2) : codes de pyramide, quads gardes, cos / sin (recycles)
local BLANC = { 255, 255, 255 }
local NUL = { yu_sillon = "tr", yu_spirale = "tr", yu_spirale_r = "add" }
-- 05/12 (optimisation, passe 3) : sommet emis sans Vector (mesh.Position(x, y, z)) : 4 passages Lua -> C au lieu de 6 ; STRIP : voir plus bas
local STRIP = true
local floor = math.floor
local mBegin, mEnd, mPos, mTex, mCol, mAdv = mesh.Begin, mesh.End, mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local function EmitS(id, ii)
    mPos(SX[id], SY[id], SZ[id])
    mTex(0, SU[id], SV[id])
    mCol(SP_CR[ii], SP_CG[ii], SP_CB[ii], SP_CA[ii])
    mAdv()
end
-- 05/12 (optimisation, passe 5) : hauteurs du sol des sommets de la grille, gardees d'une image a l'autre sur la table d'options o
-- tant que H, r0, r1, nr et ns ne changent pas : le rayon d'un anneau et l'angle d'un meridien ne dependent que d'eux, et H est une
-- fonction pure de (r, an) (grille de traces faite une fois par Y.SolGrille). Memes appels, memes valeurs. Une cle qui change d'une
-- image a l'autre (nappe qui grandit, vague qui se referme) n'est pas gardee : rien n'est ecrit, H est appele comme avant.
local function HK_Cache(o, H, nr, ns)
    local r0, r1 = o.r0, o.r1
    if o.HK_H == H and o.HK_r0 == r0 and o.HK_r1 == r1 and o.HK_nr == nr and o.HK_ns == ns then
        local hk = o.HK
        if not hk then hk = {} o.HK = hk end        -- 2e image de suite avec la meme cle : on commence a garder
        return hk
    end
    o.HK_H, o.HK_r0, o.HK_r1, o.HK_nr, o.HK_ns, o.HK = H, r0, r1, nr, ns, nil
    return nil
end
function Y.Spirale(c, o)
    local nr, ns = o.nr or 22, o.ns or 84
    local q, N, m = o.q or 3, o.N or 3, o.m or 2
    local ra = math.log(o.r1 / o.r0)
    local pu = -m / (2 * pi * max(q, 0.35))
    local col = Y.Col(o.col) or BLANC
    local Pz, Pa, Pr = SP_Z, SP_A, SP_R
    local tot = 0
    for i = 0, nr do
        local r = o.r0 * math.exp(ra * i / nr)
        Pr[i] = r
        Pa[i] = min(max(o.alpha(r / o.R), 0), 1)
        Pz[i] = (o.z or 2) + (o.relief and o.relief(r / o.R) or 0)
        tot = tot + Pa[i]
    end
    if tot < 0.02 then return end
    render.SetMaterial(S.Mat(o.mat))
    local add = o.add
    local nt = NUL[o.mat]
    local saut = (nt == "tr" and not add) or (nt == "add" and add and true) or false
    local nb = 0
    for i = 0, nr - 1 do
        local garde = not (saut and Pa[i] == 0 and Pa[i + 1] == 0)
        BANDE[i] = garde
        if garde then nb = nb + 1 end
    end
    if nb == 0 then return end
    local W = ns + 1
    local rot, flux, H, R = o.rot or 0, o.flux or 0, o.H, o.R
    local cx, cy, cz = c.x, c.y, c.z
    -- 05/12 (optimisation, passe 2) : code de pyramide de chaque sommet (S.Code) ; un quad dont les 4 codes ont un bit commun est
    -- entierement hors champ : saute. Ordre des autres garde, compte du mesh.Begin exact (quads gardes comptes avant).
    local VUE, band = S.VUE, S.band
    local cul = VUE.ok
    -- 05/12 (optimisation, passe 5) : code de pyramide calcule dans la boucle avec les expressions de S.Code (marge 0), axes de la vue
    -- lus une fois par appel (avant : un appel et 14 lectures de VUE par sommet). Memes nombres, memes codes.
    local V_ex, V_ey, V_ez, V_fx, V_fy, V_fz, V_rx, V_ry, V_rz, V_ux, V_uy, V_uz, V_tx, V_ty, V_mx, V_my, V_hm
    if cul then
        V_ex, V_ey, V_ez, V_fx, V_fy, V_fz = VUE.ex, VUE.ey, VUE.ez, VUE.fx, VUE.fy, VUE.fz
        V_rx, V_ry, V_rz, V_ux, V_uy, V_uz = VUE.rx, VUE.ry, VUE.rz, VUE.ux, VUE.uy, VUE.uz
        V_tx, V_ty, V_mx, V_my = VUE.tx, VUE.ty, 0 * VUE.kx, 0 * VUE.ky
        V_hm = VUE.hm                               -- passe 7 : refraction de l'eau, plan de coupe (voir S.VueMaj)
    end
    local hk = H and HK_Cache(o, H, nr, ns)
    for kk = 0, ns do                               -- cos / sin de chaque meridien une fois par appel (avant : par sommet), memes expressions
        local an = kk / ns * 2 * pi
        SCO[kk], SSI[kk] = cos(an), sin(an)
    end
    for i = 0, nr do
        if (i < nr and BANDE[i]) or (i > 0 and BANDE[i - 1]) then              -- anneau utilise par une bande dessinee
            local r, a, zr = Pr[i], Pa[i], Pz[i]
            local sl = math.log(r / R)
            if add then SP_CR[i], SP_CG[i], SP_CB[i], SP_CA[i] = col[1] * a, col[2] * a, col[3] * a, 255
            else SP_CR[i], SP_CG[i], SP_CB[i], SP_CA[i] = col[1], col[2], col[3], 255 * a end
            local b = i * W + 1
            for kk = 0, ns do
                local an = kk / ns * 2 * pi
                local th = an - rot
                local id = b + kk
                local hz
                if hk then
                    hz = hk[id]
                    if hz == nil then hz = H(r, an) or cz hk[id] = hz end
                else
                    hz = H and H(r, an) or cz
                end
                local x, y, z = cx + SCO[kk] * r, cy + SSI[kk] * r, hz + zr
                SX[id], SY[id], SZ[id] = x, y, z
                SU[id], SV[id] = m * th / (2 * pi) + pu * sl - flux, N * (th + q * sl) / (2 * pi)
                if cul then
                    local dx, dy, dz = x - V_ex, y - V_ey, z - V_ez
                    local c_ = dx * V_fx + dy * V_fy + dz * V_fz
                    local h_ = dx * V_rx + dy * V_ry + dz * V_rz
                    local v_ = dx * V_ux + dy * V_uy + dz * V_uz
                    local lx, ly = V_tx * c_ + V_mx, V_ty * c_ + V_my
                    local kc = 0
                    if h_ > lx then kc = 1 elseif -h_ > lx then kc = 2 end
                    if v_ > ly then kc = kc + 4 elseif -v_ > ly then kc = kc + 8 end
                    if c_ < 0 then kc = kc + 16 end
                    if V_hm and z > V_hm then kc = kc + 32 end
                    SOC[id] = kc
                end
            end
        end
    end
    local nq = 0
    for i = 0, nr - 1 do
        if BANDE[i] then
            local b = i * W + 1
            for k = 0, ns - 1 do
                local id = b + k
                if not cul or band(band(SOC[id], SOC[id + 1]), band(SOC[id + W + 1], SOC[id + W])) == 0 then nq = nq + 1 SQ[nq] = id end
            end
        end
    end
    if nq == 0 then return end
    if not STRIP then
        mBegin(MATERIAL_QUADS, nq)
        for qq = 1, nq do
            local i1 = SQ[qq]
            local ib = floor((i1 - 1) / W)               -- anneau i du quad
            -- (i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k) : meme ordre qu'avant
            EmitS(i1, ib) EmitS(i1 + 1, ib) EmitS(i1 + W + 1, ib + 1) EmitS(i1 + W, ib + 1)
        end
        mEnd()
        return
    end
    -- 05/12 (passe 3) : bandes de triangles le long d'un anneau (voir cl_yuno.lua, Emettre) : memes triangles, meme sens
    local nv = 4
    for qq = 2, nq do nv = nv + ((SQ[qq] == SQ[qq - 1] + 1) and 2 or 6) end
    mBegin(MATERIAL_TRIANGLE_STRIP, nv - 2)
    for qq = 1, nq do
        local i1 = SQ[qq]
        local ib = floor((i1 - 1) / W)
        if qq == 1 or SQ[qq - 1] ~= i1 - 1 then          -- debut de rangee : (i + 1, k), (i, k)
            local d = i1 + W
            if qq > 1 then                               -- 2 sommets doubles : triangles vides, parite gardee
                local p = SQ[qq - 1]
                EmitS(p + 1, floor((p - 1) / W)) EmitS(d, ib + 1)
            end
            EmitS(d, ib + 1) EmitS(i1, ib)
        end
        EmitS(i1 + W + 1, ib + 1) EmitS(i1 + 1, ib)
    end
    mEnd()
end

-- bras 3D le long d'une spirale logarithmique : de f0 (queue, loin) a f1 (tete, pres du centre)
-- 05/12 (passe 4, levier F) : 31 points recycles (avant : 31 tables neuves par bras) ; composantes de c lues une fois (memes valeurs)
local L_BRAS = Y.Liste()
function Y.BrasSpirale(c, R, f0, f1, an0, q, w, cam, o, H, relief)
    local pts = Y.Ouvre(L_BRAS)
    local cx, cy, cz = c.x, c.y, c.z
    local l0, l1 = math.log(f0), math.log(f1)
    for i = 0, 30 do
        local u = i / 30
        local l = l0 + (l1 - l0) * u
        local f = math.exp(l)
        local an, r = an0 - q * l, f * R
        local ww = w * (0.35 + 0.65 * f) * max(sin(pi * u ^ 1.2), 0) ^ 0.8
        Y.Pt(pts, cx + cos(an) * r, cy + sin(an) * r, (H and H(r, an) or cz) + (relief and relief(f) or 0) + 5 + ww * 0.55, ww + 0.15, L(0, 0.18, u) * L(1, 0.88, u), cos(an) * 0.82, sin(an) * 0.82, 0.57)
    end
    Y.Brin(pts, cam, o)
end

