-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/ryusetsuka/sh_ryusetsuka.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- RYUSETSUKA (竜雪華), PARTAGE. Un seul coup special, choisi par Slayn le 10/12/2026 : ZERO ABSOLU.
--   E : la lame plantee reveille le glacier qui dort sous le sol. Un lac de glace noire s'etend autour du porteur, une
--     couronne d'aiguilles perce la terre. Dedans, ON A FROID : ralenti d'office, mudras plus lents, et on gele peu a peu,
--     plus vite en bougeant (Slayn, 10/12, apres essai : « la zone, elle sert un peu a rien »). Un corps gele jusqu'au bout
--     est pris dans un bloc. E une seconde fois (ou la fin du temps) : le porteur rengaine, un silence, et tout eclate.
--   La lame : chaque coup remplit la meme jauge de Gel.
-- Aucune entite : le serveur tient des tables et une minuterie, le client dessine (cl_ryusetsuka.lua).
--
-- Ce fichier : ce que les deux cotes calculent pareil (temps, avancee du gel, terrain couvert, couronne), pour que la
-- zone ou l'on gele soit exactement celle qu'on voit.
ARK_RYUSETSUKA = ARK_RYUSETSUKA or {}
local RY = ARK_RYUSETSUKA

local sin, cos, sqrt, floor, min, max, pi = math.sin, math.cos, math.sqrt, math.floor, math.min, math.max, math.pi
local TOUR = 2 * pi

RY.CLASSE = "ark_swep_ryusetsuka"
RY.NET_ZERO = "ArkRyusetsuka_Zero"
RY.NET_RUPTURE = "ArkRyusetsuka_Rupture"
RY.NET_GEL = "ArkRyusetsuka_Gel"
RY.NET_BLOC = "ArkRyusetsuka_Bloc"

-- ── SONS (durees lues dans les en-tetes RIFF de l'objet 8) ──────────────────────────────────────────────────────
-- Partages : le serveur les joue, le client les charge d'avance, un par image (charges a leur premiere lecture, ils
-- gelaient le premier lancer).
local H, SH, VE, DO = "slayn/arkaia/arkaia_hyoton/", "slayn/arkaia/arkaia_shoton/", "slayn/arkaia/arkaia_physics_glass/",
    "slayn/arkaia/arkaia_doton/"
RY.SONS = {
    degaine = SH .. "shoton_armor_start.wav",
    morsure = VE .. "glass_impact_hard3.wav",
    touche = VE .. "glass_impact_bullet4.wav",
    carillon = "slayn/arkaia/arkaia_ambient_levels_canals/windchime2.wav",
    plante = SH .. "shoton_special_start01.wav",
    eveil = H .. "hyoton_mirror_start.wav",
    perce = H .. "hyoton_spike_start01.wav",
    perce2 = H .. "hyoton_spike_start02.wav",
    terre = "slayn/arkaia/arkaia_jutsu_doton/earth14.wav",      -- 3.91 s, un grondement qui retombe
    choc = DO .. "earth16.wav",
    vent = "slayn/arkaia/arkaia_futon/cyclone_eye.wav",         -- 19.93 s : couvre le regne, coupe net au silence
    eclate = VE .. "glass_sheet_break1.wav",
    eclate2 = VE .. "glass_sheet_break3.wav",
    souffle = SH .. "shoton_special_start02.wav",
    fonte = H .. "hyoton_mirror_end.wav",
}
RY.SONS_ORDRE = { "plante", "eveil", "terre", "choc", "perce", "perce2", "carillon", "morsure", "touche", "eclate",
    "eclate2", "souffle", "fonte", "degaine" }

-- Formes et rythme, pas reglages : le panel n'a rien a y faire.
RY.SILENCE = 0.5          -- du rengainage a l'eclatement (s)
RY.RETOMBEE = 6           -- de l'eclatement a la derniere plaque fondue (s)
RY.HAUT_ZONE = 260        -- au-dessus du lac, on n'est plus sur la glace (u)
RY.BAS_ZONE = 90

function RY.Num(t, k, d) return tonumber(t and t[k]) or d end

-- l'entree de l'arme et sa capacite (le panel ecrit ses reglages dedans)
function RY.Cfg()
    local c = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.GetConfig and ARK_SWORD_CONFIG:GetConfig(RY.CLASSE)
    return c or {}, (c and c.ability) or {}
end

-- ── OUTILS ─────────────────────────────────────────────────────────────────────────────────────────────────────
local function Borne(x) if x < 0 then return 0 elseif x > 1 then return 1 end return x end
local function Doux(x) x = Borne(x) return x * x * (3 - 2 * x) end
RY.Borne, RY.Doux = Borne, Doux

