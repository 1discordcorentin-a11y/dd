-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_9_roi.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN, rang S : le Roi au sommet de sa Pyramide (client). Le serveur (sakin_roi.lua) decide, le client dessine :
--   le trone et son disque de douze quartiers (le temps qui reste), sa bulle de sable, la tempete au pied, les quatre
--   obelisques, le bras geant et son revers, les sceaux, les lances, le soleil qui gonfle puis tombe ;
--   et, chez le Roi, sa vue reculee et ses touches.
if not SAKIN_OR or not SAKIN_PYRAMIDE then return end
local OR = SAKIN_OR
local M = OR.M
local PY = SAKIN.PYRAMIDE
local RO = PY.ROI
local sin, cos, floor, ceil, min, max, abs, sqrt = math.sin, math.cos, math.floor, math.ceil, math.min, math.max, math.abs, math.sqrt
local Rand, clamp = math.Rand, math.Clamp
local TAU = math.pi * 2
local Lisse, Sortie, Acc, Bouffee, GrainMat, Motte = OR.Lisse, OR.Sortie, OR.Acc, OR.BouffeeDoree, OR.GrainMat, OR.Motte
local Face, Quad, Bloc, Drap, Morceau = SAKIN_PYRAMIDE.Outils.Face, SAKIN_PYRAMIDE.Outils.Quad, SAKIN_PYRAMIDE.Outils.Bloc, SAKIN_PYRAMIDE.Outils.Drap, SAKIN_PYRAMIDE.Outils.Morceau

SAKIN_ROI = SAKIN_ROI or {}

local POING, LANCE, SOLEIL = 1, 2, 3
local DISQUE_Z, DISQUE_X = 250, -150                -- centre du disque, depuis le milieu du sommet

-- ════════════════════════════════════════════════════════════════════════
--  LES FORMES FIXES
-- ════════════════════════════════════════════════════════════════════════
local MAILLES
local FORME = OR.Forme("roi", function()
    local m = {}
    m.obelisque = Morceau(function()
        for cote = 0, 3 do
            local cs, sn = cos(cote * TAU / 4), sin(cote * TAU / 4)
            Bloc(0, 58, -58, 58, -20, 26, 6, cs, sn, 1)
            -- cinq assises, puis la pointe
            for i = 0, 4 do
                local z0, z1 = 26 + i * 48, 26 + (i + 1) * 48
                local a, b = 42 - i * 3, 42 - (i + 1) * 3
                Face({ a, -a, z0 }, { a, a, z0 }, { b, b, z1 - 3 }, { b, -b, z1 - 3 }, 1, 0, 0.06, cs, sn, i % 2 == 0 and 1.02 or 0.92)
                Face({ b, -b, z1 - 3 }, { b, b, z1 - 3 }, { b - 2, b - 2, z1 }, { b - 2, -b + 2, z1 }, 0.5, 0, 0.8, cs, sn, 0.7)
            end
            Face({ 31, -31, 262 }, { 31, 31, 262 }, { 27, 27, 268 }, { 27, -27, 268 }, 0.8, 0, 0.5, cs, sn, 1.2)
            Face({ 27, -27, 268 }, { 27, 27, 268 }, { 0.5, 0.5, 326 }, { 0.5, -0.5, 326 }, 0.9, 0, 0.42, cs, sn, 1.15)
        end
    end)
    -- un quartier du disque, centre en haut ; l'axe x est son epaisseur
    m.quartier = Morceau(function()
        local r0, r1, e, n = 150, 186, 13, 4
        local a0, a1 = -math.rad(12.6), math.rad(12.6)
        for i = 0, n - 1 do
            local a, b = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
            local sa, ca, sb, cb = sin(a), cos(a), sin(b), cos(b)
            local h, v = (sa + sb) / 2, (ca + cb) / 2
            for s = -1, 1, 2 do
                Face({ e * s, r0 * sa, r0 * ca }, { e * s, r0 * sb, r0 * cb }, { e * s, r1 * sb, r1 * cb }, { e * s, r1 * sa, r1 * ca }, s, 0, 0, 1, 0, 1.12)
            end
            Face({ -e, r1 * sa, r1 * ca }, { e, r1 * sa, r1 * ca }, { e, r1 * sb, r1 * cb }, { -e, r1 * sb, r1 * cb }, 0, h, v, 1, 0, 1.15)
            Face({ -e, r0 * sa, r0 * ca }, { e, r0 * sa, r0 * ca }, { e, r0 * sb, r0 * cb }, { -e, r0 * sb, r0 * cb }, 0, -h, -v, 1, 0, 0.8)
        end
        for s = -1, 1, 2 do
            local a = s > 0 and a1 or a0
            Face({ -e, r0 * sin(a), r0 * cos(a) }, { e, r0 * sin(a), r0 * cos(a) }, { e, r1 * sin(a), r1 * cos(a) }, { -e, r1 * sin(a), r1 * cos(a) }, 0, s, 0, 1, 0, 0.8)
        end
        -- son rayon : une longue pointe
        for s = -1, 1, 2 do
            Face({ 0, -7, 194 }, { 5 * s, 0, 194 }, { 0, 0, 248 }, { 0, 0, 248 }, s * 0.8, -0.6, 0, 1, 0, 1.15)
            Face({ 5 * s, 0, 194 }, { 0, 7, 194 }, { 0, 0, 248 }, { 0, 0, 248 }, s * 0.8, 0.6, 0, 1, 0, 1.15)
        end
    end)
    m.siege = Morceau(function()
        Bloc(-58, 52, -62, 62, -4, 16, 5, 1, 0, 1)
        Bloc(-50, 26, -40, 40, 14, 46, 6, 1, 0, 1.06)
        Bloc(-62, -32, -50, 50, 14, 150, 8, 1, 0, 1)
        Bloc(-60, -36, -30, 30, 146, 184, 8, 1, 0, 1.08)
        for s = -1, 1, 2 do Bloc(-50, 34, s > 0 and 40 or -58, s > 0 and 58 or -40, 14, 74, 6, 1, 0, 1.02) end
    end)
    m.pointe = Morceau(function()
        Drap(8, 8, function(u, w)
            local a = w * TAU
            local r = 19 * (1 - u) ^ 0.8 * (1 + 0.12 * sin(a * 3 + u * 6))
            return cos(a) * r, sin(a) * r, -30 + 210 * u
        end, 1, 0, 1.05)
    end)
    m.boule = Morceau(function()
        Drap(18, 30, function(u, w)
            -- aux poles le relief s'efface et l'anneau garde un rayon infime : sinon un meme point avait plusieurs hauteurs
            -- et aucune normale, ce qui pincait la boule en etoile
            local a, b = w * TAU, (u - 0.5) * (math.pi - 0.002)
            local k = Lisse(cos(b) * 2)
            local r = 100 * (1 + k * (0.035 * sin(a * 5 + b * 4) + 0.03 * sin(b * 9 - a * 3)))
            return cos(a) * cos(b) * r, sin(a) * cos(b) * r, sin(b) * r
        end, 1, 0, 1.12)
    end)
    -- la bulle : une coque de sable, dense au pied, presque claire en haut. La seconde, plus legere, est celle que voit le Roi.
    for nom, part in pairs({ bulle = 1, bulleRoi = 0.38 }) do
        local l, ni, nj = {}, 11, 36
        local function P(i, j)
            local b, a = -0.5 + (math.pi / 2 + 0.5) * i / ni, j / nj * TAU
            local n = Vector(cos(a) * cos(b), sin(a) * cos(b), sin(b))
            local h = i / ni
            local bande = 0.62 + 0.38 * sin(a * 3 + h * 9)
            return { pos = n * 100, normal = n, u = j / nj * 6, v = h * 3 - j / nj * 2, color = Color(255, 255, 255, 255 * part * min(1, (0.9 * (1 - h) ^ 1.6 + 0.1) * bande)) }
        end
        for i = 0, ni - 1 do
            for j = 0, nj - 1 do
                local a, b, c, d = P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j)
                l[#l + 1], l[#l + 2], l[#l + 3], l[#l + 4], l[#l + 5], l[#l + 6] = a, b, c, a, c, d
            end
            OR.Souffler()
        end
        m[nom] = Mesh()
        m[nom]:BuildFromTriangles(l)
    end
    MAILLES = m
end)
local function Mailles()
    if not MAILLES then OR.Finir(FORME) end
    return MAILLES
end

-- ════════════════════════════════════════════════════════════════════════
--  L'ETAT
-- ════════════════════════════════════════════════════════════════════════
local ROIS = {}                             -- [id de pyramide] = etat du Roi
local OBEL = {}                             -- [entite] = obelisque
local SCEAUX = {}                           -- [ennemi] = heure de fin
local EM
local pT, vT, dT = Vector(), Vector(), Vector()

