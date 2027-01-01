-- oink.industries
-- lua source: addons/lp_tueur_serie/lua/lp_tueur_serie/sh_config.lua
-- lp_tueur_serie — réglages. SERVEUR + CLIENT (le client lit la langue, les prix et le nom du métier).
-- Tout se règle ici : ne rien changer dans l'addon « dex » lui-même (une mise à jour de « dex » effacerait la modification).

LPSerie.Config = {
    -- Nom EXACT du métier dans jobs.lua (c'est ce nom qui donne accès à la seringue et à la boutique).
    Metier = "Tueur en série",

    -- Dossier du module de « dex » qui crée son propre métier « Serial Killer » (en anglais, catégorie « Criminals »).
    -- Il est coupé : notre métier vient de jobs.lua.
    ModuleMetierDex = "rcd_job_module",

    Langue = "fr",

    -- Durées, en secondes.
    SedationMin = 120,     -- temps minimum pendant lequel une victime piquée reste endormie
    SedationMax = 180,     -- temps maximum
    Table       = 180,     -- temps maximum sur la table avant le réveil automatique
    Sac         = 100,     -- durée de vie du sac de restes posé au sol

    -- Prix de la boutique du téléphone (classe de l'objet = prix en euros, 65 000 au maximum).
    Prix = {
        dex_bed           = 2000,   -- table
        dex_box           = 1000,   -- boîte à trophées
        dex_syringe       = 750,    -- seringue (une seule utilisation)
        dex_butcher_knife = 1500,   -- couteau de boucher
    },

    -- Nombre maximum d'objets posés en même temps par tueur.
    Limites = { dex_bed = 1, dex_box = 1 },

    -- Délai entre deux piqûres réussies d'un même tueur, en secondes.
    -- Garder au moins SedationMax + Table : en dessous, une minuterie de « dex » peut libérer la table
    -- alors qu'une nouvelle victime vient d'y être posée (la valeur est relevée toute seule si besoin).
    Delai = 420,

    -- Temps pendant lequel une personne déjà enlevée ne peut pas être piquée de nouveau, en secondes.
    DelaiVictime = 1800,

    -- Nombre minimum de policiers en service pour pouvoir piquer (0 = pas de minimum).
    PoliceMin = 0,

    -- Personnes qu'on ne peut pas piquer.
    Proteger = {
        StaffEnService = true,   -- métier « Staff en service » de lp_moderation
        AFK            = true,   -- joueurs AFK
        SansPersonnage = true,   -- joueurs qui n'ont pas encore choisi leur personnage
        Menottes       = true,   -- personnes menottées ou attachées
        Arretes        = true,   -- personnes en cellule
        EnVehicule     = true,   -- personnes assises dans un véhicule
        Police         = false,  -- true = les forces de l'ordre ne peuvent pas être piquées
    },
    -- Métiers jamais visables (nom exact du métier).
    MetiersProteges = {
        ["Enfant"] = true,
        ["Staff en service"] = true,
    },

    -- Ce qu'une victime bâillonnée peut encore écrire dans le chat (début du message, en minuscules).
    ChatAutorise = { "!ticket", "/ticket", "@" },

    -- Prévenir la victime dans le chat au moment de la piqûre (ce qui lui arrive, et la commande pour joindre le staff).
    MessageVictime = true,

    -- Arme « mains vides » du serveur (prise en main quand on ouvre la boîte à trophées).
    MainsVides = "lp_mains",
    -- « dex » donne l'arme weapon_fists (les poings de Garry's Mod, qui font des dégâts) à chaque victime piquée :
    -- true = on la lui retire aussitôt si elle ne l'avait pas avant.
    RetirerPoings = true,

    -- Santé mentale du tueur (elle baisse avec le temps, effets à l'écran sous le seuil critique).
    SanteMentale = {
        Actif = true,
        RendueParMeurtre = true,   -- un meurtre sur la table remet la santé mentale au maximum
    },

    -- « dex » prépare chaque entité créée sur le serveur (props, véhicules, objets…) pour le découpage.
    -- true = seuls les corps posés sur une table le sont. Le découpage se comporte de la même façon.
    LimiterDecoupage = true,

    -- Enregistrer piqûres, poses sur la table, libérations et meurtres dans les logs de lp_moderation.
    Journal = true,

    -- Textes français remplacés (clé de dex/dex_lang.lua = nouveau texte).
    Textes = {
        table_print_name   = "Table d'opération",
        placer_print_name  = "Téléphone du tueur",
        warning_line1      = "ATTENTION : UNE FOIS POSÉE, LA TABLE NE PEUT PLUS ÊTRE DÉPLACÉE !",
    },
}

