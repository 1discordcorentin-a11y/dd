-- oink.industries
-- lua source: addons/lp_meteo/lua/lp_meteo/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_meteo : configuration (partagée)
    Carte rp_pinescity_parislibertyrp (diagnostic du 20/10) : ciel 2D « militia_hdr », pas de soleil
    ni de ciel animable, 1 env_fog_controller, 1 shadow_control, 2 env_tonemap_controller,
    lumières commutables en styles 32 à 35 (291 lumières). Pas de ciel 3D.
---------------------------------------------------------------------------]]
LPMeteo.Config = {
    Acces = "lp_meteo_gerer",          -- permission ULX (groupe par défaut : superadmin)

    -- Journée : 24 h de jeu en (Jour + Nuit) minutes réelles. Jour = 6 h → 21 h, nuit = 21 h → 6 h.
    JourMinutes = 32,
    NuitMinutes = 16,
    HeureDepart = 9,                   -- heure au tout premier démarrage (ensuite : reprise de l'heure enregistrée)

    -- Lumière de la carte (lightstyle 0 = soleil + lumières fixes de la carte), par paliers.
    -- Chaque palier recharge l'éclairage chez les joueurs (un court à-coup) : peu de paliers,
    -- seulement à l'aube et au crépuscule. false = désactivé (seule la teinte de l'image change).
    LumiereCarte = false,  -- cycle continu via teinte, ciel et exposition
    Paliers = { "d", "f", "h", "j", "k", "m" },   -- nuit → plein jour ("m" = éclairage d'origine, "a" = noir total ; "d" = nuit de pleine lune)
    Aube = { 5, 7.5 },                 -- heure de début et de fin du lever
    Crepuscule = { 19, 21.5 },
    PropsStatiques = false,             -- recharger aussi l'éclairage des props statiques (plus juste, à-coup plus long)

    -- Lumières commutables de la carte (lampadaires ?) : styles à éteindre le jour / allumer la nuit.
    -- Vide tant qu'on n'a pas vérifié en jeu ce que contient chaque style (commande lp_meteo_style).
    StylesNuit = {},                   -- ex. { 32, 33 }

    -- Ombres dynamiques (shadow_control) orientées selon le soleil ; coupées la nuit
    Ombres = true,
    SoleilLacet = 35,                  -- direction (degrés) d'où se lève le soleil sur la carte

    -- Exposition HDR (env_tonemap_controller) : la nuit, l'œil ne s'adapte plus assez pour « éclaircir »
    -- la scène (sinon la carte HDR compense l'obscurité). false si le jour paraît changé.
    Tonemap = true,
    ExpositionNuit = { 0.5, 1.25 },
    ExpositionJour = { 0.5, 2.0 },

    -- Ciel (client) : dôme dégradé + 2 couches de nuages qui défilent, soleil, lune, étoiles.
    -- Remplace entièrement le ciel 2D de la carte (cohérent avec l'heure, la météo et le brouillard).
    -- Un joueur peut revenir au ciel d'origine : lp_meteo_ciel 0.
    Ciel = {
        Vent = 0.0016,            -- vitesse de défilement des nuages (tours de texture par seconde), × 2,5 sous l'orage
        VentAngle = 25,           -- direction du vent (degrés)
        NuagesBeauTemps = 0.45,   -- quelques cumulus même par beau temps (0 = ciel vide)
        Etoiles = 220,
    },

    -- Météo automatique
    Auto = true,
    DureeMin = 8 * 60, DureeMax = 20 * 60,   -- secondes réelles d'un épisode
    Transition = 90,                          -- secondes de fondu par défaut
    -- probabilités de passage (poids) : depuis → vers
    Chaines = {
        beau      = { beau = 45, nuageux = 30, brouillard = 7, pluie = 18 },
        nuageux   = { beau = 30, nuageux = 20, brouillard = 5, pluie = 33, orage = 12 },
        brouillard= { beau = 45, nuageux = 45, pluie = 10 },
        pluie     = { beau = 10, nuageux = 40, pluie = 25, orage = 25 },
        orage     = { nuageux = 40, pluie = 60 },
        neige     = { neige = 40, nuageux = 45, beau = 15 },   -- 1.4.0 : sortie de la neige (on n'y entre pas tout seul)
        tempete   = { neige = 65, tempete = 15, nuageux = 20 },  -- 1.5.0 : une tempête retombe en neige
    },
    BrouillardMatin = 3,               -- le brouillard est N fois plus probable entre 4 h et 9 h

    -- Temps : nuages (0-1 : ciel gris, image ternie), pluie (0-1), brouillard (début, fin, densité), éclairs
    Temps = {
        { id = "beau",      nom = "Beau temps", icone = "sun",             nuages = 0,    pluie = 0,   brouillard = { 500, 30000, 0.6 },   eclairs = false },   -- voile lointain proche de celui de la carte
        { id = "nuageux",   nom = "Nuageux",    icone = "cloud",           nuages = 0.6,  pluie = 0,   brouillard = { 1500, 16000, 0.35 }, eclairs = false },
        { id = "brouillard",nom = "Brouillard", icone = "cloud-fog",       nuages = 0.8,  pluie = 0,   brouillard = { 0, 650, 1 },         eclairs = false },   -- très épais : ~10 m de visibilité nette
        { id = "pluie",     nom = "Pluie",      icone = "cloud-rain",      nuages = 0.85, pluie = 0.6, brouillard = { 200, 8000, 0.6 },    eclairs = false },
        { id = "orage",     nom = "Orage",      icone = "cloud-lightning", nuages = 1,    pluie = 1,   brouillard = { 100, 5500, 0.7 },    eclairs = true },
        -- 1.4.0 (25/11) : neige. Jamais choisie par la météo automatique d'origine (on n'y entre que par le staff,
        -- l'événement de Noël ou lp_neige, qui remplace les chaînes en hiver) ; elle en ressort seule.
        -- 1.5.0 (01/12) : neige = 1 (flocons au lieu de gouttes, ciel laiteux, brouillard blanc), vent = force du vent.
        { id = "neige",     nom = "Neige",      icone = "cloud",           nuages = 0.75, pluie = 0.65, brouillard = { 120, 4200, 0.62 },  eclairs = false, neige = 1, vent = 0.5 },
        { id = "tempete",   nom = "Tempête de neige", court = "Tempête", icone = "cloud",     nuages = 0.95, pluie = 1,    brouillard = { 40, 1800, 0.82 },   eclairs = false, neige = 1, vent = 2.6 },
    },
    Eclairs = { 7, 22 },               -- secondes entre deux éclairs (orage)

    -- Nappes de brume autour du joueur (brouillard épais) : nombre de nappes selon la qualité choisie
    Nappes = { [0] = 0, [1] = 8, [2] = 16, [3] = 28 },

    -- Pluie (client) : gouttes par seconde à intensité 1 selon la qualité choisie par le joueur
    Qualite = { [0] = 0, [1] = 260, [2] = 520, [3] = 1000 },
    -- 1.5.0 : neige (client) — flocons fabriqués dans le pack « Liberty Paris - Neige » (lp_meteo/flocon1-4),
    -- repli sur une particule de base du jeu sans le pack.
    Neige = {
        Taux = { [0] = 0, [1] = 260, [2] = 560, [3] = 1000 },   -- flocons par seconde à intensité 1 (qualité 0-3)
        Rayon = 640,                -- autour du joueur
        Hauteur = 340,              -- apparition au-dessus des yeux
        Vitesse = { 62, 108 },      -- chute (u/s) : petits flocons lents, gros flocons plus rapides
        Vent = 34,                  -- u/s de vent par unité de « vent » du temps (tempête : × 2,6), avec rafales
        Balancement = 14,           -- u/s d'oscillation des flocons moyens et gros (qualité ≥ 2)
        Proches = { [0] = 0, [1] = 0, [2] = 10, [3] = 18 },     -- gros flocons flous tout près de la caméra (par s)
        Rideau = { [0] = 0, [1] = 4, [2] = 7, [3] = 12 },       -- voiles de neige au loin (par s)
        Poudrerie = { [0] = 0, [1] = 0, [2] = 40, [3] = 80 },  -- neige soufflée au ras du sol (tempête, par s)
        Givre = 0.22,               -- léger givre au bord de l'écran dehors pendant une tempête (0 = jamais)
        Echelle = 1.35,             -- taille des flocons (1 = textures à leur taille de base)
        MaxImage = 70,              -- flocons créés au plus par image
        Souffle = true,             -- buée de la respiration des joueurs proches quand il fait froid (neige, sol enneigé)
    },
    PluieRayon = 520,                  -- rayon autour du joueur où tombe la pluie
    PluieHauteur = 300,                -- hauteur d'apparition au-dessus des yeux

    -- Sons (le premier fichier présent est utilisé ; ajoutables dans un pack Workshop)
    Sons = {
        pluie   = { "libertyparis/meteo/pluie.wav", "ambient/weather/rumble_rain.wav", "ambient/weather/rumble_rain_nowind.wav", "ambient/water/water_flow_loop1.wav" },
        vent    = { "libertyparis/meteo/vent.wav", "ambient/wind/wind_rooftop1.wav", "ambient/wind/wind1.wav", "ambient/wind/windgust.wav" },
        tonnerre= { "libertyparis/meteo/tonnerre1.wav", "ambient/weather/thunder1.wav", "ambient/atmosphere/thunder1.wav", "ambient/atmosphere/thunder2.wav",
                    "ambient/weather/thunder2.wav", "ambient/atmosphere/thunder3.wav", "ambient/atmosphere/thunder4.wav" },
    },
}

-- index des temps par id
LPMeteo.TempsParId = {}
for i, t in ipairs(LPMeteo.Config.Temps) do t.n = i LPMeteo.TempsParId[t.id] = t end

