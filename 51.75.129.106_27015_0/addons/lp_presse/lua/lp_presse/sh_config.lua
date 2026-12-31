-- oink.industries
-- lua source: addons/lp_presse/lua/lp_presse/sh_config.lua
-- lp_presse : réglages (partagés client + serveur). Le webhook Discord est dans sv_config.lua (serveur seulement).
LPPresse.Config = {
    Media = "Liberty Info",
    Metiers = { ["Journaliste"] = true },          -- noms exacts des métiers DarkRP (jobs.lua)
    AccesULX = "lp_presse_gerer",                  -- staff : retirer, bannir, sujets (superadmin par défaut)

    Armes = { Camera = "lp_presse_camera", Micro = "lp_presse_micro", Carte = "lp_presse_carte" },
    Modeles = {
        Camera = "models/lp_presse/camera.mdl",   CameraSecours = "models/dav0r/camera.mdl",
        Micro = "models/lp_presse/micro.mdl",     MicroSecours = "models/props_junk/PopCan01a.mdl",
    },

    -- Articles
    Categories = {
        { nom = "Faits divers", couleur = { 229, 72, 77 } },
        { nom = "Politique",    couleur = { 91, 141, 239 } },
        { nom = "Économie",     couleur = { 52, 199, 120 } },
        { nom = "Société",      couleur = { 255, 159, 10 } },
        { nom = "Sport",        couleur = { 175, 82, 222 } },
        { nom = "Culture",      couleur = { 100, 210, 255 } },
    },
    Article = { TitreMin = 8, TitreMax = 90, ChapoMax = 220, CorpsMin = 120, CorpsMax = 3000,
                Delai = 300,            -- s entre deux articles d'un même journaliste
                Liste = 30,             -- articles gardés dans la liste de l'appli
                RetraitAuteur = 1800 }, -- l'auteur peut retirer son article pendant 30 min

    -- Flash info : bandeau en haut de l'écran de tous les joueurs
    Flash = { Max = 140, Duree = 11, DelaiGlobal = 600, DelaiJournaliste = 900 },

    -- Direct
    Direct = {
        MaxDirects = 2,         -- directs en même temps sur le serveur
        MaxSpectateurs = 24,    -- par direct
        TitreMax = 60,
        RayonVoix = 360,        -- u : voix entendues autour de la caméra
        RayonMicro = 140,       -- u : voix entendues autour d'un micro tenu…
        PorteeMicro = 2000,     -- … si le micro est à moins de cette distance de la caméra
        Zooms = { 70, 45, 25 }, -- champ de vision de la caméra (clic droit)
        -- image chez le spectateur (client)
        Largeur = 640, Hauteur = 360, Images = 24,      -- images par seconde du direct
    },

    -- Sujets à couvrir
    Sujets = {
        Retard = 120,           -- s après le signalement à la police / aux pompiers (pas d'indic)
        Duree = 900,            -- s avant expiration
        Rayon = 900,            -- u : filmer en direct à moins de cette distance du lieu
        Temps = 45,             -- s de direct sur place pour toucher la prime
        Flou = { 150, 420 },    -- u : décalage du lieu annoncé
        Max = 8,
        ActivitesIllegales = true,   -- hook LP_ActiviteIllegale (courses, braquages…) : sujet 90 s après
        RetardIllegal = 90,
    },

    -- Paie (en plus du salaire DarkRP) — échelle 4 000 €/h
    Paie = {
        Sujet = 450,            -- par sujet couvert
        SujetIllegal = 300,
        Audience = 6,           -- par spectateur (autre que soi) et par minute de direct
        Lecture = 15,           -- par lecteur unique d'un article (hors auteur)
        PlafondHeure = 2800,    -- primes cumulées sur une heure glissante
    },

    -- Mots refusés dans les articles et flashs (minuscules, sans accents)
    MotsInterdits = { "nigg", "negro", "bougnoul", "youpin", "pd ", "tapette", "http://", "https://", "discord.gg" },
}

