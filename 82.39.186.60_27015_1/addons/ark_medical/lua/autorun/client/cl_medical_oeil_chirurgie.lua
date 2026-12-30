-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_oeil_chirurgie.lua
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
--  ARK_MEDICAL — LA CHIRURGIE OCULAIRE (minijeu « chirurgie_oeil »)
--
--  Un geste long, en six temps, qui se joue au millimètre. L'œil est dessiné
--  en gros plan dans la loupe, avec SA pupille (tomoe du Sharingan, lames d'un
--  Mangekyô, anneaux des Mûgen…), et chaque temps opératoire a sa main :
--
--    ÉNUCLÉATION                           GREFFE
--    1 anesthésie   seringue tenue/dosée   1 hémostase    cautère tenu
--    2 péritomie    incision au limbe      2 mise en place l'œil porté, tourné
--    3 muscles      crochet puis section   3 nerf optique  fibres appariées
--    4 chakra       sceller au passage     4 chakra        ouvrir au passage
--    5 nerf optique couper en diastole     5 sutures       six points tirés
--    6 extraction   porter l'œil au bocal  6 éveil         suivre la lumière
--
--  Le temps « chakra » n'existe que pour un œil qui porte une pupille. Une
--  jauge de LÉSION remplace le compteur d'erreurs : chaque faute l'entame, à
--  100 % l'orbite est abîmée et le geste échoue. Le cœur du patient s'emballe
--  avec la douleur et les fautes — et c'est sur son rythme qu'on coupe.
--
--  Les chiffres (durées, vitesses, tolérances) vivent dans ARK_PUPILLES.Tempo,
--  partagé : le serveur en déduit le temps minimal d'un geste parfait.
--
--  Souris seule, comme les autres gestes : le clavier n'arrive pas à travers
--  un panneau qui le rend au jeu. La molette tourne l'œil à la mise en place.
--
--  Recette « UI poussée » : horloge du cadre, couleurs de brouillon en anneau,
--  particules en réserve préallouée, textes préparés au changement de temps,
--  aucune allocation dans les Paint.
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local RNDX = include("rndx.lua")
local IsValid, LocalPlayer = IsValid, LocalPlayer
local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs
local sin, cos, atan2, pi, clamp = math.sin, math.cos, math.atan2, math.pi, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_T = TEXT_ALIGN_TOP
local TAU = pi * 2

local K = ScrH() / 1080
local function S(v) return max(1, floor(v * K + 0.5)) end
hook.Add("OnScreenSizeChanged", "ARK_MedOeil_Echelle", function() K = ScrH() / 1080 end)

local F_TITRE, F_BIG, F_SUB, F_SMALL, F_NUM = "ARK_MG_Title", "ARK_MG_Big", "ARK_MG_Sub",
    "ARK_MG_Small", "ARK_MG_Num"

-- ── Palette ─────────────────────────────────────────────────────────────────
local COL = {
    texte  = Color(232, 240, 242), dim     = Color(132, 156, 164),
    accent = Color(62, 205, 210),  vert    = Color(96, 214, 130),
    ambre  = Color(238, 178, 62),  rouge   = Color(232, 84, 84),
    noir   = Color(0, 0, 0),       blanc   = Color(255, 255, 255),
    peau   = Color(196, 146, 122), peau2   = Color(152, 100, 84),
    chair  = Color(172, 56, 60),   cavite  = Color(54, 8, 12),
    sang   = Color(150, 16, 22),   sclere  = Color(244, 240, 232),
    veine  = Color(200, 62, 66),   metal   = Color(180, 190, 198),
    metal2 = Color(90, 100, 108),  muscle  = Color(184, 62, 68),
    muscle2 = Color(226, 118, 116), nerf   = Color(236, 214, 150),
    chakra = Color(96, 200, 255),  fil     = Color(22, 22, 28),
    liquide = Color(150, 196, 122), verre  = Color(206, 234, 240),
    panneau = Color(8, 20, 28),    bord    = Color(34, 78, 86),
    fumee  = Color(150, 150, 156),
}

-- ── Couleurs de brouillon (anneau : aucune allocation au dessin) ────────────
local ANNEAU, ia = {}, 0
for i = 1, 48 do ANNEAU[i] = Color(0, 0, 0, 255) end
local function CA(col, a)
    ia = ia % 48 + 1
    local c = ANNEAU[ia]
    c.r, c.g, c.b, c.a = col.r, col.g, col.b, a or col.a or 255
    return c
end
local function CM(a, b, t, alpha)
    ia = ia % 48 + 1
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

local function Trait(x1, y1, x2, y2, ep, col)
    local dx, dy = x2 - x1, y2 - y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawTexturedRectRotated((x1 + x2) * 0.5, (y1 + y2) * 0.5, l, ep,
        -math.deg(atan2(dy, dx)))
end

local TRI = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
--- Triangle plein, remis dans le sens horaire à l'écran (DrawPoly élimine
--- l'autre sens).
local function Tri(x1, y1, x2, y2, x3, y3, col)
    if (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1) < 0 then x2, y2, x3, y3 = x3, y3, x2, y2 end
    TRI[1].x, TRI[1].y = x1, y1
    TRI[2].x, TRI[2].y = x2, y2
    TRI[3].x, TRI[3].y = x3, y3
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(TRI)
end

local QUAD = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
--- Arc d'anneau de a0 à a1 (radians, sens horaire à l'écran).
local function Arc(cx, cy, r, ep, a0, a1, col)
    if a1 <= a0 then return end
    local n = max(2, math.ceil((a1 - a0) / TAU * 72))
    local ri = r - ep
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 0, n - 1 do
        local t0 = a0 + (a1 - a0) * (i / n)
        local t1 = a0 + (a1 - a0) * ((i + 1) / n)
        local c0, s0, c1, s1 = cos(t0), sin(t0), cos(t1), sin(t1)
        QUAD[1].x, QUAD[1].y = cx + c0 * r, cy + s0 * r
        QUAD[2].x, QUAD[2].y = cx + c1 * r, cy + s1 * r
        QUAD[3].x, QUAD[3].y = cx + c1 * ri, cy + s1 * ri
        QUAD[4].x, QUAD[4].y = cx + c0 * ri, cy + s0 * ri
        surface.DrawPoly(QUAD)
    end
end

