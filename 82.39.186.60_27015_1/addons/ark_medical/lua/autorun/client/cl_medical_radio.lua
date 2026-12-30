-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_radio.lua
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
--  ARK_MEDICAL — LA RADIOGRAPHIE (minijeu « radiographie »)
--
--  Le patient allonge sur la table, vu de dessus, dans la peau de son
--  personnage. Trois temps :
--
--    1 cliches     ses plaintes disent ou chercher. Le champ lumineux suit la
--                  souris et montre, en transparence, ce qu'il y a sous la
--                  peau ; la molette choisit la cassette (crane, thorax,
--                  membre) ; clic maintenu, la dose de chakra monte, on
--                  relache dans la zone juste. Champ decentre, film brule ou
--                  trop pale : a refaire
--    2 lecture     chaque film au negatoscope. Les lesions sont CELLES DU
--                  PATIENT, chacune a sa facon : un trait de fracture
--                  deplace, un os broye, des eclats de metal plus blancs que
--                  l'os, un hematome, une plaie pleine d'air, un reseau de
--                  chakra rompu ou empoisonne, un coeur eteint. On designe,
--                  on nomme. Clic droit maintenu : la loupe
--    3 compte rendu
--
--  Les chiffres et la lecture de chaque blessure vivent dans ARK_MED_RADIO
--  (sh_medical_radio), les primitives dans ARK_MED_DESSIN (cl_medical_dessin).
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local D = ARK_MED_DESSIN
local RNDX = include("rndx.lua")
local IsValid = IsValid
local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_B = TEXT_ALIGN_BOTTOM or 4
local TA_M = TEXT_ALIGN_CENTER
local TAU = pi * 2
local F_TITRE, F_SUB, F_SMALL = "ARK_MG_Title", "ARK_MG_Sub", "ARK_MG_Small"

local COL = D.COL
local CA, CM, OutCubic = D.CA, D.CM, D.OutCubic
local Rond, Cercle, Boite, Trait, Quad, Tri, Tache = D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Tri, D.Tache
local Son, Dist, Txt, Lueur = D.Son, D.Dist, D.Txt, D.Lueur
local BR = D.Bras

local CF = {
    film = Color(8, 12, 16),       mou = Color(74, 84, 92),       poumon = Color(20, 26, 32),
    coeur = Color(104, 114, 122),  os = Color(226, 233, 238),     moelle = Color(150, 162, 170),
    metal = Color(255, 255, 255),  air = Color(2, 4, 6),          hemat = Color(140, 150, 158),
    poison = Color(170, 84, 210),  poison2 = Color(120, 214, 100), chakra = Color(62, 205, 210),
    negato = Color(206, 222, 232), blouse = Color(150, 186, 210),  blouse2 = Color(116, 150, 176),
    cheveux = Color(36, 28, 24),   bandage = Color(236, 232, 222), champ = Color(255, 232, 160),
    pantalon = Color(40, 56, 82),  pale = Color(196, 198, 196),    tampon = Color(214, 60, 60),
}

