-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/sh_config.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- TOUS LES RÉGLAGES DE LA COURSE. Les deux côtés lisent ce fichier : la conduite est calculée chez le coureur ET au
-- serveur avec les mêmes nombres, sans quoi la luge tremble.

ARK_LUGE = ARK_LUGE or {}
local L = ARK_LUGE

L.PHASE = { FERMEE = 0, INSCRIPTION = 1, DEPART = 2, COURSE = 3, PODIUM = 4 }

--- Un interrupteur du staff (course, patins), gardé sur le disque à chaque changement : après un redémarrage, il
--- reprend le dernier choix du staff. Pas FCVAR_ARCHIVE : server.vdf ne s'écrit qu'à l'arrêt propre.
-- Créé des deux côtés : sans lui, le joueur ne reçoit pas la valeur du serveur.
--
-- Mais chez le joueur, la convar répliquée garde sa valeur par défaut tant que le serveur ne l'a pas CHANGÉE depuis
-- son arrivée (23/12/2026 : course allumée au redémarrage, panneau « éteinte » chez tout le monde, bouton d'ouverture
-- grisé, et « allumer » n'y pouvait rien puisqu'elle l'était déjà). Le serveur publie donc aussi chaque valeur en
-- variable globale, qu'un joueur reçoit dès son arrivée ; le joueur lit celle-là (L.Allume, L.MiseMax).
L.PUBLIEES = L.PUBLIEES or {}
function L.Interrupteur(nom, fichier, aide)
    fichier = "ark_luge/" .. fichier
    local garde = SERVER and file.Read(fichier, "DATA") == "1" and "1" or "0"
    CreateConVar(nom, garde, FCVAR_REPLICATED, aide, 0, 1)
    if not SERVER then return end
    L.PUBLIEES[nom] = true
    cvars.AddChangeCallback(nom, function(_, _, neuf)
        local oui = (tonumber(neuf) or 0) >= 1
        SetGlobal2Bool(nom, oui)
        file.CreateDir("ark_luge")
        file.Write(fichier, oui and "1" or "0")
    end, "ARK_Luge_Garde")
end

--- Vrai si l'interrupteur `nom` est allumé : la convar au serveur, la valeur publiée chez le joueur.
function L.Allume(nom)
    if CLIENT then return GetGlobal2Bool(nom, false) end
    local cv = GetConVar(nom)
    return cv ~= nil and cv:GetBool()
end

--- Le système est éteint tant que cette variable vaut 0. La couper rembourse et remet chacun à sa place.
L.Interrupteur("ark_luge_actif", "course.txt", "1 = course de luge ouverte au comptoir, 0 = éteinte")
function L.Actif() return L.Allume("ark_luge_actif") end

--- La plus forte mise qu'un animateur peut demander. 0 = courses gratuites ; gardée après un redémarrage.
-- Écrite à chaque changement, pas par FCVAR_ARCHIVE : server.vdf ne s'écrit qu'à l'arrêt propre, un plantage juste après
-- avoir fermé les mises les aurait rouvertes.
local garde = SERVER and math.Clamp(math.floor(tonumber(file.Read("ark_luge/plafond.txt", "DATA") or "") or 0), 0, 5000) or 0
CreateConVar("ark_luge_mise_max", tostring(garde), FCVAR_REPLICATED, "Plafond des mises de la course de luge, 0 = gratuite", 0, 5000)
if SERVER then
    cvars.AddChangeCallback("ark_luge_mise_max", function()
        SetGlobal2Int("ark_luge_mise_max", L.MiseMax())
        file.CreateDir("ark_luge")
        file.Write("ark_luge/plafond.txt", tostring(L.MiseMax()))
    end, "ARK_Luge_Plafond")

    -- les valeurs reprises du disque au démarrage n'ont déclenché aucun rappel : les publier une fois la map prête
    hook.Add("InitPostEntity", "ARK_Luge_Publier", function()
        for nom in pairs(L.PUBLIEES) do SetGlobal2Bool(nom, L.Allume(nom)) end
        SetGlobal2Int("ark_luge_mise_max", L.MiseMax())
    end)
end
function L.MiseMax()
    if CLIENT then return math.Clamp(GetGlobal2Int("ark_luge_mise_max", 0), 0, L.COURSE.MISE_MAX) end
    local cv = GetConVar("ark_luge_mise_max")
    return cv and math.Clamp(math.floor(cv:GetInt()), 0, L.COURSE.MISE_MAX) or 0
end

L.MODELE = "models/slayn/arkaia/arkaia_festival_luge/arkaia_festival_luge.mdl"      -- avant vers +X, patins au sol, 3 couleurs
L.LAMPADAIRE = "models/slayn/arkaia/arkaia_festival_jalon_lanterne/arkaia_festival_jalon_lanterne.mdl"
-- La pose assise et la place du bassin sur le coussin ; la première que connaît le personnage.
L.POSES = { { "drive_jeep", Vector(-28, 0, 6) }, { "arkaia_emotes_v2_sit2", Vector(-17, 0, 0) } }
function L.PoseDe(p)
    for _, e in ipairs(L.POSES) do
        local i = p:LookupSequence(e[1])
        if i and i >= 0 then return e[1] end
    end
    return L.POSES[1][1]
end
function L.AssiseDe(pose)
    for _, e in ipairs(L.POSES) do if e[1] == pose then return e[2] end end
end
L.SIEGE = Vector(-17.4, 0, 13)           -- le point du coussin où se pose le bassin, quelle que soit la taille du personnage
L.LANTERNE, L.CORDE = Vector(28.5, 0, 14.9), Vector(3.5, 4, 13)      -- repère du modèle

L.COURSE = {
    PLACES_MIN = 2, PLACES_MAX = 16,
    SALLES = 7,                             -- courses ouvertes en même temps par un autre système, une par piste
    MISE_MAX = 5000,
    DELAI_MIN = 30, DELAI_MAX = 900,        -- secondes entre l'ouverture et le départ
    COMPTE = 3,                             -- le 3-2-1
    MISE_EN_PLACE = 5,                      -- secondes sur la grille avant le compte à rebours
    DUREE_MAX = 300,                        -- au-delà, la course se ferme
    APRES_PREMIER = 60,                     -- et au plus tard une minute après l'arrivée du premier
    PODIUM = 14,                            -- secondes de podium avant le retour de chacun
    PARTS = { 60, 25, 15 },                 -- % du pot, réglables par le MJ
    COMBAT = 15,                            -- frappé ou frappeur il y a moins de quinze secondes : pas de départ
    DISTANCE = 260,                         -- distance au comptoir pour s'inscrire
    REPERE = 1500,                          -- distance entre deux points de retour sur la piste
    ELAN = 2000,                            -- la piste qu'il faut, reparti presque arrêté, pour sauter une crevasse (tout passe de 1 600 à 2 500)
    RETRAIT = 5,                            -- secondes avant de se réinscrire après s'être retiré
    PASSAGE = 1000,                         -- à cette distance du chemin à pied, un passant est prévenu
    MAINTIEN = 1.5,                         -- E maintenu pour quitter la course
    SPECTATEURS = 40,                       -- au-delà, on regarde depuis la tribune
    HORS = 260,                             -- plus loin que le bord de la piste + ça : le coureur est ramené
    ROBOTS_SEUL = 4,                        -- plus de joueurs connectés que ça :
    ROBOTS_AVEC = 5,                        -- 5 robots au plus (11 d'un coup figent le serveur ~0,3 s)
    AUTO_DELAI = 300,                       -- course ouverte seule : départ dans 5 min,
    AUTO_RAPPROCHE = 45,                    -- ramené à 45 s dès le 2e inscrit
    AUTO_PAUSE = 15,                        -- secondes libres entre deux courses, pour un animateur
    AUTO_VIDES = 3,                         -- courses vides de suite avant de s'arrêter
}

-- ── La conduite ─────────────────────────────────────────────────────────────
L.GLISSE = {
    gravite = 760,          -- chute, u/s²
    pente = 1.5,            -- ce que la pente rend en vitesse
    montee = 0.55,          -- ce qu'elle reprend quand on monte : même arrêté au pied d'une côte, l'élan suffit
    frottement = 0.07,      -- part du poids perdue en frottement sur la neige
    air = 0.000085,         -- résistance de l'air, en v²
    groupe = 0.66,          -- résistance restante quand on se couche (avancer)
    vmax = 1900,
    vmax_elan = 2250,

    pousse = 640,           -- l'élan qu'on se donne, de plus en plus faible jusqu'à `pousse_max` : la piste a de longs plats
    pousse_max = 1650,
    couche = 560,           -- vitesse où « avancer » couche le coureur sur la luge
    frein = 780,

    virage = 92,            -- degrés/s à petite vitesse
    virage_vite = 60,       -- degrés/s à pleine vitesse
    virage_groupe = 0.74,   -- couché, on tourne moins
    virage_air = 0.3,
    braquage = 5.5,         -- vitesse à laquelle la luge prend le virage
    retour = 7.5,
    perte_virage = 34,      -- u/s² perdues à fond de virage

    derape = 1.62,          -- virage en dérapage
    derape_perte = 120,
    derape_vmin = 380,
    derape_1 = 0.65,        -- secondes de dérapage pour un petit élan
    derape_2 = 1.45,        -- pour un grand
    elan = 760,             -- poussée d'un élan, u/s²
    elan_1 = 0.75,
    elan_2 = 1.35,

    depart_avant = 0.42,    -- avancer pressé moins de 0,42 s avant le signal : bon départ
    depart_apres = 0.16,
    depart_elan = 1.3,
    depart_trop = 0.55,     -- pressé trop tôt : la luge patine

    choc = 0.22,            -- part de vitesse perdue au plus contre un mur
    bord = 0.2,             -- et contre le bourrelet de neige
    colle = 0.15,           -- la luge colle à la neige tant que la pente casse de moins de ~9°
    range_vire = 200,       -- mode à pouvoirs, la ligne passée : degrés/s au plus pour tourner vers sa place
    range_loin = 0.5,       -- elle vise son couloir à cette part du chemin restant, jamais plus près que `range_pres`
    range_pres = 60,
    sol_min = 0.55,         -- au-delà de ~57°, c'est un mur
    marche = 20,
}

-- Les talus que la piste franchit et qu'aucune luge ne monterait : une rampe de neige, solide pour les luges seulement.
-- `x`, `y` : le sens de la montée ; elle part à `pied` (mesuré dans ce sens) sur `long` unités, de part et d'autre de
-- `milieu` (mesuré en travers), à la hauteur `z`. Si la map a déjà la sienne, celle-ci ne change rien.
L.RAMPE_CREUX = 9                           -- la neige qu'on en voit est plus basse : le corps du joueur dépasse sur une pente
L.RAMPES = {
    rp_arkaia = {
        -- la sortie du bras de fleuve : 50 u à pic, plus de 100 u sur le bord droit ; sous 0,48 de pente, une luge
        -- s'y cale contre la rive
        { x = 0.8963, y = 0.4434, pied = -1160, long = 230, milieu = -1430, demi = 560, z = -3161, pente = 0.5, cote = 0.8 },
    },
}

-- Les passages que la map rend plus étroits que la piste : elle s'y resserre (bourrelet, jalons, couloirs des robots),
-- puis reprend sa largeur en douceur de part et d'autre. `de`, `a` : ses deux bouts sur la map (le détour les retrouve).
L.ETROITS = {
    rp_arkaia = {
        -- la seconde rivière : la rive monte à droite, une barrière longe la gauche ; on y entre déjà resserré
        { de = { 2073, 6027, -3166 }, a = { -649, 6609, -3165 }, larg = 520 },
    },
}
L.ETROIT_FONDU = 0.5                        -- hors du passage, la largeur permise reprend 0,5 u par unité parcourue

-- ── Messages ────────────────────────────────────────────────────────────────
L.NET = {
    etat = "ark_luge_etat",             -- la course au comptoir : mise, places, inscrits, heure du départ
    ouvrir = "ark_luge_ouvrir",         -- ouvre le panneau du comptoir
    depart = "ark_luge_depart",         -- qui court, sur quel tracé, à quelle heure
    classement = "ark_luge_classement",
    sort = "ark_luge_sort",             -- un coureur quitte la piste, ou elle se vide
    arrivee = "ark_luge_arrivee",       -- le podium
    patins = "ark_luge_patins",         -- qui a des patins aux pieds
    suivi = "ark_luge_suivi",           -- le spectateur entre, change de coureur, sort
    demande = "ark_luge_demande",       -- joueur : s'inscrire, se retirer, regarder
    mj = "ark_luge_mj",                 -- animateur : ouvrir, lancer, annuler, exclure
    kart = "ark_luge_kart_ev",          -- mode à pouvoirs : cases prises, objets, coups
}
L.DEMANDE = { INSCRIRE = 1, RETIRER = 2, REGARDER = 3, SUIVANT = 4, QUITTER = 5, ETAT = 6 }
L.MJ = { OUVRIR = 1, LANCER = 2, ANNULER = 3, EXCLURE = 4, ALLUMER = 5 }

--- 12500 -> « 12 500 »
function L.Ryos(n)
    local t = tostring(math.floor(tonumber(n) or 0))
    local r = string.reverse((string.gsub(string.reverse(t), "(%d%d%d)", "%1 ")))
    return (string.gsub(r, "^%s+", ""))
end

--- 83.456 -> « 1:23.45 »
function L.Chrono(s)
    s = math.max(0, tonumber(s) or 0)
    local c = math.floor(s * 100 + 0.0001)
    return string.format("%d:%02d.%02d", math.floor(c / 6000), math.floor(c / 100) % 60, c % 100)
end

--- 1 -> « 1er », 2 -> « 2e »
function L.Rang(n) return n == 1 and "1er" or (tostring(n) .. "e") end

