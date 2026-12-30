-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/sh_festival.lua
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


-- Ce que le serveur et le client savent en commun : les stands, les messages, la carte du bar.

local F = ARK_FESTIVAL

F.NET = {
    ETAT    = "ARK_Fest_Etat",      -- serveur -> tous : les stands (changement seulement)
    MOI     = "ARK_Fest_Moi",       -- serveur -> un joueur : ses droits, son billet, sa place dans la file
    COURSE  = "ARK_Fest_Course",    -- serveur -> un joueur : chrono, étapes, résultat
    CARTE   = "ARK_Fest_Carte",     -- serveur -> un joueur : la carte d'entrée d'un stand
    PANNEAU = "ARK_Fest_Panneau",   -- serveur -> gérant ou MJ : ce que montre son panneau ouvert
    OBJET   = "ARK_Fest_Objet",     -- serveur -> voisins : ce qu'un joueur tient en main
    PHOTO   = "ARK_Fest_Photo",     -- serveur -> joueurs du studio
    FETE    = "ARK_Fest_Fete",      -- serveur -> tous : sapin, feu d'artifice
    TIR     = "ARK_Fest_Tir",       -- serveur -> un tireur : temps, points, résultat
    ACTION  = "ARK_Fest_Action",    -- client -> serveur : une intention
}

-- Le rang dans cette liste est le numéro du stand sur le réseau : on ajoute à la fin.
F.ORDRE = { "parcours", "labyrinthe", "nourriture", "photo", "tir" }
F.RANG  = {}
for i, id in ipairs(F.ORDRE) do F.RANG[id] = i end

F.DEF = {
    parcours   = { nom = "Parcours",       max = 8,  plafond = 24, chrono = true },
    labyrinthe = { nom = "Labyrinthe",     max = 12, plafond = 40, chrono = true },
    nourriture = { nom = "Bar d'hiver",    max = 30, plafond = 60 },
    photo      = { nom = "Studio photo",   max = 8,  plafond = 20 },
    tir        = { nom = "Tir aux boules", max = 4,  plafond = 6,  chrono = true, points = true },
}

-- Retirés de la map avec la venue du temple (Slayn, 22/12/2026 : « la zone du labyrinthe, tu peux
-- la retirer. […] Mais par contre, la décoration, laisse-la »). Sur une map sans la salle du
-- labyrinthe (F.SalleRetiree, sv_secours.lua), ils ne s'allument plus, même si un bout de sol reste :
-- sans ses modèles, le parcours s'ouvrirait sur la glace nue. Sur l'ancienne map, rien ne change.
-- Leurs points restent lus : le filet de sv_entree.lua ramène toujours à l'Oasis un personnage resté
-- dans la salle.
F.RETIRES = { parcours = true, labyrinthe = true }

F.PRIX_MAX  = 5000                 -- ryos : plafond d'une entrée, quoi que tape le gérant
F.DELAI     = { 3, 30, 10 }        -- minutes dans le labyrinthe : mini, maxi, au départ
F.MAINTIEN  = 1.0                  -- s : R maintenu pour abandonner

-- Intentions du client
F.ACT = {
    ENTRER = 1, QUITTER_FILE = 2, OUVRIR = 3, PRIX = 4, MAX = 5, SORTIR = 6, PASSER = 7,
    GERANT = 8, RECETTE = 9, TOUT = 10, PANNEAU = 11, FERME = 12, ABANDON = 13, DELAI = 14,
    COMMANDER = 15, POSE = 16, PRENDRE = 17, FETE = 18, ACTIF = 19, SOIREE = 20, MJ = 21,
}

-- Phases d'une course (parcours et labyrinthe)
F.PHASE = { RIEN = 0, ATTENTE = 1, PRET = 2, COURSE = 3, FINI = 4 }

--- 83.47 -> « 1:23.4 »
function F.Temps(s)
    s = math.max(0, tonumber(s) or 0)
    local m = math.floor(s / 60)
    return string.format("%d:%04.1f", m, math.floor((s - m * 60) * 10) / 10)
