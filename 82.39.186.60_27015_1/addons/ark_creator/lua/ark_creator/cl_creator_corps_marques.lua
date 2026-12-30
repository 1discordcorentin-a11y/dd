-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/cl_creator_corps_marques.lua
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

--  LES CICATRICES DU CORPS, chez le joueur : lire la peau de la tenue, y projeter le dessin, le dessiner.
--
--  1. LIRE. Les triangles de peau de la tenue portée viennent de ses fichiers (.mdl, .vvd, .dx90.vtx) et de l'alpha de sa
--     texture (alpha plein et blanc = teinté par la carnation = peau). util.GetModelMeshes ferait la même chose en 70 à 120 ms d'un
--     coup ; ici la lecture est étalée, une milliseconde par image, et ne garde que les membres qui portent une cicatrice.
--  2. PROJETER. Chaque point de peau a une place sur le corps (le long de l'os, autour de l'os). On déroule la peau autour
--     de cette place : c'est là que le dessin se lit. Les triangles sans dessin sont jetés.
--  3. DESSINER. Le petit maillage est habillé par les os du joueur, comme sa tenue, et dessiné juste après elle. Il ne
--     peint pas une couleur : il RETIRE de la lumière à ce qui est déjà à l'écran. L'ombre, la nuit et la carnation
--     suivent donc toutes seules.
--
--  La tenue, sa texture et sa matière ne sont jamais modifiées : aucune cicatrice ne peut passer sur quelqu'un d'autre par
--  la réserve de matières, et un personnage sans cicatrice ne change pas d'un pixel.
-- ───────────────────────────────────────────────────────────────

local CM = ARK_MARQUES_CORPS
if not CM then return end

local byte, sub, lower, find = string.byte, string.sub, string.lower, string.find
local floor, min, max, abs, sqrt = math.floor, math.min, math.max, math.abs, math.sqrt
local atan2, pi = math.atan2, math.pi
local DEUX_PI = pi * 2

local BUDGET         = .0010   -- secondes de préparation par image, en jeu
local BUDGET_ECRAN   = .0040   -- la même chose dans le créateur, où l'on attend le résultat
local DISTANCE       = 700     -- au-delà, une cicatrice fait dix pixels ; c'est aussi le premier LOD des tenues
local SRGB           = 1 / 2.2 -- une part de lumière vers la valeur que la carte graphique relira
local DECOLLE        = .025    -- écart à la peau, en unités : évite que les deux surfaces se battent
local ATTENTE_DISQUE = 20      -- secondes avant de renoncer à un fichier
local PLACES         = 48      -- maillages gardés en même temps
local PEAUX          = 3       -- tenues dont la peau lue reste en mémoire
local TRI_PAR_MAILLE = 400     -- un maillage plus gros coûterait une saccade à la création
local TRI_MAX        = 6000    -- garde-fou par cicatrice

-- ── LECTURE BINAIRE ──
local function U16(s, i) local a, b = byte(s, i, i + 1) return a + b * 256 end
local function I32(s, i)
    local a, b, c, d = byte(s, i, i + 3)
    local n = a + b * 256 + c * 65536 + d * 16777216
    return n >= 2147483648 and n - 4294967296 or n
end
local PUIS = {}
for e = 1, 255 do PUIS[e] = 2 ^ (e - 127) end
local function F32(s, i)
    local a, b, c, d = byte(s, i, i + 3)
    local e = (d % 128) * 2 + floor(c / 128)
    if e == 0 then return 0 end
    local v = (1 + ((c % 128) * 65536 + b * 256 + a) / 8388608) * PUIS[e]
    return d >= 128 and -v or v
end
local function Chaine(s, i)
    local f = find(s, "\0", i, true)
    return f and sub(s, i, f - 1) or ""
end

-- Le travail étalé : dans une coroutine, on rend la main dès que le temps de cette image est dépensé.
local limite = 0
local function Souffler()
    if SysTime() > limite and coroutine.running() then coroutine.yield() end
end

-- Les fichiers d'une tenue sont lus HORS du fil de jeu, et cherchés d'abord dans les articles Workshop, où elles sont
-- toutes. Mesuré en jeu : chercher dans "GAME" fouille chaque dossier de addons/ et fige l'image de 11 à 60 ms ; dans
-- "WORKSHOP", 0,08 ms. Rend le texte entier, ou nil.
local disque = false                                        -- la coroutine attend le disque : inutile de la relancer dans cette image
local function Lire(chemin)
    if not coroutine.running() then return file.Read(chemin, "GAME") end
    for passe = 1, 2 do
        local fini, texte = false, nil
        file.AsyncRead(chemin, passe == 1 and "WORKSHOP" or "GAME", function(_, _, statut, s)
            fini, texte = true, statut == FSASYNC_OK and s or nil
        end)
        local fin = SysTime() + ATTENTE_DISQUE
        while not fini and SysTime() < fin do
            disque = true
            coroutine.yield()
        end
        if texte then return texte end
    end
end
local function Bloc(s, pos, n)
    if pos < 0 or n < 0 or pos + n > #s then return nil end
    return sub(s, pos + 1, pos + n)
end

-- ── LA TENUE : os, matières, parties ──
local tenues = {}

