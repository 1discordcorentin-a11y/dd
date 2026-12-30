-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/sh_hiden_main.lua
-- ark_doton/sh_hiden_main.lua (28/11/2026) : HIDEN DOTON « Main de la Terre » (prototype local, rien n'est pousse ni publie).
-- Toshi : « Oui, Prison de terre » puis « SI possible de faire un DOme je veux faire une main qui ce referme et les joueur sont piegee dedans ».
-- Ce fichier = la MATHEMATIQUE de la main seulement (Lua pur, aucun type GMod : verifiable hors jeu avec luajit) :
--   * le temps de la technique (H.T), la hauteur de la paume (H.Hauteur), la zone tenue (H.Tenir) : lus par le SERVEUR (cibles tenues) ;
--   * la pose de chaque piece de roche (H.Pose) : lue par le CLIENT (cl_hiden.lua pose les vrais rochers 3D du Doton dessus).
-- Repere de la main : origine = dessus de la paume, au centre ; x = vers les doigts ; y = vers le pouce ; z = haut. Unites Source (u).
-- Main paume vers le haut, avant-bras qui plonge dans le sol cote poignet. Paume 210 x 270 u, doigts ~400 u, poing ferme ~3,5 persos de large.

ARK_DOTON = ARK_DOTON or {}
local H = ARK_DOTON.HIDEN or {}
ARK_DOTON.HIDEN = H

local sin, cos, rad, sqrt, max, min = math.sin, math.cos, math.rad, math.sqrt, math.max, math.min

-- ── temps (s depuis le lancement, apres les signes) ─────────────────────────────────────────────────────────────────────────────────
H.T = {
    sort = 0.55,      -- le sol tremble jusqu'ici, puis la main jaillit du sol
    leve = 1.05,      -- la paume est sortie (bouts des doigts d'abord), elle monte encore doucement et ouvre les doigts
    ferme = 2.15,     -- les doigts se referment (0,40 s, de l'auriculaire au pouce en decale) ; banc 1 : main ouverte trop breve (1,65)
    serre = 2.55,     -- poing ferme : il SERRE (pulsations, tics de degats)
    ecrase = 4.95,    -- le poing s'effrite, l'avant-bras s'enfonce, les cibles tombent
    fin = 5.55,
}
H.TIC = 0.5           -- un tic de serrage toutes les 0,5 s
H.H_SOUS, H.H_SORT, H.H_OUVERT, H.H_FERME = -360, 70, 118, 165     -- hauteur du dessus de la paume au-dessus du sol (u)

local function sm(a, b, x)
    local u = (x - a) / (b - a)
    if u < 0 then u = 0 elseif u > 1 then u = 1 end
    return u * u * (3 - 2 * u)
end
H.Lisse = sm

-- easeOutBack : les doigts claquent un peu au-dela de la pose fermee puis se posent
local function retour(u)
    if u <= 0 then return 0 elseif u >= 1 then return 1 end
    local c1 = 1.25
    local c3 = c1 + 1
    local v = u - 1
    return 1 + c3 * v * v * v + c1 * v * v
end

-- hauteur du dessus de la paume (u, au-dessus du sol), jusqu'a l'effritement
function H.Hauteur(t)
    local T = H.T
    if t < T.sort then return H.H_SOUS end
    if t < T.leve then
        local u = (t - T.sort) / (T.leve - T.sort)
        return H.H_SOUS + (H.H_SORT - H.H_SOUS) * (1 - (1 - u) ^ 3)
    end
    if t < T.ferme then return H.H_SORT + (H.H_OUVERT - H.H_SORT) * sm(T.leve, T.ferme, t) end
    if t < T.serre then return H.H_OUVERT + (H.H_FERME - H.H_OUVERT) * sm(T.ferme, T.serre, t) end
    return H.H_FERME + 5 * sin((t - T.serre) * 2.3)
end

-- pulsation de serrage (0..1) : un coup sec a chaque tic
function H.Pulse(t)
    local T = H.T
    if t < T.serre or t > T.ecrase then return 0 end
    local k = (t - T.serre) % H.TIC
    if k > 0.18 then return 0 end
    return sin(k / 0.18 * math.pi)
end

-- zone tenue dans la paume (repere de la main) : les cibles y glissent pendant la montee
H.TENUE = { xmin = 38, xmax = 92, ymin = -74, ymax = 74 }      -- sous le toit des doigts, entre les phalanges du bout et la base
function H.Tenir(lx, ly)
    local Z = H.TENUE
    -- garde la disposition des cibles, ramassee vers le centre
    lx, ly = 65 + lx * 0.2, ly * 0.6
    return max(Z.xmin, min(Z.xmax, lx)), max(Z.ymin, min(Z.ymax, ly))
end

-- ── forme ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
local function norm(x, y, z)
    local l = sqrt(x * x + y * y + z * z)
    if l < 1e-6 then return 0, 0, 1 end
    return x / l, y / l, z / l
end
local function dirYP(yaw, pitch)
    local cy, sy, cp, sp = cos(rad(yaw)), sin(rad(yaw)), cos(rad(pitch)), sin(rad(pitch))
    return cp * cy, cp * sy, sp
end
local function lerp(a, b, k) return a + (b - a) * k end

-- paume, eminences, jointures, poignet, avant-bras : { cx, cy, cz, yaw, pitch, L, W, H } (axe long du rocher = yaw / pitch)
local PAUME = {
    { 15, 0, -46, 0, 0, 248, 266, 94 },          -- dalle de la paume
    { 48, -58, -27, 18, -3, 176, 138, 58 },      -- dessus de paume, cote auriculaire
    { 2, 52, -29, -12, 2, 166, 130, 60 },        -- dessus de paume, cote pouce
    { -70, 80, -8, 35, 8, 132, 102, 76 },        -- eminence du pouce (talon)
    { -80, -70, -12, -20, 6, 126, 94, 70 },      -- eminence de l'auriculaire (talon)
    { -128, 0, -52, 0, -20, 124, 214, 142 },     -- poignet
}
local DOIGTS = {      -- base (jointure), longueurs des 3 phalanges, largeur ; poses : ecart (degres), flexions (degres)
    { b = { 128, 96, -10 }, L = { 136, 110, 88 }, W = 54, sort = { 12, 58, 14, 10 }, ouv = { 17, 16, 12, 10 }, fer = { 3, 90, 95, 85 }, d = 0.06 },  -- index
    { b = { 132, 32, -8 }, L = { 150, 122, 92 }, W = 56, sort = { 3, 58, 14, 10 }, ouv = { 5, 15, 12, 10 }, fer = { 0, 90, 95, 85 }, d = 0.03 },    -- majeur
    { b = { 129, -32, -10 }, L = { 142, 115, 88 }, W = 53, sort = { -6, 58, 14, 10 }, ouv = { -7, 16, 12, 10 }, fer = { -2, 90, 96, 84 }, d = 0.0 }, -- annulaire
    { b = { 114, -94, -14 }, L = { 114, 92, 74 }, W = 46, sort = { -15, 60, 14, 10 }, ouv = { -20, 18, 13, 10 }, fer = { -6, 92, 98, 82 }, d = 0.0 }, -- auriculaire
}
-- pouce : base, longueurs, largeurs, directions des 3 segments (sortie, ouvert, ferme)
local POUCE = {
    b = { -48, 118, -12 }, L = { 92, 84, 70 }, W = { 66, 58, 50 },
    sort = { { 0.30, 0.55, 0.78 }, { 0.35, 0.40, 0.85 }, { 0.40, 0.25, 0.88 } },
    ouv = { { 0.45, 0.80, 0.40 }, { 0.70, 0.62, 0.36 }, { 0.85, 0.45, 0.28 } },
    fer = { { 0.35, -0.20, 0.92 }, { 0.15, -0.97, 0.15 }, { 0.08, -0.98, -0.18 } },
    d = 0.10,
}
H.DOIGTS, H.POUCE, H.PAUME = DOIGTS, POUCE, PAUME
-- avant-bras : 2 rochers depuis le dessous du poignet, vers l'arriere et le bas (il plonge dans le sol)
H.BRAS = { o = { -160, 0, -82 }, yaw = 180, pitch = -62, L = { 240, 250 }, W = { 176, 168 }, H = { 152, 146 } }

-- nombre de pieces (meme ordre que H.Pose) : paume 6 + bras 2 + jointures 4 + doigts 4 x (3 + 2) + pouce 3 + 2
H.N_PIECES = #PAUME + 2 + #DOIGTS + #DOIGTS * 5 + 5

-- fermeture d'un doigt (0 ouvert -> 1 ferme, avec un leger depassement), ouverture apres la sortie (0 sortie -> 1 ouvert)
function H.Fermeture(t, d)
    local T = H.T
    return retour((t - (T.ferme + (d or 0))) / 0.30)
end
function H.Ouverture(t)
    local T = H.T
    return sm(T.leve - 0.2, T.ferme - 0.02, t)
end

-- Pose de toutes les pieces au temps t (repere de la main) : liste de { cx, cy, cz, fx, fy, fz, ux, uy, uz, L, W, H, genre }
-- genre : "paume", "bras", "doigt", "jointure", "pouce". o.figer : pose figee (apercus).
function H.Pose(t, out)
    out = out or {}
    local n = 0
    local function Ajout(cx, cy, cz, fx, fy, fz, ux, uy, uz, L, W, Hh, genre)
        n = n + 1
        local p = out[n] or {}
        out[n] = p
        p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10], p[11], p[12], p[13] = cx, cy, cz, fx, fy, fz, ux, uy, uz, L, W, Hh, genre
    end
    -- haut perpendiculaire a f, au plus pres de +z (sinon +x)
    local function Haut(fx, fy, fz)
        local ux, uy, uz = 0, 0, 1
        if fz > 0.95 or fz < -0.95 then ux, uy, uz = -1, 0, 0 end
        local d = ux * fx + uy * fy + uz * fz
        return norm(ux - d * fx, uy - d * fy, uz - d * fz)
    end
    for _, q in ipairs(PAUME) do
        local fx, fy, fz = dirYP(q[4], q[5])
        local ux, uy, uz = Haut(fx, fy, fz)
        Ajout(q[1], q[2], q[3], fx, fy, fz, ux, uy, uz, q[6], q[7], q[8], "paume")
    end
    local B = H.BRAS
    local bx, by, bz = B.o[1], B.o[2], B.o[3]
    local fx, fy, fz = dirYP(B.yaw, B.pitch)
    local ux, uy, uz = Haut(fx, fy, fz)
    local s = 0
    for i = 1, 2 do
        local c = s + B.L[i] * 0.5
        Ajout(bx + fx * c, by + fy * c, bz + fz * c, fx, fy, fz, ux, uy, uz, B.L[i] * 1.08, B.W[i], B.H[i], "bras")
        s = s + B.L[i] * 0.92
    end
    local ouv = H.Ouverture(t)
    local pulse = H.Pulse(t) * 8      -- serrage visible (banc 2 : 5 degres, a peine lisible)
    -- jointures (crete de la paume, sous la base de chaque doigt)
    for _, D in ipairs(DOIGTS) do
        Ajout(D.b[1] - 6, D.b[2], D.b[3] - 8, 1, 0, 0, 0, 0, 1, D.W * 1.45, D.W * 1.25, D.W * 1.3, "jointure")
    end
    for _, D in ipairs(DOIGTS) do
        local g = H.Fermeture(t, D.d)
        local psi = lerp(lerp(D.sort[1], D.ouv[1], ouv), D.fer[1], min(g, 1))
        local cps, sps = cos(rad(psi)), sin(rad(psi))
        local px, py, pz = D.b[1], D.b[2], D.b[3]
        local phi = 0
        for k = 1, 3 do
            local th = lerp(lerp(D.sort[k + 1], D.ouv[k + 1], ouv), D.fer[k + 1], g) + pulse
            phi = phi + th
            local cp, sp = cos(rad(phi)), sin(rad(phi))
            local dx, dy, dz = cp * cps, cp * sps, sp
            -- cote paume du segment (vers l'interieur du poing une fois ferme)
            local nx, ny, nz = -sp * cps, -sp * sps, cp
            local L = D.L[k]
            local W = D.W * (1 - 0.11 * (k - 1))
            Ajout(px + dx * L * 0.5, py + dy * L * 0.5, pz + dz * L * 0.5, dx, dy, dz, nx, ny, nz, L * 1.12, W, W * 0.95, "doigt")
            px, py, pz = px + dx * L, py + dy * L, pz + dz * L
            if k < 3 then      -- jointure : bosse cote dos du doigt
                local Wj = W * 0.98
                Ajout(px - nx * W * 0.08, py - ny * W * 0.08, pz - nz * W * 0.08, dx, dy, dz, nx, ny, nz, Wj * 1.0, Wj * 1.04, Wj * 0.98, "jointure")
            end
        end
    end
    do
        local P = POUCE
        local g = H.Fermeture(t, P.d)
        local px, py, pz = P.b[1], P.b[2], P.b[3]
        for k = 1, 3 do
            local a, b, c = P.sort[k], P.ouv[k], P.fer[k]
            local dx, dy, dz = norm(lerp(lerp(a[1], b[1], ouv), c[1], g), lerp(lerp(a[2], b[2], ouv), c[2], g), lerp(lerp(a[3], b[3], ouv), c[3], g))
            local nx, ny, nz = Haut(dx, dy, dz)
            local L, W = P.L[k], P.W[k]
            Ajout(px + dx * L * 0.5, py + dy * L * 0.5, pz + dz * L * 0.5, dx, dy, dz, nx, ny, nz, L * 1.12, W, W * 0.95, "pouce")
            px, py, pz = px + dx * L, py + dy * L, pz + dz * L
            if k < 3 then
                local Wj = W * 1.06
                Ajout(px, py, pz, dx, dy, dz, nx, ny, nz, Wj * 1.05, Wj * 1.08, Wj, "jointure")
            end
        end
    end
    for i = n + 1, #out do out[i] = nil end
    return out, n
end

-- petit tremblement du poing pendant le serrage (degres autour de x et de y du repere de la main)
function H.Tremble(t)
    local p = H.Pulse(t)
    local T = H.T
    local choc = (t > T.serre - 0.08 and t < T.serre + 0.25) and (1 - (t - T.serre + 0.08) / 0.33) or 0
    local a = 2.0 * p + 2.2 * choc
    return a * sin(t * 41), a * 0.7 * sin(t * 33 + 1.3)
end