local function Emettre(pos)
    if not EM then EM = ParticleEmitter(pos, false) end
    return EM
end

local function De(id)
    local r = ROIS[id]
    if not r then
        r = { id = id, mires = {}, t0 = CurTime(), fin = 0, dure = 1, trone = false, portee = 2200, bulle = 320, tempete = 0, bras = 260, chocs = {}, acc = {}, pret = {}, duree = {}, vus = 0 }
        ROIS[id] = r
        OR.Reveiller()
    end
    return r
end

--- Le temps qui lui reste, a cette heure.
local function Garde(r, now) return clamp(r.fin - now, 0, r.dure) end

local function Sol(p, x, y, z)
    local s = OR.SolNappe(p.nappe, x, y)
    return abs(s - z) < 90 and s or z
end

-- ════════════════════════════════════════════════════════════════════════
--  LE BRAS GEANT : des blocs a six pans emboites, de l'epaule a la main
-- ════════════════════════════════════════════════════════════════════════
local BNI, BNJ = 30, 13
local BLOC = 5                              -- rangs par bloc : chacun s'evase vers la main, puis casse net
local PAN = math.pi / 3
local OUBLI = 0.8

-- La camera du Roi tourne loin derriere le sommet : s'il tourne la tete pendant un coup, elle traverse le bras deja parti.
-- Chez lui seulement, le sable s'efface avant de l'atteindre (Slayn, 27/12). OEIL : sa derniere image dessinee, car
-- EyePos() dans un Think n'est pas la camera.
local OEIL, VIDE, PLEIN = Vector(), 250, 650          -- ecart entre l'oeil et la surface : plus rien, puis entier
local function Pres(x, y, z, r)
    return Lisse((sqrt((x - OEIL.x) ^ 2 + (y - OEIL.y) ^ 2 + (z - OEIL.z) ^ 2) - r - VIDE) / (PLEIN - VIDE))
end
--- Pour le bras qui part seul (cl_sakin_3_pyramide.lua) : cette fonction chez le Roi de cette pyramide, nil chez les autres.
function SAKIN_ROI.Pres(p)
    local r = ROIS[p.id]
    return r and r.roi == LocalPlayer() and Pres or nil
end

-- E : epaule ; C : coude ; F : poignet. `sortie` 0..1, `meurt` 0..1. `mien` : le bras du joueur local.
local function Tube(g, ex, ey, ez, cx, cy, cz, fx, fy, fz, r0, r1, sortie, meurt, now, mien)
    local P, Nn, U, V = g.P, g.N, g.U, g.V
    local sx, sy = -(fy - ey), fx - ex
    local sl = sqrt(sx * sx + sy * sy) + 1e-6
    sx, sy = sx / sl, sy / sl
    local l = sqrt((fx - ex) ^ 2 + (fy - ey) ^ 2 + (fz - ez) ^ 2)
    for i = 0, BNI - 1 do
        local bloc, rang = floor(i / BLOC), i % BLOC
        local s = i == BNI - 1 and 1 or (bloc + rang / (BLOC - 1) * 0.96) / (BNI / BLOC)
        local q = 1 - s
        local x, y, z = q * q * ex + 2 * q * s * cx + s * s * fx, q * q * ey + 2 * q * s * cy + s * s * fy, q * q * ez + 2 * q * s * cz + s * s * fz
        local tx, ty, tz = 2 * q * (cx - ex) + 2 * s * (fx - cx), 2 * q * (cy - ey) + 2 * s * (fy - cy), 2 * q * (cz - ez) + 2 * s * (fz - cz)
        local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        local d = sx * tx + sy * ty
        local ux, uy, uz = sx - d * tx, sy - d * ty, -d * tz
        local ul = sqrt(ux * ux + uy * uy + uz * uz) + 1e-6
        ux, uy, uz = ux / ul, uy / ul, uz / ul
        local wx, wy, wz = ty * uz - tz * uy, tz * ux - tx * uz, tx * uy - ty * ux
        local r = (r0 * q + r1 * s) * sortie * (1 - meurt) * (0.92 + 0.24 * rang / (BLOC - 1)) * (1 - 0.34 * sin(s * math.pi) ^ 2) * (i == 0 and 1.4 or 1)
        local vu = mien and Pres(x, y, z, r) or 1
        r = r * vu
        local n1 = vu > 0.004 and 1 or 0                   -- efface : pas de contour non plus
        local vrille = 0.22 * sin(bloc * 2.4)
        for j = 0, BNJ - 1 do
            -- deux points pres de chaque arete : les pans restent plats, l'arete est vive
            local cote = floor(j / 2)
            local a = (cote + (j % 2 == 0 and 0.05 or 0.95)) * PAN
            local pan = a - (cote + 0.5) * PAN
            local rr = r * 0.92 / cos(pan) * (1 + 0.05 * sin((cote % 6) * 2.1 + bloc * 1.7))
            local ca, sa = cos(a + vrille), sin(a + vrille)
            local nx, ny, nz = ux * ca + wx * sa, uy * ca + wy * sa, uz * ca + wz * sa
            local kk = i * BNJ + j + 1
            P[kk]:SetUnpacked(x + nx * rr, y + ny * rr, z + nz * rr)
            local cm, sm = cos((cote + 0.5) * PAN + vrille), sin((cote + 0.5) * PAN + vrille)
            Nn[kk]:SetUnpacked((ux * cm + wx * sm) * n1, (uy * cm + wy * sm) * n1, (uz * cm + wz * sm) * n1)
            U[kk], V[kk] = j / (BNJ - 1) * 3, s * l / 170 - now * 0.9
        end
    end
    OR.Sens(g)
end

-- Le sable qui tombe du bras.
local function Pleuvoir(b, g, debit, dt)
    local em = Emettre(g.P[1])
    for _ = 1, Acc(b, "g", debit, dt) do
        pT:Set(g.P[math.random(1, BNI * BNJ)])
        vT:SetUnpacked(Rand(-70, 70), Rand(-70, 70), Rand(-160, 0))
        if b.mien and pT:DistToSqr(OEIL) < PLEIN * PLEIN then      -- rien ne tombe devant ses yeux
        elseif math.random() < 0.12 then Motte(em, pT, vT, Rand(0.7, 1.2), Rand(6, 15), Rand(0.35, 0.8))
        else GrainMat(em, pT, vT, Rand(0.6, 1.2), Rand(3, 8), Rand(0.4, 0.95)) end
    end
end

-- L'impact : une couronne de sable, des mottes.
local function Eclat(x, y, z, r, force)
    OR.SolPoussiere(z)
    local em = Emettre(pT)
    local n = floor(26 * force)
    for i = 0, n do
        local a = i / n * TAU
        local v = Rand(260, 520) * (0.6 + force * 0.4)
        Bouffee(x + cos(a) * r * 0.5, y + sin(a) * r * 0.5, z + Rand(16, 60), cos(a) * v, sin(a) * v, Rand(40, 170), Rand(1, 1.9), Rand(50, 80), Rand(170, 300), Rand(0.95, 1.1), Rand(165, 220), 1.7, 10)
    end
    for _ = 1, floor(46 * force) do
        local a, v = Rand(0, TAU), Rand(80, 460)
        pT:SetUnpacked(x + cos(a) * r * 0.4, y + sin(a) * r * 0.4, z + 12)
        vT:SetUnpacked(cos(a) * v, sin(a) * v, Rand(220, 640))
        if math.random() < 0.35 then Motte(em, pT, vT, Rand(0.9, 1.6), Rand(8, 22), Rand(0.35, 0.8))
        else GrainMat(em, pT, vT, Rand(0.8, 1.6), Rand(3, 9), Rand(0.4, 1)) end
    end
end

-- La main de cl_sakin_8_main.lua, a l'echelle 1 : son poignet est a 205 u derriere elle et large de 100, ses doigts vont a 140 u devant.
local MAIN_REC, MAIN_LARGE = 205, 98
-- L'echelle de la main qui couvre un cercle de ce rayon.
local function Taille(r) return clamp(r / 80, 1.6, 4.6) end
-- L'epaule sort du flanc, sous le sommet et de cote : le bras ne passe pas devant les yeux du Roi.
local function Epaule(p, dx, dy, cote)
    local a = 1.2 * cote
    local ca, sa = cos(a), sin(a)
    local x, y = (dx * ca - dy * sa) * 440, (dx * sa + dy * ca) * 440
    -- sa racine reste noyee dans la pierre, au milieu d'un pan comme sur un escalier
    local cp, sp = cos(p.a), sin(p.a)
    local s = PY.Surface(x * cp + y * sp, -x * sp + y * cp) or 200
    return p.x + x, p.y + y, p.z + s - 130