-- hasard a graine (Lehmer) : tous les produits tiennent dans un double, meme suite sur toutes les machines
function RY.Hasard(graine)
    local s = floor(graine) % 2147483646 + 1
    for _ = 1, 3 do s = s * 16807 % 2147483647 end
    return function(a, b)
        s = s * 16807 % 2147483647
        local x = s / 2147483647
        if not a then return x end
        return a + (b - a) * x
    end
end

-- part sortie de terre, 0 = enfouie, 1 = en place : elle perce vite, depasse de 5 %, puis se tasse
function RY.Sortie(t, duree)
    local x = t / duree
    if x <= 0 then return 0 elseif x >= 1 then return 1 end
    if x < 0.7 then
        local y = 1 - x / 0.7
        return 1.05 * (1 - y * y * y)
    end
    return 1.05 - 0.05 * Doux((x - 0.7) / 0.3)
end

-- 1 jusqu'a `plein`, 0 a partir de `nul`
function RY.Proche(d, plein, nul)
    if d <= plein then return 1 elseif d >= nul then return 0 end
    return 1 - Doux((d - plein) / (nul - plein))
end

-- ── L'AVANCEE DU GEL ───────────────────────────────────────────────────────────────────────────────────────────
-- part du rayon deja prise, t secondes apres le lancer : rien pendant l'annonce, puis le front court et ralentit en
-- arrivant (55 % de la montee) ; le reste de la montee est a la couronne
RY.PART_FRONT = 0.55
function RY.Front(t, annonce, montee)
    local x = Borne((t - annonce) / max(0.05, montee * RY.PART_FRONT))
    return 1 - (1 - x) * (1 - x) * (1 - 0.35 * x)
end

-- ── LE TERRAIN COUVERT ─────────────────────────────────────────────────────────────────────────────────────────
-- Une grille en anneaux autour de l'epee, sondee un anneau par appel (64 points). Le gel se propage de proche en
-- proche : il suit les pentes, contourne un pilier, s'arrete a un mur ou au bord d'un vide, et prend l'eau par sa
-- surface. Serveur et client sondent le meme decor : meme lac des deux cotes, sans rien envoyer.
RY.RAYONS = { 0.07, 0.15, 0.24, 0.33, 0.42, 0.51, 0.60, 0.69, 0.78, 0.87, 0.95, 1.03, 1.13, 1.25, 1.375 }
RY.POINTES = 64
local NA, NP = #RY.RAYONS, RY.POINTES
local CX, SX = {}, {}
for i = 1, NP do CX[i], SX[i] = cos(TOUR * (i - 1) / NP), sin(TOUR * (i - 1) / NP) end
RY.COS, RY.SIN = CX, SX

local tr = { mask = bit.bor(MASK_SOLID_BRUSHONLY, CONTENTS_WATER), output = {} }
local trMur = { mask = MASK_SOLID_BRUSHONLY, output = {} }
local va, vb = Vector(), Vector()

-- hauteur du sol en (x, y) en venant d'un point couvert (x0, y0, z0), ou nil si l'on ne passe pas
local function Passage(x0, y0, z0, x, y)
    local r
    for essai = 1, 2 do
        va:SetUnpacked(x, y, z0 + (essai == 1 and 150 or 50))
        vb:SetUnpacked(x, y, z0 - 190)
        tr.start, tr.endpos = va, vb
        util.TraceLine(tr)
        r = tr.output
        if r.Hit and not r.StartSolid and r.HitNormal.z > 0.5 then break end
        r = nil
    end
    if not r then return nil end
    local z = r.HitPos.z
    va:SetUnpacked(x0, y0, z0 + 52)
    vb:SetUnpacked(x, y, z + 52)
    trMur.start, trMur.endpos = va, vb
    util.TraceLine(trMur)
    if trMur.output.Hit then return nil end
    return z
end

function RY.Grille(centre, rayon)
    local c = {}
    for i = 1, NP do c[i] = centre.z end
    return { x = centre.x, y = centre.y, zc = centre.z, rayon = rayon, k = 0, z = { [0] = c } }
end

