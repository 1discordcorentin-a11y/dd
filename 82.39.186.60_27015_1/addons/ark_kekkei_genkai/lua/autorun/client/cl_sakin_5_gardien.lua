-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_5_gardien.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : le gardien de sable de la Phalange d'Or (corps, poses, squelette). Dessine par cl_sakin_6_phalange.lua.

if not CLIENT then return end

local OR = SAKIN_OR
if not OR or not SAKIN_PYRAMIDE or not SAKIN_PYRAMIDE.Outils then return end
local O, Lisse = SAKIN_PYRAMIDE.Outils, OR.Lisse
local sin, cos, floor, min, max, abs, sqrt = math.sin, math.cos, math.floor, math.min, math.max, math.abs, math.sqrt
local TAU = math.pi * 2
SAKIN_PHALANGE = SAKIN_PHALANGE or {}
SAKIN_GARDIEN = {}

-- ════════════════════════════════════════════════════════════════════════
--  LES OUTILS DE TAILLE (lus aussi par cl_sakin_7_memoire.lua et cl_sakin_8_main.lua)
-- ════════════════════════════════════════════════════════════════════════
-- Profil { r, z } du bas vers le haut par le dehors, tourne autour d'un axe vertical ; ex, ey l'aplatissent.
local function Tour(cx, cy, cz, prof, nj, ton, ex, ey)
    local n = #prof - 1
    ex, ey = ex or 1, ey or 1
    O.Drap(n, nj, function(u, w)
        local p, a = prof[floor(u * n + 0.5) + 1], w * TAU
        return cx + p[1] * cos(a) * ex, cy + p[1] * sin(a) * ey, cz + p[2]
    end, 1, 0, ton)
end

-- Membre rond de A a B ; bouts arrondis.
local function Membre(ax, ay, az, bx, by, bz, ra, rb, ton, nj)
    local d = Vector(bx - ax, by - ay, bz - az)
    d:Normalize()
    local e1 = abs(d.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0)
    e1 = e1 - d * e1:Dot(d)
    e1:Normalize()
    local e2 = d:Cross(e1)
    O.Drap(8, nj or 10, function(u, w)
        local a = w * TAU
        local r = (ra + (rb - ra) * u) * max(0.03, 1 - abs(2 * u - 1) ^ 6) ^ 0.5
        local c, s = cos(a) * r, sin(a) * r
        return ax + (bx - ax) * u + e1.x * c + e2.x * s, ay + (by - ay) * u + e1.y * c + e2.y * s, az + (bz - az) * u + e1.z * c + e2.z * s
    end, 1, 0, ton)
end

SAKIN_PHALANGE.Formes = { Tour = Tour, Membre = Membre }