end

-- La main sort de l'epaule et part DEVANT, par une arche basse qui passe juste au-dessus des gradins. Le poignet la suit :
-- plus courte que le chemin fait, elle ne recule jamais vers la vue du Roi, derriere le sommet.
local ARCHE, ECART = 150, 230             -- l'arche, et ce dont elle s'ecarte de cote : le point vise reste visible
local function Lancer(b, ex, ey, ez, tx, ty, tz, s, arche, ech, cx, cy)
    local dx, dy, dz = tx - ex, ty - ey, tz - ez
    local o = 4 * s * (1 - s)
    b.tip:SetUnpacked(ex + dx * s + cx * o, ey + dy * s + cy * o, ez + dz * s + arche * o)
    return min(ech, b.tip:Distance(Vector(ex, ey, ez)) / (MAIN_REC * 1.1) + 0.01), dz + arche * 4 * (1 - 2 * s)
end

local function MajPoing(p, m, now, dt)
    local dx, dy = m.x - p.x, m.y - p.y
    local l = sqrt(dx * dx + dy * dy) + 1e-6
    dx, dy = dx / l, dy / l
    local k = clamp((now - m.t0) / (m.frappe - m.t0), 0, 1)
    -- elle s'avance, attend a demi fermee, puis grandit et s'abat
    local tombe = clamp((k - 0.66) / 0.34, 0, 1) ^ 2.4
    local s = 0.42 * Sortie(k / 0.62) + 0.58 * tombe
    local ex, ey, ez = Epaule(p, dx, dy, m.cote)
    local taille = Taille(m.r)
    local ech, pente = Lancer(m, ex, ey, ez, m.x, m.y, m.z + 80 * taille, s, ARCHE, taille * (0.6 + 0.4 * tombe), -dy * ECART * m.cote, dx * ECART * m.cote)
    -- la paume suit sa course : devant, puis vers le sol
    dT:SetUnpacked(m.x - ex, m.y - ey, pente)
    dT:Normalize()
    m.dir:Set(dT)
    local meurt = m.fin and Lisse((now - m.fin) / OUBLI) or 0
    m.meurt, m.ech = meurt, ech
    if m.fin then m.tip.z = m.tip.z - 160 * meurt end
    local rec = MAIN_REC * ech
    local fx, fy, fz = m.tip.x - dT.x * rec, m.tip.y - dT.y * rec, m.tip.z - dT.z * rec
    Tube(m.g, ex, ey, ez, (ex + fx) / 2 - dy * 120 * m.cote, (ey + fy) / 2 + dx * 120 * m.cote, (ez + fz) / 2 + 60, fx, fy, fz,
        175 + 26 * (taille - 2), MAIN_LARGE * ech, Lisse((now - m.t0) / 0.35), meurt, now, m.mien)
    m.main = m.mien and Pres(m.tip.x - dT.x * 30 * ech, m.tip.y - dT.y * 30 * ech, m.tip.z - dT.z * 30 * ech, 200 * ech) or 1
    Pleuvoir(m, m.g, m.fin and 520 or 200, dt)
end

local function MajRevers(p, r, now, dt)
    local b = r.revers
    b.mien = r.roi == LocalPlayer()
    local t = now - b.t0
    local k = clamp((t - b.annonce) / RO.balaye, 0, 1)
    local meurt = Lisse((t - b.annonce - RO.balaye) / OUBLI)
    if meurt >= 1 then OR.Rendre(b.g) r.revers = nil return end
    local a = math.rad(b.a + b.sens * b.arc * (k - 0.5))
    local ca, sa = cos(a), sin(a)
    local sort = Lisse(t / b.annonce)
    -- la main descend de l'epaule jusqu'au bout du balayage, sans passer devant le sommet
    local ex, ey, ez = Epaule(p, ca, sa, -b.sens)
    local gx, gy = p.x + ca * b.d, p.y + sa * b.d
    local ech = Lancer(b, ex, ey, ez, gx, gy, OR.SolNappe(p.nappe, gx, gy) + 75 * b.taille, sort, 120 * (1 - k), b.taille, 0, 0)
    local x, y, z = b.tip:Unpack()
    dT:SetUnpacked(-sa * b.sens * 0.85 + ca * 0.5, ca * b.sens * 0.85 + sa * 0.5, -0.12)
    dT:Normalize()
    b.dir:Set(dT)
    b.meurt, b.ech = meurt, ech
    local rec = MAIN_REC * b.ech
    local fx, fy, fz = x - dT.x * rec, y - dT.y * rec, z - dT.z * rec
    local w = b.d * 0.55
    Tube(b.g, ex, ey, ez, fx - dT.x * w, fy - dT.y * w, fz - dT.z * w + 130, fx, fy, fz, 175 + 26 * (b.taille - 2), MAIN_LARGE * b.ech, sort, meurt, now, b.mien)
    b.main = b.mien and Pres(x - dT.x * 30 * ech, y - dT.y * 30 * ech, z - dT.z * 30 * ech, 200 * ech) or 1
    Pleuvoir(b, b.g, 320, dt)
    if k > 0 and k < 1 then
        if not b.son then
            b.son = true
            OR.Son("pyramide_vise", b.tip, 78)
            util.ScreenShake(b.tip, 9, 10, 0.9, 2000)
        end
        -- il laboure le sol
        OR.SolPoussiere(z - 75 * b.taille)
        for _ = 1, Acc(b, "b", 170, dt) do
            local e = Rand(-b.bande, b.bande)
            Bouffee(x + ca * e, y + sa * e, z - 60 * b.taille, dT.x * Rand(200, 480), dT.y * Rand(200, 480), Rand(40, 180), Rand(0.9, 1.6), Rand(48, 74), Rand(170, 280), Rand(0.95, 1.1), Rand(160, 215), 1.6, 9)
        end
    end
end

-- ════════════════════════════════════════════════════════════════════════
--  UNE IMAGE
-- ════════════════════════════════════════════════════════════════════════
local function SoleilZ(p) return p.z + PY.haut + RO.soleilZ end

local function MajMires(p, r, now, dt)
    for n, m in pairs(r.mires) do
        -- le point glisse vers celui que dit le serveur
        local f = min(1, dt * (m.fixe and 20 or 9))
        m.x, m.y, m.z = m.x + (m.bx - m.x) * f, m.y + (m.by - m.y) * f, m.z + (m.bz - m.z) * f
        if not m.fin and now >= m.frappe then
            m.fin = now
            pT:SetUnpacked(m.x, m.y, m.z + 30)
            if m.genre == POING then
                OR.Son("combo_catapulte_impact", pT, 82)
                util.ScreenShake(pT, 15, 11, 0.9, 2200)
                Eclat(m.x, m.y, m.z, m.r, 1.7)
            elseif m.genre == LANCE then
                OR.Son("phalange_plante", pT, 88)
                Eclat(m.x, m.y, m.z, m.r * 0.6, 0.35)
                for _, q in ipairs(m.autres or {}) do Eclat(q.x, q.y, q.z, m.r * 0.6, 0.15) end
            else
                OR.Son("pyramide_avalanche", pT, 92)
                util.ScreenShake(pT, 22, 10, 1.8, 4000)
                Eclat(m.x, m.y, m.z, m.r, 3)
            end
        end
        if m.genre == POING then
            m.mien = r.roi == LocalPlayer()
            MajPoing(p, m, now, dt)
        end
        if m.fin and now - m.fin > OUBLI + 0.1 then
            if m.g then OR.Rendre(m.g) end
            r.mires[n] = nil
        end
    end
end

local function MajSoleil(p, r, now, dt)
    local s = r.soleil
    if not s or now > s.part + 0.2 then return end
    local presse = now > s.part - 4                       -- la fin approche : il gronde et boit le sable
    if presse and not s.son then
        s.son = true
        pT:SetUnpacked(p.x, p.y, SoleilZ(p))
        OR.Son("pyramide_gronde", pT, 120)
    end
    -- le sable monte de toute la pyramide et s'enroule en lui
    local em, z = Emettre(pT), SoleilZ(p)
    for _ = 1, Acc(r, "s", presse and 260 or 60, dt) do
        local a, d = Rand(0, TAU), Rand(260, 620)
        local x, y, h = p.x + cos(a) * d, p.y + sin(a) * d, Rand(-560, -40)
        pT:SetUnpacked(x, y, z + h)
        vT:SetUnpacked(-cos(a) * d * 1.2 - sin(a) * 260, -sin(a) * d * 1.2 + cos(a) * 260, -h * 1.3 + 90)
        if math.random() < 0.15 then Motte(em, pT, vT, Rand(0.7, 0.95), Rand(6, 16), Rand(0.4, 0.8))
        else GrainMat(em, pT, vT, Rand(0.7, 1), Rand(3, 9), Rand(0.5, 1), 0.05) end
    end