end

--- Ce qu'affiche le tableau d'un stand : un temps, ou des points.
function F.Valeur(id, v)
    if not F.DEF[id].points then return F.Temps(v) end
    v = math.floor(tonumber(v) or 0)
    return v .. (v > 1 and " points" or " point")
end

--- 12500 -> « 12 500 »
function F.Ryos(n)
    local t = string.reverse(tostring(math.floor(tonumber(n) or 0)))
    t = string.reverse((string.gsub(t, "(%d%d%d)", "%1 ")))
    return (string.gsub(t, "^%s+", ""))
end

--- Le point `p` est-il dans la boîte { min, max } ?
--- Le passage du gérant, le long du comptoir. deux[1] = la place devant, deux[2] = la place derrière, `poste` = son poste.
--- Rend la place où E le mène (1 ou 2), ou rien. Même règle pour la touche et pour l'invite.
function F.AuPassage(deux, poste, pos, face)
    if math.abs(pos.z - poste.z) > 60 then return end
    local ux, uy = deux[2].x - poste.x, deux[2].y - poste.y
    local n = math.sqrt(ux * ux + uy * uy)
    if n < 20 then return end
    ux, uy = ux / n, uy / n
    local fx, fy = -uy, ux
    if (deux[1].x - poste.x) * fx + (deux[1].y - poste.y) * fy < 0 then fx, fy = uy, -ux end
    local dx, dy = pos.x - poste.x, pos.y - poste.y
    local l, e = dx * ux + dy * uy, dx * fx + dy * fy
    if l < 40 or l > n + 130 then return end
    local vl = face.x * ux + face.y * uy
    if math.abs(e) < 50 then                          -- derrière : vers la cloison, ou tout au bout sans regarder son poste
        if vl > 0.35 or l > 100 and vl > -0.5 then return 1 end
    elseif e > 0 and e < 180 and face.x * fx + face.y * fy < -0.35 then
        return 2
    end
end

function F.DansBoite(p, b, marge)
    marge = marge or 0
    local t = b.tour
    if t then                                          -- une boîte de biais : on compte dans ses axes
        local x, y = p.x - t.x, p.y - t.y
        return math.abs(x * t.c + y * t.s) <= t.dx + marge and math.abs(y * t.c - x * t.s) <= t.dy + marge
           and p.z >= b.min.z - marge and p.z <= b.max.z + marge
    end
    local a, z = b.min, b.max
    return p.x >= a.x - marge and p.x <= z.x + marge
       and p.y >= a.y - marge and p.y <= z.y + marge
       and p.z >= a.z - marge and p.z <= z.z + marge
end