-- sonde l'anneau suivant ; rend true quand la grille est finie
function RY.Sonder(G)
    if G.k >= NA then return true end
    local k = G.k + 1
    local r, r0 = RY.RAYONS[k] * G.rayon, k > 1 and RY.RAYONS[k - 1] * G.rayon or 0
    local av, ap = G.z[k - 1], {}
    for i = 1, NP do
        local x, y, z = G.x + CX[i] * r, G.y + SX[i] * r, false
        for e = 0, 2 do
            local j = e == 0 and i or e == 1 and i % NP + 1 or (i - 2) % NP + 1
            if av[j] then z = Passage(G.x + CX[j] * r0, G.y + SX[j] * r0, av[j], x, y) or false end
            if z or k == 1 then break end
        end
        ap[i] = z
    end
    -- le derriere d'un pilier : le long de l'anneau, dans les deux sens
    for sens = -1, 1, 2 do
        local i = sens == 1 and 1 or NP
        for _ = 1, NP + 8 do
            local j = (i - 1 - sens) % NP + 1
            if not ap[i] and ap[j] then
                ap[i] = Passage(G.x + CX[j] * r, G.y + SX[j] * r, ap[j], G.x + CX[i] * r, G.y + SX[i] * r) or false
            end
            i = (i - 1 + sens) % NP + 1
        end
    end
    G.z[k] = ap
    G.k = k
    return k >= NA
end

-- hauteur de la glace sous (x, y), et la distance a l'epee ; nil si le gel ne va pas jusque-la
function RY.Sol(G, x, y)
    local dx, dy = x - G.x, y - G.y
    local d = sqrt(dx * dx + dy * dy)
    local f = d / G.rayon
    local k = 1
    while k <= NA and RY.RAYONS[k] < f do k = k + 1 end
    if k > G.k then return nil, d end
    local a = (math.atan2(dy, dx) / TOUR) % 1 * NP
    local i = floor(a) % NP + 1
    local j = i % NP + 1
    local fa = a - floor(a)
    local r0 = k > 1 and RY.RAYONS[k - 1] or 0
    local fr = Borne((f - r0) / (RY.RAYONS[k] - r0))
    local A, B = G.z[k - 1], G.z[k]
    local s, p = 0, 0
    local function Coin(z, w) if z and w > 0 then s, p = s + z * w, p + w end end
    Coin(A[i], (1 - fr) * (1 - fa))
    Coin(A[j], (1 - fr) * fa)
    Coin(B[i], fr * (1 - fa))
    Coin(B[j], fr * fa)
    if p < 0.35 then return nil, d end
    return s / p, d
end

-- ── LA COURONNE ────────────────────────────────────────────────────────────────────────────────────────────────
-- Neuf aiguilles maitresses et trente-quatre bouquets sur le bord du lac : la limite du danger. Elles percent dans
-- l'ordre, en deux vagues qui partent d'un cote et se rejoignent de l'autre. Memes mesures que les images de concept.
RY.HAUTEURS = { 958, 892, 480, 479, 480 }        -- des modeles : maitresse 1 et 2, bouquet 1, 2 et 3
local MAITRES = { { 0.12, 880 }, { 0.80, 1000 }, { 1.45, 860 }, { 2.15, 980 }, { 2.85, 820 }, { 3.55, 920 },
    { 4.25, 860 }, { 4.95, 1000 }, { 5.62, 900 } }
function RY.Couronne(graine, rayon)
    local h = RY.Hasard(graine)
    local L, e = {}, rayon / 1280
    local tourne, depart = h(0, TOUR), h(0, TOUR)
    local function Ordre(a)
        local d = math.abs((a - depart + pi) % TOUR - pi) / pi
        return d * 0.86 + h(0, 0.14)
    end
    for i, m in ipairs(MAITRES) do
        local a = m[1] + tourne
        L[#L + 1] = { modele = i % 2 + 1, a = a, r = rayon * 1.03, lacet = h(0, 360), tang = h(1, 6), haut = m[2] * e,
            ordre = Ordre(a), maitre = true }
    end
    for i = 0, 33 do
        local a = TOUR * (i + h(-0.3, 0.3)) / 34 + tourne
        L[#L + 1] = { modele = 3 + floor(h(0, 2.999)), a = a, r = rayon * h(0.93, 1.03), lacet = h(0, 360),
            tang = h(4, 22), haut = (i % 2 == 0 and h(440, 600) or h(220, 360)) * e, ordre = Ordre(a) }
    end
    for _, P in ipairs(L) do P.x, P.y = cos(P.a) * P.r, sin(P.a) * P.r end
    return L
end

-- quand une aiguille perce (s apres le lancer), et en combien de temps
function RY.Percee(P, annonce, montee)
    return annonce + montee * (0.42 + 0.48 * P.ordre), P.maitre and 0.85 or 0.55
end