local function LireTenue(modele)
    local t = tenues[modele]
    if t ~= nil then return t end
    tenues[modele] = false
    local b = Lire(modele)
    if not b or sub(b, 1, 4) ~= "IDST" then return false end
    Souffler()

    t = { os = {}, parent = {}, bind = {}, num = {}, mats = {}, parties = {} }
    local n, o = I32(b, 157), I32(b, 161)
    for k = 0, n - 1 do
        local p = o + 216 * k + 1
        local nom = Chaine(b, p + I32(b, p))
        t.os[k], t.num[nom], t.parent[k] = nom, k, I32(b, p + 4)
        local m = {}
        for j = 0, 11 do m[j + 1] = F32(b, p + 96 + j * 4) end
        t.bind[k] = m
    end
    t.nbOs = n

    local noms, dossiers = {}, {}
    local nt, ot = I32(b, 205), I32(b, 209)
    for k = 0, nt - 1 do
        local p = ot + 64 * k + 1
        noms[k] = string.gsub(Chaine(b, p + I32(b, p)), "\\", "/")
    end
    local nc, oc = I32(b, 213), I32(b, 217)
    for k = 0, nc - 1 do
        dossiers[k + 1] = string.Trim((string.gsub(Chaine(b, I32(b, oc + 4 * k + 1) + 1), "\\", "/")), "/")
    end
    local nref, nfam, os_ = I32(b, 221), I32(b, 225), I32(b, 229)
    t.nbSkins = nfam
    t.dossiers, t.noms = dossiers, noms
    for s = 0, max(nfam, 1) - 1 do
        local l = {}
        for r = 0, nref - 1 do l[r] = U16(b, os_ + (s * nref + r) * 2 + 1) end
        t.mats[s] = l
    end

    for a = 0, I32(b, 233) - 1 do
        local bp = I32(b, 237) + a * 16 + 1
        local partie = { formes = {}, nb = I32(b, bp + 4), base = I32(b, bp + 8) }
        for k = 0, partie.nb - 1 do
            local mo = bp + I32(b, bp + 12) + 148 * k
            local mailles = {}
            for q = 0, I32(b, mo + 72) - 1 do
                local me = mo + I32(b, mo + 76) + q * 116
                mailles[q] = { mat = I32(b, me), nv = I32(b, me + 8), base = I32(b, mo + 84) / 48 + I32(b, me + 12) }
            end
            partie.formes[k] = mailles
        end
        t.parties[a] = partie
    end

    -- La famille de chaque os : le premier os standard en remontant, sans le préfixe ni le côté.
    t.famille, t.coteOs = {}, {}
    local prefixe = "ValveBiped.Bip01_"
    for k = 0, n - 1 do
        local j = k
        while j >= 0 and sub(t.os[j], 1, #prefixe) ~= prefixe do j = t.parent[j] end
        local nom = j >= 0 and sub(t.os[j], #prefixe + 1) or ""
        local c = sub(nom, 1, 2)
        t.coteOs[k] = c == "L_" and 1 or c == "R_" and 2 or 0
        t.famille[k] = t.coteOs[k] > 0 and sub(nom, 3) or nom
    end
    tenues[modele] = t
    return t
end

-- ── LA PEAU : ce que dit la texture ──
--
-- Une tenue garde sa peau en BLANC PUR sous un alpha plein : c'est la carnation du joueur qui la teinte. Relevé sur les
-- 684 tenues à masque : le blanc est exact partout. L'alpha seul ne suffit pas : 121 tenues n'ont pas de masque du tout
-- (alpha plein partout), et une cicatrice s'y poserait sur le manteau. Celles-là ne portent rien, sauf CM.SANS_MASQUE.
local peaux = {}
local BLOC = { [13] = 8, [14] = 16, [15] = 16, [20] = 8 }     -- DXT1, DXT3, DXT5, DXT1 à un bit d'alpha
local PIXEL = { [0] = 4, [1] = 4, [12] = 4 }        -- RGBA, ABGR, BGRA : octets par pixel
local RANG_ALPHA = { [0] = 4, [1] = 1, [12] = 4 }
local BLANC = 200                                    -- de 0 à 255, sur la plus sombre des trois couleurs

-- Une image d'environ `vise` pixels de côté, prise dans les réductions du VTF.
local function LireVTF(rel, vise)
    local f = Lire("materials/" .. rel .. ".vtf")
    local e = f and Bloc(f, 0, 80)
    if not e or sub(e, 1, 4) ~= "VTF\0" then return nil end
    local mineur, tete = I32(e, 9), I32(e, 13)
    local W, H, images = U16(e, 17), U16(e, 19), max(1, U16(e, 25))
    local fmt, mips = I32(e, 53), byte(e, 57)
    local bloc, pixel = BLOC[fmt], PIXEL[fmt]
    if not bloc and not pixel then return nil end
    local function Poids(w, h)
        if bloc then return max(1, floor((w + 3) / 4)) * max(1, floor((h + 3) / 4)) * bloc end
        return w * h * pixel
    end
    local debut
    if mineur >= 3 then
        local t = Bloc(f, 0, tete)
        for r = 0, (t and I32(t, 69) or 0) - 1 do
            local p = 81 + 8 * r
            if byte(t, p) == 48 and byte(t, p + 1) == 0 and byte(t, p + 2) == 0 then debut = I32(t, p + 4) end
        end
    else
        local lw, lh = byte(e, 62), byte(e, 63)
        debut = tete + (I32(e, 58) == 13 and max(1, floor((lw + 3) / 4)) * max(1, floor((lh + 3) / 4)) * 8 or 0)
    end
    if not debut then return nil end
    local niveau = 0
    while niveau < mips - 1 and max(W, H) / 2 ^ niveau > vise do niveau = niveau + 1 end
    for j = mips - 1, niveau + 1, -1 do
        debut = debut + Poids(max(1, floor(W / 2 ^ j)), max(1, floor(H / 2 ^ j))) * images
    end
    local w, h = max(1, floor(W / 2 ^ niveau)), max(1, floor(H / 2 ^ niveau))
    local d = Bloc(f, debut, Poids(w, h))
    if not d then return nil end
    return { d = d, w = w, h = h, fmt = fmt, bloc = bloc, pixel = pixel, vu = {} }
end

local function Couleur565(c)
    return floor(c / 2048) * 255 / 31, floor(c / 32) % 64 * 255 / 63, c % 32 * 255 / 31
end

-- Les seize pixels d'un bloc DXT, gardés une fois lus : vrai = peau.
local function BlocPeau(t, k)
    local v = t.vu[k]
    if v then return v end
    v = {}
    local p = k * t.bloc + 1
    local q = t.bloc == 16 and p + 8 or p                  -- la partie couleur
    local c0, c1 = U16(t.d, q), U16(t.d, q + 2)
    local a, b, c = Couleur565(c0)
    local d, e, f = Couleur565(c1)
    local quatre = t.bloc == 16 or c0 > c1
    local blanc = {}
    for j = 0, 3 do
        local x = j == 0 and 0 or j == 1 and 1 or quatre and (j - 1) / 3 or .5
        blanc[j] = min(a + (d - a) * x, b + (e - b) * x, c + (f - c) * x) > BLANC and (quatre or j < 3)
    end
    for y = 0, 3 do
        local l = byte(t.d, q + 4 + y)
        for x = 0, 3 do
            v[y * 4 + x] = blanc[l % 4]
            l = floor(l / 4)
        end
    end
    if t.fmt == 15 then
        local a0, a1 = byte(t.d, p, p + 1)
        local pal = { [0] = a0, a1 }
        for j = 1, 6 do
            pal[j + 1] = a0 > a1 and ((7 - j) * a0 + j * a1) / 7 or (j < 5 and ((5 - j) * a0 + j * a1) / 5 or (j == 5 and 0 or 255))
        end
        for g = 0, 1 do
            local x, y, z = byte(t.d, p + 2 + g * 3, p + 4 + g * 3)
            local bits = x + y * 256 + z * 65536
            for j = 0, 7 do
                if pal[bits % 8] < 128 then v[g * 8 + j] = false end
                bits = floor(bits / 8)
            end
        end
    elseif t.fmt == 14 then
        for j = 0, 7 do
            local x = byte(t.d, p + j)
            if x % 16 < 8 then v[j * 2] = false end
            if x < 128 then v[j * 2 + 1] = false end
        end
    end
    t.vu[k] = v
    return v
end

local function EstPeau(t, u, v)
    local x, y = floor((u % 1) * t.w), floor((v % 1) * t.h)
    if x >= t.w then x = t.w - 1 end
    if y >= t.h then y = t.h - 1 end
    if t.pixel then
        local p, r = (y * t.w + x) * t.pixel + 1, RANG_ALPHA[t.fmt]
        if byte(t.d, p + r - 1) < 128 then return false end
        local o = r == 1 and 1 or 0
        return min(byte(t.d, p + o), byte(t.d, p + o + 1), byte(t.d, p + o + 2)) > BLANC
    end
    local bw = max(1, floor((t.w + 3) / 4))
    return BlocPeau(t, floor(y / 4) * bw + floor(x / 4))[(y % 4) * 4 + x % 4]
end

-- La texture a-t-elle un masque, c'est-à-dire au moins un pixel sans alpha ?
local function Masque(t)
    if t.fmt == 13 then return false end
    if t.pixel then
        for i = RANG_ALPHA[t.fmt], #t.d, t.pixel do if byte(t.d, i) < 128 then return true end end
        return false
    end
    for p = 1, #t.d - t.bloc + 1, t.bloc do
        if t.fmt == 15 then
            local a0, a1 = byte(t.d, p, p + 1)
            if a0 < 128 or a1 < 128 then return true end
        elseif t.fmt == 14 then
            for j = 0, 7 do if byte(t.d, p + j) < 128 then return true end end
        elseif U16(t.d, p) <= U16(t.d, p + 2) then
            for j = 4, 7 do
                local l = byte(t.d, p + j)
                for _ = 1, 4 do if l % 4 == 3 then return true end l = floor(l / 4) end
            end
        end
    end
    return false
end

-- La matière d'une tenue porte de la peau si c'est la première (celle que ARK_ApplyBodySkinColor teinte), ou si elle est
-- teintée par la couleur du joueur (147 tenues ont leurs bras sur une autre matière que la première).
local function PeauDe(t, k)
    for i = 1, max(1, #t.dossiers) do
        local d = t.dossiers[i] or ""
        local chemin = lower((d ~= "" and d .. "/" or "") .. (t.noms[k] or ""))
        local cle = chemin .. (k == 0 and "*" or "")
        if peaux[cle] ~= nil then return peaux[cle] end
        local txt = Lire("materials/" .. chemin .. ".vmt")
        if txt then
            local base = string.match(txt, '%$[bB][aA][sS][eE][tT][eE][xX][tT][uU][rR][eE]"?%s+"?([^"\r\n]+)')
            local bas = lower(txt)
            local teintee = k == 0 or (find(bas, "playercolor", 1, true)
                and find(bas, '%$blendtintbybasealpha"?%s+"?1') ~= nil)
            local tex
            if base and teintee then
                base = lower((string.gsub(string.Trim((string.gsub(base, "\\", "/"))), "%.vtf$", "")))
                tex = LireVTF(base, 256)
                if tex and (CM.PAS_PEAU[base] or not CM.SANS_MASQUE[base] and not Masque(tex)) then tex = nil end
            end
            peaux[cle] = tex or false
            Souffler()
            return peaux[cle]
        end
    end
    return false
end

-- ── LES MEMBRES ──
-- Les os dont les sommets comptent pour un membre. Une balafre posée sur le bras peut passer le coude.
local ADMIS = {
    bras   = { UpperArm = 1, Bicep = 1, Elbow = 1, Shoulder = 1, Forearm = 1, Ulna = 1, Wrist = 1, Clavicle = 1, Trapezius = 1,
               Latt = 1, Pectoral = 1, Spine4 = 2 },
    avant  = { UpperArm = 1, Bicep = 1, Elbow = 1, Forearm = 1, Ulna = 1, Wrist = 1, Hand = 1 },
    cuisse = { Thigh = 1, Quadricep = 1, Calf = 1, Pelvis = 2 },
    mollet = { Thigh = 1, Quadricep = 1, Calf = 1, Foot = 1 },
    tronc  = { Pelvis = 2, Spine = 2, Spine1 = 2, Spine2 = 2, Spine4 = 2, Neck1 = 2, Clavicle = 2, Trapezius = 2, Latt = 2,
               Pectoral = 2, UpperArm = 2, Bicep = 2, Shoulder = 2 },
}
local ETENDUE = { bras = { -.45, 1.7, 4.6 }, avant = { -.8, 1.15, 4 }, cuisse = { 0, 1.6, 6.5 }, mollet = { -.6, 1.05, 5.5 },
                  tronc = { 0, 1, 10 } }

-- Le repère d'un membre dans CETTE tenue : une matrice (12 nombres) qui rend (le long, devant, dehors).
local function Repere(t, membre, cote)
    local M = CM.MEMBRES[membre]
    local p = "ValveBiped.Bip01_" .. (cote == 1 and "L_" or cote == 2 and "R_" or "")
    local a, b = t.num[p .. M.a], t.num[p .. M.b]
    if not a or not b then return nil end
    local function Origine(k)          -- l'inverse d'une matrice rigide : -Rt.T
        local m = t.bind[k]
        return -(m[1] * m[4] + m[5] * m[8] + m[9] * m[12]), -(m[2] * m[4] + m[6] * m[8] + m[10] * m[12]),
               -(m[3] * m[4] + m[7] * m[8] + m[11] * m[12])
    end
    local ax, ay, az = Origine(a)
    local bx, by, bz = Origine(b)
    local admis = {}
    for k = 0, t.nbOs - 1 do
        local x = ADMIS[membre][t.famille[k]]
        admis[k] = x ~= nil and (x == 2 or t.coteOs[k] == cote)
    end
    local e = ETENDUE[membre]
    local r = { membre = membre, cote = cote, admis = admis, s0 = e[1], s1 = e[2], r2 = e[3] * e[3] }
    if membre == "tronc" then
        r.L = bz - az
        r.m = { 0, 0, 1, -az, 0, -1, 0, by, 1, 0, 0, 0 }
    else
        r.L = sqrt((bx - ax) ^ 2 + (by - ay) ^ 2 + (bz - az) ^ 2)
        local m, c = t.bind[a], cote == 2 and -1 or 1
        r.m = { m[1], m[2], m[3], m[4], -m[5], -m[6], -m[7], -m[8], c * m[9], c * m[10], c * m[11], c * m[12] }
    end
    return r
end

-- ── LIRE LA PEAU D'UN MEMBRE ──
-- Où le tissu passe-t-il devant la peau ? Bien des tenues gardent un corps entier dessous. Les triangles de tissu sont rangés
-- par cases (1,5 unité sur 15 degrés autour du membre). Relevé pour le mannequin d'un écran de réglage seulement.
local CASE_H, CASE_A = 1.5, pi / 12
local function Ecart(d) return d > pi and d - 2 * pi or d < -pi and d + 2 * pi or d end
local function Couvrir(p, a, b, c)
    local S, d1, C = p.S, p.D[a], p.C
    local d2, d3 = d1 + Ecart(p.D[b] - d1), d1 + Ecart(p.D[c] - d1)
    for h = floor(min(S[a], S[b], S[c]) * p.L / CASE_H), floor(max(S[a], S[b], S[c]) * p.L / CASE_H) do
        for i = floor(min(d1, d2, d3) / CASE_A), floor(max(d1, d2, d3) / CASE_A) do
            local k = h * 64 + i % 24
            local l = C[k]
            if not l then l = {} C[k] = l end
            l[#l + 1] = { a, b, c }
        end
    end
end
-- Un point de peau est-il sous un de ces triangles ?
local function Cache(p, v)
    local S, D, R, h, d = p.S, p.D, p.R, p.S[v], p.D[v]
    for _, t in ipairs(p.C[floor(h * p.L / CASE_H) * 64 + floor(d / CASE_A) % 24] or {}) do
        local a, b, c = t[1], t[2], t[3]
        local xa, xb, xc = Ecart(D[a] - d), Ecart(D[b] - d), Ecart(D[c] - d)
        local ya, yb, yc = S[a] - h, S[b] - h, S[c] - h
        local ka, kb, kc = xb * yc - xc * yb, xc * ya - xa * yc, xa * yb - xb * ya
        local aire = ka + kb + kc
        if abs(aire) > 1e-9 and ka * aire >= 0 and kb * aire >= 0 and kc * aire >= 0
           and (ka * R[a] + kb * R[b] + kc * R[c]) / aire > R[v] + .03 then return true end
    end
    return false
end
-- La part d'une cicatrice qui reste devant le tissu, de 0 à 1.
local function Devant(p, r)
    local n, vus = 0, 0
    for i = 1, r.n do
        local v = r.V[i]
        if v > 0 then
            n = n + 1
            if not Cache(p, v) then vus = vus + 1 end
            if n % 96 == 0 then Souffler() end
        end
    end
    return n > 0 and vus / n or 1
end

-- groupes = la forme choisie pour chaque partie (bodygroups) ; voir = relever aussi le tissu. Rend { [clé de membre] = morceau de peau }.
local function LirePeau(modele, skin, groupes, voulus, voir)
    local t = LireTenue(modele)
    if not t then return nil end
    local racine = sub(modele, 1, -5)
    local fv = Lire(racine .. ".vvd")
    local fx = fv and Lire(racine .. ".dx90.vtx")
    if not fx then return nil end
    local out, reps = {}, {}
    for cle, v in pairs(voulus) do
        local r = Repere(t, v[1], v[2])
        if r then
            r.p = { X = {}, Y = {}, Z = {}, NX = {}, NY = {}, NZ = {}, U = {}, V = {}, B = {}, P1 = {}, P2 = {}, S = {}, D = {}, F = {},
                    T = {}, C = voir and {}, R = voir and {}, n = 0, nt = 0, L = r.L, membre = v[1], cote = v[2] }
            out[cle], reps[#reps + 1] = r.p, r
        end
    end
    local ev = Bloc(fv, 0, 64)
    local debut, nfix, ofix = I32(ev, 57), I32(ev, 49), I32(ev, 53)
    local fixes
    if nfix > 0 then
        fixes = {}
        local s, place = Bloc(fv, ofix, nfix * 12), 0
        for k = 0, nfix - 1 do
            local src, nb = I32(s, k * 12 + 5), I32(s, k * 12 + 9)
            fixes[#fixes + 1] = { place, src, nb }
            place = place + nb
        end
    end
    local nbReps = #reps
    local mats = t.mats[skin] or t.mats[0]

    -- Un paquet de sommets : `s` = le texte lu, `premier` = le numéro du premier dans la maille.
    local function Sommets(s, nb, premier)
        for i = 0, nb - 1 do
            local o = i * 48 + 1
            local b1, b2, b3 = byte(s, o + 12, o + 14)
            local x, y, z
            for k = 1, nbReps do
                local r = reps[k]
                if r.admis[b1] then
                    if not x then x, y, z = F32(s, o + 16), F32(s, o + 20), F32(s, o + 24) end
                    local m = r.m
                    local h = (m[1] * x + m[2] * y + m[3] * z + m[4]) / r.L
                    if h > r.s0 and h < r.s1 then
                        local av = m[5] * x + m[6] * y + m[7] * z + m[8]
                        local de = m[9] * x + m[10] * y + m[11] * z + m[12]
                        if av * av + de * de < r.r2 then
                            local p = r.p
                            local n = p.n + 1
                            p.n = n
                            local nx, ny, nz = F32(s, o + 28), F32(s, o + 32), F32(s, o + 36)
                            p.X[n], p.Y[n], p.Z[n], p.NX[n], p.NY[n], p.NZ[n] = x, y, z, nx, ny, nz
                            p.U[n], p.V[n] = F32(s, o + 40), F32(s, o + 44)
                            local nbo = byte(s, o + 15)
                            p.B[n] = b1 + (nbo > 1 and b2 or b1) * 256 + (nbo > 2 and b3 or b1) * 65536
                            p.P1[n], p.P2[n] = F32(s, o), nbo > 1 and F32(s, o + 4) or 0
                            p.S[n], p.D[n] = h, atan2(de, av)
                            if voir then p.R[n] = sqrt(av * av + de * de) end
                            -- la normale regarde-t-elle vers l'extérieur du membre ?
                            p.F[n] = av * (m[5] * nx + m[6] * ny + m[7] * nz) + de * (m[9] * nx + m[10] * ny + m[11] * nz)
                            r.idx[premier + i] = n
                        end
                    end
                end
            end
        end
    end

    local function Tranche(place, nb, premier)        -- place dans l'ordre du modèle
        if not fixes then
            local s = Bloc(fv, debut + place * 48, nb * 48)
            if s then Sommets(s, nb, premier) end
            return
        end
        for _, fi in ipairs(fixes) do
            local a, z = max(place, fi[1]), min(place + nb, fi[1] + fi[3])
            if a < z then
                local s = Bloc(fv, debut + (fi[2] + a - fi[1]) * 48, (z - a) * 48)
                if s then Sommets(s, z - a, premier + a - place) end
            end
        end
    end

    local vtx = Bloc(fx, 0, 36)
    local obp = I32(vtx, 33)
    for a = 0, #t.parties do
        local partie = t.parties[a]
        if not partie then break end
        local forme = partie.nb > 0 and (groupes[a] or 0) % partie.nb or 0
        local mailles = partie.formes[forme]
        if mailles then
            local bp = obp + 8 * a
            local mo = bp + I32(Bloc(fx, bp, 8), 5) + 8 * forme
            local em = Bloc(fx, mo, 8)
            local lod = mo + I32(em, 5)
            local el = I32(em, 1) > 0 and Bloc(fx, lod, 8)
            for q = 0, (el and I32(el, 1) or 0) - 1 do
                local ma = mailles[q]
                local tex = ma and PeauDe(t, mats[ma.mat] or ma.mat)
                if ma and (tex or voir) then
                    for k = 1, nbReps do reps[k].idx = {} end
                    local avant = 0
                    for k = 1, nbReps do avant = avant + reps[k].p.n end
                    for d = 0, ma.nv - 1, 96 do
                        Tranche(ma.base + d, min(96, ma.nv - d), d)
                        Souffler()
                    end
                    local apres = 0
                    for k = 1, nbReps do apres = apres + reps[k].p.n end
                    if apres > avant then
                        local me = lod + I32(el, 5) + 9 * q
                        local eg = Bloc(fx, me, 9)
                        local ng, og = I32(eg, 1), I32(eg, 5)
                        -- Un groupe fait 25 octets, 33 pour les modèles compilés avec les tables de topologie.
                        local pas = 25
                        if ng > 1 then
                            local x = Bloc(fx, me + og + 25, 16)
                            if not x or I32(x, 1) <= 0 or I32(x, 1) > 65535 or I32(x, 9) <= 0 or I32(x, 9) % 3 ~= 0
                               or I32(x, 5) <= 0 or I32(x, 5) > 33554432 then pas = 33 end
                        end
                        for g = 0, ng - 1 do
                            local sg = me + og + pas * g
                            local es = Bloc(fx, sg, 16)
                            local nv, ov, ni, oi = I32(es, 1), I32(es, 5), I32(es, 9), I32(es, 13)
                            if nv > 0 and ni > 0 and ni % 3 == 0 then
                                local sv, si = Bloc(fx, sg + ov, nv * 9), Bloc(fx, sg + oi, ni * 2)
                                for i = 0, (sv and si) and ni - 3 or -1, 3 do
                                    local i1, i2, i3 = U16(si, i * 2 + 1), U16(si, i * 2 + 3), U16(si, i * 2 + 5)
                                    local v1, v2, v3 = U16(sv, i1 * 9 + 5), U16(sv, i2 * 9 + 5), U16(sv, i3 * 9 + 5)
                                    for k = 1, nbReps do
                                        local idx, p = reps[k].idx, reps[k].p
                                        local n1, n2, n3 = idx[v1], idx[v2], idx[v3]
                                        if n1 and n2 and n3 and p.F[n1] + p.F[n2] + p.F[n3] > 0 then
                                            if tex and EstPeau(tex, (p.U[n1] + p.U[n2] + p.U[n3]) / 3, (p.V[n1] + p.V[n2] + p.V[n3]) / 3) then
                                                local c, T = p.nt * 3, p.T
                                                T[c + 1], T[c + 2], T[c + 3] = n1, n2, n3
                                                p.nt = p.nt + 1
                                            elseif voir then
                                                Couvrir(p, n1, n2, n3)
                                            end
                                        end
                                    end
                                    if i % 96 == 0 then Souffler() end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return out, t
end

-- ── DÉROULER LA PEAU ──
-- La longueur de peau parcourue en tournant autour d'un membre, à une hauteur donnée : 48 pas.
local PAS = 48
local anneaux = {}
local function Rayon(texte, ligne, col)
    local i = (ligne * CM.CORPS_NT + col % CM.CORPS_NT) * 2 + 1
    return tonumber(sub(texte, i, i + 1)) / 10
end
local function Anneau(femme, membre, s)
    local s0 = CM.CORPS_S0[membre] or 0
    local h = math.Clamp((s - s0) / (1 - s0) * CM.CORPS_NS - .5, 0, CM.CORPS_NS - 1)
    local rang = floor(h * 4 + .5)                         -- un quart de ligne suffit, et l'anneau se garde
    local cle = (femme and "femme/" or "homme/") .. membre .. rang
    local a = anneaux[cle]
    if a then return a end
    local texte = CM.CORPS[(femme and "femme/" or "homme/") .. membre]
    h = rang / 4
    local l0 = floor(h)
    local l1, k = min(l0 + 1, CM.CORPS_NS - 1), h - l0
    a = { [0] = 0 }
    local px, py
    for i = 0, PAS do
        local c = i / PAS * CM.CORPS_NT - .5               -- la valeur d'une case est celle de son milieu
        local c0 = floor(c)
        local f = c - c0
        local r = (Rayon(texte, l0, c0) * (1 - f) + Rayon(texte, l0, c0 + 1) * f) * (1 - k)
                + (Rayon(texte, l1, c0) * (1 - f) + Rayon(texte, l1, c0 + 1) * f) * k
        local x, y = math.cos(i / PAS * DEUX_PI) * r, math.sin(i / PAS * DEUX_PI) * r
        if px then a[i] = a[i - 1] + sqrt((x - px) ^ 2 + (y - py) ^ 2) end
        px, py = x, y
    end
    anneaux[cle] = a
    return a
end
local function Arc(a, angle)
    local x = (angle % DEUX_PI) / DEUX_PI * PAS
    local i = floor(x)
    if i >= PAS then return a[PAS] end
    return a[i] + (a[i + 1] - a[i]) * (x - i)
end

-- Où le dessin a-t-il de l'encre ? Une grille grossière, lue une fois dans l'atlas. Un triangle qui n'en touche pas ne
-- sert à rien : une balafre ne couvre que le cinquième de sa case.
local atlas
local function Encre(id)
    local d = CM.DESSINS[id]
    if d.encre ~= nil then return d.encre end
    if atlas == nil then atlas = LireVTF(CM.ATLAS, CM.ATLAS_T / 8) or false end
    if not atlas then return nil end                        -- texture pas encore là : on redemandera
    local k = atlas.w / CM.ATLAS_T
    local x0, y0 = floor(d.x * k), floor(d.y * k)
    local w, h = max(1, floor(d.w * k)), max(1, floor(d.h * k))
    local g, bw = { w = w, h = h, nb = 0, plein = {} }, floor((atlas.w + 3) / 4)
    local plein = g.plein
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local X, Y = x0 + x, y0 + y
            local p = (floor(Y / 4) * bw + floor(X / 4)) * 8 + 1
            local c0, c1 = U16(atlas.d, p), U16(atlas.d, p + 2)
            local v0, v1 = floor(c0 / 32) % 64, floor(c1 / 32) % 64
            local q = floor(byte(atlas.d, p + 4 + Y % 4) / 4 ^ (X % 4)) % 4
            local v = q == 0 and v0 or q == 1 and v1 or (c0 > c1 and (q == 2 and (2 * v0 + v1) / 3 or (v0 + 2 * v1) / 3)
                      or (q == 2 and (v0 + v1) / 2 or 0))
            if v >= 2 then plein[y * w + x] = true g.nb = g.nb + 1 end
        end
        if y % 4 == 0 then Souffler() end
    end
    for y = 0, h - 1 do                                     -- une case de marge tout autour
        for x = 0, w - 1 do
            for j = max(0, y - 1), min(h - 1, y + 1) do
                for i = max(0, x - 1), min(w - 1, x + 1) do
                    if plein[j * w + i] then g[y * w + x] = true end
                end
            end
        end
    end
    d.encre = g
    return g
end

local function PlaceDe(m, femme)
    local Z = CM.ZONES[m.zone]
    local z = femme and Z.femme or Z
    return z.s0 + (z.s1 - z.s0) * m.s / 100, math.rad(Z.centre + (m.a / 360 - .5) * Z.tour)
end
CM.PlaceDe = PlaceDe

-- Un point neuf entre deux points de peau : place, normale, et les trois os qui pèsent le plus.
local function Os3(p, i)
    if i < 0 then return p.ajout[-i] end
    local b, w1, w2 = p.B[i], p.P1[i], p.P2[i]
    return { p.X[i], p.Y[i], p.Z[i], p.NX[i], p.NY[i], p.NZ[i],
             { { b % 256, w1 }, { floor(b / 256) % 256, w2 }, { floor(b / 65536), max(0, 1 - w1 - w2) } } }
end
local function Entre(r, i, j, k)
    local a, b = Os3(r, i), Os3(r, j)
    local n = {}
    for x = 1, 6 do n[x] = a[x] + (b[x] - a[x]) * k end
    local poids, l = {}, {}
    for _, o in ipairs(a[7]) do poids[o[1]] = (poids[o[1]] or 0) + o[2] * (1 - k) end
    for _, o in ipairs(b[7]) do poids[o[1]] = (poids[o[1]] or 0) + o[2] * k end
    for o, w in pairs(poids) do l[#l + 1] = { o, w } end
    table.sort(l, function(x, y) return x[2] > y[2] end)
    local t = l[1][2] + (l[2] and l[2][2] or 0) + (l[3] and l[3][2] or 0)
    for x = 1, 3 do l[x] = l[x] and { l[x][1], l[x][2] / t } or { l[1][1], 0 } end
    n[7] = { l[1], l[2], l[3] }
    local fa, fb = i > 0 and r.force[i] or a[8], j > 0 and r.force[j] or b[8]
    n[8] = fa + (fb - fa) * k
    r.ajout[#r.ajout + 1] = n
    return -#r.ajout
end

-- Un triangle qui dépasse de la case montrerait le dessin d'à côté : on le recoupe au bord. Les tenues fines n'en ont
-- presque pas ; le torse nu, dont les triangles font trois centimètres, en a pour chaque cicatrice.
-- poly = { numéro, x, y, ... }
local function Couper(r, poly, axe, borne, signe)
    local out, n = {}, #poly
    for i = 1, n, 3 do
        local j = i + 3 > n and 1 or i + 3
        local di, dj = (poly[i + axe] - borne) * signe, (poly[j + axe] - borne) * signe
        local c = #out
        if di >= 0 then out[c + 1], out[c + 2], out[c + 3] = poly[i], poly[i + 1], poly[i + 2] c = c + 3 end
        if (di >= 0) ~= (dj >= 0) then
            local k = di / (di - dj)
            out[c + 1] = Entre(r, poly[i], poly[j], k)
            out[c + 2] = poly[i + 1] + (poly[j + 1] - poly[i + 1]) * k
            out[c + 3] = poly[i + 2] + (poly[j + 2] - poly[i + 2]) * k
        end
    end
    return out
end

-- Rend les triangles de peau que touche une cicatrice : trois numéros de sommet et leurs places dans l'atlas. Un numéro
-- négatif désigne un point ajouté par la recoupe (r.ajout).
local function Projeter(p, m, femme)
    local d, encre = CM.DESSINS[m.id], Encre(m.id)
    if not encre then return nil end
    local s0, a0 = PlaceDe(m, femme)
    local anneau = Anneau(femme, p.membre, s0)
    local tour, u0 = anneau[PAS], nil
    u0 = Arc(anneau, a0)
    local h = m.taille / 10
    local w = h * d.w / d.h
    local r = math.rad(m.angle)
    local ca, sa = math.cos(r), math.sin(r)
    local sens = p.membre == "tronc" and -1 or 1            -- le haut du dessin vers la tête, ou vers l'épaule
    local portee = sqrt(w * w + h * h) / 2 + 1
    local PX, PY, PF = {}, {}, {}
    local S, D, L = p.S, p.D, p.L
    for i = 1, p.n do
        local v = (S[i] - s0) * L * sens
        if v > -portee and v < portee then
            local u = Arc(anneau, D[i]) - u0
            if u > tour / 2 then u = u - tour elseif u < -tour / 2 then u = u + tour end
            if u > -portee and u < portee then
                local f = CM.Permis(p.membre, S[i], abs(D[i]) * 180 / pi, femme)
                PX[i], PY[i], PF[i] = (u * ca + v * sa) / w + .5, (v * ca - u * sa) / h + .5, f
            end
        end
        if i % 96 == 0 then Souffler() end
    end
    local gw, gh = encre.w, encre.h
    local touche, vus = {}, 0
    local kx, ky, kw, kh = d.x / CM.ATLAS_T, d.y / CM.ATLAS_T, d.w / CM.ATLAS_T, d.h / CM.ATLAS_T
    local V, U1, V1, K, n = {}, {}, {}, {}, 0
    local T = p.T
    local res = setmetatable({ ajout = {}, force = PF }, { __index = p })
    local function Ajouter(i, x, y)
        n = n + 1
        V[n], U1[n], V1[n] = i, kx + x * kw, ky + y * kh
        K[n] = i > 0 and PF[i] or res.ajout[-i][8]
    end
    for t = 0, p.nt - 1 do
        local a, b, c = T[t * 3 + 1], T[t * 3 + 2], T[t * 3 + 3]
        local xa, xb, xc = PX[a], PX[b], PX[c]
        if xa and xb and xc and PF[a] + PF[b] + PF[c] > 0 then
            local ya, yb, yc = PY[a], PY[b], PY[c]
            local x0, x1 = min(xa, xb, xc), max(xa, xb, xc)
            local y0, y1 = min(ya, yb, yc), max(ya, yb, yc)
            -- x1 - x0 trop grand : le triangle est à cheval sur la couture, derrière le membre
            if x1 > 0 and x0 < 1 and y1 > 0 and y0 < 1 and (x1 - x0) * w < tour / 3 then
                local garde = false
                for j = max(0, floor(y0 * gh)), min(gh - 1, floor(y1 * gh)) do
                    for i = max(0, floor(x0 * gw)), min(gw - 1, floor(x1 * gw)) do
                        local c = j * gw + i
                        if encre[c] then
                            garde = true
                            if encre.plein[c] and not touche[c] then touche[c] = true vus = vus + 1 end
                        end
                    end
                end
                if garde and n < TRI_MAX * 3 then
                    if x0 >= 0 and x1 <= 1 and y0 >= 0 and y1 <= 1 then
                        Ajouter(a, xa, ya) Ajouter(b, xb, yb) Ajouter(c, xc, yc)
                    else
                        local q = { a, xa, ya, b, xb, yb, c, xc, yc }
                        if x0 < 0 then q = Couper(res, q, 1, 0, 1) end
                        if x1 > 1 then q = Couper(res, q, 1, 1, -1) end
                        if y0 < 0 then q = Couper(res, q, 2, 0, 1) end
                        if y1 > 1 then q = Couper(res, q, 2, 1, -1) end
                        for i = 4, #q - 5, 3 do
                            Ajouter(q[1], q[2], q[3])
                            Ajouter(q[i], q[i + 1], q[i + 2])
                            Ajouter(q[i + 3], q[i + 4], q[i + 5])
                        end
                    end
                end
            end
        end
        if t % 48 == 0 then Souffler() end
    end
    res.V, res.U, res.W, res.K, res.n, res.m = V, U1, V1, K, n, m
    res.force = nil
    res.part = vus / max(1, encre.nb)
    return res
end

CM._Coeur = { LireTenue = LireTenue, LirePeau = LirePeau, Projeter = Projeter, Anneau = Anneau, Arc = Arc, Encre = Encre, Os3 = Os3,
              EstPeau = EstPeau, PeauDe = PeauDe, Devant = Devant, Limite = function(t) limite = t end }
-- ══════════════════════════════════════════════════════════════════════════════
--  LE DESSIN
-- ══════════════════════════════════════════════════════════════════════════════
-- Un joueur sans cicatrice n'entre jamais ici : aucune fiche, aucun hook, aucun test.

local fiches, nbFiches = {}, 0      -- [entité] = fiche : qui porte quoi
local tissus = {}                   -- [tenue + forme + liste] = maillage, partagé par le joueur, ses doubles et ses aperçus
local nbJoueurs = 0
local attente = {}                  -- fiches à refaire, dans l'ordre
local travail                       -- la coroutine en cours
local memoire = {}                  -- [tenue] = { [membre] = morceau de peau, vu = heure }
local ecran = 0                     -- nombre d'écrans ouverts qui attendent un résultat rapide

local HABILLE = FindMetaTable("IMesh") ~= nil and FindMetaTable("IMesh").DrawSkinned ~= nil and mesh.BoneData ~= nil

-- Faux si l'image des dessins manque (article Workshop pas encore reçu) : rien ne se dessine, plutôt qu'un damier sur la peau.
local matiere
local function Matiere()
    if matiere ~= nil then return matiere end
    matiere = CreateMaterial("ark_cr_corps_marque", "UnlitGeneric", {
        ["$basetexture"] = CM.ATLAS, ["$model"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1,
        ["$nofog"] = 1, ["$nomip"] = 0,
    })
    local t = matiere:GetTexture("$basetexture")
    if not t or t:IsError() then matiere = false end
    return matiere
end

local function CleTenue(ent)
    local c = { ent:GetModel() or "", ent:GetSkin() or 0 }
    for a = 0, (ent:GetNumBodyGroups() or 1) - 1 do c[a + 3] = ent:GetBodygroup(a) end
    return table.concat(c, "|")
end

local function Jeter(tissu)
    for _, ma in ipairs(tissu.mailles) do if ma.im:IsValid() then ma.im:Destroy() end end
    tissu.mailles = {}
    tissu.mort = true
    if tissus[tissu.cle] == tissu then tissus[tissu.cle] = nil end
end

local function Lacher(fiche)
    local ti = fiche.tissu
    fiche.tissu = nil
    if not ti then return end
    ti.porteurs = ti.porteurs - 1
    -- Pendant un réglage, chaque cran de la souris fait un maillage : l'ancien ne ressert pas.
    if ti.porteurs <= 0 and ecran > 0 then Jeter(ti) end
end

local function Porter(fiche, tissu)
    if fiche.tissu == tissu then return end
    Lacher(fiche)
    fiche.tissu = tissu
    tissu.porteurs = tissu.porteurs + 1
end

-- ── FABRIQUER LE MAILLAGE ──
local vPos, vNor = Vector(), Vector()

local function Remplir(im, l, debut, fin)
    mesh.Begin(im, MATERIAL_TRIANGLES, (fin - debut + 1) / 3)
    local ok, err = pcall(function()
        for i = debut, fin do
            local s = l[i]
            local o = s[1]
            vNor:SetUnpacked(o[4], o[5], o[6])
            vPos:SetUnpacked(o[1] + o[4] * DECOLLE, o[2] + o[5] * DECOLLE, o[3] + o[6] * DECOLLE)
            mesh.Position(vPos)
            mesh.Normal(vNor)
            mesh.TexCoord(0, s[2], s[3])
            mesh.Color(s[4], s[5], s[6], 255)
            local b = o[7]
            mesh.BoneData(0, s[7], b[1][2])
            mesh.BoneData(1, s[8], b[2][2])
            mesh.BoneData(2, s[9], b[3][2])
            mesh.AdvanceVertex()
        end
    end)
    mesh.End()
    if not ok then ErrorNoHalt("[ark_creator] cicatrices du corps : " .. tostring(err) .. "\n") end
    return ok
end

local function Tisser(fiche, liste, t)
    local mailles = {}
    for passe = 1, 2 do                                     -- les sombres, puis les blanches : deux mélanges
        local l, palette, os, nbOs = {}, {}, {}, 0
        local function Finir()
            if #l == 0 then return end
            -- 3 os par sommet, comme la tenue. Un jeu trop vieux le refuse : pas de cicatrice, plutôt qu'une erreur en boucle.
            local ok, im = pcall(Mesh, Matiere(), 3)
            if not ok then HABILLE = false return end
            if Remplir(im, l, 1, #l) then
                local lies, mats = {}, {}
                for k = 1, nbOs do
                    local b = t.bind[os[k]]
                    lies[k] = Matrix({ { b[1], b[2], b[3], b[4] }, { b[5], b[6], b[7], b[8] }, { b[9], b[10], b[11], b[12] }, { 0, 0, 0, 1 } })
                    mats[k - 1] = Matrix()                  -- l'indice j de BoneData lit la case j : la table part de 0 (vu en jeu)
                end
                mailles[#mailles + 1] = { im = im, tri = #l / 3, os = os, lies = lies, mats = mats, clair = passe == 2 }
            else
                im:Destroy()
            end
            l, palette, os, nbOs = {}, {}, {}, 0
            Souffler()
        end
        for _, r in ipairs(liste) do
            local T = CM.TEINTES[r.m.teinte]
            if (T.clair and 2 or 1) == passe then
                for i = 1, r.n do
                    if i % 3 == 1 and (#l >= TRI_PAR_MAILLE * 3 or nbOs > 42) then Finir() end
                    local o = Os3(r, r.V[i])
                    -- La carte graphique relit la couleur d'un sommet en sRGB : sans cette puissance, .48 n'en retirait que .16 (mesuré en jeu).
                    local f = r.m.force * .01 * r.K[i]
                    local s = { o, r.U[i], r.W[i], floor((T.r * f) ^ SRGB * 255 + .5), floor((T.g * f) ^ SRGB * 255 + .5), floor((T.b * f) ^ SRGB * 255 + .5) }
                    for j = 1, 3 do
                        local b = o[7][j][1]
                        if not palette[b] then nbOs = nbOs + 1 os[nbOs] = b palette[b] = nbOs - 1 end
                        s[6 + j] = palette[b]
                    end
                    l[#l + 1] = s
                    if i % 48 == 0 then Souffler() end
                end
            end
        end
        Finir()
    end
    return mailles
end

local function PeauVoulue(fiche, cle, liste)
    local me = memoire[cle]
    local manque
    for _, m in ipairs(liste) do
        local mb = CM.ZONES[m.zone].membre
        local k = mb .. m.cote
        if not (me and me[k] ~= nil) then
            manque = manque or {}
            manque[k] = { mb, m.cote }
        end
    end
    if manque then
        local p, t = LirePeau(fiche.modele, fiche.skin, fiche.groupes, manque, fiche.voir)
        me = memoire[cle] or { tenue = t }
        for k in pairs(manque) do me[k] = p and p[k] or false end
        local n, vieux, quand = 0, nil, math.huge
        for c, x in pairs(memoire) do
            n = n + 1
            if x.vu < quand then vieux, quand = c, x.vu end
        end
        if n >= PEAUX and vieux then memoire[vieux] = nil end
        memoire[cle] = me
    end
    me.vu = SysTime()
    return me
end

-- Vers où regarde une cicatrice : la normale moyenne de sa peau, dans le repère de l'os qui la porte.
local function Cap(r, t)
    local x, y, z, os = 0, 0, 0, nil
    for i = 1, r.n do
        local s = Os3(r, r.V[i])
        x, y, z, os = x + s[4], y + s[5], z + s[6], os or s[7][1][1]
    end
    local b = os and t.bind[os]
    if not b then return nil end
    return { os = os, x = b[1] * x + b[2] * y + b[3] * z, y = b[5] * x + b[6] * y + b[7] * z, z = b[9] * x + b[10] * y + b[11] * z }
end

-- voir : le mannequin d'un écran de réglage a son propre maillage, qui sait en plus où il regarde et ce que le tissu cache.
local function CleTissu(cle, femme, texte, voir) return cle .. (femme and "|f|" or "|h|") .. (voir and "voir|" or "") .. texte end

local function Refaire(fiche)
    local ent = fiche.ent
    -- Tout est relevé maintenant : la fiche peut changer pendant que ce travail s'étale sur plusieurs images.
    local texte, cle, femme = fiche.texte, CleTenue(ent), fiche.femme
    local voir = fiche.voir
    local cleTissu = CleTissu(cle, femme, texte, voir)
    if tissus[cleTissu] then Porter(fiche, tissus[cleTissu]) return end         -- un double vient de le faire
    fiche.modele, fiche.skin, fiche.groupes = ent:GetModel(), ent:GetSkin() or 0, {}
    for a = 0, (ent:GetNumBodyGroups() or 1) - 1 do fiche.groupes[a] = ent:GetBodygroup(a) end
    local liste = CM.Decoder(texte)
    local me = PeauVoulue(fiche, voir and cle .. "|voir" or cle, liste)
    if fiche.resCle ~= cle or fiche.resFemme ~= femme then fiche.res, fiche.resCle, fiche.resFemme = {}, cle, femme end
    local avant, garde, res = fiche.res, {}, {}
    for _, m in ipairs(liste) do
        local k = CM.Texte(m)
        local r = avant[k]
        if r == nil then
            local p = me[CM.ZONES[m.zone].membre .. m.cote]
            r = p and Projeter(p, m, femme) or false
        end
        garde[k] = r
        if r and r.n > 0 then res[#res + 1] = r end
    end
    local mailles = #res > 0 and Tisser(fiche, res, me.tenue) or {}
    local part, cap = {}, voir and {} or nil
    for k, r in pairs(garde) do
        if voir and r and r.n > 0 and not r.devant then r.devant = Devant(r, r) end
        part[k] = r and r.part * (r.devant or 1) or 0
        if cap and r and r.n > 0 then cap[k] = Cap(r, me.tenue) end
    end
    if tissus[cleTissu] then Jeter(tissus[cleTissu]) end
    local tissu = { cle = cleTissu, texte = texte, modele = fiche.modele, mailles = mailles, part = part, cap = cap,
                    porteurs = 0, vu = SysTime() }
    tissus[cleTissu] = tissu
    -- Hors des écrans de réglage, la peau projetée ne resservira pas : on ne garde que le maillage.
    fiche.res = voir and garde or {}
    -- L'ancien maillage reste à l'écran jusqu'ici : pas de clignotement pendant qu'on règle une cicatrice.
    if IsValid(ent) and fiches[ent] == fiche then Porter(fiche, tissu) end
end

-- ── LA FILE ──
local derniere = 0
local function Travailler()
    limite = SysTime() + (ecran > 0 and BUDGET_ECRAN or BUDGET)
    while SysTime() < limite do
        if not travail then
            local f = table.remove(attente, 1)
            if not f then
                hook.Remove("Think", "ArkMarquesCorps_Travail")
                derniere = SysTime()
                return
            end
            f.enFile = nil
            if IsValid(f.ent) and fiches[f.ent] == f then
                travail = { co = coroutine.create(Refaire), f = f }
            end
        end
        if travail then
            disque = false
            local ok, err = coroutine.resume(travail.co, travail.f)
            if not ok then
                ErrorNoHalt("[ark_creator] cicatrices du corps : " .. tostring(err) .. "\n")
                -- Une tenue illisible ne se retente pas à chaque image.
                local f = travail.f
                if IsValid(f.ent) and fiches[f.ent] == f then
                    local cle = CleTissu(CleTenue(f.ent), f.femme, f.texte, f.voir)
                    local vide = { cle = cle, texte = f.texte, modele = "", mailles = {}, part = {}, porteurs = 0, vu = SysTime() }
                    tissus[cle] = vide
                    Porter(f, vide)
                end
            end
            if not ok or coroutine.status(travail.co) == "dead" then travail = nil
            elseif disque then return end
        end
    end
end

local function Demander(fiche)
    if fiche.enFile or (travail and travail.f == fiche) then return end
    local n, vieux = 0, nil                                 -- une place de plus : la moins vue part
    for _, ti in pairs(tissus) do
        if #ti.mailles > 0 then
            n = n + 1
            if not vieux or ti.vu < vieux.vu then vieux = ti end
        end
    end
    if n >= PLACES then
        if SysTime() - vieux.vu < 2 then return end
        Jeter(vieux)
    end
    fiche.enFile = true
    attente[#attente + 1] = fiche
    hook.Add("Think", "ArkMarquesCorps_Travail", Travailler)
end

local function Femme(ent, sexe)
    if isbool(sexe) then return sexe end
    local s = isstring(sexe) and sexe or ent.ARKOutfitSex
    if not isstring(s) or s == "" then s = ent:IsPlayer() and ent:GetNWString("CharacterSexe", "") or "" end
    s = lower(s)
    -- Forme inconnue (un clone, un aperçu qui ne la dit pas) : la règle la plus stricte.
    return s == "" or sub(s, 1, 1) == "f" or s == "girl" or find(lower(ent:GetModel() or ""), "woman", 1, true) ~= nil
end

-- La tenue, la forme ou la liste ont-elles changé ? Un double trouve ici le maillage de son joueur, déjà prêt.
local function Verifier(fiche)
    local ent = fiche.ent
    fiche.femme = Femme(ent, fiche.sexe)
    local cle, ti = CleTissu(CleTenue(ent), fiche.femme, fiche.texte, fiche.voir), fiche.tissu
    if ti and ti.cle == cle and not ti.mort then return end
    ti = tissus[cle]
    if ti then Porter(fiche, ti) else Demander(fiche) end
end

-- ── DESSINER ──
-- corps : celui qui est à l'écran (le joueur, ou le corps de remplacement qui joue son geste). neuf : il a bougé depuis
-- le dernier dessin de cette image (aperçus), ses os sont à relire.
local vUn = Vector(1, 1, 1)
local coupe = false                                     -- ark_cicatrices_corps 0 : seuls les écrans de réglage dessinent
local function Peindre(fiche, corps, neuf)
    if coupe and not fiche.voir or not Matiere() then return end
    local t = SysTime()
    if t > (fiche.controle or 0) then
        fiche.controle = t + (ecran > 0 and .05 or .25)
        Verifier(fiche)
    end
    local tissu = fiche.tissu
    if not tissu then return end
    tissu.vu = t
    local mailles = tissu.mailles
    if #mailles == 0 or tissu.modele ~= corps:GetModel() then return end

    local image = FrameNumber()
    if neuf or tissu.image ~= image or tissu.corps ~= corps then    -- les os, une fois par image
        tissu.image, tissu.corps = nil, corps
        for i = 1, #mailles do
            local ma = mailles[i]
            for k = 1, #ma.os do
                local m = corps:GetBoneMatrix(ma.os[k])
                if not m then return end
                local mat = ma.mats[k - 1]
                mat:Set(m)
                mat:Mul(ma.lies[k])
            end
        end
        tissu.image = image
    end
    local ton = render.GetToneMappingScaleLinear()
    render.SetToneMappingScaleLinear(vUn)                   -- on retire une part de lumière : l'exposition n'y change rien
    render.SetMaterial(Matiere())
    render.OverrideDepthEnable(true, false)
    for i = 1, #mailles do
        local ma = mailles[i]
        if ma.clair then render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
        else render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_COLOR, BLENDFUNC_ADD) end
        ma.im:DrawSkinned(ma.mats)
    end
    render.OverrideBlend(false)
    render.OverrideDepthEnable(false, false)
    render.SetToneMappingScaleLinear(ton)
end

-- Le corps a-t-il sa peau à lui ? Eau, pierre, camouflage, transparence : une cicatrice y serait une tache.
local function PeauNormale(ent)
    return ent:GetMaterial() == "" and render.GetBlend() > .95 and not ent:GetNoDraw()
end

local band = bit.band
local vuParVue = setmetatable({}, { __mode = "k" })
local cvLOD
local function Portee()
    cvLOD = cvLOD or GetConVar("ark_personnages_lod_distance")
    local d = cvLOD and cvLOD:GetFloat() or DISTANCE
    if d <= 0 or d > DISTANCE then d = DISTANCE end
    return d * d
end

-- flags = 0 : un accessoire demande la pose du corps, rien n'est dessiné. Seul le passage réel (bit 1) compte.
local function ApresJoueur(ply, flags)
    local fiche = fiches[ply]
    if not fiche or ARK_OutlinePass or ARK_PasseRefraction then return end
    flags = tonumber(flags) or 0
    if band(flags, 1) == 0 or band(flags, 0x60000000) ~= 0 then return end
    if ply:GetPos():DistToSqr(EyePos()) > Portee() or not PeauNormale(ply) then return end
    if ply:GetNWBool("HoshigakiMeta_Active", false) then return end                     -- un requin n'a pas la peau de sa fiche
    if ARK_UneFoisParVue and ARK_UneFoisParVue(vuParVue, ply, flags) then return end
    Peindre(fiche, ply)
end

-- Un joueur caché (Invisibilité, palourde, forces spéciales, staff, autre monde, mort) garde parfois un corps de
-- remplacement qui n'est pas en NoDraw : c'est son dessin qui s'arrête tout seul. Une cicatrice peinte là le trahirait.
-- Le cavalier (ArkCav) est à part : pendant la descente de monture, le joueur est en NoDraw et son cavalier se voit.
local function JoueurCache(ply, corps)
    if not corps.ArkCav then
        if Ark_Toshi and Ark_Toshi.Cache then return Ark_Toshi.Cache(ply) end
        if ply:GetNoDraw() or ply:GetObserverMode() ~= OBS_MODE_NONE then return true end
    end
    return not ply:Alive() or (ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(ply))
end

-- Les corps que le jeu dessine tout seul : mannequins du créateur et du salon, clones, et le corps qui remplace un joueur
-- pendant un geste de combat. Ce dernier porte la tête du joueur : c'est elle qui nous mène à lui, sans rien demander aux
-- treize fichiers qui en fabriquent un.
-- Le ciel 3D est le TROISIÈME argument : le deuxième vaut vrai dans la vue principale de notre map (voir cl_hyuga_byakugan.lua).
local function ApresDecor(profondeur, _, ciel3d)
    if profondeur or ciel3d or ARK_OutlinePass or ARK_PasseRefraction then return end
    local oeil, portee = EyePos(), Portee()
    for ent, fiche in pairs(fiches) do
        if IsValid(ent) then
            local corps = ent
            if fiche.joueur then
                local tete = ent.ARKHead
                corps = IsValid(tete) and tete:GetParent() or ent
                if corps == ent or JoueurCache(ent, corps) then corps = nil end
            end
            if IsValid(corps) and not corps:IsDormant() and corps:GetPos():DistToSqr(oeil) <= portee and PeauNormale(corps) then
                Peindre(fiche, corps)
            end
        end
    end
end

local function Brancher()
    if nbJoueurs > 0 and not coupe then hook.Add("PostPlayerDraw", "ArkMarquesCorps", ApresJoueur)
    else hook.Remove("PostPlayerDraw", "ArkMarquesCorps") end
    if nbFiches > 0 and (not coupe or ecran > 0) then hook.Add("PostDrawOpaqueRenderables", "ArkMarquesCorps", ApresDecor)
    else hook.Remove("PostDrawOpaqueRenderables", "ArkMarquesCorps") end
end

local function Oublier(ent)
    local f = fiches[ent]
    if not f then return end
    Lacher(f)
    fiches[ent] = nil
    nbFiches = nbFiches - 1
    if f.joueur then nbJoueurs = nbJoueurs - 1 end
    Brancher()
end

-- ── CE QUE LES AUTRES FICHIERS APPELLENT ──

-- Donne ses cicatrices à un corps : joueur, mannequin, double. Texte vide = plus rien. S'appelle autant qu'on veut.
--   sexe : "Femme" / "Homme" si l'appelant le sait (sinon lu sur le corps)
-- Un corps en SetNoDraw est dessiné à la main par son écran : CM.Dessiner le suit (voir ARK_DessinerCheveux).
-- regle : vrai pour le mannequin d'un écran de réglage (CM.CapDe, et une part visible qui tient compte du tissu).
function CM.Poser(ent, texte, sexe, regle)
    if not IsValid(ent) then return end
    if not HABILLE or not isstring(texte) or texte == "" then
        if fiches[ent] then Oublier(ent) end
        return
    end
    local f = fiches[ent]
    if not f then
        f = { ent = ent, joueur = ent:IsPlayer(), res = {} }
        fiches[ent] = f
        nbFiches = nbFiches + 1
        if f.joueur then nbJoueurs = nbJoueurs + 1 end
        Brancher()
    end
    f.sexe = sexe
    if regle and not f.voir then f.voir, f.controle = true, 0 end
    if f.texte ~= texte then f.texte, f.controle = texte, 0 end
end

-- Pour un corps dessiné à la main, juste après son DrawModel.
function CM.Dessiner(ent)
    local f = fiches[ent]
    if f and not ARK_OutlinePass and ent:GetMaterial() == "" and render.GetBlend() > .95 then Peindre(f, ent, true) end
end

function CM.TexteDe(ent)
    local f = fiches[ent]
    return f and f.texte or ""
end

-- La part du dessin posée sur de la peau, de 0 à 1 ; nil tant que ce n'est pas calculé. 0 = la tenue la cache.
-- cle : CM.Texte(cicatrice).
function CM.PartVisible(ent, cle)
    local f = fiches[ent]
    local ti = f and f.tissu
    return ti and ti.texte == f.texte and ti.part[cle] or nil
end

-- Vers où regarde une cicatrice, en degrés autour du corps (0 = devant lui, 90 = à sa gauche). Nil si on ne la voit pas.
function CM.CapDe(ent, cle)
    local f = fiches[ent]
    local c = f and f.tissu and f.tissu.cap
    c = c and c[cle]
    local m = c and ent:GetBoneMatrix(c.os)
    if not m then return nil end
    local a, b, h = m:GetForward(), m:GetRight(), m:GetUp()
    local x, y = a.x * c.x - b.x * c.y + h.x * c.z, a.y * c.x - b.y * c.y + h.y * c.z
    return math.NormalizeAngle(math.deg(atan2(y, x)) - ent:GetAngles().y)
end

-- L'image des dessins pour les vignettes d'un écran ; faux si elle manque.
local vignette
function CM.Vignette()
    if vignette == nil then
        vignette = Matiere() and CreateMaterial("ark_cr_corps_vignette", "UnlitGeneric",
            { ["$basetexture"] = CM.ATLAS, ["$vertexcolor"] = 1, ["$translucent"] = 1 }) or false
    end
    return vignette
end

-- Un écran de réglage s'ouvre ou se ferme : le résultat doit suivre la souris.
function CM.Ecran(ouvert)
    ecran = max(0, ecran + (ouvert and 1 or -1))
    Brancher()
end

-- Ce qui n'a pas servi depuis vingt secondes rend sa place ; la peau lue ne reste pas en mémoire.
-- Le coupe-circuit se relit ici : chez le joueur, cvars.AddChangeCallback ne voit pas une convar changée par le serveur.
timer.Create("ArkMarquesCorps_Menage", 5, 0, function()
    local t = SysTime()
    if CM.cvDessin:GetBool() == coupe then
        coupe = not coupe
        Brancher()
    end
    for ent in pairs(fiches) do if not IsValid(ent) then Oublier(ent) end end
    for _, ti in pairs(tissus) do if t - ti.vu > 20 then Jeter(ti) end end
    if derniere > 0 and ecran == 0 and #attente == 0 and not travail and t - derniere > 20 then
        derniere = 0
        memoire, tenues, peaux, anneaux, atlas = {}, {}, {}, {}, nil
    end
end)

function CM.Etat()
    local nt, n, tri = 0, 0, 0
    for _, ti in pairs(tissus) do
        nt = nt + 1
        for _, ma in ipairs(ti.mailles) do n = n + 1 tri = tri + (ma.tri or 0) end
    end
    return { fiches = nbFiches, joueurs = nbJoueurs, tissus = nt, mailles = n, triangles = tri, attente = #attente,
             habille = HABILLE, image = Matiere() ~= false }
end
CM._Coeur.Fiches = function() return fiches, tissus end