-- ── Anatomie (unites du corps : 0 en haut du crane, x > 0 = cote gauche du
--    patient, a droite de l'ecran). Les membres sont decrits a gauche et
--    reflechis par sx = -1 pour la droite.
local BRAS = {
    -- os longs : x1, y1, x2, y2, r1, r2, epiphyse haute, epiphyse basse
    longs = {
        { 110, 178, 126, 300, 9, 8, 15, 12 },     -- humerus
        { 133, 314, 146, 420, 5, 5.5, 7, 7 },     -- radius
        { 121, 314, 132, 422, 5.5, 4.5, 8, 6 },   -- cubitus
    },
    carpes = { 138, 432, 4.5, 130, 431, 4, 146, 433, 4, 134, 440, 4, 142, 441, 4, 127, 439, 3.5 },
    mou = { 110, 165, 128, 305, 25, 20, 128, 305, 147, 430, 20, 15 },
    main = { 138, 478, 24, 42 },
    chakra = { 108, 172, 126, 300, 145, 425, 142, 500 },
    coupe = 0.62,
    epais = 20,
}
BRAS.doigts = {
    148, 438, 158, 458, 3,  158, 459, 164, 474, 2.5,  164, 475, 167, 486, 2.2,
}
for j = 1, 4 do
    local x = 146 - 7 * (j - 1)
    local seg = { x, 442, x + 1, 470, 2.8,  x + 1, 472, x + 1.5, 490, 2.3,
                  x + 1.5, 492, x + 1.8, 503, 2,  x + 1.8, 505, x + 2, 513, 1.8 }
    for _, v in ipairs(seg) do BRAS.doigts[#BRAS.doigts + 1] = v end
end

local JAMBE = {
    longs = {
        { 52, 414, 50, 560, 10, 9, 0, 15 },       -- femur
        { 50, 582, 48, 728, 9, 7, 14, 8 },        -- tibia
        { 64, 586, 62, 726, 4, 3.5, 5, 6 },       -- perone
    },
    mou = { 46, 395, 50, 570, 34, 25, 50, 570, 46, 738, 25, 15 },
    pied = { 48, 768, 18, 28 },
    chakra = { 44, 400, 50, 560, 48, 730, 48, 772 },
    cheville = { 52, 740 },
    epais = 28,
}
JAMBE.orteils = {}
for i = 0, 4 do
    local x = 40 + 6.5 * i
    local seg = { x, 752, x, 776, 2.6,  x, 778, x, 790, 2 }
    for _, v in ipairs(seg) do JAMBE.orteils[#JAMBE.orteils + 1] = v end
end

local MACHOIRE = { -40, 94, -38, 120, -20, 134, 0, 138, 20, 134, 38, 120, 40, 94 }
local COTES = {}
for k = 0, 9 do
    local y = 182 + 19 * k
    if k < 8 then
        COTES[#COTES + 1] = { 10, y, 44, y - 6, 76, y + 6, 88, y + 26 }
    else
        COTES[#COTES + 1] = { 10, y, 40, y - 2, 66, y + 10 }
    end
end
local CHAKRA_THORAX = { 0, 172, 0, 388 }
local COEUR = { 16, 272 }

-- Les boites des regions (x0, y0, x1, y1) et les formats de cassette.
local BOITES = {
    tete = { -58, 0, 58, 170 },        thorax = { -98, 150, 98, 395 },
    bras_d = { -180, 150, -92, 520 },  bras_g = { 92, 150, 180, 520 },
    jambe_d = { -100, 370, -6, 800 },  jambe_g = { 6, 370, 100, 800 },
}
local FORMATS = {
    { nom = "18 × 24", w = 130, h = 175 },
    { nom = "35 × 43", w = 225, h = 285 },
    { nom = "20 × 90", w = 110, h = 450 },
}
local COTE = { bras_d = -1, bras_g = 1, jambe_d = -1, jambe_g = 1 }
local APERCU = { "thorax", "tete", "bras_d", "bras_g", "jambe_d", "jambe_g" }
local MEMBRE = { bras_d = "bras", bras_g = "bras", jambe_d = "jambe", jambe_g = "jambe" }
local REPLI = { "empoisonnement", "reseau_chakra_abime", "hemorragie", "commotion", "eclats_metal" }

local E = {
    cliches = { scene = "cliches", court = "CLICHÉS", titre = "LES CLICHÉS",
        hint = "Centrez le champ sur ce qui fait mal. Molette : cassette. Clic maintenu : dose, relâchez dans la zone." },
    lecture = { scene = "lecture", court = "LECTURE", titre = "LECTURE AU NÉGATOSCOPE",
        hint = "Désignez chaque anomalie et nommez-la. Rien à voir : RIEN À SIGNALER. Clic droit maintenu : loupe." },
    rapport = { scene = "rapport", court = "COMPTE RENDU", titre = "COMPTE RENDU",
        hint = "Le compte rendu part au dossier du patient." },
}
local ETAPES = { E.cliches, E.lecture, E.rapport }
local NUMS = { "1", "2", "3" }

local T, RA
local PH = {}

local function Info(p, G, msg) G.info, G.infoT = msg, p.Clock end

local function Avancer(p, G, n)
    G.temps = n
    G.scene = ETAPES[n].scene
    G.trans = T.transition
    G.transDebut = p.Clock
    p.Titre, p.Hint = ETAPES[n].titre, ETAPES[n].hint
    Son("buttons/lightswitch2.wav", 110 + n * 6, 0.35)
end

-- ── Transformations (corps -> ecran) ────────────────────────────────────────
local function PX(F, x) return F.ox + (x - F.cx) * F.s end
local function PY(F, y) return F.oy + (y - F.cy) * F.s end

local function Os(F, x1, y1, x2, y2, r1, r2, a)
    local X1, Y1, X2, Y2 = PX(F, x1), PY(F, y1), PX(F, x2), PY(F, y2)
    local dx, dy = X2 - X1, Y2 - Y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    local nx, ny = -dy / l, dx / l
    local R1, R2 = r1 * F.s, r2 * F.s
    Quad(X1 + nx * R1, Y1 + ny * R1, X2 + nx * R2, Y2 + ny * R2, X2 - nx * R2, Y2 - ny * R2,
        X1 - nx * R1, Y1 - ny * R1, CA(CF.os, a))
    local q1, q2 = R1 * 0.42, R2 * 0.42
    if q1 > 0.6 then
        Quad(X1 + nx * q1, Y1 + ny * q1, X2 + nx * q2, Y2 + ny * q2, X2 - nx * q2, Y2 - ny * q2,
            X1 - nx * q1, Y1 - ny * q1, CA(CF.moelle, a * 0.7))
    end
end

local function Capsule(F, x1, y1, x2, y2, r1, r2, col, a)
    local X1, Y1, X2, Y2 = PX(F, x1), PY(F, y1), PX(F, x2), PY(F, y2)
    local dx, dy = X2 - X1, Y2 - Y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    local nx, ny = -dy / l, dx / l
    local R1, R2 = r1 * F.s, r2 * F.s
    Quad(X1 + nx * R1, Y1 + ny * R1, X2 + nx * R2, Y2 + ny * R2, X2 - nx * R2, Y2 - ny * R2,
        X1 - nx * R1, Y1 - ny * R1, CA(col, a))
    Rond(X1, Y1, R1, CA(col, a))
    Rond(X2, Y2, R2, CA(col, a))
end

local function Disque(F, x, y, r, col, a) Rond(PX(F, x), PY(F, y), r * F.s, CA(col, a)) end
local function Ligne(F, x1, y1, x2, y2, ep, col, a)
    Trait(PX(F, x1), PY(F, y1), PX(F, x2), PY(F, y2), max(1, ep * F.s), CA(col, a))
end

local ELL = {}
for i = 1, 28 do ELL[i] = { x = 0, y = 0 } end
local function Ellipse(F, x, y, rx, ry, col, a)
    local X, Y = PX(F, x), PY(F, y)
    for i = 1, 28 do
        local t = (i - 1) / 28 * TAU
        ELL[i].x, ELL[i].y = X + cos(t) * rx * F.s, Y + sin(t) * ry * F.s
    end
    draw.NoTexture()
    surface.SetDrawColor(CA(col, a))
    surface.DrawPoly(ELL)
end

local function Anneau(F, x, y, rx, ry, ep, col, a, a0, a1)
    a0, a1 = a0 or 0, a1 or TAU
    local n = max(4, floor((a1 - a0) / TAU * 32))
    local X, Y, s = PX(F, x), PY(F, y), F.s
    for i = 0, n - 1 do
        local t0, t1 = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
        local c0, s0, c1, s1 = cos(t0), sin(t0), cos(t1), sin(t1)
        Quad(X + c0 * rx * s, Y + s0 * ry * s, X + c1 * rx * s, Y + s1 * ry * s,
            X + c1 * (rx - ep) * s, Y + s1 * (ry - ep) * s, X + c0 * (rx - ep) * s, Y + s0 * (ry - ep) * s, CA(col, a))
    end
end

--- Point a la fraction u d'une polyligne (plate), reflechie par sx.
local function SurChemin(ch, u, sx)
    local total = 0
    for i = 1, #ch - 3, 2 do total = total + Dist(ch[i], ch[i + 1], ch[i + 2], ch[i + 3]) end
    local cible = clamp(u, 0, 1) * total
    for i = 1, #ch - 3, 2 do
        local l = Dist(ch[i], ch[i + 1], ch[i + 2], ch[i + 3])
        if cible <= l or i >= #ch - 3 then
            local t = l > 0 and clamp(cible / l, 0, 1) or 0
            local x = ch[i] + (ch[i + 2] - ch[i]) * t
            local y = ch[i + 1] + (ch[i + 3] - ch[i + 1]) * t
            local nx, ny = -(ch[i + 3] - ch[i + 1]), ch[i + 2] - ch[i]
            local nl = sqrt(nx * nx + ny * ny)
            if nl > 0 then nx, ny = nx / nl, ny / nl end
            return sx * x, y, sx * nx, ny
        end
        cible = cible - l
    end
    return sx * ch[1], ch[2], 1, 0
end

-- ============================================================================
--  LE PATIENT ET SES LESIONS (poses une fois a l'ouverture)
-- ============================================================================

local function Etat(G, reg)
    local e = G.etat[reg]
    if not e then
        e = { frac = {}, rupt = {}, poison = {}, oeil = {} }
        G.etat[reg] = e
    end
    return e
end

local function Libre(G, reg, x, y, ecart)
    for _, l in ipairs(G.lesions) do
        if l.reg == reg and l.x and Dist(l.x, l.y, x, y) < ecart then return false end
    end
    return true
end

--- Les choix du diagnostic : la bonne lesion et trois autres possibles a cet
--- endroit du corps, melangees.
local function Options(reg, juste)
    local pool, vu = {}, { [juste] = true }
    local ids = {}
    for id in pairs(RA.LECTURE) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local def = ARK_MEDICAL and ARK_MEDICAL.Injuries and ARK_MEDICAL.Injuries[id]
        if def and not vu[id] then
            for _, z in ipairs(def.zones or {}) do
                if RA.RegionDe(id, z) == reg then pool[#pool + 1] = id vu[id] = true break end
            end
        end
    end
    for _, id in ipairs(REPLI) do
        if #pool >= 6 then break end
        if not vu[id] then pool[#pool + 1] = id vu[id] = true end
    end
    local out = { juste }
    while #out < 4 and #pool > 0 do
        out[#out + 1] = table.remove(pool, math.random(#pool))
    end
    for i = #out, 2, -1 do
        local j = math.random(i)
        out[i], out[j] = out[j], out[i]
    end
    return out
end

local function NomDe(id)
    local L = RA.LECTURE[id]
    if L and L.nom then return L.nom end
    local def = ARK_MEDICAL and ARK_MEDICAL.Injuries and ARK_MEDICAL.Injuries[id]
    return def and def.name or id
end

local function Triangles(g, x, y, n, rayon, t0, t1)
    for _ = 1, n do
        local cx, cy = x + math.Rand(-rayon, rayon), y + math.Rand(-rayon, rayon)
        local s, a = math.Rand(t0, t1), math.Rand(0, TAU)
        for k = 0, 2 do
            local b = a + k * TAU / 3 + math.Rand(-0.4, 0.4)
            local r = s * math.Rand(0.6, 1.2)
            g[#g + 1] = cx + cos(b) * r
            g[#g + 1] = cy + sin(b) * r
        end
    end
end

--- Pose une lesion du patient sur son film : ou elle est, et sa forme.
local function Placer(G, l)
    local reg, k = l.reg, l.k
    local e = Etat(G, reg)
    local g = {}
    l.g, l.r = g, 22
    local sx = COTE[reg] or 1
    local membre = MEMBRE[reg]

    if membre then
        local A = membre == "bras" and BRAS or JAMBE
        if k == "fracture" or k == "comminutive" then
            local libres = {}
            for i = 1, 3 do
                if not e.frac[i] and not (e.ampute and i > 1) and not (e.cal and i ~= 1) then libres[#libres + 1] = i end
            end
            local b = #libres > 0 and libres[math.random(#libres)] or 1
            local O = A.longs[b]
            local t = math.Rand(0.32, 0.66)
            if e.ampute then t = math.Rand(0.2, 0.42) end
            local sg = math.random() < 0.5 and -1 or 1
            local Fr = { t = t, gap = k == "comminutive" and 0.04 or 0.012,
                dx = math.Rand(2.5, 5) * sg * (k == "comminutive" and 1.7 or 1), dy = math.Rand(1, 3),
                rot = math.Rand(0.03, 0.08) * sg * (k == "comminutive" and 2 or 1), ang = math.Rand(-0.7, 0.7) }
            e.frac[b] = Fr
            l.x, l.y = sx * (O[1] + (O[3] - O[1]) * t), O[2] + (O[4] - O[2]) * t
            if k == "comminutive" then Triangles(g, l.x, l.y, 7, O[5] * 2.4, 2, 4.5) end
            l.r = 24
            return
        elseif k == "amputation" and membre == "bras" then
            e.ampute = true
            local O = A.longs[1]
            local t = A.coupe
            l.x, l.y = sx * (O[1] + (O[3] - O[1]) * t), O[2] + (O[4] - O[2]) * t + 10
            l.r = 26
            return
        elseif k == "cal_vicieux" and membre == "jambe" then
            e.cal = { ang = math.Rand(0.16, 0.26) * (math.random() < 0.5 and -1 or 1) }
            local O = A.longs[2]
            l.x, l.y = sx * (O[1] + O[3]) * 0.5, (O[2] + O[4]) * 0.5
            l.r = 26
            return
        elseif k == "entorse" and membre == "jambe" then
            e.entorse = true
            l.x, l.y = sx * A.cheville[1], A.cheville[2]
            l.r = 24
            return
        end
        -- le reste se pose le long du membre, dans les parties molles
        local u0, u1 = 0.08, 0.92
        if e.ampute then u0, u1 = 0.04, 0.42 end
        local x, y, nx, ny
        for _ = 1, 12 do
            local u = math.Rand(u0, u1)
            x, y, nx, ny = SurChemin(A.chakra, u, sx)
            local lat = (k == "chakra" or k == "poison" or k == "hematome") and 0
                or math.Rand(0.3, 0.75) * A.epais * (math.random() < 0.5 and -1 or 1)
            x, y = x + nx * lat, y + ny * lat
            if Libre(G, reg, x, y, 44) then break end
        end
        l.x, l.y = x, y
    elseif reg == "tete" then
        if k == "crane" then
            local th = math.Rand(-2.5, -0.65)
            l.x, l.y = cos(th) * 50, 68 + sin(th) * 60
            for i = 0, 4 do
                local f = 1.12 - i * 0.1
                local j = th + math.Rand(-0.06, 0.06)
                g[#g + 1] = cos(j) * 50 * f
                g[#g + 1] = 68 + sin(j) * 60 * f
            end
            l.hx, l.hy = cos(th) * 50 * 0.74, 68 + sin(th) * 60 * 0.74
            l.r = 24
            return
        elseif k == "commotion" then
            e.commotion = true
            l.x, l.y, l.r = 0, 60, 30
            return
        elseif k == "oculaire" or k == "oeil_creve" then
            local side = l.z == "oeil_g" and 1 or (l.z == "oeil_d" and -1 or nil)
            if not side then side = e.oeil[1] and -1 or (e.oeil[-1] and 1 or (math.random() < 0.5 and -1 or 1)) end
            l.x, l.y, l.r = side * 20, 74, 18
            if k == "oeil_creve" then e.oeil[side] = true return end
            g[1], g[2] = l.x + math.Rand(-4, 4), l.y + math.Rand(-3, 3)
            for i = 0, 3 do
                g[#g + 1] = l.x - 10 + i * 7 + math.Rand(-1, 1)
                g[#g + 1] = 86 + (i % 2) * 3
            end
            return
        end
        local x, y
        for _ = 1, 12 do
            if k == "poison" then
                x, y = math.Rand(-22, 22), math.Rand(44, 88)
            elseif k == "chakra" then
                local th = math.Rand(0, TAU)
                x, y = cos(th) * 30, 64 + sin(th) * 34
            else
                local th = math.Rand(-2.6, -0.5)
                x, y = cos(th) * 54, 68 + sin(th) * 64
            end
            if Libre(G, reg, x, y, 30) then break end
        end
        l.x, l.y = x, y
    else
        if k == "arret" then
            e.arret = true
            l.x, l.y, l.r = COEUR[1], COEUR[2], 30
            return
        end
        local x, y
        for _ = 1, 12 do
            if k == "chakra" then
                x, y = 0, math.Rand(190, 370)
            else
                x, y = math.Rand(-70, 70), math.Rand(190, 340)
            end
            if Libre(G, reg, x, y, 44) and Dist(x, y, COEUR[1], COEUR[2]) > 40 then break end
        end
        l.x, l.y = x, y
    end

    -- la forme, la ou la lesion est tombee
    local x, y = l.x, l.y
    if k == "eclats" then
        Triangles(g, x, y, math.random(4, 7), 14, 2.2, 5)
        l.r = 26
    elseif k == "plaie_profonde" or k == "coupure" or k == "entaille" then
        local long = k == "plaie_profonde" and 34 or (k == "entaille" and 24 or 14)
        local a = math.Rand(0, pi)
        g[1], g[2] = x - cos(a) * long * 0.5, y - sin(a) * long * 0.5
        g[3], g[4] = x + cos(a) * long * 0.5, y + sin(a) * long * 0.5
        l.ep = k == "plaie_profonde" and 3.2 or (k == "entaille" and 2.4 or 1.6)
    elseif k == "lacerations" or k == "cicatrices" then
        for _ = 1, 3 do
            local a = math.Rand(0, pi)
            local ox, oy = x + math.Rand(-10, 10), y + math.Rand(-10, 10)
            for i = 0, 3 do
                local f = (i - 1.5) * 6
                local j = k == "lacerations" and math.Rand(-2.5, 2.5) or (i - 1.5) * (i - 1.5) * 0.6
                g[#g + 1] = ox + cos(a) * f - sin(a) * j
                g[#g + 1] = oy + sin(a) * f + cos(a) * j
            end
        end
    elseif k == "beante" then
        local a = math.Rand(0, pi)
        for i = 0, 9 do
            local t = i / 10 * TAU
            local rx, ry = math.Rand(12, 16), math.Rand(5, 8)
            local px, py = cos(t) * rx, sin(t) * ry
            g[#g + 1] = x + px * cos(a) - py * sin(a)
            g[#g + 1] = y + px * sin(a) + py * cos(a)
        end
        l.r = 26
    elseif k == "ecorchures" then
        for _ = 1, 16 do
            g[#g + 1] = x + math.Rand(-12, 12)
            g[#g + 1] = y + math.Rand(-12, 12)
        end
    elseif k == "poison" then
        e.poison[#e.poison + 1] = x
        e.poison[#e.poison + 1] = y
        for _ = 1, 7 do
            g[#g + 1] = math.Rand(0, TAU)
            g[#g + 1] = math.Rand(14, 34)
        end
        l.r = 26
    elseif k == "chakra" then
        e.rupt[#e.rupt + 1] = x
        e.rupt[#e.rupt + 1] = y
        for _ = 1, 9 do
            g[#g + 1] = x + math.Rand(-12, 12)
            g[#g + 1] = y + math.Rand(-12, 12)
        end
    elseif k == "hematome" then
        l.r = 28
    end
end

-- ── Init ────────────────────────────────────────────────────────────────────
local function Init(p, cfg)
    RA = ARK_MED_RADIO
    T = RA and RA.Tempo
    if not (T and D and BR) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0,
        nom = isstring(cfg.nom) and cfg.nom ~= "" and cfg.nom or "PATIENT",
        etat = {}, lesions = {}, films = {}, fmt = 2, flashT = -9, charge = nil,
        champ = { bx = 0, by = 0, x = 0, y = 0, w = 0, h = 0 }, vise = nil, cov = 0, ratio = 0,
        FB = { ox = 0, oy = 0, cx = 0, cy = 0, s = 0 }, FF = { ox = 0, oy = 0, cx = 0, cy = 0, s = 0 },
        FL = { ox = 0, oy = 0, cx = 0, cy = 0, s = 0 },
        peau = BR.PEAU_DEFAUT,
        pale = (tonumber(cfg.bl) or 100) < 60,
    }
    p.G = G
    local function X(v) return G.cx + v * U end
    local function Y(v) return G.oy + v * U end
    G.zone = { x = X(-930), y = Y(150), w = 760 * U, h = 720 * U }
    G.colA = { x = X(-150), w = 420 * U }
    G.plaintes = { x = X(-150), y = Y(150), w = 420 * U, h = 330 * U }
    G.consts = { x = X(-150), y = Y(500), w = 420 * U, h = 370 * U }
    G.negC = { x = X(290), y = Y(150), w = 600 * U, h = 720 * U }
    G.negL = G.zone
    G.liste = { x = X(-150), y = Y(500), w = 420 * U, h = 270 * U }
    G.ras = { x = X(-150), y = Y(790), w = 420 * U, h = 80 * U }
    G.constats = { x = X(290), y = Y(150), w = 600 * U, h = 720 * U }
    G.plateau = { x = X(-930), y = Y(892), w = 1820 * U, h = 58 * U }
    G.FB.ox, G.FB.oy, G.FB.s = G.zone.x + G.zone.w * 0.5, G.zone.y + 14 * U, 0.86 * U
    G.fbx = G.FB.ox

    -- les lesions du patient, telles que le serveur les a passees
    for _, src in ipairs(RA.Lesions(cfg)) do
        local L = RA.LECTURE[src.id]
        local l = { id = src.id, z = src.z, reg = RA.RegionDe(src.id, src.z),
            k = L and L.k or "generique", nom = NomDe(src.id), trouve = false }
        if l.k == "amputation" and MEMBRE[l.reg] ~= "bras" then l.k = "generique" end
        if l.k == "cal_vicieux" and MEMBRE[l.reg] ~= "jambe" then l.k = "fracture" end
        if l.k == "entorse" and MEMBRE[l.reg] ~= "jambe" then l.k = "hematome" end
        G.lesions[#G.lesions + 1] = l
    end
    -- d'abord ce qui change l'anatomie (le moignon avant les plaies du bras)
    for _, l in ipairs(G.lesions) do if l.k == "amputation" or l.k == "cal_vicieux" then Placer(G, l) end end
    for _, l in ipairs(G.lesions) do if not l.x then Placer(G, l) end end
    for _, l in ipairs(G.lesions) do l.opts = Options(l.reg, l.id) end

    -- ses plaintes, region par region : c'est ce qui dit ou chercher
    G.requises = RA.Requises(G.lesions)
    G.lignes = {}
    for _, reg in ipairs(G.requises) do
        local dits, n = {}, 0
        for _, l in ipairs(G.lesions) do
            if l.reg == reg and n < 2 then
                local L = RA.LECTURE[l.id]
                local pl = L and L.plainte or string.lower(l.nom)
                local deja = false
                for _, d in ipairs(dits) do if d == pl then deja = true end end
                if not deja then dits[#dits + 1] = pl n = n + 1 end
            end
        end
        local texte = #dits > 0 and table.concat(dits, " ; ") or "aucune plainte : cliché de contrôle"
        G.lignes[#G.lignes + 1] = { reg = reg, titre = RA.REGIONS[reg].nom, texte = texte }
    end
    G.lec = { i = 1, films = {}, glisseT = -9, menu = nil, faits = {} }
    Avancer(p, G, 1)
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Boite(reg) return BOITES[reg] end
function PH.Centre(G, reg)
    local B = BOITES[reg]
    return PX(G.FB, (B[1] + B[3]) * 0.5), PY(G.FB, (B[2] + B[4]) * 0.5)
end
function PH.FormatJuste(reg) return ARK_MED_RADIO.REGIONS[reg].format end
function PH.Film(G) return G.lec.films[G.lec.i] end
function PH.Dans(px, py, b) return px >= b.x and px <= b.x + b.w and py >= b.y and py <= b.y + b.h end

local function TransfoFilm(G, F, reg, N)
    local B = BOITES[reg]
    local bw, bh = B[3] - B[1] + 30, B[4] - B[2] + 30
    local iw, ih = N.w - 40 * G.U, N.h - 110 * G.U
    F.s = min(iw / bw, ih / bh)
    F.cx, F.cy = (B[1] + B[3]) * 0.5, (B[2] + B[4]) * 0.5
    F.ox, F.oy = N.x + N.w * 0.5, N.y + 70 * G.U + ih * 0.5
    return F
end

function PH.Point(G, l)
    local F = TransfoFilm(G, G.FF, l.reg, G.negL)
    return PX(F, l.x), PY(F, l.y)
end
function PH.Option(G, id)
    local M = G.lec.menu
    if not M then return nil end
    for i, o in ipairs(M.l.opts) do
        if o == id then return M.x + 10 * G.U, M.y + (i - 1) * 50 * G.U + 20 * G.U end
    end
end

-- ── Le champ ────────────────────────────────────────────────────────────────
local function Champ(G, mx, my)
    local Z, F, c = G.zone, G.FB, G.champ
    local fmt = FORMATS[G.fmt]
    local bx, by
    if G.charge then
        bx, by = G.charge.bx, G.charge.by
    else
        local x, y = clamp(mx, Z.x, Z.x + Z.w), clamp(my, Z.y, Z.y + Z.h)
        bx, by = F.cx + (x - F.ox) / F.s, F.cy + (y - F.oy) / F.s
    end
    c.bx, c.by = bx, by
    c.x, c.y = PX(F, bx - fmt.w * 0.5), PY(F, by - fmt.h * 0.5)
    c.w, c.h = fmt.w * F.s, fmt.h * F.s
    -- la region qu'il couvre le mieux
    local x0, y0, x1, y1 = bx - fmt.w * 0.5, by - fmt.h * 0.5, bx + fmt.w * 0.5, by + fmt.h * 0.5
    local best, cov, ratio = nil, 0, 0
    for _, reg in ipairs(RA.ORDRE) do
        local B = BOITES[reg]
        local ox = max(0, min(x1, B[3]) - max(x0, B[1]))
        local oy = max(0, min(y1, B[4]) - max(y0, B[2]))
        local aire = (B[3] - B[1]) * (B[4] - B[2])
        local cv = ox * oy / aire
        if cv > cov then best, cov, ratio = reg, cv, fmt.w * fmt.h / aire end
    end
    if cov < 0.5 then best = nil end
    G.vise, G.cov, G.ratio = best, cov, ratio
end

local function FilmPret(G, reg)
    local f = G.films[reg]
    return f and f.ok and G.clock - f.t0 >= T.developpe
end

local function Tirer(p, G)
    local c = G.charge
    G.charge = nil
    local reg, v = G.vise, c.v
    G.flashT = G.clock
    p.Shake = max(p.Shake or 0, 3 * G.U)
    Son("ambient/energy/whiteflash.wav", 130, 0.35)
    if not reg then
        p:Warn("Le champ ne vise aucune région.", 0.5, 3)
        return
    end
    local f = { reg = reg, v = v, t0 = G.clock, ok = true, cov = G.cov,
        fx = G.champ.bx, fy = G.champ.by, fw = FORMATS[G.fmt].w, fh = FORMATS[G.fmt].h }
    local bande = RA.REGIONS[reg].expo
    if G.cov < T.couverture then
        f.ok, f.coupe = false, true
        p:Warn("Champ décentré : la région est coupée. À refaire.", 0.5, 4)
    elseif v < bande[1] then
        f.ok, f.sous = false, true
        p:Warn("Cliché sous-exposé : trop peu de chakra. À refaire.", 0.5, 4)
    elseif v > bande[2] then
        f.ok, f.sur = false, true
        p:Warn("Cliché surexposé : le film est brûlé. À refaire.", 0.5, 4)
    elseif G.ratio > T.trop_large then
        p:Warn("Champ trop large : dose inutile. Prenez une cassette plus petite.", 0.5, 3)
    end
    if f.ok then
        Info(p, G, RA.REGIONS[reg].nom .. " : cliché net.")
    end
    G.films[reg] = f.ok and f or (G.films[reg] and G.films[reg].ok and G.films[reg]) or f
    G.dernier = f
    Son("physics/plastic/plastic_box_impact_soft1.wav", 120, 0.3)
end

local function VersLecture(p, G)
    local L = G.lec
    for _, reg in ipairs(RA.ORDRE) do
        if G.films[reg] and G.films[reg].ok then L.films[#L.films + 1] = reg end
    end
    L.i, L.glisseT = 1, G.clock
    Avancer(p, G, 2)
end

local function FilmLu(G, reg)
    for _, l in ipairs(G.lesions) do
        if l.reg == reg and not l.trouve then return false end
    end
    return true
end

local function VersRapport(p, G)
    local lignes = {}
    for _, reg in ipairs(G.lec.films) do
        local n = 0
        for _, l in ipairs(G.lec.faits) do
            if l.reg == reg then
                n = n + 1
                lignes[#lignes + 1] = { RA.REGIONS[reg].court .. " : " .. string.lower(l.nom), COL.texte }
            end
        end
        if n == 0 then lignes[#lignes + 1] = { RA.REGIONS[reg].court .. " : rien à signaler", COL.dim } end
    end
    local n = #G.lec.faits
    lignes[#lignes + 1] = { n == 0 and "Conclusion : examen normal."
        or ("Conclusion : " .. n .. (n > 1 and " lésions." or " lésion.") .. " Prise en charge possible."), COL.accent }
    G.rapport = { lignes = lignes }
    Avancer(p, G, 3)
end

local function FilmSuivant(p, G)
    local L = G.lec
    L.menu = nil
    if L.i >= #L.films then
        VersRapport(p, G)
        return
    end
    L.i, L.glisseT = L.i + 1, G.clock
    Son("physics/plastic/plastic_box_impact_soft1.wav", 100, 0.3)
end

-- ── Mise a jour, clics ──────────────────────────────────────────────────────
local function Update(p, dt)
    local G = p.G
    if not G or G.erreur then p:Fail("GESTE INDISPONIBLE") return end
    G.clock = p.Clock
    local mx, my = p:CursorPos()
    if not G.peauLue then
        G.peauLue = true
        local c = IsValid(p.Patient) and BR.PeauDe(p.Patient)
        if c then G.peau = c end
        if G.pale then
            local c2 = CM(G.peau, CF.pale, 0.35, 255)
            G.peau = Color(c2.r, c2.g, c2.b)
        end
    end
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.radiographie.Release(p, MOUSE_LEFT) end
        if G.droite and not input.IsMouseDown(MOUSE_RIGHT) then G.droite = false end
    end
    if G.trans > 0 then G.trans = G.trans - dt return end

    local sc = G.scene
    if sc == "cliches" then
        if G.charge then
            local c = G.charge
            c.t = c.t + dt
            c.v = min(1, c.t / T.charge)
            if c.v >= c.bip then
                c.bip = c.bip + 0.1
                Son("buttons/blip1.wav", 80 + floor(c.v * 120), 0.18)
            end
        end
        Champ(G, mx, my)
        local tout = true
        for _, reg in ipairs(G.requises) do
            if not FilmPret(G, reg) then tout = false break end
        end
        if tout and not G.charge then VersLecture(p, G) end
    elseif sc == "rapport" then
        G.rapport.t0 = G.rapport.t0 or G.clock
        if G.clock - G.rapport.t0 >= T.compte_rendu then
            p:Win(clamp(1 - 0.8 * p.Errors / max(1, p.MaxErr), 0.4, 1))
        end
    end
end

local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = true return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = true
    if G.trans > 0 then return end
    local sc = G.scene
    if sc == "cliches" then
        if PH.Dans(mx, my, G.zone) and not G.charge then
            Champ(G, mx, my)
            G.charge = { bx = G.champ.bx, by = G.champ.by, t = 0, v = 0, bip = 0.1 }
        end
        return
    end
    if sc ~= "lecture" then return end
    local L = G.lec
    if G.clock - L.glisseT < T.glisse then return end
    local reg = L.films[L.i]
    if not reg then return end
    -- le menu de diagnostic ouvert : on choisit, ou on le ferme
    local M = L.menu
    if M then
        if G.clock - M.t0 < T.menu then return end
        for i, id in ipairs(M.l.opts) do
            local y = M.y + (i - 1) * 50 * G.U
            if mx >= M.x and mx <= M.x + 330 * G.U and my >= y and my <= y + 44 * G.U then
                L.menu = nil
                if id == M.l.id then
                    M.l.trouve = true
                    L.faits[#L.faits + 1] = M.l
                    Son("buttons/button14.wav", 115, 0.4)
                    Info(p, G, M.l.nom .. " : noté.")
                    if FilmLu(G, reg) then FilmSuivant(p, G) end
                else
                    p:Warn("Mauvaise lecture : ce n'est pas « " .. NomDe(id) .. " ».", 1, 5)
                end
                return
            end
        end
        L.menu = nil
        return
    end
    if PH.Dans(mx, my, G.ras) then
        if FilmLu(G, reg) then
            FilmSuivant(p, G)
        else
            p:Warn("Une lésion vous échappe sur ce cliché.", 1, 5)
        end
        return
    end
    if not PH.Dans(mx, my, G.negL) then return end
    local F = TransfoFilm(G, G.FF, reg, G.negL)
    local bx, by = F.cx + (mx - F.ox) / F.s, F.cy + (my - F.oy) / F.s
    for _, l in ipairs(G.lesions) do
        if l.reg == reg and not l.trouve and Dist(bx, by, l.x, l.y) <= l.r then
            local x = min(mx + 16 * G.U, G.w - 350 * G.U)
            local y = min(my - 20 * G.U, G.h - 220 * G.U)
            L.menu = { l = l, x = x, y = y, t0 = G.clock }
            Son("buttons/lightswitch2.wav", 150, 0.25)
            return
        end
    end
    for _, l in ipairs(G.lesions) do
        if l.reg == reg and l.trouve and Dist(bx, by, l.x, l.y) <= l.r then return end
    end
    local N = G.negL
    if mx < N.x + 16 * G.U or mx > N.x + N.w - 16 * G.U or my < N.y + 50 * G.U or my > N.y + N.h - 16 * G.U then return end
    p:Warn("Rien d'anormal ici.", 0.5, 3)
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = false return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = false
    if G.scene == "cliches" and G.charge then Tirer(p, G) end
end

local function Wheel(p, delta)
    local G = p.G
    if not G or G.erreur or G.scene ~= "cliches" or G.charge then return end
    G.fmt = (G.fmt - 1 + (delta > 0 and 1 or -1)) % #FORMATS + 1
    Son("buttons/lightswitch2.wav", 140 + G.fmt * 10, 0.2)
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

-- ── Le patient sur la table ─────────────────────────────────────────────────
local function DessinerPatient(G, F)
    local peau = G.peau
    Ellipse(F, 0, 420, 170, 400, COL.noir, 60)
    for s = -1, 1, 2 do
        Capsule(F, s * 46, 395, s * 50, 570, 34, 25, CF.pantalon, 255)
        Capsule(F, s * 50, 570, s * 46, 738, 25, 15, CF.pantalon, 255)
        Ellipse(F, s * 48, 768, 18, 28, peau, 255)
    end
    for s = -1, 1, 2 do
        local e = G.etat[s < 0 and "bras_d" or "bras_g"]
        if e and e.ampute then
            local O = BRAS.longs[1]
            local t = BRAS.coupe
            local x, y = s * (O[1] + (O[3] - O[1]) * t), O[2] + (O[4] - O[2]) * t
            Capsule(F, s * 110, 168, x, y, 25, 22, peau, 255)
            Disque(F, x, y + 4, 22, CF.bandage, 255)
        else
            Capsule(F, s * 110, 168, s * 128, 305, 25, 20, peau, 255)
            Capsule(F, s * 128, 305, s * 147, 430, 20, 15, peau, 255)
            Ellipse(F, s * 138, 478, 22, 40, peau, 255)
        end
    end
    -- la blouse
    Quad(PX(F, -98), PY(F, 165), PX(F, 98), PY(F, 165), PX(F, 80), PY(F, 395), PX(F, -80), PY(F, 395), CA(CF.blouse, 255))
    Quad(PX(F, 40), PY(F, 165), PX(F, 98), PY(F, 165), PX(F, 80), PY(F, 395), PX(F, 34), PY(F, 395), CA(CF.blouse2, 120))
    Ellipse(F, -104, 184, 30, 26, CF.blouse, 255)
    Ellipse(F, 104, 184, 30, 26, CF.blouse, 255)
    Ligne(F, 0, 170, 0, 230, 2, CF.blouse2, 200)
    -- la tete
    Capsule(F, 0, 128, 0, 168, 22, 24, peau, 255)
    Ellipse(F, 0, 54, 57, 50, CF.cheveux, 255)
    Ellipse(F, 0, 76, 50, 60, peau, 255)
    local eo = G.etat.tete and G.etat.tete.oeil or nil
    for s = -1, 1, 2 do
        if eo and eo[s] then
            Ellipse(F, s * 20, 74, 14, 11, COL.noir, 230)
            Ligne(F, s * 20 - 26, 64, s * 20 + 26, 64, 2.5, COL.noir, 200)
        else
            Ligne(F, s * 20 - 10, 74, s * 20 + 10, 75, 2, CM(peau, COL.noir, 0.5, 255), 220)
        end
    end
    Ligne(F, 0, 82, -3, 96, 3, CM(peau, COL.noir, 0.35, 255), 120)
    Ligne(F, -12, 112, 12, 112, 3, CM(peau, COL.noir, 0.4, 255), 200)
end

-- ── Le squelette ─────────────────────────────────────────────────────────────
local function OsLong(F, sx, O, Fr, a, tronque)
    local x1, y1, x2, y2 = sx * O[1], O[2], sx * O[3], O[4]
    local r2, e2 = O[6], O[8]
    if O[7] > 0 then Disque(F, x1, y1, O[7], CF.os, a * 0.9) end
    if tronque then
        -- le moignon : l'os s'arrete net, arrondi
        x2, y2 = x1 + (x2 - x1) * tronque, y1 + (y2 - y1) * tronque
        r2, e2 = O[5], O[5] * 1.15
    end
    if not Fr then
        Os(F, x1, y1, x2, y2, O[5], r2, a)
        if e2 > 0 then Disque(F, x2, y2, e2, CF.os, a * 0.9) end
        return
    end
    local t, g = Fr.t / (tronque or 1), Fr.gap
    local mx, my = x1 + (x2 - x1) * t, y1 + (y2 - y1) * t
    local ra = O[5] + (r2 - O[5]) * t
    Os(F, x1, y1, x1 + (x2 - x1) * (t - g), y1 + (y2 - y1) * (t - g), O[5], ra, a)
    local c, s = cos(Fr.rot), sin(Fr.rot)
    local ax, ay = (x2 - x1) * g, (y2 - y1) * g
    local bx, by = x2 - mx, y2 - my
    local Ax, Ay = mx + ax * c - ay * s + Fr.dx * sx, my + ax * s + ay * c + Fr.dy
    local Bx, By = mx + bx * c - by * s + Fr.dx * sx, my + bx * s + by * c + Fr.dy
    Os(F, Ax, Ay, Bx, By, ra, r2, a)
    if e2 > 0 then Disque(F, Bx, By, e2, CF.os, a * 0.9) end
    -- le trait de fracture : un liseré net a travers la corticale
    local d = ra * 1.6
    Ligne(F, mx - cos(Fr.ang) * d, my - sin(Fr.ang) * d * 0.4, mx + cos(Fr.ang) * d, my + sin(Fr.ang) * d * 0.4,
        1.2, CF.film, a)
end

local function DessinerBras(G, F, sx, e, a, fluo)
    local A = BRAS
    local L = A.mou
    local tronque = e and e.ampute and A.coupe or nil
    if tronque then
        local O = A.longs[1]
        local x, y = sx * (O[1] + (O[3] - O[1]) * tronque), O[2] + (O[4] - O[2]) * tronque + 14
        Capsule(F, sx * L[1], L[2], x, y, L[5], L[5] * 0.9, CF.mou, a * 0.55)
    else
        Capsule(F, sx * L[1], L[2], sx * L[3], L[4], L[5], L[6], CF.mou, a * 0.55)
        Capsule(F, sx * L[7], L[8], sx * L[9], L[10], L[11], L[12], CF.mou, a * 0.55)
        Ellipse(F, sx * A.main[1], A.main[2], A.main[3], A.main[4], CF.mou, a * 0.5)
    end
    local fr = e and e.frac or nil
    OsLong(F, sx, A.longs[1], fr and fr[1], a, tronque)
    if tronque then return end
    OsLong(F, sx, A.longs[2], fr and fr[2], a)
    OsLong(F, sx, A.longs[3], fr and fr[3], a)
    local c = A.carpes
    for i = 1, #c, 3 do Disque(F, sx * c[i], c[i + 1], c[i + 2], CF.os, a * 0.85) end
    local dg = A.doigts
    for i = 1, #dg, 5 do Os(F, sx * dg[i], dg[i + 1], sx * dg[i + 2], dg[i + 3], dg[i + 4], dg[i + 4] * 0.85, a * 0.9) end
end

local function DessinerJambe(G, F, sx, e, a)
    local A = JAMBE
    local L = A.mou
    local entorse = e and e.entorse
    Capsule(F, sx * L[1], L[2], sx * L[3], L[4], L[5], L[6], CF.mou, a * 0.55)
    Capsule(F, sx * L[7], L[8], sx * L[9], L[10], L[11], L[12], CF.mou, a * 0.55)
    Ellipse(F, sx * A.pied[1], A.pied[2], A.pied[3], A.pied[4], CF.mou, a * 0.5)
    if entorse then
        Ellipse(F, sx * A.cheville[1], A.cheville[2], 30, 22, CF.mou, a * 0.45)
    end
    -- le bassin et la tete du femur
    Anneau(F, sx * 54, 384, 40, 18, 4, CF.os, a * 0.7, pi, TAU)
    Disque(F, sx * 40, 400, 15, CF.os, a * 0.9)
    Os(F, sx * 40, 400, sx * 52, 414, 8, 9, a)
    Disque(F, sx * 66, 410, 9, CF.os, a * 0.85)
    local fr = e and e.frac or nil
    OsLong(F, sx, A.longs[1], fr and fr[1], a)
    Disque(F, sx * 50, 566, 9, CF.os, a * 0.5)
    if e and e.cal then
        -- un cal vicieux : le tibia et le perone tordus, un bourrelet d'os
        for b = 2, 3 do
            local O = A.longs[b]
            local x1, y1, x2, y2 = sx * O[1], O[2], sx * O[3], O[4]
            local mx, my = (x1 + x2) * 0.5, (y1 + y2) * 0.5
            local c, s = cos(e.cal.ang * sx), sin(e.cal.ang * sx)
            local bx, by = x2 - mx, y2 - my
            Os(F, x1, y1, mx, my, O[5], O[5], a)
            Os(F, mx, my, mx + bx * c - by * s, my + bx * s + by * c, O[5], O[6], a)
            if O[7] > 0 then Disque(F, x1, y1, O[7], CF.os, a * 0.9) end
            if b == 2 then
                Disque(F, mx, my, O[5] * 2.0, CF.os, a * 0.5)
                Disque(F, mx + 4 * sx, my - 3, O[5] * 1.5, CF.os, a * 0.45)
            end
        end
    else
        OsLong(F, sx, A.longs[2], fr and fr[2], a)
        OsLong(F, sx, A.longs[3], fr and fr[3], a)
    end
    local dz = entorse and 5 or 0
    Disque(F, sx * 44, 736, 7, CF.os, a * 0.85)
    Disque(F, sx * 62, 734, 6, CF.os, a * 0.85)
    Disque(F, sx * 52, 744 + dz, 9, CF.os, a * 0.85)
    Disque(F, sx * 52, 756 + dz, 8, CF.os, a * 0.8)
    local o = A.orteils
    for i = 1, #o, 5 do Os(F, sx * o[i], o[i + 1] + dz, sx * o[i + 2], o[i + 3] + dz, o[i + 4], o[i + 4] * 0.85, a * 0.9) end
end

local function DessinerTete(G, F, e, a)
    Ellipse(F, 0, 72, 57, 70, CF.mou, a * 0.5)
    Ellipse(F, 0, 68, 46, 55, CF.mou, a * 0.35)
    Anneau(F, 0, 68, 50, 60, 6.5, CF.os, a)
    for s = -1, 1, 2 do
        if e and e.oeil[s] then
            Ellipse(F, s * 20, 74, 12, 10, CF.film, a * 0.9)
            Anneau(F, s * 20, 74, 14, 12, 3, CF.os, a * 0.75, 0.4, TAU - 0.9)
        else
            Anneau(F, s * 20, 74, 13, 11, 3, CF.os, a * 0.85)
        end
    end
    Tri(PX(F, 0), PY(F, 84), PX(F, 8), PY(F, 100), PX(F, -8), PY(F, 100), CA(CF.film, a * 0.7))
    for i = -4, 4 do Os(F, i * 5, 104, i * 5, 112, 2, 2, a * 0.9) end
    for i = 1, #MACHOIRE - 3, 2 do
        Os(F, MACHOIRE[i], MACHOIRE[i + 1], MACHOIRE[i + 2], MACHOIRE[i + 3], 3.6, 3.6, a)
    end
    for y = 146, 166, 10 do Os(F, -9, y, 9, y, 3.6, 3.6, a * 0.9) end
end

local function DessinerThorax(G, F, e, a)
    Quad(PX(F, -98), PY(F, 165), PX(F, 98), PY(F, 165), PX(F, 80), PY(F, 395), PX(F, -80), PY(F, 395), CA(CF.mou, a * 0.5))
    Ellipse(F, -48, 252, 40, 82, CF.poumon, a * 0.85)
    Ellipse(F, 48, 252, 40, 82, CF.poumon, a * 0.85)
    local gros = e and e.arret and 1.12 or 1
    Ellipse(F, COEUR[1], COEUR[2], 46 * gros, 52 * gros, CF.coeur, a * 0.7)
    for y = 172, 384, 12 do Os(F, -9, y, 9, y, 4.2, 4.2, a * 0.9) end
    Os(F, 0, 176, 0, 262, 7, 6, a * 0.6)
    for s = -1, 1, 2 do
        Os(F, s * 8, 170, s * 90, 160, 5, 5, a)
        Anneau(F, s * 78, 200, 22, 40, 2, CF.os, a * 0.4)
        for _, c in ipairs(COTES) do
            for i = 1, #c - 3, 2 do Os(F, s * c[i], c[i + 1], s * c[i + 2], c[i + 3], 3, 3, a * 0.8) end
        end
    end
end

-- ── Les lesions par-dessus ──────────────────────────────────────────────────
local function DessinerLesion(G, F, l, a)
    local k, g = l.k, l.g
    if k == "eclats" then
        for i = 1, #g - 5, 6 do
            Tri(PX(F, g[i]), PY(F, g[i + 1]), PX(F, g[i + 2]), PY(F, g[i + 3]), PX(F, g[i + 4]), PY(F, g[i + 5]), CA(CF.metal, a))
        end
        Rond(PX(F, l.x), PY(F, l.y), 18 * F.s, CA(CF.metal, a * 0.08))
    elseif k == "comminutive" then
        for i = 1, #g - 5, 6 do
            Tri(PX(F, g[i]), PY(F, g[i + 1]), PX(F, g[i + 2]), PY(F, g[i + 3]), PX(F, g[i + 4]), PY(F, g[i + 5]), CA(CF.os, a * 0.95))
        end
    elseif k == "plaie_profonde" or k == "coupure" or k == "entaille" then
        if k == "plaie_profonde" then Tache(PX(F, l.x), PY(F, l.y), 20 * F.s, CF.hemat, a * 0.35) end
        Ligne(F, g[1], g[2], g[3], g[4], l.ep, CF.air, a * 0.95)
        if k == "entaille" then
            Tri(PX(F, g[3]), PY(F, g[4]) - 3 * F.s, PX(F, g[3]) + 4 * F.s, PY(F, g[4]) + 3 * F.s,
                PX(F, g[3]) - 4 * F.s, PY(F, g[4]) + 3 * F.s, CA(CF.air, a * 0.9))
        end
    elseif k == "lacerations" or k == "cicatrices" then
        local col, ep, al = CF.air, 2, a * 0.9
        if k == "cicatrices" then col, ep, al = CF.os, 1.4, a * 0.4 end
        for p0 = 1, #g - 7, 8 do
            for i = p0, p0 + 4, 2 do Ligne(F, g[i], g[i + 1], g[i + 2], g[i + 3], ep, col, al) end
        end
    elseif k == "beante" then
        local cx, cy = PX(F, l.x), PY(F, l.y)
        local n = #g
        for i = 1, n - 1, 2 do
            local j = i + 2 > n and 1 or i + 2
            Tri(cx, cy, PX(F, g[i]), PY(F, g[i + 1]), PX(F, g[j]), PY(F, g[j + 1]), CA(CF.air, a * 0.95))
        end
    elseif k == "hematome" then
        Tache(PX(F, l.x), PY(F, l.y), 30 * F.s, CF.hemat, a * 0.5)
        Tache(PX(F, l.x) + 6 * F.s, PY(F, l.y) - 4 * F.s, 18 * F.s, CF.hemat, a * 0.35)
    elseif k == "ecorchures" then
        for i = 1, #g - 1, 2 do Rond(PX(F, g[i]), PY(F, g[i + 1]), 1.1 * F.s, CA(CF.os, a * 0.35)) end
    elseif k == "poison" then
        local cx, cy = PX(F, l.x), PY(F, l.y)
        local pul = 0.7 + 0.3 * sin(G.clock * 3)
        Tache(cx, cy, 22 * F.s, CF.poison, a * 0.55 * pul)
        for i = 1, #g - 1, 2 do
            local an, lg = g[i], g[i + 1]
            Trait(cx, cy, cx + cos(an) * lg * F.s, cy + sin(an) * lg * F.s, max(1, 1.4 * F.s),
                CA(i % 4 == 1 and CF.poison or CF.poison2, a * 0.7 * pul))
        end
    elseif k == "chakra" then
        for i = 1, #g - 1, 2 do
            local f = 0.5 + 0.5 * sin(G.clock * 13 + i)
            Rond(PX(F, g[i]), PY(F, g[i + 1]), (1 + f) * F.s, CA(f > 0.6 and COL.blanc or CF.chakra, a * f))
        end
    elseif k == "crane" then
        Tache(PX(F, l.hx), PY(F, l.hy), 16 * F.s, CF.hemat, a * 0.45)
        for i = 1, #g - 3, 2 do Ligne(F, g[i], g[i + 1], g[i + 2], g[i + 3], 2, CF.film, a) end
    elseif k == "oculaire" then
        Rond(PX(F, g[1]), PY(F, g[2]), 2.6 * F.s, CA(CF.metal, a))
        Rond(PX(F, g[1]), PY(F, g[2]), 6 * F.s, CA(CF.metal, a * 0.15))
        for i = 3, #g - 3, 2 do Ligne(F, g[i], g[i + 1], g[i + 2], g[i + 3], 1.5, CF.film, a) end
    elseif k == "entorse" then
        Tache(PX(F, l.x), PY(F, l.y), 24 * F.s, CF.hemat, a * 0.3)
    elseif k == "generique" then
        Tache(PX(F, l.x), PY(F, l.y), 20 * F.s, CF.hemat, a * 0.4)
    end
end

-- ── Le reseau de chakra (la radiographie au chakra le montre) ──────────────
local function Rompu(e, x, y)
    local r = e and e.rupt
    if not r then return false end
    for i = 1, #r - 1, 2 do if Dist(r[i], r[i + 1], x, y) < 13 then return true end end
    return false
end
local function Empoisonne(e, x, y)
    local r = e and e.poison
    if not r then return false end
    for i = 1, #r - 1, 2 do if Dist(r[i], r[i + 1], x, y) < 60 then return true end end
    return false
end

local function Tirets(G, F, e, ch, sx, a, jusqua)
    local t = G.clock
    local d0 = 0
    for i = 1, #ch - 3, 2 do
        local x1, y1, x2, y2 = sx * ch[i], ch[i + 1], sx * ch[i + 2], ch[i + 3]
        if jusqua and y1 >= jusqua then return end
        local l = Dist(x1, y1, x2, y2)
        local n = max(1, floor(l / 9))
        for j = 0, n - 1 do
            local f0, f1 = j / n, (j + 0.55) / n
            local ax, ay = x1 + (x2 - x1) * f0, y1 + (y2 - y1) * f0
            if jusqua and ay >= jusqua then return end
            if not Rompu(e, ax, ay) then
                local bx, by = x1 + (x2 - x1) * f1, y1 + (y2 - y1) * f1
                local fl = 0.55 + 0.45 * sin(t * 5 - (d0 + j * 9) * 0.07)
                local col = Empoisonne(e, ax, ay) and CF.poison or CF.chakra
                Ligne(F, ax, ay, bx, by, 2.2, col, a * 0.5 * fl)
            end
        end
        d0 = d0 + l
        if not Rompu(e, x2, y2) then
            Disque(F, x2, y2, 2.6, Empoisonne(e, x2, y2) and CF.poison or CF.chakra, a * 0.7)
        end
    end
end

local function DessinerChakra(G, F, reg, a)
    local e = G.etat[reg]
    local t = G.clock
    if MEMBRE[reg] == "bras" then
        local jusqua
        if e and e.ampute then
            local O = BRAS.longs[1]
            jusqua = O[2] + (O[4] - O[2]) * BRAS.coupe
        end
        Tirets(G, F, e, BRAS.chakra, COTE[reg], a, jusqua)
    elseif MEMBRE[reg] == "jambe" then
        Tirets(G, F, e, JAMBE.chakra, COTE[reg], a)
    elseif reg == "tete" then
        local n = 26
        for i = 0, n - 1 do
            local t0, t1 = i / n * TAU, (i + 0.5) / n * TAU
            local x0, y0 = cos(t0) * 30, 64 + sin(t0) * 34
            if not Rompu(e, x0, y0) then
                local col = Empoisonne(e, x0, y0) and CF.poison or CF.chakra
                Ligne(F, x0, y0, cos(t1) * 30, 64 + sin(t1) * 34, 2, col, a * 0.4 * (0.6 + 0.4 * sin(t * 4 - i)))
            end
        end
        if e and e.commotion then
            -- une commotion : le chakra du cerveau tremble, se trouble
            local f = 0.5 + 0.25 * sin(t * 7.3) + 0.25 * sin(t * 11.9 + 1)
            Tache(PX(F, 0), PY(F, 60), (14 + 8 * f) * F.s, CF.poison, a * 0.35 * f)
            Tache(PX(F, -4 + 6 * sin(t * 3)), PY(F, 64), 10 * F.s, CF.chakra, a * 0.3 * (1 - f))
        else
            Tache(PX(F, 0), PY(F, 60), 12 * F.s, CF.chakra, a * (0.3 + 0.1 * sin(t * 2)))
        end
        for s = -1, 1, 2 do
            if not (e and e.oeil[s]) then Disque(F, s * 20, 74, 3.2, CF.chakra, a * 0.8) end
        end
    else
        Tirets(G, F, e, CHAKRA_THORAX, 1, a)
        for s = -1, 1, 2 do
            if not (e and e.arret) then
                Ligne(F, COEUR[1], COEUR[2], s * 84, 168, 1.6, CF.chakra, a * 0.25)
            end
        end
        if e and e.arret then
            Disque(F, COEUR[1], COEUR[2], 10, CF.film, a)
            Anneau(F, COEUR[1], COEUR[2], 13, 13, 1.5, CF.chakra, a * 0.25)
        else
            local b = (t * 72 / 60) % 1
            local f = math.exp(-b * 6)
            Disque(F, COEUR[1], COEUR[2], 7 + 3 * f, CF.chakra, a * (0.5 + 0.5 * f))
            Tache(PX(F, COEUR[1]), PY(F, COEUR[2]), (16 + 8 * f) * F.s, CF.chakra, a * 0.3 * f)
        end
    end
end

local function DessinerRegion(G, F, reg, a)
    local e = G.etat[reg]
    local m = MEMBRE[reg]
    if m == "bras" then DessinerBras(G, F, COTE[reg], e, a)
    elseif m == "jambe" then DessinerJambe(G, F, COTE[reg], e, a)
    elseif reg == "tete" then DessinerTete(G, F, e, a)
    else DessinerThorax(G, F, e, a) end
    for _, l in ipairs(G.lesions) do
        if l.reg == reg then DessinerLesion(G, F, l, a) end
    end
    DessinerChakra(G, F, reg, a)
end

-- ── Le champ et l'apercu sous la peau ───────────────────────────────────────
local function Ciseaux(x0, y0, x1, y1)
    render.SetScissorRect(floor(x0), floor(y0), floor(x1 + 0.999), floor(y1 + 0.999), true)
end
local function SansCiseaux() render.SetScissorRect(0, 0, 0, 0, false) end

local function DessinerChamp(p, G)
    local c, U = G.champ, G.U
    local ch = G.charge
    -- sous le champ, on voit au travers
    Ciseaux(c.x, c.y, c.x + c.w, c.y + c.h)
    surface.SetDrawColor(CA(CF.film, 225))
    surface.DrawRect(c.x, c.y, c.w, c.h)
    -- seules les regions que le champ touche (le thorax d'abord : les bras
    -- passent par-dessus)
    local fm = FORMATS[G.fmt]
    local x0, y0 = c.bx - fm.w * 0.5, c.by - fm.h * 0.5
    local x1, y1 = x0 + fm.w, y0 + fm.h
    for _, reg in ipairs(APERCU) do
        local B = BOITES[reg]
        if x1 > B[1] and x0 < B[3] and y1 > B[2] and y0 < B[4] then DessinerRegion(G, G.FB, reg, 150) end
    end
    if ch then
        surface.SetDrawColor(CA(CF.champ, 50 * ch.v))
        surface.DrawRect(c.x, c.y, c.w, c.h)
    end
    SansCiseaux()
    -- le cadre lumineux, la croix du centreur
    local col = ch and CM(CF.champ, COL.blanc, ch.v, 255) or CF.champ
    RNDX.DrawOutlined(4 * U, c.x, c.y, c.w, c.h, CA(col, 230), max(1, 2 * U))
    local x, y = c.x + c.w * 0.5, c.y + c.h * 0.5
    Trait(x - 18 * U, y, x + 18 * U, y, max(1, 1.5 * U), CA(col, 200))
    Trait(x, y - 18 * U, x, y + 18 * U, max(1, 1.5 * U), CA(col, 200))
    SimpleText(FORMATS[G.fmt].nom, F_SMALL, c.x + 6 * U, c.y - 4 * U, CA(col, 240), TA_L, TA_B)
    if G.vise then
        SimpleText(RA.REGIONS[G.vise].nom, F_SMALL, c.x + c.w - 6 * U, c.y - 4 * U,
            CA(G.cov >= T.couverture and COL.vert or COL.ambre, 240), TA_R, TA_B)
    end
end

-- ── Le negatoscope et ses films ─────────────────────────────────────────────
local function DessinerFilm(p, G, f, N, a, decal)
    local U = G.U
    local F = TransfoFilm(G, G.FF, f.reg, N)
    F.ox = F.ox + decal
    local dev = clamp((G.clock - f.t0) / T.developpe, 0, 1)
    local fx, fy, fw, fh = N.x + 16 * U + decal, N.y + 50 * U, N.w - 32 * U, N.h - 66 * U
    Boite(fx, fy, fw, fh, 6 * U, CM(CF.moelle, CF.film, 0.3 + 0.7 * dev, a))
    local x0, y0, x1, y1 = fx, fy, fx + fw, fy + fh
    if f.coupe then
        -- la region coupee : seul ce que le champ a vu est sur le film
        x0 = max(x0, PX(F, f.fx - f.fw * 0.5))
        x1 = min(x1, PX(F, f.fx + f.fw * 0.5))
        y0 = max(y0, PY(F, f.fy - f.fh * 0.5))
        y1 = min(y1, PY(F, f.fy + f.fh * 0.5))
    end
    if x1 > x0 and y1 > y0 then
        Ciseaux(x0, y0, x1, y1)
        local al = a * dev * dev
        if f.sur then al = al * 0.22 end
        DessinerRegion(G, F, f.reg, al)
        if f.sous then
            surface.SetDrawColor(CA(CF.moelle, 150 * dev))
            surface.DrawRect(fx, fy, fw, fh)
        end
        SansCiseaux()
    end
    SimpleText(RA.REGIONS[f.reg].nom, F_SUB, fx + 14 * U, fy + 10 * U, CA(COL.blanc, 200 * dev))
    SimpleText("FACE · CHAKRA", F_SMALL, fx + fw - 14 * U, fy + 14 * U, CA(COL.dim, 200 * dev), TA_R)
    if not f.ok then
        local msg = f.coupe and "CHAMP COUPÉ" or (f.sur and "SUREXPOSÉ" or "SOUS-EXPOSÉ")
        RNDX.DrawOutlined(8 * U, fx + fw * 0.5 - 150 * U, fy + fh * 0.5 - 40 * U, 300 * U, 80 * U, CA(CF.tampon, 220), max(1, 3 * U))
        SimpleText(msg, F_SUB, fx + fw * 0.5, fy + fh * 0.5 - 12 * U, CA(CF.tampon, 240), TA_C, TA_M)
        SimpleText("À REFAIRE", F_SMALL, fx + fw * 0.5, fy + fh * 0.5 + 18 * U, CA(CF.tampon, 240), TA_C, TA_M)
    end
    return F
end

local function DessinerNegato(G, N, a)
    local U = G.U
    RNDX.DrawShadows(14 * U, N.x, N.y, N.w, N.h, CA(COL.noir, 180), 20 * U, 30 * U)
    Boite(N.x, N.y, N.w, N.h, 14 * U, CA(CF.negato, a))
    Boite(N.x, N.y, N.w, 40 * U, 14 * U, CA(COL.panneau, 240))
    SimpleText("NÉGATOSCOPE", F_SMALL, N.x + 16 * U, N.y + 20 * U, CA(COL.dim, 230), TA_L, TA_M)
end

-- ── Les panneaux ────────────────────────────────────────────────────────────
local function Panneau(G, P, titre)
    local U = G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText(titre, F_SMALL, P.x + 16 * U, P.y + 10 * U, CA(COL.dim, 230))
end

local function DessinerPlaintes(G)
    local P, U = G.plaintes, G.U
    Panneau(G, P, "PLAINTES DU PATIENT")
    SimpleText(G.nom, F_SUB, P.x + P.w - 16 * U, P.y + 6 * U, CA(COL.texte, 230), TA_R)
    local y = P.y + 44 * U
    for _, li in ipairs(G.lignes) do
        local f = G.films[li.reg]
        local fait = f and f.ok
        Rond(P.x + 26 * U, y + 12 * U, 9 * U, CA(fait and COL.vert or (f and CF.tampon or COL.dim), 230))
        SimpleText(li.titre, F_SMALL, P.x + 46 * U, y + 2 * U, CA(fait and COL.vert or COL.texte, 240))
        SimpleText(li.texte, F_SMALL, P.x + 46 * U, y + 24 * U, CA(COL.dim, 230))
        y = y + 56 * U
        if y > P.y + P.h - 40 * U then break end
    end
end

local function DessinerConstantes(G)
    local P, U = G.consts, G.U
    Panneau(G, P, "CONSTANTES")
    SimpleText("CASSETTE", F_SMALL, P.x + 16 * U, P.y + 44 * U, CA(COL.dim, 220))
    for i, fm in ipairs(FORMATS) do
        local x = P.x + 16 * U + (i - 1) * 132 * U
        local sel = i == G.fmt
        Boite(x, P.y + 68 * U, 122 * U, 40 * U, 8 * U, CA(sel and COL.accent or COL.noir, sel and 230 or 150))
        SimpleText(fm.nom, F_SMALL, x + 61 * U, P.y + 88 * U, CA(sel and COL.fond or COL.texte, 240), TA_C, TA_M)
    end
    SimpleText("RÉGION", F_SMALL, P.x + 16 * U, P.y + 126 * U, CA(COL.dim, 220))
    SimpleText(G.vise and RA.REGIONS[G.vise].nom or "—", F_SUB, P.x + 16 * U, P.y + 148 * U,
        CA(G.vise and COL.texte or COL.dim, 240))
    -- la dose de chakra : la zone juste depend de l'epaisseur visee
    SimpleText("DOSE DE CHAKRA", F_SMALL, P.x + 16 * U, P.y + 200 * U, CA(COL.dim, 220))
    local bx, by, bw, bh = P.x + 16 * U, P.y + 226 * U, P.w - 32 * U, 26 * U
    Boite(bx, by, bw, bh, 8 * U, CA(COL.noir, 180))
    if G.vise then
        local b = RA.REGIONS[G.vise].expo
        Boite(bx + bw * b[1], by, bw * (b[2] - b[1]), bh, 6 * U, CA(COL.vert, 120))
    end
    local v = G.charge and G.charge.v or 0
    if v > 0 then
        Boite(bx, by + 4 * U, bw * v, bh - 8 * U, 6 * U, CA(v >= 1 and COL.rouge or CF.chakra, 230))
    end
    if G.dernier then
        Trait(bx + bw * G.dernier.v, by - 6 * U, bx + bw * G.dernier.v, by + bh + 6 * U, max(1, 2 * U), CA(COL.blanc, 200))
    end
    SimpleText(Txt(G, "dose", floor(v * 100), "%d %%"), F_SUB, bx + bw, by + bh + 8 * U, CA(COL.texte, 230), TA_R)
    SimpleText("Molette : cassette  ·  clic maintenu : dose", F_SMALL, P.x + 16 * U, P.y + P.h - 34 * U, CA(COL.dim, 200))
end

local function DessinerListe(G, avecRas)
    local P, U, L = G.liste, G.U, G.lec
    Panneau(G, P, "CLICHÉS À LIRE")
    local y = P.y + 44 * U
    for i, reg in ipairs(L.films) do
        local cour, fait = i == L.i, i < L.i
        Boite(P.x + 12 * U, y, P.w - 24 * U, 40 * U, 8 * U, CA(cour and COL.accent or COL.noir, cour and 60 or 110))
        Rond(P.x + 32 * U, y + 20 * U, 8 * U, CA(fait and COL.vert or (cour and COL.accent or COL.dim), 230))
        SimpleText(RA.REGIONS[reg].nom, F_SMALL, P.x + 52 * U, y + 20 * U, CA(cour and COL.texte or COL.dim, 240), TA_L, TA_M)
        y = y + 46 * U
        if y > P.y + P.h - 44 * U then break end
    end
    if not avecRas then return end
    local R0 = G.ras
    Boite(R0.x, R0.y, R0.w, R0.h, 12 * U, CA(COL.panneau, 240))
    RNDX.DrawOutlined(12 * U, R0.x, R0.y, R0.w, R0.h, CA(COL.vert, 200), max(1, 2 * U))
    SimpleText("RIEN À SIGNALER", F_SUB, R0.x + R0.w * 0.5, R0.y + R0.h * 0.5, CA(COL.vert, 240), TA_C, TA_M)
end

local function DessinerConstats(G)
    local P, U = G.constats, G.U
    Panneau(G, P, "CONSTATS")
    local y = P.y + 46 * U
    for _, l in ipairs(G.lec.faits) do
        Rond(P.x + 26 * U, y + 12 * U, 7 * U, CA(COL.rouge, 230))
        SimpleText(RA.REGIONS[l.reg].court, F_SMALL, P.x + 44 * U, y + 2 * U, CA(COL.dim, 230))
        SimpleText(l.nom, F_SUB, P.x + 44 * U, y + 20 * U, CA(COL.texte, 240))
        y = y + 64 * U
        if y > P.y + P.h - 60 * U then break end
    end
end

local function DessinerMarques(G, F, reg, a)
    local U = G.U
    for _, l in ipairs(G.lesions) do
        if l.reg == reg and l.trouve then
            local x, y = PX(F, l.x), PY(F, l.y)
            Cercle(x, y, l.r * F.s, max(1, 2.5 * U), CA(COL.rouge, a))
            SimpleText(l.nom, F_SMALL, x, y - l.r * F.s - 6 * U, CA(COL.rouge, a), TA_C, TA_B)
        end
    end
end

local function DessinerMenu(G)
    local M, U = G.lec.menu, G.U
    if not M then return end
    local ouv = OutCubic((G.clock - M.t0) / T.menu)
    for i, id in ipairs(M.l.opts) do
        local y = M.y + (i - 1) * 50 * U
        local x = M.x - (1 - ouv) * 30 * U
        Boite(x, y, 330 * U, 44 * U, 8 * U, CA(COL.panneau, 245 * ouv))
        RNDX.DrawOutlined(8 * U, x, y, 330 * U, 44 * U, CA(COL.accent, 200 * ouv), max(1, 1.5 * U))
        SimpleText(NomDe(id), F_SMALL, x + 16 * U, y + 22 * U, CA(COL.texte, 255 * ouv), TA_L, TA_M)
    end
end

local function DessinerLoupe(p, G, mx, my)
    local U, L = G.U, G.lec
    local reg = L.films[L.i]
    if not reg or not PH.Dans(mx, my, G.negL) then return end
    local F = TransfoFilm(G, G.FF, reg, G.negL)
    local Lp = G.FL
    Lp.s = F.s * 2.2
    Lp.cx, Lp.cy = F.cx + (mx - F.ox) / F.s, F.cy + (my - F.oy) / F.s
    Lp.ox, Lp.oy = mx, my
    local r = 140 * U
    Ciseaux(mx - r, my - r, mx + r, my + r)
    surface.SetDrawColor(CA(CF.film, 255))
    surface.DrawRect(mx - r, my - r, r * 2, r * 2)
    DessinerRegion(G, Lp, reg, 255)
    DessinerMarques(G, Lp, reg, 255)
    SansCiseaux()
    RNDX.DrawOutlined(10 * U, mx - r, my - r, r * 2, r * 2, CA(COL.accent, 230), max(1, 3 * U))
end

local function DessinerRapport(G)
    local P, U, Rp = G.constats, G.U, G.rapport
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.lampe, 245))
    SimpleText("COMPTE RENDU RADIOLOGIQUE", F_SUB, P.x + 24 * U, P.y + 20 * U, CA(COL.fond, 255))
    SimpleText(G.nom, F_SMALL, P.x + 24 * U, P.y + 52 * U, CA(COL.fond, 200))
    Trait(P.x + 24 * U, P.y + 80 * U, P.x + P.w - 24 * U, P.y + 80 * U, max(1, 2 * U), CA(COL.fond, 120))
    local n = #Rp.lignes
    local vus = Rp.t0 and clamp(floor((G.clock - Rp.t0) / T.compte_rendu * n) + 1, 1, n) or 0
    local y = P.y + 100 * U
    for i = 1, vus do
        local li = Rp.lignes[i]
        SimpleText(li[1], F_SMALL, P.x + 24 * U, y, CA(i == n and COL.fond or CM(li[2], COL.fond, 0.75, 255), 255))
        y = y + 30 * U
        if y > P.y + P.h - 30 * U then break end
    end
end

local function DessinerPlateau(p, G)
    local P, U = G.plateau, G.U
    local n = #ETAPES
    local gap = 14 * U
    local cw = (P.w - gap * (n - 1)) / n
    for i = 1, n do
        local x = P.x + (i - 1) * (cw + gap)
        local fait, cour = i < G.temps, i == G.temps
        local col = fait and COL.vert or (cour and COL.accent or COL.dim)
        Boite(x, P.y, cw, P.h, 10 * U, CA(COL.panneau, cour and 245 or 200))
        if cour then
            RNDX.DrawOutlined(10 * U, x, P.y, cw, P.h, CA(COL.accent, 140 + 100 * (0.5 + 0.5 * sin(p.Clock * 4))), max(1, 2 * U))
        end
        local cx0, cy0 = x + 30 * U, P.y + P.h * 0.5
        Rond(cx0, cy0, 15 * U, CA(col, fait and 230 or 200))
        if fait then
            Trait(cx0 - 7 * U, cy0, cx0 - 2 * U, cy0 + 5 * U, 3 * U, CA(COL.fond, 255))
            Trait(cx0 - 2 * U, cy0 + 5 * U, cx0 + 7 * U, cy0 - 5 * U, 3 * U, CA(COL.fond, 255))
        else
            SimpleText(NUMS[i], F_SMALL, cx0, cy0, CA(COL.fond, 255), TA_C, TA_M)
        end
        SimpleText(ETAPES[i].court, F_SMALL, x + 56 * U, cy0, CA(col, 240), TA_L, TA_M)
    end
end

local function DessinerBandeau(p, G)
    if G.trans <= 0 then return end
    local U, Z = G.U, G.zone
    local age = p.Clock - (G.transDebut or 0)
    local entree = OutCubic(age / 0.3)
    local a = 255 * min(entree, clamp((T.transition - age) / 0.25, 0, 1))
    local x, y = G.cx, Z.y + Z.h * 0.5
    Boite(G.plateau.x, y - 46 * U, G.plateau.w, 92 * U, 0, CA(COL.noir, 150 * a / 255))
    Trait(x - G.plateau.w * 0.5 * entree, y + 40 * U, x + G.plateau.w * 0.5 * entree, y + 40 * U, 2 * U, CA(COL.accent, a))
    SimpleText(Txt(G, "bandeau", G.temps, "TEMPS %d"), F_SMALL, x, y - 30 * U, CA(COL.accent, a), TA_C)
    SimpleText(ETAPES[G.temps].titre, F_TITRE, x + (1 - entree) * 60 * U, y + 4 * U, CA(COL.texte, a), TA_C, TA_M)
end

local function Paint(p, w, h, ox, oy)
    local G = p.G
    if not G or G.erreur then return end
    local mx, my = p:CursorPos()
    local U, Z = G.U, G.zone
    local sc = G.scene
    G.FB.ox = G.fbx + ox
    G.FB.oy = G.zone.y + 14 * U + oy

    if sc == "cliches" then
        RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
        Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
        Lueur(G.FB.ox, G.FB.oy + 380 * G.FB.s, 560 * U, CA(COL.lampe, 18))
        DessinerPatient(G, G.FB)
        if G.trans <= 0 then DessinerChamp(p, G) end
        if G.clock - G.flashT < 0.25 then
            local c = G.champ
            surface.SetDrawColor(CA(COL.blanc, 230 * (1 - (G.clock - G.flashT) / 0.25)))
            surface.DrawRect(c.x, c.y, c.w, c.h)
        end
        DessinerPlaintes(G)
        DessinerConstantes(G)
        local N = G.negC
        DessinerNegato(G, N, 200)
        if G.dernier then
            DessinerFilm(p, G, G.dernier, N, 255, 0)
        else
            SimpleText("Aucun cliché", F_SUB, N.x + N.w * 0.5, N.y + N.h * 0.5, CA(COL.fond, 160), TA_C, TA_M)
        end
    else
        local N = G.negL
        DessinerNegato(G, N, 230)
        local L = G.lec
        local reg = L.films[L.i]
        if reg and G.films[reg] then
            local gl = OutCubic((G.clock - L.glisseT) / T.glisse)
            local F = DessinerFilm(p, G, G.films[reg], N, 255, (1 - gl) * 300 * U)
            DessinerMarques(G, F, reg, 230 * gl)
        end
        DessinerPlaintes(G)
        if sc == "lecture" then
            DessinerListe(G, true)
            DessinerConstats(G)
            if G.droite and not L.menu then DessinerLoupe(p, G, mx, my) end
            DessinerMenu(G)
        else
            DessinerListe(G, false)
            DessinerRapport(G)
        end
    end

    DessinerPlateau(p, G)
    if G.info and p.Clock - (G.infoT or -9) < 3 then
        local a = 255 * clamp(3 - (p.Clock - G.infoT), 0, 1)
        SimpleText(G.info, F_SUB, Z.x + Z.w * 0.5, Z.y + Z.h - 12 * U, CA(COL.ambre, a), TA_C, TA_B)
    end
    DessinerBandeau(p, G)
end

local function Curseur(p, mx, my)
    local G = p.G
    if not G or G.erreur then return end
    local U = G.U
    if G.scene == "cliches" and PH.Dans(mx, my, G.zone) and G.trans <= 0 then return end
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

ARK_MED_MG.Register("radiographie", {
    name = "RADIOGRAPHIE",
    hint = "",
    limit = 150, maxErr = 4,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Wheel = Wheel,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
})

