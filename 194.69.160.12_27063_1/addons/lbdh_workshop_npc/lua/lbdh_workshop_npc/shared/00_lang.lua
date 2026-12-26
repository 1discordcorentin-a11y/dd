-- oink.industries
-- lua source: addons/lbdh_workshop_npc/lua/lbdh_workshop_npc/shared/00_lang.lua
--[[ PNJ d'accueil : textes (clés « lbdh_workshop_npc.* »). En shared : le menu de la lib traduit chez le joueur,
     un Limule.Lang placé dans server/ ne lui arriverait pas.

     Les textes vus par les joueurs (pnj.*, discord.*, avis.*) sont ceux d'avant, au mot près, et leur anglais est
     celui de lbdh_langue. Ils sont lus par LBDH_PNJ.T (shared/10_config.lua), dans la langue choisie par le joueur
     pour LBDH (convar lbdh_langue), pas dans celle de son jeu. ]]

Limule.Lang("lbdh_workshop_npc", "fr", {
    nom = "PNJ d'accueil",
    desc = "Collection Workshop, Discord, règlement et spécialités : l'étiquette au-dessus de chaque PNJ et ce qu'il ouvre.",

    pnj = {
        workshop = { titre = "Collection Workshop", action = "[E] Accéder" },
        discord = { titre = "Discord LBDH", action = "[E] Rejoindre" },
        reglement = { titre = "Règlement", action = "[E] Consulter" },
        specialites = { titre = "Spécialités", action = "[E] Consulter" },
    },

    discord = {
        titre = "Discord LBDH",
        aide = "Page blanche ? Copie le lien dans ton navigateur.",
        lien = "Lien d'invitation :",
        copier = "Copier le lien",
        copie = "Copié !",
        ouvrir = "Ouvrir dans l'overlay",
    },

    avis = {
        spec_absent = "[Spécialités] Le système de spécialités n'est pas disponible.",
    },

    cmd = {
        discord = "Affiche le lien d'invitation Discord, à copier",
    },

    perm = {
        config = "Modifier les liens et les réglages des PNJ d'accueil",
    },

    cfg = {
        cat_liens = "Liens",
        cat_usage = "Utilisation",
        cat_etiquette = "Étiquette",
        lien_workshop = "Collection Workshop (lien)",
        lien_workshop_desc = "Adresse ouverte par le PNJ « Collection Workshop ».",
        lien_discord = "Discord (lien d'invitation)",
        lien_discord_desc = "Adresse ouverte par le PNJ « Discord LBDH » et montrée dans la fenêtre du lien à copier. Une adresse discord.com/invite s'affiche mieux qu'une adresse discord.gg.",
        lien_reglement = "Règlement (lien)",
        lien_reglement_desc = "Adresse ouverte par le PNJ « Règlement ».",
        delai = "Délai entre deux appuis (s)",
        delai_desc = "Par joueur, pour les quatre PNJ.",
        portee = "Portée d'utilisation (unités)",
        portee_desc = "Le joueur doit être à moins de cette distance du PNJ pour l'utiliser.",
        dist_pleine = "Étiquette pleine jusqu'à (unités)",
        dist_pleine_desc = "Plus loin, l'étiquette s'efface peu à peu.",
        dist_max = "Étiquette visible jusqu'à (unités)",
        dist_max_desc = "Au-delà, l'étiquette n'est plus dessinée.",
    },

    error = {
        url = "L'adresse doit commencer par https://",
        dist = "Doit être plus grande que la distance de l'étiquette pleine",
    },

    doctor = {
        liens_ok = "Liens des PNJ d'accueil valides",
        lien_invalide = "Lien du PNJ « {pnj} » invalide",
        lien_fix = "Menu LimuleLib > PNJ d'accueil > Configuration : une adresse qui commence par https://",
        poses = "PNJ d'accueil posés sur la carte : {n}",
        spec_absent = "PNJ « Spécialités » posé sans l'addon lbdh_specialites",
        spec_absent_detail = "{n} sur la carte : l'appui sur E répond que le système n'est pas disponible.",
        spec_absent_fix = "Installer lbdh_specialites, ou retirer ce PNJ.",
    },
})

Limule.Lang("lbdh_workshop_npc", "en", {
    nom = "Welcome NPCs",
    desc = "Workshop collection, Discord, rules and specialties: the label above each NPC and what it opens.",

    pnj = {
        workshop = { titre = "Workshop collection", action = "[E] Access" },
        discord = { titre = "Discord LBDH", action = "[E] Join" },
        reglement = { titre = "Rules", action = "[E] View" },
        specialites = { titre = "Specialties", action = "[E] View" },
    },

    discord = {
        titre = "Discord LBDH",
        aide = "Blank page? Copy the link into your browser.",
        lien = "Invitation link:",
        copier = "Copy the link",
        copie = "Copied!",
        ouvrir = "Open in the overlay",
    },

    avis = {
        spec_absent = "[Specialties] The specialty system is not available.",
    },

    cmd = {
        discord = "Shows the Discord invitation link, to copy",
    },

    perm = {
        config = "Edit the links and settings of the welcome NPCs",
    },

    cfg = {
        cat_liens = "Links",
        cat_usage = "Use",
        cat_etiquette = "Label",
        lien_workshop = "Workshop collection (link)",
        lien_workshop_desc = "Address opened by the \"Workshop collection\" NPC.",
        lien_discord = "Discord (invitation link)",
        lien_discord_desc = "Address opened by the \"Discord LBDH\" NPC and shown in the window with the link to copy. A discord.com/invite address displays better than a discord.gg one.",
        lien_reglement = "Rules (link)",
        lien_reglement_desc = "Address opened by the \"Rules\" NPC.",
        delai = "Delay between two presses (s)",
        delai_desc = "Per player, for the four NPCs.",
        portee = "Use range (units)",
        portee_desc = "The player must be closer than this distance to use the NPC.",
        dist_pleine = "Label fully visible up to (units)",
        dist_pleine_desc = "Farther away, the label fades little by little.",
        dist_max = "Label visible up to (units)",
        dist_max_desc = "Beyond this distance, the label is no longer drawn.",
    },

    error = {
        url = "The address must start with https://",
        dist = "Must be greater than the fully visible distance",
    },

    doctor = {
        liens_ok = "Welcome NPC links are valid",
        lien_invalide = "Invalid link for the \"{pnj}\" NPC",
        lien_fix = "LimuleLib menu > Welcome NPCs > Configuration: an address that starts with https://",
        poses = "Welcome NPCs placed on the map: {n}",
        spec_absent = "\"Specialties\" NPC placed without the lbdh_specialites addon",
        spec_absent_detail = "{n} on the map: pressing E answers that the system is not available.",
        spec_absent_fix = "Install lbdh_specialites, or remove this NPC.",
    },
})