end

-- La tempete : des nappes de sable qui courent autour du pied, et des mottes prises dedans.
local function MajTempete(p, r, now, dt)
    if r.tempete <= 0 or not p.vu then return end
    local k = Lisse((now - r.t0 - PY.annonce) / 2)
    local loin = p.d2 > 2600 * 2600 and 0.5 or 1
    local em, r0 = Emettre(pT), PY.pied * 0.98
    for _ = 1, Acc(r, "t", 46 * k * loin, dt) do
        local a, d = Rand(0, TAU), Rand(r0, r.tempete)
        local ca, sa = cos(a), sin(a)
        local x, y = p.x + ca * d, p.y + sa * d
        local z, h, v = OR.SolNappe(p.nappe, x, y), Rand(0, 1) ^ 1.6, Rand(520, 820)
        OR.SolPoussiere(z)
        Bouffee(x, y, z + 40 + 380 * h, -sa * v - ca * v * 0.32, ca * v - sa * v * 0.32, Rand(-10, 70), Rand(1, 1.7), Rand(80, 120), Rand(210, 330), Rand(0.95, 1.1), Rand(80, 130) * (1 - 0.45 * h), 0.5, 4)
    end
    for _ = 1, Acc(r, "tg", 130 * k * loin, dt) do
        local a, d = Rand(0, TAU), Rand(r0, r.tempete)
        local ca, sa, v = cos(a), sin(a), Rand(640, 980)
        local x, y = p.x + ca * d, p.y + sa * d
        pT:SetUnpacked(x, y, OR.SolNappe(p.nappe, x, y) + Rand(10, 420))
        vT:SetUnpacked(-sa * v - ca * v * 0.4, ca * v - sa * v * 0.4, Rand(-20, 140))
        if math.random() < 0.1 then Motte(em, pT, vT, Rand(0.8, 1.3), Rand(6, 15), Rand(0.35, 0.8))
        else GrainMat(em, pT, vT, Rand(0.7, 1.2), Rand(3, 8), Rand(0.45, 1), 0.05) end
    end
end

-- La bulle : le sable monte le long de sa coque.
local function MajBulle(p, r, now, dt)
    for i = #r.chocs, 1, -1 do if now - r.chocs[i].t0 > 0.6 then table.remove(r.chocs, i) end end
    if not p.vu or p.d2 > 2600 * 2600 or r.f < 0.5 then return end
    local em, z0 = Emettre(pT), p.z + PY.haut
    for _ = 1, Acc(r, "bu", 70, dt) do
        local a, b = Rand(0, TAU), Rand(-0.2, 0.7)
        local cb = cos(b) * r.bulle
        pT:SetUnpacked(p.x + cos(a) * cb, p.y + sin(a) * cb, z0 + sin(b) * r.bulle)
        vT:SetUnpacked(-sin(a) * 230 - cos(a) * 60, cos(a) * 230 - sin(a) * 60, Rand(60, 170))
        GrainMat(em, pT, vT, Rand(0.6, 1.1), Rand(2.5, 6), Rand(0.5, 1), 0.05)
    end
end

local function MajObelisque(e, o, now, dt, ex, ey, ez)
    if o.chute then
        if now - o.chute > 1.5 then return false end
    elseif not IsValid(e) then return false
    else
        o.dort = e:IsDormant()
        if o.dort then o.vu = false return true end
        local v = e:GetVie()
        if v < o.vie - 0.001 and o.vu then
            pT:SetUnpacked(o.x, o.y, o.z + Rand(80, 220))
            OR.Son("phalange_pare", pT, 84)
            local em = Emettre(pT)
            for _ = 1, 16 do
                local a = Rand(0, TAU)
                pT:SetUnpacked(o.x + cos(a) * 44, o.y + sin(a) * 44, o.z + Rand(60, 250))
                vT:SetUnpacked(cos(a) * Rand(80, 260), sin(a) * Rand(80, 260), Rand(0, 220))
                Motte(em, pT, vT, Rand(0.7, 1.2), Rand(5, 13), Rand(0.35, 0.8))
            end
        end
        o.vie = v
    end
    o.k = Sortie((now - o.t0) / RO.leve)
    o.d2 = (o.x - ex) ^ 2 + (o.y - ey) ^ 2 + (o.z + 150 - ez) ^ 2
    o.vu = o.d2 < OR.DIST_MAX2 * 2.5
    if o.vu and (o.chute or o.k > 0 and o.k < 0.97) then
        OR.SolPoussiere(o.z)
        for _ = 1, Acc(o, "b", o.chute and 34 or 22, dt) do
            local a = Rand(0, TAU)
            Bouffee(o.x + cos(a) * 60, o.y + sin(a) * 60, o.z + Rand(6, 40), cos(a) * Rand(60, 240), sin(a) * Rand(60, 240), Rand(20, 90), Rand(0.9, 1.6), Rand(36, 56), Rand(110, 190), Rand(0.95, 1.1), Rand(150, 200), 1.6, 8)
        end
    end
    return true
end

local function Rendre(r)
    for _, m in pairs(r.mires) do if m.g then OR.Rendre(m.g) end end
    if r.revers then OR.Rendre(r.revers.g) end
    ROIS[r.id] = nil
end

local function Maj(now, dt, ex, ey, ez)
    for id, r in pairs(ROIS) do
        local p = SAKIN_PYRAMIDE.De(id)
        -- la pyramide tombe : tout ce qui tenait d'elle s'en va
        if not p and now - r.t0 > 1 or p and p.chute and not r.chute then
            if p then r.chute = now end
            if r.revers then OR.Rendre(r.revers.g) r.revers = nil end
            for n, m in pairs(r.mires) do if not m.fin then if m.g then OR.Rendre(m.g) end r.mires[n] = nil end end
        end
        if not p then if now - r.t0 > 1 then Rendre(r) end
        else
            r.p = p
            r.f = r.chute and 1 - Lisse((now - r.chute) / 0.7) or Lisse((now - r.t0) / 0.9)
            if r.revers then MajRevers(p, r, now, dt) end
            MajMires(p, r, now, dt)
            if not r.chute then
                MajSoleil(p, r, now, dt)
                MajTempete(p, r, now, dt)
                MajBulle(p, r, now, dt)
            end
        end
    end
    for e, o in pairs(OBEL) do if not MajObelisque(e, o, now, dt, ex, ey, ez) then OBEL[e] = nil end end
    for e, s in pairs(SCEAUX) do
        if not IsValid(e) or now > s.fin or e:IsPlayer() and not e:Alive() then SCEAUX[e] = nil end
    end
    if next(ROIS) or next(OBEL) or next(SCEAUX) then return true end
    if EM then EM:Finish() EM = nil end
    return false
end

-- ── ce que disent les entites et le serveur ─────────────────────────────────────────────────────
function SAKIN_ROI.Naitre(e)
    local p = e:GetPos()
    OBEL[e] = { x = p.x, y = p.y, z = p.z, yaw = e:GetAngles().y, t0 = e:GetDepuis(), vie = e:GetVie(), k = 0, d2 = 0, acc = {}, pente = Rand(0, 360) }
    OR.Reveiller()
end

function SAKIN_ROI.Tomber(e)
    local o = OBEL[e]
    if not o or o.chute then return end
    if o.dort or not o.vu then OBEL[e] = nil return end
    o.chute = CurTime()
    pT:SetUnpacked(o.x, o.y, o.z + 100)
    OR.Son("phalange_fin", pT, 84)
    util.ScreenShake(pT, 5, 9, 0.6, 900)
end

function SAKIN_ROI.Trone(id, ply, trone, fin, dure, portee, bulle, tempete, bras)
    local r = De(id)
    r.roi, r.trone, r.fin, r.dure = ply, trone, fin, max(0.1, dure)
    r.portee, r.bulle, r.tempete, r.bras = portee, bulle, tempete, bras
    if ply == LocalPlayer() then SAKIN_ROI.Afficher() end
end