-- ── Le bar d'hiver ──────────────────────────────────────────────────────────
--
-- Aucun bonus : on mange et on boit pour le plaisir. `parts` : le plat tenu dans la main droite
-- ({ modèle, position, angle, échelle } dans le repère de l'os). `geste` : une émote qui existe déjà.

-- Deux émotes du jeu, coupées quand la main redescend. `suit` : jusque-là le bras tient encore le
-- plat devant soi, puis il suit l'émote ; `son` : l'instant de la bouche.
F.GESTES = {
    boire   = { anim = "arkaia_lobby_etc_emotion_festivals_type9", duree = 8.6, suit = 1.7, son = 4.9 },
    croquer = { anim = "arkaia_lobby_etc_emotion_festivals_type8", duree = 5.8, suit = 1.1, son = 3.7 },
}

local function Plat(nom, prix, modele, pos, ang, geste, son)
    local ch = "models/slayn/arkaia/arkaia_festival_" .. modele .. "/arkaia_festival_" .. modele .. ".mdl"
    return { nom = nom, prix = prix, verbe = son == "boire" and "Boire" or "Manger", fois = 3, geste = geste, son = son,
             parts = { { ch, pos, ang, 1 } } }
end
local DROIT = Angle(0, 0, 180)       -- le bras relevé : le haut du plat est l'opposé de l'axe Z de la main
F.BAR = {
    Plat("Chocolat chaud",    30, "chope",            Vector(3.6, -2.6, 0),   DROIT, "boire",   "boire"),
    Plat("Thé brûlant",       20, "tasse",            Vector(3.8, -2.2, 0),   DROIT, "boire",   "boire"),
    Plat("Bol de nouilles",   50, "bol",              Vector(4.2, -4.6, 1.6), DROIT, "boire",   "boire"),
    Plat("Brioches vapeur",   35, "assiette_brioches", Vector(4.4, -5.4, 0.6), DROIT, "boire",  "manger"),
    Plat("Brochette grillée", 40, "brochette",        Vector(3.4, -1.5, 0),   DROIT, "croquer", "manger"),
    Plat("Dango",             25, "dango",            Vector(3.4, -1.5, 0),   DROIT, "croquer", "manger"),
    Plat("Pomme d'amour",     25, "pomme_amour",      Vector(3.4, -1.5, 0),   DROIT, "croquer", "manger"),
    Plat("Sucre d'orge",      15, "sucre_orge",       Vector(3.4, -1.5, 0),   DROIT, "croquer", "manger"),
}

-- La durée des deux spectacles du MJ, en secondes (l'illumination suit sa musique).
F.FETE = { SAPIN = 19.5, ARTIFICE = 32 }
F.SAPIN = 1273                      -- la hauteur de l'ancien sapin de la place : celle de référence (cl_sapins.lua, plan B)

-- ── Le tir aux boules ───────────────────────────────────────────────────────

local M = "models/slayn/arkaia/arkaia_festival_"
F.TIR = {
    DUREE = 30,                      -- s, à partir de la première boule
    MAIN  = 3,                       -- boules en main, rendues à mesure
    OR    = 3,                       -- points de l'étoile ; les autres en valent un
    FLOCON = M .. "enseigne_flocon/arkaia_festival_enseigne_flocon.mdl",
    ETOILE = M .. "enseigne_labyrinthe/arkaia_festival_enseigne_labyrinthe.mdl",
    -- le rang dans cette liste est celui qu'écrit Festival_Noel/outils/tir.py
    DECOR = { M .. "etal/arkaia_festival_etal.mdl", M .. "ballots_3/arkaia_festival_ballots_3.mdl",
              M .. "ballots_1/arkaia_festival_ballots_1.mdl" },
}

-- ── Le studio photo ─────────────────────────────────────────────────────────
--
-- Des vues prises sur notre map, sous la neige de décembre. Le rang dans la liste voyage sur le réseau : on ajoute à la fin.

F.FONDS = {
    { nom = "L'Oasis",  mat = "slayn/arkaia/arkaia_festival/vue_oasis" },
    { nom = "Le phare", mat = "slayn/arkaia/arkaia_festival/vue_phare" },
    { nom = "Konoha",   mat = "slayn/arkaia/arkaia_festival/vue_konoha" },
    { nom = "Kiri",     mat = "slayn/arkaia/arkaia_festival/vue_kiri" },
}

local L = "arkaia_lobby_etc_emotion_"
F.POSES = {
    { "Bras croisés",  L .. "pose_type01_loop" }, { "Les doigts",    L .. "photosoot_type02_loop" },
    { "Sourire",       L .. "photosoot_type01_loop" }, { "Le chat",  L .. "photosoot_type05_loop" },
    { "Poing tendu",   L .. "pose_type17_loop" }, { "Fierté",        L .. "pose_type08_loop" },
    { "Défi",          L .. "pose_type12_loop" }, { "Hanches",       L .. "pose_type02_loop" },
    { "Cœur gauche",   L .. "combination_type02_left_loop" }, { "Cœur droit", L .. "combination_type02_right_loop" },
}

if SERVER then
    for _, nom in pairs(F.NET) do util.AddNetworkString(nom) end
end

