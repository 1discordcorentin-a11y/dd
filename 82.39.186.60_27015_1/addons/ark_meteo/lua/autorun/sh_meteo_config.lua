-- oink.industries
-- lua source: addons/ark_meteo/lua/autorun/sh_meteo_config.lua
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

--
--  ARK_METEO — UNE MÉTÉO POUR TOUTE LA MAP
--
--  UN SEUL ÉTAT, GLOBAL. Le staff choisit un temps (menu F11 ou console), il
--  s'applique PARTOUT, pour tout le monde. Il n'y a plus de zones : l'ancien
--  système exigeait de délimiter des volumes en jeu avant de pouvoir lancer
--  quoi que ce soit, et sans zone la commande répondait « Zone inconnue ».
--
--  LE SERVEUR NE DESSINE RIEN. Il tient une clé (`neige`, `pluie_forte`…) dans
--  une variable globale réseautée, et c'est tout : rien ne part sur le fil tant
--  que le temps ne change pas, quel que soit le nombre de joueurs.
--
--  CHAQUE CLIENT DESSINE SA MÉTÉO AUTOUR DE SA CAMÉRA (cl_meteo.lua) : flocons
--  et gouttes en particules Lua, jamais sous un toit (test du ciel par colonne,
--  mis en cache), nombre borné, réduit en mode PERFORMANCE de /fps.
--
--  LES ASSETS SONT À NOUS ET PARTENT PAR LE WORKSHOP : textures générées
--  (`materials/slayn/arkaia/arkaia_meteo/`) et boucles de pluie
--  (`sound/slayn/arkaia/arkaia_meteo/`). L'ancienne pluie tirait des .pcf et
--  des sons qui n'existaient que sur le serveur : les joueurs ne les recevaient
--  jamais, d'où « la météo ne marche pas ».

ARK_METEO = ARK_METEO or {}

--- La variable globale qui porte la clé du temps courant ("" = rien).
ARK_METEO.GLOBALE = "ark_meteo"