local function Son(chemin, hauteur, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(chemin, 60, hauteur or 100, vol or 0.5, CHAN_STATIC) end
end

-- `player/heartbeat1.wav` BOUCLE TOUT SEUL : un Son() par battement empilait
-- des boucles que rien n'arretait, le chirurgien gardait le coeur du patient
-- dans les oreilles. Lance une fois, coupe par StopSound (fin, ou Quitter).
local SON_COEUR = "player/heartbeat1.wav"
local function Coeur(G, oui)
    if oui == (G.coeur or false) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    G.coeur = oui
    if oui then lp:EmitSound(SON_COEUR, 60, 100, 0.25, CHAN_STATIC) else lp:StopSound(SON_COEUR) end
end

local function Dist(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    return sqrt(dx * dx + dy * dy)
end

--- Écart d'angle ramené dans ]-pi, pi].
local function Ecart(a, b)
    local d = (a - b) % TAU
    if d > pi then d = d - TAU end
    return d
end

--- Distance d'un point à un segment.
local function DistSegment(px, py, ax, ay, bx, by)
    local vx, vy = bx - ax, by - ay
    local l2 = vx * vx + vy * vy
    if l2 < 1 then return Dist(px, py, ax, ay), 0 end
    local t = clamp(((px - ax) * vx + (py - ay) * vy) / l2, 0, 1)
    return Dist(px, py, ax + vx * t, ay + vy * t), t
end

-- ── Particules (réserve préallouée par partie) ──────────────────────────────
local P_SANG, P_CHAKRA, P_BULLE, P_FUMEE = 1, 2, 3, 4

local function Reserve(n)
    local t = { i = 0 }
    for k = 1, n do
        t[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 }
    end
    return t
end

local function Emettre(res, x, y, vx, vy, duree, taille, genre)
    res.i = res.i % #res + 1
    local q = res[res.i]
    q.x, q.y, q.vx, q.vy = x, y, vx, vy
    q.vie, q.duree, q.taille, q.genre = duree, duree, taille, genre
end

local function Gerbe(G, x, y, n, genre, force, taille)
    for _ = 1, n do
        local a = math.Rand(0, TAU)
        local v = math.Rand(0.3, 1) * force
        Emettre(G.parts, x, y, cos(a) * v, sin(a) * v - (genre == P_SANG and force * 0.3 or 0),
            math.Rand(0.5, 1.1), taille * math.Rand(0.6, 1.2), genre)
    end
end

local function AvancerParticules(G, dt)
    local res = G.parts
    for k = 1, #res do
        local q = res[k]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            if q.genre == P_SANG then
                q.vy = q.vy + S(900) * dt
            elseif q.genre == P_BULLE then
                q.vy = q.vy - S(60) * dt
            else
                q.vx, q.vy = q.vx * (1 - dt * 2), q.vy * (1 - dt * 2)
            end
        end
    end
end

local function DessinerParticules(G)
    local res = G.parts
    for k = 1, #res do
        local q = res[k]
        if q.vie > 0 then
            local f = q.vie / q.duree
            if q.genre == P_SANG then
                Rond(q.x, q.y, q.taille, CA(COL.sang, 230 * f))
            elseif q.genre == P_CHAKRA then
                Rond(q.x, q.y, q.taille * (0.5 + f), CA(COL.chakra, 220 * f))
            elseif q.genre == P_BULLE then
                Cercle(q.x, q.y, q.taille, S(1.5), CA(COL.blanc, 180 * f))
            else
                Rond(q.x, q.y, q.taille * (2 - f), CA(COL.fumee, 90 * f))
            end
        end
    end
end

-- ── Les visages des pupilles ────────────────────────────────────────────────
--
-- Ce qu'on voit dans la loupe : la couleur de l'iris et son motif. Une clé
-- inconnue retombe sur l'œil ordinaire, un Mangekyô inconnu sur le dessin
-- générique à trois lames.
local LOOKS = {
    [""]                  = { iris = Color(112, 76, 54),  motif = "stries" },
    sub_sharingan         = { iris = Color(196, 22, 30),  motif = "tomoe", n = 3 },
    sub_byakugan          = { iris = Color(224, 222, 238), motif = "blanc" },
    sub_tenseigan         = { iris = Color(118, 186, 255), motif = "etoile", n = 8 },
    sub_ketsuryugan       = { iris = Color(170, 10, 24),  motif = "points", n = 3 },
    sub_kirisogan         = { iris = Color(140, 196, 226), motif = "spirale" },
    sub_soryugan          = { iris = Color(150, 110, 210), motif = "anneaux" },
    sub_pupille_kibutsuji = { iris = Color(226, 140, 40), motif = "fente" },
    sub_pupille_izuno     = { iris = Color(96, 176, 110), motif = "couronne", n = 6 },
    sub_taiyogan          = { iris = Color(255, 184, 56), motif = "etoile", n = 8 },
    sub_suiko_yeux        = { iris = Color(181, 139, 224), motif = "etoile", n = 5 },
    ["ms:itachi"]         = { iris = Color(200, 18, 26),  motif = "lames", n = 3 },
    ["ms:shisui"]         = { iris = Color(200, 18, 26),  motif = "lames", n = 4 },
    ["ms:sasuke"]         = { iris = Color(200, 18, 26),  motif = "lames", n = 6 },
    ["ms:madara"]         = { iris = Color(200, 18, 26),  motif = "lames", n = 3, anneau = true },
    ["ms:obito"]          = { iris = Color(200, 18, 26),  motif = "lames", n = 3, tourne = true },
    ["ms:sarada"]         = { iris = Color(200, 18, 26),  motif = "lames", n = 4, anneau = true },
    ms                    = { iris = Color(200, 18, 26),  motif = "lames", n = 3 },
}

local function LookDe(cle)
    if LOOKS[cle] then return LOOKS[cle] end
    if isstring(cle) and string.sub(cle, 1, 3) == "ms:" then return LOOKS.ms end
    return LOOKS[""]
end

--- Le motif de l'iris en (x, y), rayon ri. `rot` fait tourner ce qui tourne.
local function DessinerIris(look, x, y, ri, rot, a, eveil)
    local iris = look.iris
    Rond(x, y, ri, CA(iris, a))
    -- limbe : l'anneau sombre qui borde tout iris
    Cercle(x, y, ri, max(2, ri * 0.08), CA(COL.noir, 150 * a / 255))
    local motif = look.motif
    local fonce = CA(COL.noir, 235 * a / 255)

    if motif == "stries" then
        for i = 0, 15 do
            local an = i * (TAU / 16) + 0.2
            Trait(x + cos(an) * ri * 0.42, y + sin(an) * ri * 0.42,
                x + cos(an) * ri * 0.92, y + sin(an) * ri * 0.92, max(1, ri * 0.035),
                CA(COL.noir, 60 * a / 255))
        end
        Rond(x, y, ri * 0.38, fonce)
    elseif motif == "tomoe" then
        Cercle(x, y, ri * 0.62, max(1, ri * 0.04), CA(COL.noir, 200 * a / 255))
        for i = 0, look.n - 1 do
            local an = rot + i * (TAU / look.n)
            local tx, ty = x + cos(an) * ri * 0.62, y + sin(an) * ri * 0.62
            Rond(tx, ty, ri * 0.13, fonce)
            local qa = an + pi * 0.5
            Tri(tx + cos(an) * ri * 0.13, ty + sin(an) * ri * 0.13,
                tx - cos(an) * ri * 0.13, ty - sin(an) * ri * 0.13,
                tx + cos(qa) * ri * 0.30, ty + sin(qa) * ri * 0.30, fonce)
        end
        Rond(x, y, ri * 0.24, fonce)
    elseif motif == "lames" then
        local n = look.n
        local r0 = look.tourne and rot * 1.6 or rot * 0.4
        for i = 0, n - 1 do
            local an = r0 + i * (TAU / n)
            local l = pi / n * 0.42
            Tri(x, y, x + cos(an - l) * ri * 0.94, y + sin(an - l) * ri * 0.94,
                x + cos(an + l * 0.4) * ri * 0.94, y + sin(an + l * 0.4) * ri * 0.94, fonce)
        end
        if look.anneau then Cercle(x, y, ri * 0.70, max(1, ri * 0.07), fonce) end
        Rond(x, y, ri * 0.18, fonce)
    elseif motif == "blanc" then
        Rond(x, y, ri * 0.20, CA(COL.dim, 70 * a / 255))
    elseif motif == "etoile" then
        for i = 0, look.n - 1 do
            local an = rot * 0.3 + i * (TAU / look.n)
            Trait(x, y, x + cos(an) * ri * 0.9, y + sin(an) * ri * 0.9, max(1, ri * 0.05),
                CA(COL.blanc, 200 * a / 255))
        end
        Rond(x, y, ri * 0.22, CA(COL.blanc, 230 * a / 255))
    elseif motif == "points" then
        Cercle(x, y, ri * 0.58, max(1, ri * 0.05), fonce)
        for i = 0, look.n - 1 do
            local an = rot * 0.5 + i * (TAU / look.n) - pi * 0.5
            Rond(x + cos(an) * ri * 0.58, y + sin(an) * ri * 0.58, ri * 0.11, fonce)
        end
        Rond(x, y, ri * 0.20, fonce)
    elseif motif == "spirale" then
        for k = 1, 3 do Cercle(x, y, ri * (0.30 + k * 0.19), max(1, ri * 0.03), CA(COL.blanc, 120 * a / 255)) end
        for i = 0, 3 do
            local an = rot + i * (pi * 0.5)
            Arc(x, y, ri * 0.84, max(2, ri * 0.06), an, an + 0.7, CA(COL.noir, 150 * a / 255))
        end
        Rond(x, y, ri * 0.22, fonce)
    elseif motif == "anneaux" then
        for k = 1, 4 do Cercle(x, y, ri * (0.18 + k * 0.19), max(1, ri * 0.045), fonce) end
        Rond(x, y, ri * 0.16, fonce)
    elseif motif == "fente" then
        RNDX.Draw(ri * 0.09, x - ri * 0.09, y - ri * 0.62, ri * 0.18, ri * 1.24, fonce)
        local an = rot
        Rond(x + cos(an) * ri * 0.66, y + sin(an) * ri * 0.66, ri * 0.10, fonce)
    elseif motif == "couronne" then
        for i = 0, look.n - 1 do
            local an = rot * 0.5 + i * (TAU / look.n)
            Rond(x + cos(an) * ri * 0.70, y + sin(an) * ri * 0.70, ri * 0.09, fonce)
        end
        Rond(x, y, ri * 0.30, fonce)
    end

    -- l'éveil d'une pupille greffée : un halo de chakra qui monte
    if eveil and eveil > 0 then
        Cercle(x, y, ri * (1.05 + eveil * 0.25), max(2, ri * 0.06), CA(COL.chakra, 160 * eveil))
    end
    -- reflet de la cornée
    Rond(x - ri * 0.34, y - ri * 0.36, ri * 0.12, CA(COL.blanc, 200 * a / 255))
end

-- ── Les temps opératoires ───────────────────────────────────────────────────
--
-- `titre` va dans le bandeau et la liste ; `l1` sous le titre du cadre ; `l2`
-- dans le panneau, en précision. Tout est écrit ici, une fois.
local TEMPS = {
    anesthesie = { titre = "ANESTHESIE LOCALE",
        l1 = "Piquez les quatre points, dans l'ordre indique.",
        l2 = "Maintenez le clic, relachez quand l'anneau est dans le vert." },
    peritomie  = { titre = "PERITOMIE",
        l1 = "Incisez la conjonctive tout autour de l'iris.",
        l2 = "Maintenez le clic et suivez le cercle, sans vous presser." },
    muscles    = { titre = "SECTION DES MUSCLES",
        l1 = "Accrochez le muscle numerote, puis coupez-le.",
        l2 = "Coupez quand le curseur de tension passe dans le vert." },
    chakra     = { titre = "CANAUX DE CHAKRA",
        l1 = "Scellez chaque noeud au passage du flux.",
        l2 = "Trop tot ou trop tard, le chakra se decharge dans l'orbite." },
    nerf       = { titre = "NERF OPTIQUE",
        l1 = "Coupez les trois fibres entre deux battements.",
        l2 = "Jamais pendant la contraction : hemorragie. Une fibre par battement." },
    extraction = { titre = "EXTRACTION",
        l1 = "Saisissez l'oeil a la cuillere et portez-le au bocal.",
        l2 = "Lentement : une main trop vive le laisse glisser." },
    hemostase  = { titre = "PREPARATION DE L'ORBITE",
        l1 = "Cauterisez chaque saignement de l'orbite.",
        l2 = "Maintenez le cautere sur le point jusqu'a ce qu'il se ferme." },
    placement  = { titre = "MISE EN PLACE",
        l1 = "Amenez l'oeil du bocal dans l'orbite.",
        l2 = "Molette : alignez le repere blanc sur le vert, puis attendez." },
    nerf_g     = { titre = "RACCORD DU NERF",
        l1 = "Reliez chaque fibre de l'oeil a sa jumelle.",
        l2 = "Meme couleur, meme nombre de traits. Relachez entre deux battements." },
    chakra_g   = { titre = "CANAUX DE CHAKRA",
        l1 = "Ouvrez chaque noeud au passage du flux.",
        l2 = "La pupille doit recevoir le chakra de son nouveau porteur." },
    sutures    = { titre = "SUTURE DES MUSCLES",
        l1 = "Tirez chaque point de l'oeil vers l'orbite.",
        l2 = "Un trait droit et pose : le fil ne doit ni devier ni casser." },
    eveil      = { titre = "EVEIL",
        l1 = "Suivez la lumiere du regard.",
        l2 = "Gardez-la dans le cercle jusqu'a ce que l'oeil l'accepte." },
}

-- Les tolérances par difficulté : 1 un œil ordinaire, 3 un Mangekyô.
local DIFF = {
    [1] = { tol = 1.25, vit = 0.85, pen = 0.80 },
    [2] = { tol = 1.00, vit = 1.00, pen = 1.00 },
    [3] = { tol = 0.75, vit = 1.20, pen = 1.25 },
}

-- « POULS 112 », « 37 % » : faits une fois, jamais pendant le geste.
local TXT_POULS, TXT_PCT = {}, {}
for n = 0, 220 do TXT_POULS[n] = tostring(n) end
for n = 0, 100 do TXT_PCT[n] = n .. " %" end

-- ── Le geste ────────────────────────────────────────────────────────────────

--- La géométrie de la scène, LUE PAR LE DESSIN ET PAR LES CLICS : une
--- secousse déplace ce qu'on voit ET ce qu'on touche, sinon on clique à côté.
local function Geo(p)
    local w, h = p:GetWide(), p:GetTall()
    local R = min(h * 0.31, w * 0.22)
    local G = p.O
    local cx = w * 0.42 + (G and G.sx or 0)
    local cy = h * 0.57 + (G and G.sy or 0)
    local re = R * 0.50
    local jx = max(S(100), cx - R - S(150))
    local jy = cy + S(40)
    return cx, cy, R, re, jx, jy
end

--- Une faute. Les points sont des pourcents de lésion, pondérés par la
--- difficulté ; le cœur s'emballe avec.
local function Blesser(p, pts, msg, secousse)
    local G = p.O
    if not G or p.Done then return end
    G.lesion = G.lesion + pts * G.d.pen
    G.pouls = G.pouls + pts * 0.6
    G.flash = 1
    p.Msg, p.MsgClock = msg, p.Clock
    p.Shake = S(secousse or 8)
    Son("physics/flesh/flesh_squishy_impact_hard1.wav", 95 + math.random(0, 15), 0.5)
    if G.lesion >= 100 then
        G.lesion = 100
        p:Fail("ORBITE ABIMEE")
    end
end

local function Bien(p, son, hauteur)
    Son(son or "slayn/arkaia/arkaia_medical/heal_2.wav", hauteur or 115, 0.7)
end

local PHASES = {}

--- Passe au temps suivant, ou conclut.
local function Suivant(p)
    local G = p.O
    G.k = G.k + 1
    if G.k > #G.liste then
        G.fin = p.Clock
        return
    end
    G.phase = G.liste[G.k]
    G.t = 0
    G.trans = ARK_PUPILLES.Tempo.transition
    local tx = TEMPS[G.phase]
    p.Hint = tx.l1
    -- la précision tient sur deux lignes du panneau : coupée ici, une fois
    G.l2a, G.l2b = tx.l2, ""
    if #tx.l2 > 52 then
        local coupe = 52
        while coupe > 20 and string.sub(tx.l2, coupe, coupe) ~= " " do coupe = coupe - 1 end
        G.l2a, G.l2b = string.sub(tx.l2, 1, coupe - 1), string.sub(tx.l2, coupe + 1)
    end
    G.bandeau = "TEMPS " .. G.k .. " / " .. #G.liste .. "  —  " .. tx.titre
    local ph = PHASES[G.phase]
    if ph and ph.Init then ph.Init(p, G) end
    Son("buttons/blip1.wav", 90, 0.35)
end

--- Le cœur du patient : il bat, il s'emballe, et le geste se cale dessus.
--- Rend la phase dans le battement (0 = contraction).
local function Phase(G)
    return G.bt / (60 / G.pouls)
end

local function EnDiastole(G)
    local ph = Phase(G)
    return ph >= 0.35 and ph <= 0.82
end

-- ── 1. ANESTHÉSIE ───────────────────────────────────────────────────────────
PHASES.anesthesie = {
    Init = function(p, G)
        local T = ARK_PUPILLES.Tempo
        G.pts = {}
        local angles = { -pi * 0.5, 0, pi * 0.5, pi }
        for i = 1, T.piqures do G.pts[i] = { a = angles[(i - 1) % 4 + 1], fait = false } end
        G.ordre = { 1, 2, 3, 4 }
        for i = #G.ordre, 2, -1 do
            local j = math.random(1, i)
            G.ordre[i], G.ordre[j] = G.ordre[j], G.ordre[i]
        end
        G.n, G.tenir, G.dose = 1, false, 0
    end,
    Pos = function(p, G, i)
        local cx, cy, R = Geo(p)
        local q = G.pts[i]
        return cx + cos(q.a) * R * 0.80 + G.tx, cy + sin(q.a) * R * 0.80 + G.ty
    end,
    Update = function(p, G, dt, mx, my)
        if not G.tenir then return end
        local T = ARK_PUPILLES.Tempo
        G.dose = G.dose + dt / T.dose
        local x, y = PHASES.anesthesie.Pos(p, G, G.ordre[G.n])
        if Dist(mx, my, x, y) > S(30) then
            G.tenir, G.dose = false, 0
            Blesser(p, 6, "L'aiguille a glisse", 8)
        elseif G.dose > T.dose_max then
            G.tenir, G.dose = false, 0
            Blesser(p, 10, "Surdosage", 10)
        end
    end,
    Click = function(p, G, mx, my)
        for k = G.n, #G.ordre do
            local i = G.ordre[k]
            local x, y = PHASES.anesthesie.Pos(p, G, i)
            if Dist(mx, my, x, y) <= S(26) then
                if k == G.n then
                    G.tenir, G.dose = true, 0
                    Son("buttons/lightswitch2.wav", 150, 0.3)
                else
                    Blesser(p, 4, "Pas ce point : suivez l'ordre", 5)
                end
                return
            end
        end
    end,
    Release = function(p, G)
        if not G.tenir then return end
        G.tenir = false
        local T = ARK_PUPILLES.Tempo
        if G.dose >= T.dose_min then
            local i = G.ordre[G.n]
            G.pts[i].fait = true
            G.douleur = max(0.15, G.douleur - 0.21)
            G.n = G.n + 1
            Bien(p, nil, 120)
            if G.n > #G.ordre then Suivant(p) end
        else
            Blesser(p, 5, "Dose insuffisante", 6)
        end
        G.dose = 0
    end,
    Paint = function(p, G)
        local T = ARK_PUPILLES.Tempo
        for k = 1, #G.ordre do
            local i = G.ordre[k]
            local q = G.pts[i]
            local x, y = PHASES.anesthesie.Pos(p, G, i)
            if q.fait then
                Rond(x, y, S(7), CA(COL.vert, 220))
            else
                local actif = (k == G.n)
                local pulse = actif and (0.5 + 0.5 * sin(p.Clock * 6)) or 0
                Cercle(x, y, S(22) + pulse * S(4), S(2), CA(actif and COL.accent or COL.dim, 220))
                SimpleText(TXT_POULS[k], F_SMALL, x, y - S(40), CA(actif and COL.texte or COL.dim, 230), TA_C, TA_C)
                if actif then
                    -- la fenêtre de dose : de dose_min à 1
                    local a0 = -pi * 0.5
                    Arc(x, y, S(30), S(4), a0 + TAU * T.dose_min, a0 + TAU, CA(COL.vert, 110))
                    if G.tenir then
                        local f = min(G.dose, 1.25)
                        local col = (G.dose > 1.0) and COL.rouge
                            or (G.dose >= T.dose_min and COL.vert or COL.ambre)
                        Arc(x, y, S(26), S(6), a0, a0 + TAU * min(f, 1), CA(col, 240))
                    end
                end
            end
        end
    end,
}

-- ── 2. PÉRITOMIE ────────────────────────────────────────────────────────────
PHASES.peritomie = {
    Init = function(p, G)
        G.a0 = -pi * 0.5
        G.prog, G.coupe, G.hors, G.vite = 0, false, 0, 0
    end,
    Rayon = function(p, G)
        local _, _, _, re = Geo(p)
        return re * 0.47 * 1.22
    end,
    Click = function(p, G, mx, my)
        local r0 = PHASES.peritomie.Rayon(p, G)
        local a = G.a0 + G.prog
        if Dist(mx, my, G.ex + cos(a) * r0, G.ey + sin(a) * r0) <= S(34) then
            G.coupe = true
            Son("physics/flesh/flesh_impact_bullet1.wav", 140, 0.3)
        else
            p.Msg, p.MsgClock = "Reprenez au bout de l'incision", p.Clock
        end
    end,
    Release = function(p, G) G.coupe = false end,
    Update = function(p, G, dt, mx, my)
        if not G.coupe then return end
        local T = ARK_PUPILLES.Tempo
        local r0 = PHASES.peritomie.Rayon(p, G)
        local tol = S(12) * G.d.tol
        local rr = Dist(mx, my, G.ex, G.ey)
        if abs(rr - r0) > tol then
            G.hors = G.hors + dt
            if G.hors >= 0.25 then
                G.hors = 0
                Blesser(p, 4, "Hors du limbe : la sclere est entamee", 6)
                Gerbe(G, mx, my, 4, P_SANG, S(120), S(3))
            end
            return
        end
        G.hors = 0
        local d = Ecart(atan2(my - G.ey, mx - G.ex), G.a0 + G.prog)
        if d > 0 then
            local cap = T.incision_vmax * dt
            if d > cap * 2.5 then
                G.vite = G.vite + dt
                if G.vite > 0.4 then
                    G.vite = 0
                    Blesser(p, 3, "Trop vite : la lame accroche", 5)
                end
            end
            G.prog = G.prog + min(d, cap)
            if math.random() < dt * 6 then
                local a = G.a0 + G.prog
                Gerbe(G, G.ex + cos(a) * r0, G.ey + sin(a) * r0, 1, P_SANG, S(40), S(2))
            end
        end
        if G.prog >= TAU then
            G.prog, G.coupe = TAU, false
            Bien(p)
            Suivant(p)
        end
    end,
    Paint = function(p, G)
        local r0 = PHASES.peritomie.Rayon(p, G)
        local tol = S(12) * G.d.tol
        -- le couloir du limbe, et des repères tous les 10 degrés
        Cercle(G.ex, G.ey, r0 + tol, S(1), CA(COL.accent, 60))
        Cercle(G.ex, G.ey, r0 - tol, S(1), CA(COL.accent, 60))
        for i = 0, 35 do
            local a = G.a0 + i * (TAU / 36)
            if a - G.a0 > G.prog then
                Rond(G.ex + cos(a) * r0, G.ey + sin(a) * r0, S(2), CA(COL.accent, 150))
            end
        end
        if G.prog > 0 then
            Arc(G.ex, G.ey, r0 + S(2), S(4), G.a0, G.a0 + G.prog, CA(COL.sang, 240))
        end
        local a = G.a0 + G.prog
        local tx, ty = G.ex + cos(a) * r0, G.ey + sin(a) * r0
        Cercle(tx, ty, S(14) + sin(p.Clock * 6) * S(2), S(2), CA(G.coupe and COL.vert or COL.ambre, 230))
        -- la flèche du sens
        local fa = a + 0.18
        Tri(G.ex + cos(fa) * (r0 - S(8)), G.ey + sin(fa) * (r0 - S(8)),
            G.ex + cos(fa) * (r0 + S(8)), G.ey + sin(fa) * (r0 + S(8)),
            G.ex + cos(fa + 0.12) * r0, G.ey + sin(fa + 0.12) * r0, CA(COL.accent, 200))
    end,
}

-- ── 3. MUSCLES ──────────────────────────────────────────────────────────────
local ANGLES_MUSCLES = { -pi * 0.5, pi * 0.5, 0, pi, -pi * 0.25, pi * 0.75 }

PHASES.muscles = {
    Init = function(p, G)
        G.mus = {}
        for i = 1, #ANGLES_MUSCLES do G.mus[i] = { a = ANGLES_MUSCLES[i], coupe = false } end
        G.seq = { 1, 2, 3, 4, 5, 6 }
        for i = #G.seq, 2, -1 do
            local j = math.random(1, i)
            G.seq[i], G.seq[j] = G.seq[j], G.seq[i]
        end
        G.n, G.croc, G.tc, G.zc = 1, nil, 0, 0.7
    end,
    Point = function(p, G, i)
        local _, _, _, re = Geo(p)
        local a = G.mus[i].a
        return G.ex + cos(a) * re * 1.22, G.ey + sin(a) * re * 1.22
    end,
    Marqueur = function(G)
        return 0.5 - 0.5 * cos(G.tc * 3.0 * G.d.vit)
    end,
    Update = function(p, G, dt)
        if not G.croc then return end
        G.tc = G.tc + dt
        if G.tc > 6 then
            G.croc = nil
            Blesser(p, 3, "Le muscle glisse du crochet", 5)
        end
    end,
    Click = function(p, G, mx, my)
        local T = ARK_PUPILLES.Tempo
        if G.croc then
            local m = PHASES.muscles.Marqueur(G)
            local hw = 0.09 * G.d.tol
            if G.tc >= T.muscle_min and abs(m - G.zc) <= hw then
                local i = G.croc
                G.mus[i].coupe = true
                G.croc = nil
                G.n = G.n + 1
                local x, y = PHASES.muscles.Point(p, G, i)
                Gerbe(G, x, y, 8, P_SANG, S(160), S(3))
                Son("physics/flesh/flesh_impact_hard1.wav", 120, 0.6)
                if G.n > #G.seq then Suivant(p) end
            else
                Blesser(p, 6, "Section imparfaite", 7)
            end
            return
        end
        for i = 1, #G.mus do
            if not G.mus[i].coupe then
                local x, y = PHASES.muscles.Point(p, G, i)
                if Dist(mx, my, x, y) <= S(30) then
                    if i == G.seq[G.n] then
                        G.croc, G.tc = i, 0
                        G.zc = math.Rand(0.58, 0.88)
                        Son("physics/metal/metal_solid_impact_soft1.wav", 150, 0.4)
                    else
                        Blesser(p, 5, "Pas ce muscle", 6)
                    end
                    return
                end
            end
        end
    end,
    Paint = function(p, G)
        local _, _, _, re = Geo(p)
        for k = 1, #G.seq do
            local i = G.seq[k]
            local q = G.mus[i]
            local a = q.a
            local x1, y1 = G.ex + cos(a) * re * 0.96, G.ey + sin(a) * re * 0.96
            if q.coupe then
                -- deux moignons rétractés
                Trait(x1, y1, G.ex + cos(a) * re * 1.06, G.ey + sin(a) * re * 1.06, S(14),
                    CA(COL.muscle, 200))
                Trait(G.ex + cos(a) * re * 1.32, G.ey + sin(a) * re * 1.32,
                    G.ex + cos(a) * re * 1.46, G.ey + sin(a) * re * 1.46, S(14), CA(COL.muscle, 200))
            else
                local cible = (k == G.n)
                local col = (G.croc == i) and COL.muscle2 or COL.muscle
                Trait(x1, y1, G.ex + cos(a) * re * 1.46, G.ey + sin(a) * re * 1.46, S(16), CA(col, 235))
                local x, y = PHASES.muscles.Point(p, G, i)
                if cible then
                    Cercle(x, y, S(24) + sin(p.Clock * 6) * S(3), S(2), CA(COL.accent, 230))
                end
                SimpleText(TXT_POULS[k], F_SMALL, G.ex + cos(a) * re * 1.68,
                    G.ey + sin(a) * re * 1.68, CA(cible and COL.texte or COL.dim, 230), TA_C, TA_C)
            end
        end
    end,
    -- la jauge de tension, sous la loupe
    Jauge = function(p, G)
        if not G.croc then return end
        local cx, cy, R = Geo(p)
        local w0, h0 = S(380), S(16)
        local x0, y0 = cx - w0 * 0.5, cy - R - S(44)
        local hw = 0.09 * G.d.tol
        RNDX.Draw(S(6), x0, y0, w0, h0, CA(COL.noir, 190))
        RNDX.Draw(S(4), x0 + w0 * (G.zc - hw), y0, w0 * hw * 2, h0, CA(COL.vert, 170))
        local m = PHASES.muscles.Marqueur(G)
        RNDX.Draw(S(3), x0 + w0 * m - S(3), y0 - S(6), S(6), h0 + S(12), CA(COL.blanc, 245))
        SimpleText("TENSION DU MUSCLE", F_SMALL, cx, y0 - S(20), CA(COL.dim, 230), TA_C, TA_C)
    end,
}

-- ── 4. CANAUX DE CHAKRA (les deux sens) ─────────────────────────────────────
-- Déclarée AVANT d'être remplie : ses fonctions s'appellent entre elles, et
-- dans `local X = { ... }` le X du constructeur serait encore la globale.
local Chakra
Chakra = {
    Init = function(p, G)
        local T = ARK_PUPILLES.Tempo
        local n = T.noeuds[G.diff]
        G.noeuds = {}
        for i = 1, n do
            G.noeuds[i] = { a = -pi * 0.5 + (i - 1) * (TAU / n) + math.Rand(-0.12, 0.12),
                            r = math.Rand(1.28, 1.42), scelle = false, vu = false }
        end
        G.I = T.pulsation[G.diff]
        G.win = T.fenetre[G.diff]
        -- le flux part de la source : le premier nœud est atteint après un
        -- intervalle entier
        G.pt = 0
    end,
    Pos = function(p, G, i)
        local _, _, _, re = Geo(p)
        local q = G.noeuds[i]
        return G.ex + cos(q.a) * re * q.r, G.ey + sin(q.a) * re * q.r
    end,
    --- Le nœud que le flux vient d'atteindre (1..n) et le temps depuis.
    Ou = function(G)
        local n = #G.noeuds
        local pas = floor(G.pt / G.I)
        local depuis = G.pt - pas * G.I
        if pas < 1 then return nil, depuis, G.I - depuis end
        return (pas - 1) % n + 1, depuis, G.I - depuis
    end,
    Update = function(p, G, dt)
        G.pt = G.pt + dt
        local n = #G.noeuds
        -- le flux quitte un nœud resté ouvert : le chakra fuit dans l'orbite.
        -- Une fuite entame la lésion sans jamais l'achever à elle seule.
        local j, depuis = Chakra.Ou(G)
        if j and depuis > G.win and not G.noeuds[j].vu then
            G.noeuds[j].vu = true
            if not G.noeuds[j].scelle then
                G.lesion = min(99, G.lesion + 1.5 * G.d.pen)
                p.Msg, p.MsgClock = "Fuite de chakra", p.Clock
                local x, y = Chakra.Pos(p, G, j)
                Gerbe(G, x, y, 4, P_CHAKRA, S(80), S(3))
            end
        end
        -- le nœud suivant redevient « à surveiller » avant que le flux y arrive
        local suivant = j and (j % n + 1) or 1
        if G.noeuds[suivant] then G.noeuds[suivant].vu = false end
        local tous = true
        for i = 1, n do if not G.noeuds[i].scelle then tous = false break end end
        if tous then
            Bien(p, "ambient/energy/zap1.wav", 140)
            Suivant(p)
        end
    end,
    Click = function(p, G, mx, my)
        local n = #G.noeuds
        local cible
        for i = 1, n do
            local x, y = Chakra.Pos(p, G, i)
            if Dist(mx, my, x, y) <= S(28) then cible = i break end
        end
        if not cible or G.noeuds[cible].scelle then return end
        local j, depuis, reste = Chakra.Ou(G)
        local bon = (j == cible and depuis <= G.win)
            or ((j and (j % n + 1) or 1) == cible and reste <= G.win)
        if bon then
            G.noeuds[cible].scelle = true
            local x, y = Chakra.Pos(p, G, cible)
            Gerbe(G, x, y, 10, P_CHAKRA, S(140), S(4))
            Son("ambient/energy/spark" .. math.random(1, 3) .. ".wav", 130, 0.5)
        else
            local x, y = Chakra.Pos(p, G, cible)
            Gerbe(G, x, y, 12, P_CHAKRA, S(220), S(4))
            Son("ambient/energy/zap" .. math.random(1, 3) .. ".wav", 90, 0.6)
            Blesser(p, 8, "Decharge de chakra", 10)
        end
    end,
    Paint = function(p, G, ouvrir)
        local n = #G.noeuds
        -- le réseau : l'anneau des canaux et leurs rayons vers l'œil
        for i = 1, n do
            local x, y = Chakra.Pos(p, G, i)
            local x2, y2 = Chakra.Pos(p, G, i % n + 1)
            local s1 = G.noeuds[i].scelle
            Trait(x, y, x2, y2, S(3), CA(COL.chakra, s1 and 60 or 120))
            Trait(x, y, G.ex + (x - G.ex) * 0.62, G.ey + (y - G.ey) * 0.62, S(2), CA(COL.chakra, 70))
        end
        -- le flux qui court
        local j, depuis = Chakra.Ou(G)
        local f = depuis / G.I
        local ax, ay, bx, by
        if j then
            ax, ay = Chakra.Pos(p, G, j)
            bx, by = Chakra.Pos(p, G, j % n + 1)
        else
            ax, ay = G.ex, G.ey
            bx, by = Chakra.Pos(p, G, 1)
        end
        local fx, fy = ax + (bx - ax) * f, ay + (by - ay) * f
        Rond(fx, fy, S(9), CA(COL.blanc, 240))
        Rond(fx, fy, S(16), CA(COL.chakra, 90))
        for i = 1, n do
            local x, y = Chakra.Pos(p, G, i)
            local q = G.noeuds[i]
            if q.scelle then
                Rond(x, y, S(12), CA(ouvrir and COL.chakra or COL.metal2, 240))
                Cercle(x, y, S(15), S(2), CA(ouvrir and COL.blanc or COL.metal, 220))
            else
                Rond(x, y, S(12), CA(COL.panneau, 220))
                Cercle(x, y, S(15), S(3), CA(COL.chakra, 230))
            end
        end
    end,
}
PHASES.chakra = {
    Init = Chakra.Init, Update = Chakra.Update, Click = Chakra.Click,
    Paint = function(p, G) Chakra.Paint(p, G, false) end,
}
PHASES.chakra_g = {
    Init = Chakra.Init, Update = Chakra.Update, Click = Chakra.Click,
    Paint = function(p, G) Chakra.Paint(p, G, true) end,
}

-- ── 5. NERF OPTIQUE (énucléation) ───────────────────────────────────────────
local function Fibre(p, G, i)
    local cx, cy, R, re = Geo(p)
    local off = (i - 2) * re * 0.22
    local houle = sin(p.Clock * 3 + i) * S(3) + (1 - min(1, Phase(G) * 3)) * S(5)
    local ax, ay = G.ex + off * 0.6, G.ey + re * 0.92
    local bx, by = cx + off * 1.5 + houle, cy + R * 0.80
    return ax, ay, bx, by, (ax + bx) * 0.5 + houle, (ay + by) * 0.5
end

PHASES.nerf = {
    Init = function(p, G)
        G.fib = { false, false, false }
        G.nf, G.dejaBat = 0, -1
    end,
    Click = function(p, G, mx, my)
        for i = 1, 3 do
            if not G.fib[i] then
                local _, _, _, _, x, y = Fibre(p, G, i)
                if Dist(mx, my, x, y) <= S(18) then
                    if not EnDiastole(G) then
                        G.pouls = G.pouls + 10
                        Gerbe(G, x, y, 16, P_SANG, S(260), S(4))
                        Blesser(p, 12, "Hemorragie : coupe en pleine contraction", 12)
                    elseif G.dejaBat == G.beatN then
                        Blesser(p, 3, "Une fibre par battement", 5)
                    else
                        G.fib[i] = true
                        G.dejaBat = G.beatN
                        G.nf = G.nf + 1
                        Gerbe(G, x, y, 6, P_SANG, S(120), S(3))
                        Son("physics/flesh/flesh_impact_hard1.wav", 150, 0.55)
                        if G.nf >= 3 then Suivant(p) end
                    end
                    return
                end
            end
        end
        Blesser(p, 2, "Ciseaux dans le vide", 4)
    end,
    Paint = function(p, G)
        for i = 1, 3 do
            local ax, ay, bx, by, mx2, my2 = Fibre(p, G, i)
            if G.fib[i] then
                Trait(ax, ay, ax + (mx2 - ax) * 0.6, ay + (my2 - ay) * 0.6, S(7), CA(COL.nerf, 200))
                Trait(bx, by, bx + (mx2 - bx) * 0.6, by + (my2 - by) * 0.6, S(7), CA(COL.nerf, 200))
            else
                Trait(ax, ay, mx2, my2, S(8), CA(COL.nerf, 240))
                Trait(mx2, my2, bx, by, S(8), CA(COL.nerf, 240))
                Cercle(mx2, my2, S(16), S(2), CA(EnDiastole(G) and COL.vert or COL.rouge, 200))
            end
        end
    end,
}

-- ── 6. EXTRACTION ───────────────────────────────────────────────────────────
--
-- La main porte l'œil, elle ne le téléporte pas : il avance vers la cuillère
-- d'au plus `main_v` par seconde. Un geste trop vif creuse l'écart, et au-delà
-- l'œil glisse — c'est ce qui rend le trajet réellement long.
local function Porter(p, G, dt, mx, my)
    local T = ARK_PUPILLES.Tempo
    local vmax = S(T.main_v) * G.d.vit
    local dx, dy = mx - G.px, my - G.py
    local d = sqrt(dx * dx + dy * dy)
    local pas = vmax * dt
    if d <= pas then
        G.px, G.py = mx, my
    else
        G.px, G.py = G.px + dx / d * pas, G.py + dy / d * pas
    end
    return Dist(mx, my, G.px, G.py)
end

local function DansBocal(p, x, y)
    local _, _, _, _, jx, jy = Geo(p)
    return abs(x - jx) <= S(64) and y >= jy - S(90) and y <= jy + S(100)
end

PHASES.extraction = {
    Init = function(p, G)
        G.tient, G.px, G.py = false, G.ex, G.ey
        G.chute = 0
    end,
    Click = function(p, G, mx, my)
        local _, _, _, re = Geo(p)
        if Dist(mx, my, G.px, G.py) <= re * 0.8 then
            G.tient = true
            Son("physics/metal/metal_solid_impact_soft1.wav", 120, 0.4)
        end
    end,
    Release = function(p, G)
        if not G.tient then return end
        G.tient = false
        if DansBocal(p, G.px, G.py) then
            G.aubocal = p.Clock
            Son("ambient/water/water_splash1.wav", 110, 0.7)
            Gerbe(G, G.px, G.py, 14, P_BULLE, S(70), S(5))
            Suivant(p)
        end
    end,
    Update = function(p, G, dt, mx, my)
        local cx, cy = Geo(p)
        if G.tient then
            local ecart = Porter(p, G, dt, mx, my)
            if ecart > S(70) then
                G.tient = false
                Blesser(p, 5, "Trop brusque : l'oeil glisse de la cuillere", 8)
            end
        else
            -- relâché hors du bocal : il retombe dans l'orbite
            G.px = G.px + (cx - G.px) * min(1, dt * 6)
            G.py = G.py + (cy - G.py) * min(1, dt * 6)
        end
        G.ex, G.ey = G.px, G.py
    end,
}

-- ── GREFFE 1. HÉMOSTASE ─────────────────────────────────────────────────────
PHASES.hemostase = {
    Init = function(p, G)
        local T = ARK_PUPILLES.Tempo
        G.sai = {}
        local n = T.saignements[G.diff]
        for i = 1, n do
            local a, r = math.Rand(0, TAU), math.Rand(0.15, 0.78)
            G.sai[i] = { x = cos(a) * r, y = sin(a) * r, ferme = false, age = 0,
                         actif = (i <= 2), fill = 0 }
        end
        G.cau = nil
    end,
    Pos = function(p, G, i)
        local cx, cy, _, re = Geo(p)
        local q = G.sai[i]
        return cx + q.x * re, cy + q.y * re
    end,
    Update = function(p, G, dt, mx, my)
        local T = ARK_PUPILLES.Tempo
        local ouverts, restants = 0, 0
        for i, q in ipairs(G.sai) do
            if not q.ferme then
                restants = restants + 1
                if q.actif then
                    ouverts = ouverts + 1
                    q.age = q.age + dt
                    if q.age > 6 then
                        q.age = 3
                        Blesser(p, 3, "Un saignement inonde l'orbite", 4)
                    end
                    if math.random() < dt * 4 then
                        local x, y = PHASES.hemostase.Pos(p, G, i)
                        Gerbe(G, x, y, 1, P_SANG, S(50), S(3))
                    end
                end
            end
        end
        -- deux saignements à la fois au plus
        if ouverts < 2 then
            for _, q in ipairs(G.sai) do
                if not q.ferme and not q.actif then q.actif = true break end
            end
        end
        if G.cau then
            local q = G.sai[G.cau]
            local x, y = PHASES.hemostase.Pos(p, G, G.cau)
            if Dist(mx, my, x, y) > S(26) then
                G.cau = nil
                q.fill = 0
            else
                q.fill = q.fill + dt / T.cauter
                if math.random() < dt * 10 then Gerbe(G, x, y, 1, P_FUMEE, S(30), S(6)) end
                if q.fill >= 1 then
                    q.ferme, G.cau = true, nil
                    Son("ambient/fire/ignite.wav", 140, 0.4)
                    Gerbe(G, x, y, 6, P_FUMEE, S(50), S(7))
                    restants = restants - 1
                end
            end
        end
        if restants <= 0 then
            Bien(p)
            Suivant(p)
        end
    end,
    Click = function(p, G, mx, my)
        for i, q in ipairs(G.sai) do
            if q.actif and not q.ferme then
                local x, y = PHASES.hemostase.Pos(p, G, i)
                if Dist(mx, my, x, y) <= S(22) then
                    G.cau = i
                    q.fill = 0
                    return
                end
            end
        end
        Blesser(p, 2, "Cautere sur une chair saine", 4)
    end,
    Release = function(p, G)
        if G.cau then
            G.sai[G.cau].fill = 0
            G.cau = nil
        end
    end,
    Paint = function(p, G)
        for i, q in ipairs(G.sai) do
            local x, y = PHASES.hemostase.Pos(p, G, i)
            if q.ferme then
                Rond(x, y, S(6), CA(COL.fil, 200))
            elseif q.actif then
                Rond(x, y, S(9) + sin(p.Clock * 8 + i) * S(2), CA(COL.sang, 240))
                Cercle(x, y, S(18), S(2), CA(COL.rouge, 200))
                if G.cau == i then
                    Arc(x, y, S(24), S(5), -pi * 0.5, -pi * 0.5 + TAU * min(1, q.fill), CA(COL.ambre, 240))
                end
            end
        end
    end,
}

-- ── GREFFE 2. MISE EN PLACE ─────────────────────────────────────────────────
PHASES.placement = {
    Init = function(p, G)
        local _, _, _, _, jx, jy = Geo(p)
        G.px, G.py = jx, jy + S(20)
        G.tient, G.pose = false, false
        G.rot = math.Rand(0, TAU)
        G.cibleRot = G.rot + (math.random(0, 1) * 2 - 1) * math.Rand(1.0, 2.6)
        G.tenu = 0
    end,
    Aligne = function(G)
        return abs(Ecart(G.rot, G.cibleRot)) <= math.rad(6) * G.d.tol
    end,
    Click = function(p, G, mx, my)
        if G.pose then return end
        local _, _, _, re = Geo(p)
        if Dist(mx, my, G.px, G.py) <= re * 0.7 then
            G.tient = true
            Son("physics/metal/metal_solid_impact_soft1.wav", 130, 0.4)
        end
    end,
    Release = function(p, G)
        if not G.tient then return end
        G.tient = false
        local cx, cy, _, _, jx, jy = Geo(p)
        if Dist(G.px, G.py, cx, cy) <= S(40) then
            G.pose = true
            G.px, G.py = cx, cy
            Son("physics/flesh/flesh_squishy_impact_hard1.wav", 140, 0.4)
        elseif not DansBocal(p, G.px, G.py) then
            G.px, G.py = jx, jy + S(20)
            Blesser(p, 6, "L'oeil est tombe", 8)
        end
    end,
    Wheel = function(p, G, delta)
        G.rot = G.rot + delta * math.rad(6)
        G.tenu = 0
        Son("buttons/lightswitch2.wav", 170, 0.15)
    end,
    Update = function(p, G, dt, mx, my)
        local T = ARK_PUPILLES.Tempo
        if G.tient then
            if Porter(p, G, dt, mx, my) > S(70) then
                local _, _, _, _, jx, jy = Geo(p)
                G.tient = false
                G.px, G.py = jx, jy + S(20)
                Blesser(p, 5, "Trop brusque : l'oeil glisse de la pince", 8)
            end
        end
        if G.pose and PHASES.placement.Aligne(G) then
            G.tenu = G.tenu + dt
            if G.tenu >= T.orient_tenir then
                Bien(p)
                Suivant(p)
            end
        else
            G.tenu = 0
        end
        G.ex, G.ey = G.px, G.py
    end,
    Paint = function(p, G)
        local cx, cy, _, re = Geo(p)
        -- le repère de l'orbite (vert) et celui de l'œil (blanc, dessiné avec l'œil)
        local a = G.cibleRot
        Trait(cx + cos(a) * re * 1.04, cy + sin(a) * re * 1.04,
            cx + cos(a) * re * 1.24, cy + sin(a) * re * 1.24, S(5), CA(COL.vert, 235))
        if G.pose then
            local T = ARK_PUPILLES.Tempo
            local ok = PHASES.placement.Aligne(G)
            Arc(cx, cy, re * 1.14, S(5), -pi * 0.5, -pi * 0.5 + TAU * min(1, G.tenu / T.orient_tenir),
                CA(ok and COL.vert or COL.ambre, 220))
        end
    end,
}

-- ── GREFFE 3. RACCORD DU NERF ───────────────────────────────────────────────
local FIBRES_COL = { Color(236, 214, 150), Color(240, 240, 236), Color(232, 160, 70) }

PHASES.nerf_g = {
    Init = function(p, G)
        G.lien = { false, false, false }
        G.ordreOrb = { 1, 2, 3 }
        for i = 3, 2, -1 do
            local j = math.random(1, i)
            G.ordreOrb[i], G.ordreOrb[j] = G.ordreOrb[j], G.ordreOrb[i]
        end
        G.tire, G.nl, G.dejaBat = nil, 0, -1
    end,
    -- les bouts de fibre de l'œil (à gauche), ceux de l'orbite (à droite)
    PosOeil = function(p, G, i)
        local cx, cy, R, re = Geo(p)
        return cx - re * 0.9, cy + R * 0.55 + (i - 2) * S(46)
    end,
    PosOrb = function(p, G, slotOrb)
        local cx, cy, R, re = Geo(p)
        return cx + re * 0.9, cy + R * 0.55 + (slotOrb - 2) * S(46)
    end,
    Click = function(p, G, mx, my)
        for i = 1, 3 do
            if not G.lien[i] then
                local x, y = PHASES.nerf_g.PosOeil(p, G, i)
                if Dist(mx, my, x, y) <= S(18) then
                    G.tire = i
                    Son("buttons/lightswitch2.wav", 150, 0.3)
                    return
                end
            end
        end
    end,
    Release = function(p, G, mx, my)
        local i = G.tire
        if not i then return end
        G.tire = nil
        for slotOrb = 1, 3 do
            local x, y = PHASES.nerf_g.PosOrb(p, G, slotOrb)
            if Dist(mx, my, x, y) <= S(20) then
                if G.ordreOrb[slotOrb] ~= i then
                    Blesser(p, 6, "Mauvaise fibre", 7)
                elseif not EnDiastole(G) then
                    Blesser(p, 6, "Le nerf s'est retracte : attendez la diastole", 7)
                elseif G.dejaBat == G.beatN then
                    Blesser(p, 3, "Une fibre par battement", 5)
                else
                    G.lien[i] = true
                    G.dejaBat = G.beatN
                    G.nl = G.nl + 1
                    Son("physics/flesh/flesh_impact_bullet1.wav", 150, 0.5)
                    if G.nl >= 3 then Suivant(p) end
                end
                return
            end
        end
        Blesser(p, 2, "Fibre lachee", 4)
    end,
    Paint = function(p, G)
        local mx, my = p:CursorPos()
        for i = 1, 3 do
            local x, y = PHASES.nerf_g.PosOeil(p, G, i)
            local col = FIBRES_COL[i]
            Rond(x, y, S(10), CA(col, 240))
            for k = 1, i do Rond(x - S(18) - (k - 1) * S(8), y, S(2), CA(col, 230)) end
        end
        for slotOrb = 1, 3 do
            local i = G.ordreOrb[slotOrb]
            local x, y = PHASES.nerf_g.PosOrb(p, G, slotOrb)
            local col = FIBRES_COL[i]
            Cercle(x, y, S(11), S(3), CA(col, 240))
            for k = 1, i do Rond(x + S(18) + (k - 1) * S(8), y, S(2), CA(col, 230)) end
            if G.lien[i] then
                local ox, oy = PHASES.nerf_g.PosOeil(p, G, i)
                Trait(ox, oy, x, y, S(5), CA(col, 230))
            end
        end
        if G.tire then
            local ox, oy = PHASES.nerf_g.PosOeil(p, G, G.tire)
            Trait(ox, oy, mx, my, S(5), CA(FIBRES_COL[G.tire], 220))
        end
    end,
}

-- ── GREFFE 5. SUTURES ───────────────────────────────────────────────────────
PHASES.sutures = {
    Init = function(p, G)
        G.pts = {}
        for i = 1, #ANGLES_MUSCLES do G.pts[i] = { a = ANGLES_MUSCLES[i], fait = false } end
        G.n, G.trace, G.tt = 1, false, 0
    end,
    Bouts = function(p, G, i)
        local cx, cy, _, re = Geo(p)
        local a = G.pts[i].a
        return cx + cos(a) * re * 0.98, cy + sin(a) * re * 0.98,
               cx + cos(a) * re * 1.40, cy + sin(a) * re * 1.40
    end,
    Click = function(p, G, mx, my)
        if G.n > #G.pts then return end
        local ax, ay = PHASES.sutures.Bouts(p, G, G.n)
        if Dist(mx, my, ax, ay) <= S(18) then
            G.trace, G.tt = true, 0
            Son("buttons/lightswitch2.wav", 160, 0.3)
        end
    end,
    Update = function(p, G, dt, mx, my)
        if not G.trace then return end
        G.tt = G.tt + dt
        local ax, ay, bx, by = PHASES.sutures.Bouts(p, G, G.n)
        if DistSegment(mx, my, ax, ay, bx, by) > S(12) * G.d.tol then
            G.trace = false
            Blesser(p, 4, "Le fil devie", 5)
        end
    end,
    Release = function(p, G, mx, my)
        if not G.trace then return end
        G.trace = false
        local T = ARK_PUPILLES.Tempo
        local _, _, bx, by = PHASES.sutures.Bouts(p, G, G.n)
        if Dist(mx, my, bx, by) > S(20) then return end
        if G.tt < T.suture_min then
            Blesser(p, 4, "Trop vite : le fil casse", 5)
            return
        end
        G.pts[G.n].fait = true
        G.n = G.n + 1
        Son("physics/flesh/flesh_impact_bullet1.wav", 160, 0.4)
        if G.n > #G.pts then
            Bien(p)
            Suivant(p)
        end
    end,
    Paint = function(p, G)
        local mx, my = p:CursorPos()
        for i = 1, #G.pts do
            local ax, ay, bx, by = PHASES.sutures.Bouts(p, G, i)
            if G.pts[i].fait then
                Trait(ax, ay, bx, by, S(3), CA(COL.fil, 240))
                Rond(bx, by, S(4), CA(COL.fil, 240))
                Rond(ax, ay, S(4), CA(COL.fil, 240))
            elseif i == G.n then
                -- le couloir du fil
                Trait(ax, ay, bx, by, S(12) * G.d.tol * 2, CA(COL.accent, 40))
                Rond(ax, ay, S(7), CA(COL.accent, 240))
                Cercle(bx, by, S(14) + sin(p.Clock * 6) * S(2), S(2), CA(COL.vert, 230))
                if G.trace then Trait(ax, ay, mx, my, S(3), CA(COL.fil, 230)) end
            else
                Rond(ax, ay, S(4), CA(COL.dim, 160))
            end
        end
    end,
}

-- ── GREFFE 6. ÉVEIL ─────────────────────────────────────────────────────────
PHASES.eveil = {
    Init = function(p, G)
        G.acc, G.horsT, G.lt = 0, 0, 0
        G.eveilFx = 0
    end,
    Lumiere = function(p, G)
        local cx, cy, R = Geo(p)
        local t = G.lt
        return cx + sin(t * 0.9) * R * 0.62, cy + sin(t * 1.37 + 0.8) * R * 0.48
    end,
    Update = function(p, G, dt, mx, my)
        local T = ARK_PUPILLES.Tempo
        G.lt = G.lt + dt * G.d.vit
        G.eveilFx = min(1, G.eveilFx + dt * 0.5)
        local lx, ly = PHASES.eveil.Lumiere(p, G)
        if Dist(mx, my, lx, ly) <= S(30) then
            G.acc = G.acc + dt / T.eveil[G.diff]
            G.horsT = 0
        else
            G.acc = max(0, G.acc - dt * 0.15)
            G.horsT = G.horsT + dt
            if G.horsT >= 1.2 then
                G.horsT = 0
                Blesser(p, 4, "Rejet : le regard se perd", 5)
            end
        end
        -- l'œil suit la lumière
        G.regX, G.regY = (lx - G.ex) * 0.10, (ly - G.ey) * 0.10
        if G.acc >= 1 then
            G.acc = 1
            Son("slayn/arkaia/arkaia_medical/heal_3.wav", 100, 0.9)
            if G.chakra then
                Gerbe(G, G.ex, G.ey, 24, P_CHAKRA, S(260), S(4))
            end
            Suivant(p)
        end
    end,
    Paint = function(p, G)
        local lx, ly = PHASES.eveil.Lumiere(p, G)
        Rond(lx, ly, S(26), CA(COL.blanc, 50))
        Rond(lx, ly, S(9), CA(COL.blanc, 245))
        Cercle(lx, ly, S(30), S(2), CA(COL.ambre, 180))
        local cx, cy, R = Geo(p)
        local w0 = S(300)
        RNDX.Draw(S(5), cx - w0 * 0.5, cy - R - S(44), w0, S(12), CA(COL.noir, 190))
        RNDX.Draw(S(5), cx - w0 * 0.5, cy - R - S(44), w0 * G.acc, S(12), CA(COL.vert, 230))
        SimpleText("ACCEPTATION", F_SMALL, cx, cy - R - S(60), CA(COL.dim, 230), TA_C, TA_C)
    end,
}

-- ── La scène ────────────────────────────────────────────────────────────────

--- La loupe : peau, paupières écartées, orbite.
local function DessinerLoupe(p, G, cx, cy, R, re)
    Rond(cx, cy, R + S(14), CA(COL.noir, 220))
    Rond(cx, cy, R, CA(COL.peau, 255))
    Cercle(cx, cy, R, S(18), CA(COL.peau2, 140))
    -- l'orbite ouverte
    Rond(cx, cy, re * 1.22, CA(COL.chair, 255))
    Rond(cx, cy, re * 1.10, CA(COL.cavite, 255))
    -- le blépharostat : deux lames d'acier qui tiennent les paupières
    Arc(cx, cy, re * 1.40, S(10), pi * 1.15, pi * 1.85, CA(COL.metal, 240))
    Arc(cx, cy, re * 1.40, S(10), pi * 0.15, pi * 0.85, CA(COL.metal, 240))
    Arc(cx, cy, re * 1.40, S(3), pi * 1.15, pi * 1.85, CA(COL.blanc, 120))
    Arc(cx, cy, re * 1.40, S(3), pi * 0.15, pi * 0.85, CA(COL.blanc, 120))
end

--- L'œil entier en (x, y) : sclère, veinules, iris, pupille.
local function DessinerOeil(p, G, x, y, re, a)
    Rond(x, y, re + S(2), CA(COL.noir, 90 * a / 255))
    Rond(x, y, re, CA(COL.sclere, a))
    for i = 1, #G.veines do
        local v = G.veines[i]
        local x1, y1 = x + cos(v.a) * re * 0.97, y + sin(v.a) * re * 0.97
        local x2, y2 = x + cos(v.a + v.c) * re * v.l, y + sin(v.a + v.c) * re * v.l
        Trait(x1, y1, x2, y2, max(1, S(1.5)), CA(COL.veine, (G.byaku and 150 or 70) * a / 255))
    end
    local ri = re * 0.47
    local ix, iy = x + (G.regX or 0), y + (G.regY or 0)
    -- en greffe, la pupille ne se montre qu'à l'éveil ; avant, l'œil est éteint
    local eveil = G.mode == "greffe" and (G.eveilFx or 0) or 1
    local look = (G.mode == "greffe" and eveil < 0.5) and LOOKS[""] or G.lookT
    DessinerIris(look, ix, iy, ri, G.rotIris, a, (G.mode == "greffe" and G.chakra) and G.eveilFx or nil)
    -- le repère d'orientation de la greffe
    if G.mode == "greffe" and (G.phase == "placement") then
        Trait(x + cos(G.rot) * re * 0.80, y + sin(G.rot) * re * 0.80,
            x + cos(G.rot) * re * 1.0, y + sin(G.rot) * re * 1.0, S(5), CA(COL.blanc, 250))
        Trait(x + cos(G.rot) * re * 0.80, y + sin(G.rot) * re * 0.80,
            x + cos(G.rot) * re * 1.0, y + sin(G.rot) * re * 1.0, S(2), CA(COL.noir, 200))
    end
end

local function DessinerBocal(p, G, jx, jy, plein)
    local w0, h0 = S(128), S(176)
    local x0, y0 = jx - w0 * 0.5, jy - h0 * 0.5
    RNDX.Draw(S(18), x0, y0 + S(30), w0, h0 - S(30), CA(COL.verre, 50))
    RNDX.Draw(S(14), x0 + S(6), y0 + S(64), w0 - S(12), h0 - S(70), CA(COL.liquide, 110))
    RNDX.DrawOutlined(S(18), x0, y0 + S(30), w0, h0 - S(30), CA(COL.verre, 200), S(3))
    RNDX.Draw(S(6), x0 - S(6), y0 + S(16), w0 + S(12), S(20), CA(COL.metal2, 240))
    if plein then
        DessinerOeil(p, G, jx, jy + S(28), S(42), 255)
    end
    SimpleText("BOCAL", F_SMALL, jx, y0 + h0 + S(18), CA(COL.dim, 230), TA_C, TA_C)
end

local function ECG(G, ph)
    if ph < 0.04 then return ph / 0.04 * 0.25 end
    if ph < 0.07 then return 0.25 - (ph - 0.04) / 0.03 * 1.25 end
    if ph < 0.11 then return -1.0 + (ph - 0.07) / 0.04 * 2.0 end
    if ph < 0.15 then return 1.0 - (ph - 0.11) / 0.04 * 1.0 end
    if ph > 0.30 and ph < 0.45 then return sin((ph - 0.30) / 0.15 * pi) * 0.22 end
    return 0
end

--- Le panneau de droite : le temps en cours, la liste, le pouls, la lésion.
local function DessinerPanneau(p, G, w, h)
    local x0 = w * 0.665
    local y0 = S(150)
    local pw = w - x0 - S(40)
    local ph = h - y0 - S(130)
    RNDX.Draw(S(14), x0, y0, pw, ph, CA(COL.panneau, 225))
    RNDX.DrawOutlined(S(14), x0, y0, pw, ph, CA(COL.bord, 220), S(2))

    local x, y = x0 + S(22), y0 + S(20)
    SimpleText(G.entete, F_SMALL, x, y, CA(COL.accent, 240), TA_L, TA_T)
    y = y + S(26)
    SimpleText(G.titres[G.k] or "", F_SUB, x, y, CA(COL.texte, 250), TA_L, TA_T)
    y = y + S(34)
    SimpleText(G.l2a or "", F_SMALL, x, y, CA(COL.dim, 230), TA_L, TA_T)
    SimpleText(G.l2b or "", F_SMALL, x, y + S(20), CA(COL.dim, 230), TA_L, TA_T)
    y = y + S(50)

    -- les temps opératoires
    for i = 1, #G.liste do
        local fait, cour = i < G.k, i == G.k
        local col = fait and COL.vert or (cour and COL.accent or COL.dim)
        Rond(x + S(7), y + S(9), S(6), CA(col, fait and 240 or (cour and 240 or 120)))
        SimpleText(G.titres[i], F_SMALL, x + S(24), y, CA(cour and COL.texte or COL.dim, cour and 250 or 190), TA_L, TA_T)
        y = y + S(26)
    end
    y = y + S(14)

    -- le pouls et son tracé
    SimpleText("POULS", F_SMALL, x, y, CA(COL.dim, 230), TA_L, TA_T)
    local pouls = clamp(floor(G.pouls + 0.5), 0, 220)
    local alerte = pouls >= 120
    SimpleText(TXT_POULS[pouls], F_NUM, x + pw - S(44), y - S(6), CA(alerte and COL.rouge or COL.vert, 250), TA_R, TA_T)
    y = y + S(30)
    local ew, eh = pw - S(44), S(54)
    RNDX.Draw(S(6), x, y, ew, eh, CA(COL.noir, 170))
    local n = #G.ecg
    surface.SetDrawColor(CA(alerte and COL.rouge or COL.vert, 230))
    local px, py
    for i = 1, n do
        local v = G.ecg[(G.ecgT + i - 1) % n + 1]
        local qx, qy = x + (i - 1) / (n - 1) * ew, y + eh * 0.5 - v * eh * 0.42
        if px then surface.DrawLine(px, py, qx, qy) end
        px, py = qx, qy
    end
    y = y + eh + S(12)
    -- la contraction se voit : un témoin rouge/vert, utile au nerf
    local diast = EnDiastole(G)
    Rond(x + S(7), y + S(9), S(6), CA(diast and COL.vert or COL.rouge, 240))
    SimpleText(diast and "DIASTOLE — on peut couper" or "CONTRACTION", F_SMALL, x + S(24), y,
        CA(diast and COL.vert or COL.rouge, 230), TA_L, TA_T)
    y = y + S(34)

    -- la lésion de l'orbite
    SimpleText("LESION DE L'ORBITE", F_SMALL, x, y, CA(COL.dim, 230), TA_L, TA_T)
    local pct = clamp(floor(G.lesion + 0.5), 0, 100)
    SimpleText(TXT_PCT[pct], F_SMALL, x + pw - S(44), y,
        CA(pct >= 60 and COL.rouge or (pct >= 30 and COL.ambre or COL.texte), 250), TA_R, TA_T)
    y = y + S(24)
    RNDX.Draw(S(5), x, y, pw - S(44), S(12), CA(COL.noir, 190))
    RNDX.Draw(S(5), x, y, (pw - S(44)) * G.lesion / 100, S(12),
        CM(COL.ambre, COL.rouge, G.lesion / 100, 240))
    y = y + S(30)

    SimpleText(G.contenu, F_SMALL, x, y, CA(COL.texte, 220), TA_L, TA_T)
end

--- Les instruments, au bout du curseur.
local function DessinerCurseur(p, G, mx, my)
    local ph = G.phase
    if ph == "anesthesie" then
        Trait(mx, my, mx + S(30), my - S(30), S(3), CA(COL.metal, 245))
        Trait(mx + S(30), my - S(30), mx + S(46), my - S(46), S(9), CA(COL.verre, 230))
        Rond(mx, my, S(2), CA(COL.blanc, 255))
    elseif ph == "peritomie" then
        Trait(mx, my, mx + S(20), my - S(26), S(2), CA(COL.blanc, 250))
        Trait(mx + S(20), my - S(26), mx + S(44), my - S(52), S(6), CA(COL.metal2, 245))
    elseif ph == "muscles" or ph == "nerf" then
        local col = (ph == "nerf") and (EnDiastole(G) and COL.vert or COL.rouge) or COL.metal
        Trait(mx, my, mx - S(14), my - S(30), S(3), CA(COL.metal, 245))
        Trait(mx, my, mx + S(14), my - S(30), S(3), CA(COL.metal, 245))
        Cercle(mx - S(16), my - S(36), S(6), S(2), CA(col, 245))
        Cercle(mx + S(16), my - S(36), S(6), S(2), CA(col, 245))
    elseif ph == "extraction" then
        RNDX.Draw(S(10), mx - S(16), my - S(10), S(32), S(20), CA(COL.metal, 200))
        Trait(mx + S(14), my - S(4), mx + S(54), my - S(30), S(5), CA(COL.metal2, 245))
    elseif ph == "hemostase" then
        Trait(mx, my, mx + S(38), my - S(38), S(5), CA(COL.metal2, 245))
        Rond(mx, my, S(4), CA(G.cau and COL.ambre or COL.rouge, 250))
    elseif ph == "sutures" then
        Trait(mx, my, mx + S(26), my - S(20), S(2), CA(COL.metal, 250))
        Cercle(mx + S(28), my - S(22), S(3), S(1), CA(COL.metal, 250))
    else
        Cercle(mx, my, S(10), S(2), CA(COL.accent, 240))
        Rond(mx, my, S(2), CA(COL.accent, 255))
    end
end

-- ── Le registre ─────────────────────────────────────────────────────────────

ARK_MED_MG.Games.chirurgie_oeil = {
    id = "chirurgie_oeil",
    name = "CHIRURGIE OCULAIRE",
    hint = "",
    limit = 320, maxErr = 1000,
    SansErreurs = true,

    Init = function(p, cfg)
        local G = {}
        p.O = G
        G.mode = (cfg.mode == "greffe") and "greffe" or "extraction"
        G.diff = clamp(floor(tonumber(cfg.diff) or 2), 1, 3)
        G.d = DIFF[G.diff]
        G.chakra = cfg.chakra == true
        G.look = isstring(cfg.look) and cfg.look or ""
        G.lookT = LookDe(G.look)
        G.byaku = (G.look == "sub_byakugan" or G.look == "sub_tenseigan")
        G.lesion, G.pouls, G.bt, G.beatN = 0, 78, 0, 0
        G.douleur = (G.mode == "extraction") and 1 or 0.4
        G.flash, G.tx, G.ty = 0, 0, 0
        G.rotIris, G.rot = 0, 0
        G.parts = Reserve(96)
        G.ecg, G.ecgT, G.ecgAcc = {}, 0, 0
        for i = 1, 140 do G.ecg[i] = 0 end
        G.veines = {}
        for i = 1, 12 do
            G.veines[i] = { a = i * (TAU / 12) + math.Rand(-0.2, 0.2), c = math.Rand(-0.25, 0.25),
                            l = math.Rand(0.62, 0.80) }
        end

        if G.mode == "greffe" then
            G.liste = G.chakra
                and { "hemostase", "placement", "nerf_g", "chakra_g", "sutures", "eveil" }
                or { "hemostase", "placement", "nerf_g", "sutures", "eveil" }
            G.eveilFx = 0
        else
            G.liste = G.chakra
                and { "anesthesie", "peritomie", "muscles", "chakra", "nerf", "extraction" }
                or { "anesthesie", "peritomie", "muscles", "nerf", "extraction" }
        end
        G.titres = {}
        for i, id in ipairs(G.liste) do G.titres[i] = TEMPS[id].titre end

        local cote = (cfg.cote == "g") and "OEIL GAUCHE" or "OEIL DROIT"
        G.entete = (G.mode == "greffe" and "GREFFE" or "ENUCLEATION") .. "  ·  " .. cote
        G.contenu = "Contenu : " .. (isstring(cfg.nom) and string.sub(cfg.nom, 1, 60) or "?")
        p.Titre = isstring(cfg.act) and cfg.act or "CHIRURGIE OCULAIRE"

        local cx, cy = Geo(p)
        G.ex, G.ey, G.px, G.py = cx, cy, cx, cy
        G.k = 0
        Suivant(p)
        -- l'ouverture laisse le temps de regarder avant le premier geste
        G.trans = 1.6
    end,

    -- panneau retire (fin, echec, abandon) : le coeur se tait
    Quitter = function(p)
        if p.O then Coeur(p.O, false) end
    end,

    Update = function(p, dt)
        local G = p.O
        if not G then return end
        local mx, my = p:CursorPos()

        -- le cœur
        local cible = 70 + G.lesion * 0.45 + G.douleur * 26
        G.pouls = clamp(G.pouls + (cible - G.pouls) * min(1, dt * 0.6), 58, 150)
        G.bt = G.bt + dt
        local per = 60 / G.pouls
        if G.bt >= per then
            G.bt = G.bt - per
            G.beatN = G.beatN + 1
        end
        Coeur(G, G.pouls >= 120 and not G.fin and not p.Done)
        G.ecgAcc = G.ecgAcc + dt
        while G.ecgAcc >= 1 / 60 do
            G.ecgAcc = G.ecgAcc - 1 / 60
            G.ecgT = G.ecgT % #G.ecg + 1
            G.ecg[G.ecgT] = ECG(G, Phase(G))
        end

        -- la secousse d'une faute, une fois par image (voir Geo)
        local sh = p.Shake or 0
        G.sx = (sh > 0.4) and math.Rand(-1, 1) * sh or 0
        G.sy = (sh > 0.4) and math.Rand(-1, 1) * sh or 0

        G.rotIris = G.rotIris + dt * 0.35
        G.flash = max(0, G.flash - dt * 2.5)
        AvancerParticules(G, dt)

        -- le patient respire, et son œil tremble tant qu'il a mal
        local t = p.Clock
        G.tx, G.ty = sin(t * 0.9) * S(2), sin(t * 1.3) * S(2)
        local cx, cy = Geo(p)
        local amp = S(2) + G.douleur * S(10) * G.d.vit
        if G.phase ~= "extraction" and G.phase ~= "placement" then
            local _, _, R, re = Geo(p)
            local lever = (G.phase == "nerf") and re * 0.45 * OutCubic(G.t / 0.8) or 0
            if G.mode == "greffe" and G.k > 2 then lever = 0 end
            G.ex = cx + (sin(t * 1.7) * 0.6 + sin(t * 3.1 + 1) * 0.4) * amp
            G.ey = cy + (sin(t * 2.3 + 2) * 0.6 + sin(t * 2.9) * 0.4) * amp - lever
        end

        if G.fin then
            if p.Clock - G.fin >= 1.2 then
                p:Win(clamp(1 - G.lesion / 100, 0.3, 1))
            end
            return
        end

        G.t = G.t + dt
        if G.trans > 0 then
            G.trans = G.trans - dt
            return
        end
        local ph = PHASES[G.phase]
        if ph and ph.Update then ph.Update(p, G, dt, mx, my) end
    end,

    Click = function(p, mx, my, mc)
        local G = p.O
        if not G or G.fin or G.trans > 0 or mc ~= MOUSE_LEFT then return end
        local ph = PHASES[G.phase]
        if ph and ph.Click then ph.Click(p, G, mx, my) end
    end,

    Release = function(p, mc)
        local G = p.O
        if not G or G.fin or mc ~= MOUSE_LEFT then return end
        local ph = PHASES[G.phase]
        if ph and ph.Release then
            local mx, my = p:CursorPos()
            ph.Release(p, G, mx, my)
        end
    end,

    Wheel = function(p, delta)
        local G = p.O
        if not G or G.fin or G.trans > 0 then return end
        local ph = PHASES[G.phase]
        if ph and ph.Wheel then ph.Wheel(p, G, delta) end
    end,

    Paint = function(p, w, h)
        local G = p.O
        if not G then return end
        local cx, cy, R, re, jx, jy = Geo(p)

        DessinerLoupe(p, G, cx, cy, R, re)

        -- l'œil, là où il est : dans l'orbite, sur la cuillère, ou au bocal
        local ph = G.phase
        local auBocal = (G.mode == "extraction" and G.fin ~= nil)
        local dansBocal = (G.mode == "greffe" and ph == "hemostase")
        if not auBocal and not dansBocal then
            if ph == "nerf" then
                -- l'œil soulevé laisse voir le fond de l'orbite et le nerf
                PHASES.nerf.Paint(p, G)
            end
            DessinerOeil(p, G, G.ex, G.ey, re, 255)
        end
        DessinerBocal(p, G, jx, jy, auBocal or dansBocal)

        local def = PHASES[ph]
        if def and def.Paint and ph ~= "nerf" and not G.fin then def.Paint(p, G) end
        if ph == "muscles" then PHASES.muscles.Jauge(p, G) end

        DessinerParticules(G)

        -- l'éclair d'une faute
        if G.flash > 0 then
            Cercle(cx, cy, R, S(10), CA(COL.rouge, 200 * G.flash))
        end

        -- le bandeau du temps qui commence
        if G.trans > 0 and not G.fin then
            local f = clamp(G.trans / ARK_PUPILLES.Tempo.transition, 0, 1)
            local a = 255 * min(1, f * 2)
            surface.SetDrawColor(CA(COL.noir, 150 * min(1, f * 2)))
            surface.DrawRect(0, cy - S(40), w, S(80))
            SimpleText(G.bandeau, F_TITRE, w * 0.5, cy, CA(COL.texte, a), TA_C, TA_C)
        end

        DessinerPanneau(p, G, w, h)
    end,

    Cursor = function(p, mx, my)
        local G = p.O
        if not G then return end
        DessinerCurseur(p, G, mx, my)
    end,
}