--- Un coup s'ecrase sur la bulle, venu de `n`.
function SAKIN_ROI.Choc(id, n)
    local r = ROIS[id]
    local p = r and r.p
    if not p or #r.chocs > 5 then return end
    r.chocs[#r.chocs + 1] = { t0 = CurTime(), n = n }
    pT:SetUnpacked(p.x + n.x * r.bulle, p.y + n.y * r.bulle, p.z + PY.haut + n.z * r.bulle)
    OR.Son("phalange_pare", pT, 78)
    local em = Emettre(pT)
    for _ = 1, 22 do
        vT:SetUnpacked(n.x * 180 + Rand(-170, 170), n.y * 180 + Rand(-170, 170), n.z * 180 + Rand(-60, 220))
        GrainMat(em, pT, vT, Rand(0.4, 0.8), Rand(3, 7), Rand(0.5, 1))
    end
end

function SAKIN_ROI.Mire(id, n, genre, pos, rayon, onde, frappe, autres)
    local r, now = De(id), CurTime()
    local vieux = r.mires[n]
    if vieux and vieux.g then OR.Rendre(vieux.g) end
    local m = { genre = genre, x = pos.x, y = pos.y, z = pos.z, bx = pos.x, by = pos.y, bz = pos.z, r = rayon, onde = onde, t0 = now, frappe = frappe, acc = {}, tour = Rand(0, TAU), cote = n % 2 == 0 and 1 or -1, autres = autres }
    r.mires[n] = m
    if genre == POING then
        m.g, m.tip, m.dir = OR.Grille(BNI, BNJ), Vector(pos), Vector(1, 0, 0)
        local p = SAKIN_PYRAMIDE.De(id)
        if p then OR.Son("pyramide_bras", p.centre, 74) end
    elseif genre == SOLEIL then
        OR.Son("combo_catapulte_vol", pos, 74)
    end
end
function SAKIN_ROI.Point(id, n, pos, fixe)
    local r = ROIS[id]
    local m = r and r.mires[n]
    if m then m.bx, m.by, m.bz, m.fixe = pos.x, pos.y, pos.z, fixe or m.fixe end
end

--- Un coup du Roi tombe pres de cet oeil : sa pyramide se dessine meme de tres loin, sinon il frapperait sans rien montrer.
function SAKIN_ROI.Frappe(p, ex, ey)
    local r = ROIS[p.id]
    if not r then return false end
    for _, m in pairs(r.mires) do
        if (m.x - ex) ^ 2 + (m.y - ey) ^ 2 < OR.DIST_MAX2 then return true end
    end
    return r.revers ~= nil and abs(sqrt((p.x - ex) ^ 2 + (p.y - ey) ^ 2) - r.revers.d) < 2500
end

function SAKIN_ROI.Revers(id, t0, a, d, sens, arc, bande, annonce)
    local r = De(id)
    if r.revers then OR.Rendre(r.revers.g) end
    r.revers = { g = OR.Grille(BNI, BNJ), t0 = t0, a = a, d = d, sens = sens and 1 or -1, arc = arc, bande = bande, annonce = annonce, taille = clamp(bande / 90, 1.6, 4), tip = Vector(), dir = Vector(1, 0, 0), ech = 0.01, meurt = 0, acc = {} }
    local p = SAKIN_PYRAMIDE.De(id)
    if p then OR.Son("pyramide_bras", p.centre, 88) end
end

function SAKIN_ROI.Sceau(e, fin)
    if not IsValid(e) then return end
    if fin <= CurTime() then SCEAUX[e] = nil return end
    SCEAUX[e] = { t0 = CurTime(), fin = fin }
    OR.Son("combo_signe", e:GetPos(), 112)
    OR.Reveiller()
end

function SAKIN_ROI.Soleil(id, t0, part, debout)
    local r = De(id)
    r.soleil = { t0 = t0, part = part, debout = debout, e = r.soleil and r.soleil.e or 0, son = r.soleil and r.soleil.son }
end

net.Receive("Ark_Sakin_Roi", function()
    local ev, id = net.ReadUInt(4), net.ReadUInt(12)
    if ev == 0 then
        local ply, trone = net.ReadEntity(), net.ReadBool()
        local fin, dure = net.ReadFloat(), net.ReadFloat()
        local portee, bulle, tempete = net.ReadUInt(13), net.ReadUInt(10), net.ReadUInt(12)
        SAKIN_ROI.Trone(id, ply, trone, fin, dure, portee, bulle, tempete, net.ReadUInt(10))
    elseif ev == 1 then
        local n, genre = net.ReadUInt(8), net.ReadUInt(2)
        local pos, rayon, onde = net.ReadVector(), net.ReadUInt(10), net.ReadUInt(11)
        local frappe, autres = net.ReadFloat(), nil
        local nb = genre == LANCE and net.ReadUInt(3) + 1 or 1
        if nb > 1 then
            autres = {}
            local tour = net.ReadUInt(8) / 256 * TAU
            for i = 1, nb - 1 do
                local dz = net.ReadInt(10)
                local dx, dy = PY.LanceAutour(i, nb, tour, rayon)
                if dz ~= -512 then autres[#autres + 1] = Vector(pos.x + dx, pos.y + dy, pos.z + dz) end
            end
        end
        SAKIN_ROI.Mire(id, n, genre, pos, rayon, onde, frappe, autres)
    elseif ev == 2 or ev == 3 then
        local n = net.ReadUInt(8)
        SAKIN_ROI.Point(id, n, net.ReadVector(), ev == 3)
    elseif ev == 4 then
        local t0, a, d = net.ReadFloat(), net.ReadFloat(), net.ReadUInt(13)
        local sens, arc, bande = net.ReadBool(), net.ReadUInt(9), net.ReadUInt(10)
        SAKIN_ROI.Revers(id, t0, a, d, sens, arc, bande, net.ReadFloat())
    elseif ev == 5 then
        local e = net.ReadEntity()
        SAKIN_ROI.Sceau(e, net.ReadFloat())
    elseif ev == 6 then
        local t0, part = net.ReadFloat(), net.ReadFloat()
        SAKIN_ROI.Soleil(id, t0, part, net.ReadUInt(3))
    elseif ev == 7 then
        local touche, fin = net.ReadUInt(2), net.ReadFloat()
        local r = De(id)
        r.pret[touche], r.duree[touche] = fin, net.ReadFloat()
    elseif ev == 8 then SAKIN_ROI.Choc(id, net.ReadNormal())
    end
end)

-- ════════════════════════════════════════════════════════════════════════
--  LE DESSIN
-- ════════════════════════════════════════════════════════════════════════
local MAT, ANG, ECH, COL = Matrix(), Angle(), Vector(), Color(255, 255, 255)
local OPT = { matiere = M.orVif, contour = 2.4, lisere = 0.6, contraste = 1.6, t = 0 }
local PASSES = { "rampe", "grain", "plaques2", "contour" }

-- fn(cle) pousse ses matrices et dessine : une matiere a la fois.
local function EnPasses(det, fn)
    for n = 1, 4 do
        local cle = PASSES[n]
        local mat = cle == "contour" and OR.matContour or n == 1 and M.orFixe or M[cle]
        if mat and (det == 1 or n == 1 or n == 4) then
            render.SetMaterial(mat)
            if n == 4 then render.CullMode(MATERIAL_CULLMODE_CW) end
            fn(n == 3 and "grain" or cle)
            if n == 4 then render.CullMode(MATERIAL_CULLMODE_CCW) end
        end
    end
end

local function Tirer(m, cle)
    cam.PushModelMatrix(MAT)
    m[cle]:Draw()
    cam.PopModelMatrix()
end

local function Poser(x, y, z, pi, ya, ro, e)
    MAT:Identity()
    pT:SetUnpacked(x, y, z)
    MAT:Translate(pT)
    ANG:SetUnpacked(pi, ya, ro)
    MAT:Rotate(ANG)
    if e ~= 1 then
        ECH:SetUnpacked(e, e, e)
        MAT:Scale(ECH)
    end
end

local function DessinerObelisque(o, now, cle, m)
    local bas = (1 - o.k) * 350
    local pi = (1 - o.vie) * 5
    if o.chute then
        local f = (now - o.chute) / 1.5
        pi, bas = pi + 24 * f * f, bas + 370 * Lisse(f)
    end
    Poser(o.x, o.y, o.z - bas, pi, o.yaw + floor(o.pente / 90) * 90, 0, 1)
    Tirer(m.obelisque, cle)
end

-- Le trone et son disque. Le Roi lui-meme ne doit pas les avoir devant les yeux.
local function DessinerTrone(r, p, now, cle, m, eye)
    local ca, sa = cos(p.a), sin(p.a)
    local top = p.z + PY.haut - (1 - p.k) * p.enfoui
    local moi = r.roi == LocalPlayer()
    local x, y = p.x + ca * -118, p.y + sa * -118
    if not moi or (x - eye.x) ^ 2 + (y - eye.y) ^ 2 > 200 * 200 then
        Poser(x, y, top - 190 * (1 - r.f), 0, p.yaw, 0, 1)
        Tirer(m.siege, cle)
    end
    local n = ceil(12 * Garde(r, now) / r.dure - 0.001)
    -- vus de sa camera, le disque et le soleil couvriraient ce qu'il vise : chez lui, l'ecran donne le temps
    if moi or r.f < 0.05 or n <= 0 then return end
    x, y = p.x + ca * DISQUE_X, p.y + sa * DISQUE_X
    local z, e = top + DISQUE_Z, 1.25 * r.f
    local lent = now * 4
    for i = 0, n - 1 do
        local ro = i * 30 + lent
        Poser(x, y, z, 0, p.yaw, -ro, e)
        Tirer(m.quartier, cle)
    end
end

local function DessinerSoleil(x, y, z, e, now, cle, m)
    Poser(x, y, z, now * 23 % 360, now * 41 % 360, 0, e)
    Tirer(m.boule, cle)
    -- sa couronne : douze quartiers qui tournent
    for i = 0, 11 do
        Poser(x, y, z, 18, now * 30 % 360, i * 30 + now * 60 % 360, e * 1.02)
        Tirer(m.quartier, cle)
    end
end

local function DessinerLances(mi, now, cle, m)
    if not mi.fin then return end
    local t = now - mi.fin
    local poing = mi.genre == POING
    local k = Sortie(t / (poing and 0.16 or 0.1)) * (1 - Lisse((t - (poing and 0.4 or 0.35)) / 0.5))
    if k <= 0.01 then return end
    -- sous une lance : un bouquet ; autour du poing : une couronne que le choc fait jaillir
    local n = poing and 12 or 6
    local d0, e = poing and mi.r * 0.95 or mi.r * 0.55, poing and 1.7 or 0.75 + mi.r / 280
    for i = 0, poing and n - 1 or n do
        local a = mi.tour + i * TAU / n
        local d = i == n and 0 or d0
        Poser(mi.x + cos(a) * d, mi.y + sin(a) * d, mi.z - 190 * e * (1 - k), d > 0 and (poing and 34 or 16) or 0, math.deg(a), 0, d > 0 and e * (i % 2 == 0 and 1 or 0.8) or e * 1.3)
        Tirer(m.pointe, cle)
    end
    -- les autres du groupe : trois pointes et deux matieres, pour que 32 a la fois restent legeres
    if not mi.autres or cle == "grain" then return end
    for q, v in ipairs(mi.autres) do
        for i = 0, 2 do
            local a = mi.tour + q + i * TAU / 3
            local d = i == 0 and 0 or d0 * 0.7
            Poser(v.x + cos(a) * d, v.y + sin(a) * d, v.z - 190 * e * (1 - k), d > 0 and 16 or 0, math.deg(a), 0, d > 0 and e * 0.85 or e * 1.2)
            Tirer(m.pointe, cle)
        end
    end
end

-- Ou en est un soleil qui tombe.
local function Chute(p, r, mi, now)
    local part = r.soleil and r.soleil.part or mi.t0
    local k = clamp((now - part) / max(0.1, mi.frappe - part), 0, 1)
    local f = k ^ 2.2
    local g = Lisse(k * 1.3)
    local z0 = SoleilZ(p)
    return p.x + (mi.x - p.x) * g, p.y + (mi.y - p.y) * g, z0 + (mi.z + 60 - z0) * f
end

local function Soleils(p, r, now, fn)
    local s = r.soleil
    if not s or r.chute and now > r.chute + 0.8 then return end
    -- il gonfle avec le temps, un quart par obelisque debout, sans saut quand l'un d'eux tombe
    local but = (1 + 2.8 * clamp((now - s.t0) / max(0.1, s.part - s.t0), 0, 1) ^ 1.5) * s.debout / 4 * Lisse((now - s.t0) / 1.5)
    if s.vu ~= now then s.e, s.vu = s.e + (but - s.e) * min(1, (now - (s.vu or now)) * 3), now end
    local e = s.e
    local lances
    for _, mi in pairs(r.mires) do
        if mi.genre == SOLEIL then
            lances = true
            local meurt = mi.fin and Lisse((now - mi.fin) / 0.5) or 0
            if meurt < 1 then
                local x, y, z = Chute(p, r, mi, now)
                fn(x, y, z - 260 * meurt, max(0.1, e * 0.8 * (1 - meurt * 0.6)))
            end
        end
    end
    -- parti sans marque ni Roi pour le guider : il se defait
    if not lances and r.roi ~= LocalPlayer() then
        local reste = 1 - Lisse((now - s.part - 0.15) / 0.5)
        if e * reste > 0.05 then fn(p.x, p.y, SoleilZ(p), e * reste) end
    end
end

local function Opaque()
    if not next(ROIS) and not next(OBEL) then return end
    local now, eye = CurTime(), EyePos()
    OEIL:Set(eye)
    local m = Mailles()
    local det = 2
    for _, o in pairs(OBEL) do if o.vu and o.d2 < 1800 * 1800 then det = 1 break end end
    for _, r in pairs(ROIS) do if r.p and r.p.vu and r.p.d2 < 1800 * 1800 then det = 1 break end end
    EnPasses(det, function(cle)
        for _, o in pairs(OBEL) do if o.vu and o.k > 0 then DessinerObelisque(o, now, cle, m) end end
        for _, r in pairs(ROIS) do
            local p = r.p
            if p and p.vu then
                DessinerTrone(r, p, now, cle, m, eye)
                Soleils(p, r, now, function(x, y, z, e) DessinerSoleil(x, y, z, e, now, cle, m) end)
                for _, mi in pairs(r.mires) do if mi.genre ~= SOLEIL then DessinerLances(mi, now, cle, m) end end
            end
        end
    end)
    OPT.t = now
    for _, r in pairs(ROIS) do
        if r.p and r.p.vu then
            for _, b in pairs(r.mires) do
                if b.g and b.ech and b.meurt < 0.98 then
                    OR.Dessiner(b.g, OPT, det)
                    if SAKIN_MAIN and SAKIN_MAIN.Dessiner and (b.main or 1) > 0.03 then SAKIN_MAIN.Dessiner(b.tip, b.dir, b.ech * (1 - b.meurt) * (b.main or 1) + 0.01, 0.12, det, now) end
                end
            end
            local b = r.revers
            if b and b.meurt < 0.98 then
                OR.Dessiner(b.g, OPT, det)
                if SAKIN_MAIN and SAKIN_MAIN.Dessiner and (b.main or 1) > 0.03 then SAKIN_MAIN.Dessiner(b.tip, b.dir, b.ech * (1 - b.meurt) * (b.main or 1) + 0.01, 0.2, det, now) end
            end
        end
    end
end

-- ── a plat sur le sol : ce qui va frapper, qui est marque ───────────────────
local function Cercle(p, x, y, z, r, larg, n)
    render.StartBeam(n + 1)
    for k = 0, n do
        local t = k / n * TAU
        local a, b = x + cos(t) * r, y + sin(t) * r
        pT:SetUnpacked(a, b, (p and Sol(p, a, b, z) or z) + 5)
        render.AddBeam(pT, larg, 0.5, COL)
    end
    render.EndBeam()
end

local function Ombre(p, x, y, z, r, al)
    local n = 28
    mesh.Begin(MATERIAL_TRIANGLES, n)
    for k = 0, n - 1 do
        local a, b = k / n * TAU, (k + 1) / n * TAU
        local x1, y1, x2, y2 = x + cos(a) * r, y + sin(a) * r, x + cos(b) * r, y + sin(b) * r
        pT:SetUnpacked(x, y, Sol(p, x, y, z) + 4) mesh.Position(pT) mesh.TexCoord(0, 0.5, 0.5) mesh.Color(58, 18, 8, al) mesh.AdvanceVertex()
        pT:SetUnpacked(x2, y2, Sol(p, x2, y2, z) + 4) mesh.Position(pT) mesh.TexCoord(0, 0.5, 0.5) mesh.Color(58, 18, 8, al * 0.6) mesh.AdvanceVertex()
        pT:SetUnpacked(x1, y1, Sol(p, x1, y1, z) + 4) mesh.Position(pT) mesh.TexCoord(0, 0.5, 0.5) mesh.Color(58, 18, 8, al * 0.6) mesh.AdvanceVertex()
    end
    mesh.End()
end

local function Bande(p, b, now)
    local k = clamp((now - b.t0) / b.annonce, 0, 1)
    local al = 200 * k * (1 - Lisse((now - b.t0 - b.annonce - RO.balaye) / 0.3))
    if al < 2 then return end
    COL:SetUnpacked(226, 74, 44, al)
    for s = -1, 1, 2 do
        local d = b.d + s * b.bande
        render.StartBeam(25)
        for i = 0, 24 do
            local a = math.rad(b.a - b.sens * b.arc / 2 + b.sens * b.arc * i / 24 * k)
            local x, y = p.x + cos(a) * d, p.y + sin(a) * d
            pT:SetUnpacked(x, y, OR.SolNappe(p.nappe, x, y) + 6)
            render.AddBeam(pT, 9, 0.5, COL)
        end
        render.EndBeam()
    end
end

-- Ou l'ordre du Roi tomberait : lui seul le voit, a travers sa pierre. Meme calcul que Point (sakin_roi.lua).
local VISEE = { t = 0, x = 0, y = 0, z = 0 }
local trVise = { mask = MASK_SOLID_BRUSHONLY }
local function Viser(p, r, now)
    local v = VISEE
    if now < v.t and now > v.t - 1 then return v end
    v.t = now + 0.05
    local o, d = PY.Oeil(p.x, p.y, p.z + PY.haut), LocalPlayer():GetAimVector()
    trVise.start, trVise.endpos = o, o + d * (r.portee * 2)
    local h = util.TraceLine(trVise).HitPos
    local dx, dy = h.x - p.x, h.y - p.y
    local l = sqrt(dx * dx + dy * dy)
    local k = l > r.portee and r.portee / l or 1
    v.x, v.y = p.x + dx * k, p.y + dy * k
    local s = PY.Surface(dx * k * cos(p.a) + dy * k * sin(p.a), -dx * k * sin(p.a) + dy * k * cos(p.a))
    v.z = max(k < 1 and OR.SolNappe(p.nappe, v.x, v.y) or h.z, s and p.z + s or -1e9)
    return v
end

-- La bulle : deux coques qui tournent en sens contraire, et les ronds des coups qu'elle arrete.
local function DessinerBulle(p, r, now)
    local k = Lisse((now - r.t0 - PY.annonce - 1) / 1.4) * (r.chute and r.f or 1)
    if k < 0.03 then return end
    local m = Mailles()
    local forme = r.roi == LocalPlayer() and m.bulleRoi or m.bulle
    local z = p.z + PY.haut - (1 - p.k) * p.enfoui
    render.SetMaterial(M.sableOr or M.sable or OR.matTrait)
    for i = 0, 1 do
        Poser(p.x, p.y, z, 0, (i == 0 and now * 26 or -now * 17) % 360, 0, r.bulle / 100 * k * (1 + i * 0.05))
        cam.PushModelMatrix(MAT)
        forme:Draw()
        cam.PopModelMatrix()
    end
    render.SetMaterial(OR.matTrait)
    for _, c in ipairs(r.chocs) do
        local t = (now - c.t0) / 0.6
        local n, d = c.n, 0.08 + 0.6 * Sortie(t)
        dT:SetUnpacked(-n.y, n.x, 0)
        if dT:LengthSqr() < 0.01 then dT:SetUnpacked(1, 0, 0) end
        dT:Normalize()
        local ux, uy = dT.x, dT.y
        local wx, wy, wz = -n.z * uy, n.z * ux, n.x * uy - n.y * ux
        local rb, cd, sd = r.bulle * 1.03, cos(d), sin(d)
        COL:SetUnpacked(255, 226, 160, 235 * (1 - t))
        render.StartBeam(25)
        for i = 0, 24 do
            local a = i / 24 * TAU
            local ca, sa = cos(a) * sd, sin(a) * sd
            pT:SetUnpacked(p.x + (n.x * cd + ux * ca + wx * sa) * rb, p.y + (n.y * cd + uy * ca + wy * sa) * rb, z + (n.z * cd + wz * sa) * rb)
            render.AddBeam(pT, 10 * (1 - t) + 2, 0.5, COL)
        end
        render.EndBeam()
    end
end

local MonRoi
local function Translucide(now)
    if not next(ROIS) and not next(SCEAUX) then return end
    render.SetMaterial(OR.matTrait)
    local mien = MonRoi()
    if mien and mien.p and mien.p.vu then
        local v = Viser(mien.p, mien, now)
        cam.IgnoreZ(true)
        COL:SetUnpacked(255, 222, 150, 150)
        Cercle(nil, v.x, v.y, v.z, mien.bras, 6, 44)
        cam.IgnoreZ(false)
    end
    for _, r in pairs(ROIS) do
        local p = r.p
        if p and p.vu then
            for _, m in pairs(r.mires) do
                local al = m.fin and 1 - Lisse((now - m.fin) / 0.25) or 1
                if al > 0.02 then
                    local k = clamp((now - m.t0) / max(0.05, m.frappe - m.t0), 0, 1)
                    Ombre(p, m.x, m.y, m.z, m.r, (60 + 120 * k) * al)
                    COL:SetUnpacked(226, 74, 44, 235 * al)
                    Cercle(p, m.x, m.y, m.z, m.r, m.genre == LANCE and 5 or 9, 36)
                    -- le cercle interieur rejoint le bord a l'impact
                    COL:SetUnpacked(255, 214, 140, 220 * al)
                    Cercle(p, m.x, m.y, m.z, max(4, m.r * k), m.genre == LANCE and 3 or 5, 36)
                    if m.autres then
                        COL:SetUnpacked(226, 74, 44, 235 * al)
                        for _, q in ipairs(m.autres) do Cercle(nil, q.x, q.y, q.z, m.r, 5, 18) end
                    end
                end
            end
            if r.revers then Bande(p, r.revers, now) end
            for _, m in pairs(r.mires) do
                -- l'onde du poing court au sol
                local t = m.fin and m.onde > m.r and (now - m.fin) / 0.35 or 1
                if t < 1 then
                    COL:SetUnpacked(255, 214, 140, 230 * (1 - t))
                    Cercle(p, m.x, m.y, m.z, m.r + (m.onde - m.r) * Sortie(t), 26 * (1 - t) + 4, 44)
                end
            end
            -- chaque obelisque debout nourrit le disque : on voit quoi casser
            if not r.chute and Garde(r, now) > 0 then
                local x, y = p.x + cos(p.a) * DISQUE_X, p.y + sin(p.a) * DISQUE_X
                local z = p.z + PY.haut + DISQUE_Z
                for e, o in pairs(OBEL) do
                    if o.vu and not o.chute and o.k > 0.95 and IsValid(e) and e:GetLanceur() == r.roi then
                        render.StartBeam(15)
                        for i = 0, 14 do
                            local s = i / 14
                            pT:SetUnpacked(o.x + (x - o.x) * s, o.y + (y - o.y) * s, o.z + 326 + (z - o.z - 326) * s + 90 * sin(s * math.pi))
                            COL:SetUnpacked(255, 206, 110, 70 + 90 * max(0, sin(s * 14 - now * 5)))
                            render.AddBeam(pT, 5, 0.5, COL)
                        end
                        render.EndBeam()
                    end
                end
            end
        end
    end
    for _, r in pairs(ROIS) do if r.p and r.p.vu then DessinerBulle(r.p, r, now) end end
    if mien then cam.IgnoreZ(true) end               -- le Roi voit ses marques a travers sa pierre
    for e, s in pairs(SCEAUX) do
        if IsValid(e) and not e:IsDormant() and not (ARK_IsPlayerInvisible and e:IsPlayer() and ARK_IsPlayerInvisible(e)) then
            local q = e:GetPos()
            local k = Sortie((now - s.t0) / 0.35)
            local r = 46 + 60 * (1 - k)
            -- douze traits autour de lui ; ils s'eteignent un a un
            local n = ceil(12 * clamp((s.fin - now) / max(0.1, s.fin - s.t0), 0, 1))
            for i = 0, n - 1 do
                local a = i / 12 * TAU + now * 0.8
                local ca, sa = cos(a), sin(a)
                render.StartBeam(2)
                COL:SetUnpacked(255, 206, 110, 240 * k)
                pT:SetUnpacked(q.x + ca * r, q.y + sa * r, q.z + 4) render.AddBeam(pT, 6, 0, COL)
                pT:SetUnpacked(q.x + ca * (r + 16), q.y + sa * (r + 16), q.z + 4) render.AddBeam(pT, 2, 1, COL)
                render.EndBeam()
            end
            COL:SetUnpacked(226, 74, 44, 220 * k)
            Cercle(nil, q.x, q.y, q.z, r - 5, 4, 28)
        end
    end
    if mien then cam.IgnoreZ(false) end
end

-- ════════════════════════════════════════════════════════════════════════
--  LES TOUCHES DU ROI
-- ════════════════════════════════════════════════════════════════════════
local ENVOI = 0
local BINDS = { ["+attack"] = 1, ["+attack2"] = 2, ["+reload"] = 3 }

function MonRoi()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_SakinTrone", false) then return end
    for _, r in pairs(ROIS) do if r.roi == lp and r.trone and not r.chute then return r end end
end

local function Ordonner(r, touche)
    local now = CurTime()
    if now < ENVOI or now < (r.pret[touche] or 0) or LocalPlayer():GetNWBool("IsStunned", false) then return end
    ENVOI = now + 0.15
    net.Start("Ark_Sakin_Roi_Ordre")
    net.WriteUInt(touche, 2)
    net.SendToServer()
end

local TIENT                                 -- la touche du bras, tant qu'elle est enfoncee
hook.Add("PlayerBindPress", "Ark_Sakin_Roi", function(_, bind, presse, code)
    local touche = BINDS[string.lower(bind)]
    if not touche or not next(ROIS) then return end
    local r = MonRoi()
    if not r then return end
    if presse then
        if touche == 1 then TIENT = code end
        Ordonner(r, touche)
    end
    return true
end)

-- ════════════════════════════════════════════════════════════════════════
--  LA VUE DU ROI : reculee et haute, il voit sa pyramide et la zone. Un mur de la map l'arrete : elle ne passe pas derriere.
-- ════════════════════════════════════════════════════════════════════════
local VUE = { k = 0, d = 0, o = Vector(), origin = Vector(), angles = Angle(), fov = 90, drawviewer = true }
local trRecul = { mins = Vector(-14, -14, -14), maxs = Vector(14, 14, 14), mask = MASK_SOLID_BRUSHONLY }
local CROCHET = "Ark_Sakin_Roi"

local function Cede() return VUE.k > 0 or MonRoi() ~= nil end
local function AutreVue(ply)
    for nom, f in pairs(ARK_CAM_CEDE or {}) do
        if nom ~= "SakinRoi" and f(ply) then return true end
    end
    return false
end

-- Sa pyramide tient encore. Le trone (NWBool) peut arriver apres le message : la vue l'attend.
local function MaPyramide()
    local lp = LocalPlayer()
    for _, r in pairs(ROIS) do if r.roi == lp and not r.chute then return true end end
    return false
end

local function LacherVue()
    VUE.k, VUE.d, TIENT = 0, 0, nil
    if ARK_CAM_CEDE then ARK_CAM_CEDE.SakinRoi = nil end
    for _, h in ipairs({ "CalcView", "ShouldDrawLocalPlayer", "PreDrawViewModel", "PreDrawPlayerHands", "StartCommand" }) do hook.Remove(h, CROCHET) end
end

local function Voir(ply, _, angles, fov)
    if ply ~= LocalPlayer() then return end
    local r = MonRoi()
    local p = r and r.p
    local dt = FrameTime()
    VUE.k = math.Approach(VUE.k, p and 1 or 0, dt / (p and 1.2 or 0.7))
    if not ply:Alive() or VUE.k <= 0 and not r and not MaPyramide() then LacherVue() return end
    if AutreVue(ply) then return end
    if p then VUE.o:Set(PY.Oeil(p.x, p.y, p.z + PY.haut)) end
    -- regard leve : la vue reste au-dessus de la pierre
    ANG:SetUnpacked(max(angles.p, 8), angles.y, 0)
    local arriere = ANG:Forward()
    trRecul.start, trRecul.endpos = VUE.o, VUE.o - arriere * RO.recul
    local libre = util.TraceHull(trRecul).Fraction * RO.recul
    VUE.d = libre < VUE.d and libre or VUE.d + (libre - VUE.d) * min(1, dt * 5)
    local base = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(ply, angles, fov)
    local b = base and base.origin or ply:EyePos()
    local k = Lisse(VUE.k)
    VUE.origin:SetUnpacked(b.x + (VUE.o.x - arriere.x * VUE.d - b.x) * k, b.y + (VUE.o.y - arriere.y * VUE.d - b.y) * k, b.z + (VUE.o.z - arriere.z * VUE.d - b.z) * k)
    VUE.angles:SetUnpacked(angles.p, angles.y, 0)
    VUE.fov = base and base.fov or fov
    return VUE
end

local function Prendre()
    ARK_CAM_CEDE = ARK_CAM_CEDE or {}
    if ARK_CAM_CEDE.SakinRoi then return end
    ARK_CAM_CEDE.SakinRoi = Cede
    hook.Add("CalcView", CROCHET, Voir)
    hook.Add("ShouldDrawLocalPlayer", CROCHET, function() if VUE.k > 0 then return true end end)
    hook.Add("PreDrawViewModel", CROCHET, function() if VUE.k > 0 then return true end end)
    hook.Add("PreDrawPlayerHands", CROCHET, function() if VUE.k > 0 then return true end end)
    -- memes touches retenues que sur le serveur : pas de saccade
    hook.Add("StartCommand", CROCHET, function(ply, cmd)
        if ply ~= LocalPlayer() then return end
        local r = MonRoi()
        if not r then return end
        cmd:ClearMovement()
        cmd:RemoveKey(IN_JUMP)
        cmd:RemoveKey(IN_DUCK)
        if TIENT and not vgui.CursorVisible() then
            if input.IsButtonDown(TIENT) then Ordonner(r, 1) else TIENT = nil end
        end
    end)
end

local TOUCHES = { { "attack", "Bras", 1 }, { "attack2", "Revers", 2 }, { "reload", "Sceau", 3 }, { "touche:E", "Avalanche", 4 } }
local OMBRE, OR_, BLANC, GRIS, CYAN, VIDE = Color(0, 0, 0, 200), Color(232, 168, 72), Color(240, 244, 250), Color(176, 186, 202), Color(143, 208, 255), Color(12, 16, 22, 150)
local BISEAU = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function Texte(t, police, x, y, c)
    draw.SimpleText(t, police, x + 1, y + 1, OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(t, police, x, y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
local function Barre(x, y, w, h, c)
    if w <= h then return end
    local b = BISEAU
    b[1].x, b[1].y, b[2].x, b[2].y, b[3].x, b[3].y, b[4].x, b[4].y = x + h, y, x + w, y, x + w - h, y + h, x, y + h
    surface.SetDrawColor(c)
    surface.DrawPoly(b)
end

local function Ecran()
    if not next(ROIS) then hook.Remove("HUDPaint", "Ark_Sakin_Roi") return end
    local r, now = MonRoi(), CurTime()
    if not r or not ARK_UI then return end
    local s = ScrH() / 1080
    local cx, y = ScrW() / 2, ScrH() - 196 * s
    draw.NoTexture()
    -- la garde : douze quartiers, comme le disque
    local reste, debout = Garde(r, now), 0
    for e, o in pairs(OBEL) do if not o.chute and IsValid(e) and e:GetLanceur() == r.roi then debout = debout + 1 end end
    local n = ceil(12 * reste / r.dure - 0.001)
    local w, e = 17 * s, 4 * s
    local x0 = cx - (12 * w + 11 * e) / 2
    for i = 0, 11 do Barre(x0 + i * (w + e), y - 40 * s, w, 5 * s, i < n and CYAN or VIDE) end
    Texte(string.format("Le temple tient %.1f s   ·   Obélisques %d/4", reste, debout), ARK_UI.F("Tiny"), cx, y - 52 * s, BLANC)
    draw.NoTexture()
    for i = 1, 4 do
        local t = TOUCHES[i]
        local x = cx + (i - 2.5) * 104 * s
        local attente = (r.pret[t[3]] or 0) - now
        local pret = attente <= 0
        Texte(ARK_COMBAT and ARK_COMBAT.NomCommande and ARK_COMBAT.NomCommande(t[1]) or "?", ARK_UI.F("Small"), x, y - 14 * s, pret and OR_ or GRIS)
        Texte(pret and t[2] or string.format("%.1f s", attente), ARK_UI.F("Tiny"), x, y + 5 * s, pret and BLANC or GRIS)
        draw.NoTexture()
        local l = 72 * s
        Barre(x - l / 2, y + 17 * s, l, 4 * s, VIDE)
        Barre(x - l / 2, y + 17 * s, l * (pret and 1 or 1 - clamp(attente / max(0.1, r.duree[t[3]] or 1), 0, 1)), 4 * s, OR_)
    end
end

OR.Module("roi", { maj = Maj, opaque = Opaque, translucide = Translucide })
-- branche seulement chez le Roi, le temps de sa pyramide
function SAKIN_ROI.Afficher()
    hook.Add("HUDPaint", "Ark_Sakin_Roi", Ecran)
    Prendre()
end