-- Pierre taillee : des coupes { x, y, z, a, b } reliees par des faces planes. L'axe est `axe` ("z", ou "y" pour ce qui part de
-- cote) ; a et b sont les demi-largeurs dans les deux autres directions (x d'abord), `biseau` la part des angles abattus.
local function Taille(coupes, axe, ton, biseau)
    local bi, R = biseau or 0.35, {}
    for i, q in ipairs(coupes) do
        local a, b, r = q[4], q[5], {}
        local ka, kb = a * (1 - bi), b * (1 - bi)
        for k, o in ipairs({ { a, -kb }, { a, kb }, { ka, b }, { -ka, b }, { -a, kb }, { -a, -kb }, { -ka, -b }, { ka, -b } }) do
            r[k] = axe == "y" and { q[1] + o[1], q[2], q[3] + o[2] } or { q[1] + o[1], q[2] + o[2], q[3] }
        end
        R[i] = r
    end
    local function Pan(a, b, c, d, cx, cy, cz, f)
        local ux, uy, uz, vx, vy, vz = c[1] - a[1], c[2] - a[2], c[3] - a[3], d[1] - b[1], d[2] - b[2], d[3] - b[3]
        local x, y, z = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
        local l = sqrt(x * x + y * y + z * z)
        if l < 1e-4 then return end
        local mx, my, mz = (a[1] + b[1] + c[1] + d[1]) / 4 - cx, (a[2] + b[2] + c[2] + d[2]) / 4 - cy, (a[3] + b[3] + c[3] + d[3]) / 4 - cz
        if x * mx + y * my + z * mz < 0 then l = -l end
        O.Face(a, b, c, d, x / l, y / l, z / l, 1, 0, ton * f)
    end
    for i = 1, #R - 1 do
        local a, b, p, q = R[i], R[i + 1], coupes[i], coupes[i + 1]
        local cx, cy, cz = (p[1] + q[1]) / 2, (p[2] + q[2]) / 2, (p[3] + q[3]) / 2
        for k = 1, 8 do
            local n = k % 8 + 1
            Pan(a[k], a[n], b[n], b[k], cx, cy, cz, k % 2 == 0 and 1.12 or 1)
        end
    end
    for _, e in ipairs({ { R[1], coupes[2] }, { R[#R], coupes[#R - 1] } }) do
        local r, q = e[1], e[2]
        Pan(r[1], r[2], r[3], r[8], q[1], q[2], q[3], 0.95)
        Pan(r[3], r[4], r[7], r[8], q[1], q[2], q[3], 0.95)
        Pan(r[4], r[5], r[6], r[7], q[1], q[2], q[3], 0.95)
    end
end
SAKIN_PHALANGE.Formes.Taille = Taille

-- Une lame dressee : contour { x, z } autour d'un coeur, epaisse de e au milieu et tranchante au bord.
local function Lame(y, cx, cz, e, contour, ton)
    local n = #contour
    for s = -1, 1, 2 do
        for i = 1, n do
            local p, q = contour[i], contour[i % n + 1]
            local a, b, c = { cx, y + e * s, cz }, { p[1], y, p[2] }, { q[1], y, q[2] }
            local ux, uy, uz, vx, vy, vz = b[1] - a[1], b[2] - a[2], b[3] - a[3], c[1] - a[1], c[2] - a[2], c[3] - a[3]
            local x, yy, z = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
            local l = sqrt(x * x + yy * yy + z * z) + 1e-6
            if yy * s < 0 then l = -l end
            O.Face(a, b, c, c, x / l, yy / l, z / l, 1, 0, ton)
        end
    end
end

-- ════════════════════════════════════════════════════════════════════════
--  LES PIECES : chacune dans le repere de son articulation, au repos (x devant, y a gauche, z en haut).
--  Trois valeurs, pour que la silhouette se lise de loin : le corps dans l'ombre, l'armure d'or, les aretes claires.
-- ════════════════════════════════════════════════════════════════════════
local S, A, C = 0.20, 0.92, 1.36

local function Bassin()
    Taille({ { 0, 0, -9, 6, 8 }, { 0, 0, 0, 9, 13 }, { 0, 0, 12, 8, 11 } }, "z", S)
    Taille({ { 0, 0, 6, 10.5, 14 }, { 0, 0, 12, 10.5, 14 } }, "z", C, 0.4)                       -- la ceinture
    -- deux pans etroits, devant et derriere : les jambes restent visibles de chaque cote
    Taille({ { 13, 0, -34, 0.6, 0.6 }, { 12, 0, -25, 1.4, 6 }, { 10, 0, 7, 2, 6.5 } }, "z", A, 0.2)
    Taille({ { -14, 0, -38, 0.6, 1 }, { -13, 0, -28, 1.4, 8 }, { -10, 0, 7, 2, 8 } }, "z", 0.7, 0.2)
end

-- origine : la taille
local function Torse()
    Taille({ { 0, 0, -3, 7, 10 }, { 0, 0, 12, 8.5, 12 }, { 0, 0, 40, 8, 13 }, { 0, 0, 47, 5, 6 } }, "z", S)
    -- le plastron : deux plaques, un creux entre elles
    for s = -1, 1, 2 do
        Taille({ { 6, s * 6.5, 15, 3, 3 }, { 9, s * 9.5, 27, 4.5, 7.5 }, { 6.5, s * 10.5, 40, 4, 7.5 } }, "z", A, 0.3)
        Taille({ { -7, s * 7, 14, 2, 4 }, { -9.5, s * 9.5, 30, 3, 8 }, { -7, s * 10, 41, 3, 7 } }, "z", 0.8, 0.3)
    end
    -- les cotes du ventre : trois lames horizontales, l'ombre entre deux
    for i = 0, 2 do Taille({ { 6.5, 0, -1 + i * 6, 2.6, 8 + i }, { 7, 0, 2.6 + i * 6, 3, 8.6 + i } }, "z", 0.85, 0.3) end
    Taille({ { 0, 0, 41, 9.5, 11 }, { 0, 0, 46, 8, 8.5 } }, "z", C, 0.4)                           -- le col
    -- les cornes d'epaule : elles partent du col et se relevent en pointe
    for s = -1, 1, 2 do
        Taille({ { 0, s * 13, 44, 8, 3 }, { 0, s * 25, 46.5, 9, 3.4 }, { -1, s * 36, 52, 5.5, 3 }, { -3, s * 43, 65, 0.6, 0.6 } }, "y", 1.1, 0.35)
    end
end

-- origine : la base du cou
local function Tete()
    Taille({ { 0, 0, -4, 4, 4 }, { 1, 0, 6, 4.5, 4.5 } }, "z", S)
    Taille({ { 3, 0, 4, 4, 3.5 }, { 2.5, 0, 12, 7.5, 6.5 }, { 1, 0, 21, 7.5, 7 }, { -0.5, 0, 26, 4, 4 } }, "z", S)
    -- le casque : calotte, nasal, joues ; le visage reste un creux noir
    Taille({ { 0, 0, 16.5, 9.6, 8.6 }, { -0.5, 0, 23, 8.5, 7.8 }, { -1.5, 0, 28.5, 4.5, 4.2 } }, "z", A, 0.4)
    Taille({ { 11, 0, 6, 0.8, 0.8 }, { 10.8, 0, 17, 1.5, 1.3 }, { 8, 0, 25, 1.5, 1.5 } }, "z", C, 0.4)
    for s = -1, 1, 2 do
        Taille({ { 6.5, s * 5, 1, 1.2, 0.8 }, { 5.5, s * 7, 9, 4, 1.4 }, { 3, s * 8, 18, 5.5, 1.4 } }, "z", A, 0.3)
        Taille({ { -7, s * 5, 2, 1.5, 5 }, { -6.5, s * 4.5, 17, 2.5, 4.5 } }, "z", 0.75, 0.3)
    end
    -- la pointe du casque, une lame qui file vers l'arriere
    Lame(0, -3, 29, 2.4, { { 8.5, 22 }, { 5, 34 }, { -4, 51 }, { -9, 38 }, { -14, 30 }, { -10, 20 } }, C)
end

local function Yeux()
    for s = -1, 1, 2 do Taille({ { 10.6, s * 2.2, 14.2, 0.7, 0.8 }, { 9.4, s * 5.4, 15.2, 0.7, 0.9 } }, "y", 1, 0.2) end
end

-- origine : l'epaule ; le bras pend. L'epauliere le suit.
local function BrasHaut()
    Taille({ { 0, 0, -30, 3.6, 3.6 }, { 0, 0, -16, 5, 4.8 }, { 0, 0, 2, 5, 5 } }, "z", S)
    Taille({ { 0, 0, -23, 5.6, 5.4 }, { 0, 0, -17, 6.4, 6.2 } }, "z", C, 0.4)
    Taille({ { 0, 0, -13, 9, 8.4 }, { 0, 0, -6, 9.6, 9 }, { 0, 0, -4, 7, 6.8 } }, "z", 0.8, 0.35)
    Taille({ { 0, 0, -5, 10.4, 9.6 }, { 0, 0, 4, 9.6, 9 }, { 0, 0, 9, 5, 4.6 } }, "z", A, 0.35)
end

-- origine : le coude ; le poing est au bout, ferme sur la hampe
local function BrasBas()
    Taille({ { 0, 0, -25, 3, 3 }, { 0, 0, -8, 4.2, 4.2 }, { 0, 0, 2, 3.8, 3.8 } }, "z", S)
    Taille({ { 0, 0, -23, 4.4, 4.4 }, { 0, 0, -7, 6.2, 6 } }, "z", A, 0.35)
    Taille({ { 0, 0, -24.5, 5.2, 5.2 }, { 0, 0, -21.5, 5.2, 5.2 } }, "z", C, 0.35)
    Taille({ { 0, 0, -34, 4, 4 }, { 0, 0, -29, 5.4, 5.2 }, { 0, 0, -24, 4, 4 } }, "z", 0.5, 0.35)
end

-- origine : la hanche
local function Cuisse()
    Taille({ { 0, 0, -42, 5, 5 }, { 1, 0, -20, 7.4, 7 }, { 0, 0, 3, 7.4, 7 } }, "z", S)
    Taille({ { 5.5, 0, -34, 2, 3 }, { 7, 0, -20, 2.8, 6.4 }, { 5.5, 0, -6, 2.4, 6 } }, "z", A, 0.3)
end

-- origine : le genou
local function Tibia()
    Taille({ { 0, 0, -40, 3.6, 3.6 }, { -1.5, 0, -14, 5.8, 5.4 }, { 0, 0, 2, 5, 5 } }, "z", S)
    Taille({ { 4, 0, -38, 2, 4 }, { 5, 0, -16, 2.6, 5.8 }, { 5, 0, -7, 2, 5 } }, "z", A, 0.3)
    Taille({ { 5, 0, -8, 1.4, 2 }, { 6, 0, 0, 3.4, 5 }, { 4.6, 0, 8, 1.2, 2 } }, "z", C, 0.4)          -- la genouillere
end

-- origine : la cheville
local function Pied()
    Taille({ { 3, 0, -8, 11.5, 5.4 }, { 2, 0, -4, 10, 5 }, { -1, 0, 1, 5, 4.2 } }, "z", 0.6, 0.3)
    Taille({ { 9.5, 0, -7, 4.6, 5 }, { 7, 0, -2, 3, 3.6 } }, "z", A, 0.35)
end

-- origine : la main droite ; la hampe est couchee le long de x
local TALON, POINTE = -64, 100
local function Lance()
    local function Fut(x0, x1, r, ton)
        for i = 0, 5 do
            local a, b = i / 6 * TAU, (i + 1) / 6 * TAU
            local function P(x, t) return { x, r * cos(t), r * sin(t) } end
            O.Face(P(x0, a), P(x1, a), P(x1, b), P(x0, b), 0, cos((a + b) / 2), sin((a + b) / 2), 1, 0, ton)
        end
    end
    Fut(TALON, POINTE - 34, 2.1, 0.42)
    Fut(TALON - 3, TALON + 6, 3.4, C)
    Fut(POINTE - 42, POINTE - 33, 3.6, C)
end
-- le fer, a part : il rougit chez l'attaquant. Une feuille longue, plate, claire.
local function Fer()
    Lame(0, POINTE - 18, 0, 2.4, { { POINTE - 36, 0 }, { POINTE - 30, 6 }, { POINTE - 24, 9.5 }, { POINTE, 0 }, { POINTE - 24, -9.5 }, { POINTE - 30, -6 } }, 1.4)
end

local MAILLES
local FORME = OR.Forme("gardien", function()
    MAILLES = { bassin = O.Morceau(Bassin, 0.13), torse = O.Morceau(Torse, 0.13), tete = O.Morceau(Tete, 0.13), yeux = O.Morceau(Yeux), brash = O.Morceau(BrasHaut, 0.13),
        brasb = O.Morceau(BrasBas, 0.13), cuisse = O.Morceau(Cuisse, 0.13), tibia = O.Morceau(Tibia, 0.13), pied = O.Morceau(Pied, 0.13), lance = O.Morceau(Lance, 0.13), fer = O.Morceau(Fer, 0.13) }
end)
function SAKIN_GARDIEN.Mailles()
    if not MAILLES then OR.Finir(FORME) end
    return MAILLES
end

-- ════════════════════════════════════════════════════════════════════════
--  LES POSES
-- ════════════════════════════════════════════════════════════════════════
-- px, pz : le bassin (avance, hauteur) ; py : son cap ; dos, tors : le buste (penche, tourne) ; tx : la tete (penche) ;
-- gx, gy, dx, dy : les pieds gauche et droit ; hx, hy, hz : la main droite ; lp, ly : la lance (leve, cap) ;
-- prise : la main gauche le long de la hampe. Les deux mains tiennent TOUJOURS la hampe : les coudes en decoulent.
local CHAMPS = { "px", "pz", "py", "dos", "tors", "tx", "gx", "gy", "dx", "dy", "hx", "hy", "hz", "lp", "ly", "prise" }
local function P(t)
    local r = {}
    for i = 1, #CHAMPS do r[i] = t[i] end
    return r
end
-- Un gardien frappe un joueur (72 u) arrete a 95 u devant lui : la lance PLONGE, la pointe arrive a la poitrine.
local POSES = {
    --            px   pz  py  dos tors tx   gx  gy   dx  dy   hx   hy   hz  lp  ly  prise
    garde    = P({ 0,  82, -14, 3, -26, 0,  17, 13, -17, -14,  2, -25,  94, 56, 26, 42 }),
    pointe   = P({ 2,  72, -26, 12, -36, -4, 34, 13, -30, -17, -6, -24,  97, -17,  5, 44 }),
    recul    = P({ -13, 67, -34, 5, -52, -2, 34, 13, -34, -18, -36, -26, 101, -20,  6, 44 }),
    estoc    = P({ 17, 61, 2, 26,  12, -8, 62, 12, -40, -17, 42, -11, 88, -27,  4, 12 }),
    marche   = P({ 0,  78,  0, 13, -16, -8,  0,  9,   0,  -9,  0, -24,  92, 24, 14, 42 }),
    choc     = P({ -12, 70, -16, -12, -20, 8, 16, 14, -34, -16, 4, -22, 101, 40, 36, 40 }),
    fauche0  = P({ -4, 68, -34, 10, -56, -2, 32, 14, -28, -18, -10, -24, 98, -20, -46, 30 }),
    fauche1  = P({ 8,  66,  16, 16, 44, -2, 34, 14, -30, -18, 20,  -2, 94, -24,  62, 32 }),
    naitre   = P({ 0,  44,   0, 46,  0, 30, 20, 13, -30, -13, 26, -13,  56, 80, 10, 34 }),
    chute    = P({ 6,  40,   8, 52, 10, 34, 18, 14, -40, -14, 40, -14,  44, -14, 8, 24 }),
}
SAKIN_GARDIEN.POSES = POSES

local X, REPOS = {}, {}                     -- la pose de l'image ; la meme, sans le coup en cours
local function Mettre(p) for i = 1, 16 do X[i] = p[i] end end
local function Vers(p, k) if k > 0 then for i = 1, 16 do X[i] = X[i] + (p[i] - X[i]) * k end end end

-- L'estoc, cale sur le coup du serveur (t = 0 : il touche). Il arme, pousse du pied et du buste, rend la hampe.
local POUSSE, RETOUR = 0.10, 0.50
SAKIN_GARDIEN.RETOUR = RETOUR
-- `d`, `h` : la cible, devant lui et par rapport a son sol (95 u de face, faute de mieux). La main va a 62 u d'elle, la hampe
-- vise sa poitrine : de pres, il pousse moins loin et plonge ; la pointe ne ressort jamais par-dessus la tete.
local COUP = P(POSES.estoc)
local function Estoc(t, arme, d, h)
    if t < -arme or t > RETOUR then return end
    d, h = d or 95, h or 0
    COUP[11] = math.Clamp(d - 62, 0, 56)
    COUP[14] = math.Clamp(math.deg(math.atan2(h + 46 - COUP[13], d - COUP[11])), -52, 25)
    if t < -POUSSE then Vers(POSES.recul, Lisse((t + arme) / (arme - POUSSE) * 1.25))
    elseif t < 0 then
        Vers(POSES.recul, 1)
        Vers(COUP, 1 - (-t / POUSSE) ^ 1.6)
    else Vers(COUP, 1 - Lisse((t - 0.10) / (RETOUR - 0.10))) end
end

-- Le balayage de la garde royale : t = 0 au contact.
local function Fauche(t)
    if t < 0 or t > 0.7 then return end
    if t < 0.12 then Vers(POSES.fauche0, Lisse(t / 0.12))
    else
        Vers(POSES.fauche0, 1)
        Vers(POSES.fauche1, Lisse((t - 0.12) / 0.16))
        if t > 0.36 then
            local k = Lisse((t - 0.36) / 0.34)
            for i = 1, 16 do X[i] = X[i] + (REPOS[i] - X[i]) * k end
        end
    end
end

-- ════════════════════════════════════════════════════════════════════════
--  LE SQUELETTE
-- ════════════════════════════════════════════════════════════════════════
local BRAS, AVANT, CUISSE, TIBIA = 30, 29, 41, 40
local RAD = math.pi / 180
SAKIN_GARDIEN.LONG = { bras = BRAS, avant = AVANT, cuisse = CUISSE, tibia = TIBIA }

-- Une matrice depuis l'axe du membre (dx, dy, dz : de l'articulation vers le bout) et un devant souhaite, dans le repere du soldat.
local function Os(m, w, px, py, pz, dx, dy, dz, fx, fy, fz)
    local l = 1 / sqrt(dx * dx + dy * dy + dz * dz + 1e-9)
    local zx, zy, zz = -dx * l, -dy * l, -dz * l
    local k = fx * zx + fy * zy + fz * zz
    fx, fy, fz = fx - zx * k, fy - zy * k, fz - zz * k
    l = 1 / sqrt(fx * fx + fy * fy + fz * fz + 1e-9)
    fx, fy, fz = fx * l, fy * l, fz * l
    local yx, yy, yz = zy * fz - zz * fy, zz * fx - zx * fz, zx * fy - zy * fx
    local c, s = w.c, w.s
    m:SetUnpacked(c * fx - s * fy, c * yx - s * yy, c * zx - s * zy, w.x + c * px - s * py,
        s * fx + c * fy, s * yx + c * yy, s * zx + c * zy, w.y + s * px + c * py,
        fz, yz, zz, w.z + pz, 0, 0, 0, 1)
end

-- Le coude ou le genou : deux os de A vers T, plies du cote (hx, hy, hz). Rend l'articulation ; `trop` si T est hors de portee.
local function Plier(ax, ay, az, tx, ty, tz, l1, l2, hx, hy, hz)
    local dx, dy, dz = tx - ax, ty - ay, tz - az
    local d = sqrt(dx * dx + dy * dy + dz * dz + 1e-6)
    local ux, uy, uz = dx / d, dy / d, dz / d
    local q = min(d, l1 + l2 - 0.05)
    local a = (l1 * l1 - l2 * l2 + q * q) / (2 * q)
    local h = sqrt(max(0, l1 * l1 - a * a))
    local k = hx * ux + hy * uy + hz * uz
    hx, hy, hz = hx - ux * k, hy - uy * k, hz - uz * k
    local l = 1 / sqrt(hx * hx + hy * hy + hz * hz + 1e-9)
    return ax + ux * a + hx * l * h, ay + uy * a + hy * l * h, az + uz * a + hz * l * h, d - l1 - l2
end

-- Un pied : pose au sol pendant l'appui (u < 1), leve au retour. Rend son avance et sa hauteur.
local function Pas(u, x, pas, al)
    if al <= 0 then return x, 8 end
    if u < 1 then return x + pas * (1 - 2 * u), 8 end
    return x + pas * (2 * Lisse(u - 1) - 1), 8 + 19 * al * sin((u - 1) * math.pi)
end

--- Les os d'un gardien : 14 matrices dans `g`. Un gardien = { x, y, z, yaw, d (chemin), al (marche), att (attaque), k (leve), f (tombe),
--- arme, choc, fauche }. Rend le plus grand ecart entre une main ou un pied et son but (0 : tout tient).
function SAKIN_GARDIEN.Poser(g, s, now, arme, foulee)
    local grain = s.grain or 0
    Mettre(POSES.garde)
    Vers(POSES.pointe, Lisse(s.att))
    local al = s.al
    if al > 0 then
        -- en marche, le haut du corps garde un peu de sa pose : la lance reste basse pour l'attaquant
        local lp, ly = X[14], X[15]
        Vers(POSES.marche, al)
        X[14], X[15] = X[14] + (lp - X[14]) * 0.6 * s.att, X[15] + (ly - X[15]) * 0.6 * s.att
    end
    for i = 1, 16 do REPOS[i] = X[i] end
    if s.arme and s.arme > 0 then Estoc(now - s.arme, arme, s.visd, s.vish) end
    if s.fauche then Fauche(now - s.fauche) end
    if s.choc then
        local t = now - s.choc
        if t >= 0 and t < 0.45 then Vers(POSES.choc, t < 0.06 and t / 0.06 or 1 - Lisse((t - 0.06) / 0.39)) end
    end
    if s.k < 1 then Vers(POSES.naitre, 1 - Lisse(s.k * 1.5 - 0.5)) end
    if s.f > 0 then Vers(POSES.chute, Lisse(s.f * 2.2)) end

    -- il respire ; en marche, le bassin monte et descend
    local ph = s.d / foulee * math.pi
    local souffle = sin(now * 1.9 + grain) * (1 - al)
    local px, pz = X[1], X[2] + souffle * 0.7 - al * 4 * abs(cos(ph))
    local dos = (X[4] + souffle * 0.8) * RAD
    local cy = X[3] + al * 9 * sin(ph)
    local ct = (X[5] - al * 9 * sin(ph)) * RAD
    cy = cy * RAD

    local pas = foulee / 2 * al

    local w = g.w
    w.c, w.s = cos(s.yaw * RAD), sin(s.yaw * RAD)
    w.x, w.y, w.z = s.x, s.y, s.z - (1 - s.k) * 150
    local cb, sb = cos(cy), sin(cy)
    Os(g.bassin, w, px, 0, pz, sin(dos * 0.35) * -cb, sin(dos * 0.35) * -sb, -1, cb, sb, 0)
    local trop = 0
    for c = 1, 2 do
        local sg = c == 1 and 1 or -1
        local hx, hy = px - sb * 9.5 * sg, cb * 9.5 * sg
        local fx, fz = Pas((ph / math.pi + c - 1) % 2, X[c == 1 and 7 or 9], pas, al)
        local fy = X[c == 1 and 8 or 10]
        local kx, ky, kz, e = Plier(hx, hy, pz - 2, fx, fy, fz, CUISSE, TIBIA, cb - sb * 0.25 * sg, sb + cb * 0.25 * sg, 0.1)
        if e > 0 then                       -- jambe tendue : le pied decolle plutot que l'os ne s'allonge
            local q = (CUISSE + TIBIA) / (e + CUISSE + TIBIA)
            fx, fy, fz = hx + (fx - hx) * q, hy + (fy - hy) * q, pz - 2 + (fz - pz + 2) * q
            g.pas = max(g.pas or 0, e)
        end
        Os(g["cuisse" .. c], w, hx, hy, pz - 2, kx - hx, ky - hy, kz - pz + 2, cb, sb, 0)
        Os(g["tibia" .. c], w, kx, ky, kz, fx - kx, fy - ky, fz - kz, cb, sb, 0.01)
        local ouvre = (c == 1 and 0.06 or -0.38) * (1 - al)
        Os(g["pied" .. c], w, fx, fy, fz, 0, 0, -1, 1, ouvre, 0)
    end

    -- le buste : son axe monte, penche vers ou il regarde
    local ca, sa, cd, sd = cos(ct), sin(ct), cos(dos), sin(dos)
    local ux, uy, uz = sd * ca, sd * sa, cd
    local tx, ty, tz = px, 0, pz + 9
    Os(g.torse, w, tx, ty, tz, -ux, -uy, -uz, ca, sa, 0)
    -- la tete regarde devant, quoi que fasse le buste
    local tp, nx, ny, nz = X[6] * RAD + dos * 0.25, tx + ux * 46, ty + uy * 46, tz + uz * 46
    local ta = ct * 0.25
    Os(g.tete, w, nx, ny, nz, -sin(tp) * cos(ta), -sin(tp) * sin(ta), -cos(tp), cos(ta), sin(ta), 0)

    -- la lance suit la main droite, la main gauche suit la hampe
    local lp, la = X[14] * RAD, X[15] * RAD
    local lx, ly, lz = cos(lp) * cos(la), cos(lp) * sin(la), sin(lp)
    local vz = X[13] + souffle * 0.9 - al * 3 * abs(cos(ph))
    local mx, my, mz = X[11], X[12], vz
    local ex, ey, ez = -sa * 21, ca * 21, 0
    local bx, by, bz = tx + ux * 38, ty + uy * 38, tz + uz * 38
    for c = 1, 2 do
        local sg = c == 1 and 1 or -1
        local qx, qy, qz = mx, my, mz
        if c == 1 then qx, qy, qz = mx + lx * X[16], my + ly * X[16], mz + lz * X[16] end
        local ax, ay, az = bx + ex * sg, by + ey * sg, bz + ez * sg
        local kx, ky, kz, e = Plier(ax, ay, az, qx, qy, qz, BRAS, AVANT, -sa * 0.75 * sg - ca * 0.45, ca * 0.75 * sg - sa * 0.45, -0.75)
        trop = max(trop, e)
        -- d'ou le sable coule de lui : les epaules, les coudes
        local q, n = g.coule, c * 6 - 5
        q[n], q[n + 1], q[n + 2], q[n + 3], q[n + 4], q[n + 5] = ax, ay + 8 * sg, az, kx, ky, kz
        Os(g["brash" .. c], w, ax, ay, az, kx - ax, ky - ay, kz - az, ca, sa, 0.01)
        Os(g["brasb" .. c], w, kx, ky, kz, qx - kx, qy - ky, qz - kz, ca, sa, 0.4)
    end
    -- Os() pose -z le long de l'axe : la hampe, elle, est le long de x
    Os(g.lance, w, mx, my, mz, lz * cos(la), lz * sin(la), -cos(lp), lx, ly, lz)
    return trop
end

-- la piece de chaque os
SAKIN_GARDIEN.OS = { { "bassin", "bassin" }, { "torse", "torse" }, { "tete", "tete" }, { "cuisse1", "cuisse" }, { "cuisse2", "cuisse" }, { "tibia1", "tibia" },
    { "tibia2", "tibia" }, { "pied1", "pied" }, { "pied2", "pied" }, { "brash1", "brash" }, { "brash2", "brash" }, { "brasb1", "brasb" }, { "brasb2", "brasb" },
    { "lance", "lance" }, { "lance", "fer" } }
function SAKIN_GARDIEN.Neuf()
    local g = { w = {}, coule = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } }
    for _, o in ipairs(SAKIN_GARDIEN.OS) do g[o[1]] = g[o[1]] or Matrix() end
    return g
end

