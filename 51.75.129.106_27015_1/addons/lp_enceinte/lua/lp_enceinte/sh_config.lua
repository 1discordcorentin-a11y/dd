-- oink.industries
-- lua source: addons/lp_enceinte/lua/lp_enceinte/sh_config.lua
-- lp_enceinte 2 : réglages (partagés). S'appuie sur « 3D Stream Radio » (Grocel, Workshop 246756300), non modifié.
LPEnceinte.Config = {
    Achat = "lp_enceinte_achat",            -- entité vendue au F4 (remplacée à l'achat par un radio 3D Stream Radio)
    Arme = "lp_enceinte_main",              -- enceinte tenue en main
    Modele = "models/sligwolf/grocel/radio/ghettoblaster.mdl",   -- ghetto blaster fourni par 3D Stream Radio

    -- Son (géré par 3D Stream Radio : vrai son 3D, baisse avec la distance, plus bas derrière les murs)
    Portee = 1100,          -- u (≈ 28 m) : rayon du son de l'enceinte
    VolumeDefaut = 70,      -- %
    VolumeMax = 100,        -- %

    -- Limites (performances)
    MaxServeur = 20,        -- enceintes de joueurs en même temps sur le serveur
    Delai = 3,              -- secondes entre deux changements de musique par joueur

    -- Liens que les joueurs peuvent coller : sites autorisés (le nom de domaine ou ses sous-domaines).
    -- 3D Stream Radio n'accepte que les liens en liste blanche ; cette liste s'y ajoute. YouTube n'est pas lisible.
    Domaines = {
        "icecast.radiofrance.fr",           -- webradios Radio France
        "dropbox.com", "dropboxusercontent.com",   -- fichiers MP3 partagés depuis Dropbox
        "catbox.moe",                       -- hébergeur de fichiers audio
        "cdn.discordapp.com",               -- fichiers audio envoyés sur Discord (liens temporaires)
    },

    -- Webradios proposées en un clic (MP3 direct)
    Radios = {
        { nom = "FIP", url = "https://icecast.radiofrance.fr/fip-midfi.mp3" },
        { nom = "FIP Rock", url = "https://icecast.radiofrance.fr/fiprock-midfi.mp3" },
        { nom = "FIP Électro", url = "https://icecast.radiofrance.fr/fipelectro-midfi.mp3" },
        { nom = "FIP Hip-Hop", url = "https://icecast.radiofrance.fr/fiphiphop-midfi.mp3" },
        { nom = "FIP Groove", url = "https://icecast.radiofrance.fr/fipgroove-midfi.mp3" },
        { nom = "Mouv'", url = "https://icecast.radiofrance.fr/mouv-midfi.mp3" },
        { nom = "France Inter", url = "https://icecast.radiofrance.fr/franceinter-midfi.mp3" },
    },

    -- Police (DarkRP ply:isCP()) : couper la musique ou saisir une enceinte posée
    Police = true,
    -- Outil « streamradio » et radios du menu de spawn réservés au staff (sinon chacun pose des radios à l'infini)
    OutilStaff = true,
    AccesULX = "lp_enceinte",
}