-- ── LES TEMPS ───────────────────────────────────────────────────────────────
--
--  `type`        "neige" | "pluie" | nil (brouillard seul, sans particule)
--  `proches`     particules proches visées en mode QUALITÉ (vivantes en même
--                temps). Le mode PERFORMANCE et le réglage du joueur les
--                réduisent ; c'est le seul coût qui grandit avec la météo.
--  `nappes`      grandes nappes lointaines (une nappe = des dizaines de petits
--                flocons ou de traits sur une seule particule) : la densité au
--                loin pour presque rien
--  `chute`       { min, max } vitesse de chute, unités par seconde
--  `vent`        dérive horizontale, unités par seconde
--  `taille`      { min, max } taille d'un flocon / hauteur du trait d'une goutte
--  `brouillard`  { r, g, b, debut, fin, densite } : se MÊLE à la brume du
--                cycle jour / nuit (jamais un filtre posé sur l'écran)
--  `son`         boucle entendue dehors (assourdie sous un toit) ; `volume` 0-1
ARK_METEO.Temps = {
    -- 24/11, Slayn : « une neige vraiment légère, pas en tas, quelques flocons qui
    -- tombent de partout ». Pas de nappes (elles font des paquets) : des flocons
    -- seuls, sur un grand rayon, peu serrés.
    neige_legere = {
        nom = "Neige légère", ordre = 1, type = "neige",
        proches = 900, nappes = 0, rayon = 1600,
        chute = { 38, 66 }, vent = 12, taille = { 1.8, 3.2 },
        brouillard = { r = 206, g = 212, b = 222, debut = 400, fin = 11000, densite = 0.18 },
    },
    neige = {
        nom = "Neige", ordre = 2, type = "neige",
        proches = 1700, nappes = 0, rayon = 1600,
        chute = { 42, 78 }, vent = 20, taille = { 2.0, 3.4 },
        brouillard = { r = 200, g = 207, b = 218, debut = 200, fin = 8000, densite = 0.28 },
    },
    tempete_neige = {
        nom = "Tempête de neige", ordre = 3, type = "neige",
        proches = 3200, nappes = 150,
        chute = { 85, 150 }, vent = 230, taille = { 1.3, 3.0 },
        brouillard = { r = 192, g = 199, b = 210, debut = 0, fin = 2600, densite = 0.66 },
        son = "ambient/wind/wind_med2.wav", volume = 0.32,
    },
    pluie_legere = {
        nom = "Pluie légère", ordre = 4, type = "pluie",
        proches = 900, nappes = 30,
        chute = { 620, 760 }, vent = 20, taille = { 22, 30 },
        brouillard = { r = 140, g = 144, b = 156, debut = 0, fin = 8000, densite = 0.22 },
        son = "slayn/arkaia/arkaia_meteo/arkaia_pluie_legere.wav", volume = 0.20,
    },
    pluie_forte = {
        nom = "Pluie forte", ordre = 5, type = "pluie",
        proches = 1800, nappes = 60,
        chute = { 820, 980 }, vent = 55, taille = { 26, 36 },
        brouillard = { r = 122, g = 126, b = 138, debut = 0, fin = 5000, densite = 0.34 },
        son = "slayn/arkaia/arkaia_meteo/arkaia_pluie_forte.wav", volume = 0.28,
    },
    pluie_diluvienne = {
        nom = "Pluie diluvienne", ordre = 6, type = "pluie",
        proches = 2800, nappes = 100,
        chute = { 950, 1100 }, vent = 120, taille = { 30, 42 },
        brouillard = { r = 104, g = 108, b = 120, debut = 0, fin = 3200, densite = 0.46 },
        son = "slayn/arkaia/arkaia_meteo/arkaia_pluie_forte.wav", volume = 0.38,
    },
    brouillard = {
        nom = "Brouillard épais", ordre = 7, type = nil,
        brouillard = { r = 165, g = 168, b = 172, debut = 0, fin = 1500, densite = 0.62 },
    },
}

--- Les clés dans l'ordre du menu. Recopiées dans le module SAM : SAM fige ses
--- listes déroulantes au chargement (voir ark_sam_meteo.lua).
ARK_METEO.Ordre = {}
for k, t in pairs(ARK_METEO.Temps) do ARK_METEO.Ordre[#ARK_METEO.Ordre + 1] = k end
table.sort(ARK_METEO.Ordre, function(a, b) return ARK_METEO.Temps[a].ordre < ARK_METEO.Temps[b].ordre end)

-- ── CE QUI SE RÈGLE ─────────────────────────────────────────────────────────

ARK_METEO.Reglages = {
    -- Fondu d'entrée et de sortie d'un temps, en secondes. Un joueur qui se
    -- connecte sous la neige la voit tout de suite, sans fondu.
    fondu_entree = 8,
    fondu_sortie = 6,

    -- Rayon des particules proches et des nappes autour de la caméra.
    rayon_proche = 1300,
    nappe_min    = 520,
    nappe_max    = 1700,

    -- Hauteur d'apparition au-dessus de la caméra (bornée par le ciel).
    haut_min = 120,
    haut_max = 720,

    -- Taille d'une colonne de la grille du ciel (unités). Chaque colonne est
    -- sondée UNE fois (2 à 4 traces), puis lue depuis le cache.
    colonne = 192,
    -- Colonnes sondées au plus par image, tant qu'il en manque.
    sondes_par_image = 8,
    -- Une colonne se resonde quand la caméra a changé de hauteur de plus de ça
    -- depuis la sonde (changement d'étage de la map, téléportation).
    resonde_dz = 700,

    -- Ce qui reste du son sous un toit.
    volume_interieur = 0.4,

    -- Mode de /fps -> part des particules gardées.
    perf = { quality = 1.0, boost = 0.55, ultra = 0.3 },
    -- Mode ULTRA, pluie forte et diluvienne (`proches` >= pluie_forte_min) : part gardee EN PLUS du 0,3
    -- ci-dessus (09/12/2026, chantier FPS). Coupe-circuit serveur : ark_ultra_pluie_reduite 0.
    perf_ultra_pluie_forte = 0.5,
    pluie_forte_min = 1800,
}

