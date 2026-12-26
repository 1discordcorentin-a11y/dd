-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/lbdh_menu_c/cl_config.lua
--[[ Menu C : configuration. Toutes les adresses sont ici. ]]

local URL = {
    DiscordLBDH  = "https://discord.gg/cdVQXRgfG2",
    DiscordAide  = "https://discord.gg/AjRfhTUDEX",
    DiscordALL   = "https://discord.gg/5YVDvFSHJs",
    DiscordUS    = "https://discord.gg/DthpqVwnkf",
    -- Même adresse que le PNJ lbdh_workshop_npc/lua/entities/lbdh_reglement_npc/cl_init.lua
    Reglement    = "https://docs.google.com/document/d/1hDsvGtCaJf7BfEkOjXFGk7kxmhYSXqTWygHtqaWUAf0/edit?usp=sharing",
    Collection   = "https://steamcommunity.com/sharedfiles/filedetails/?id=3744631576",
    Boutique     = "https://la-bataille-des-haies.tebex.io",
}

local M = LBDH_MenuC

M.Config = {
    URL = URL,

    -- Colonne de liens à droite (icônes rondes, bulle au survol). camp = "US" / "ALL" : visible pour ce camp,
    -- le staff et les joueurs sans camp. badge : petite marque sur l'icône. image : logo rond en couleur
    -- (materials/lbdh_menu_c/liens/, envoyé par le serveur) ; sans elle, l'icône ico.
    -- groupe : un filet sépare deux groupes voisins dans la colonne (Discord, puis le reste).
    Liens = {
        { groupe = "discord", id = "discord",    titre = "Discord LBDH",          sous = "Annonces, salons des camps",     url = URL.DiscordLBDH, ico = "discord-logo", image = "lbdh_menu_c/liens/aide.png" },  -- logo noir (choix du 09/11)
        { groupe = "discord", id = "aide",       titre = "Discord Centre d'aide", sous = "Tickets, entraide",              url = URL.DiscordAide, ico = "question",     image = "lbdh_menu_c/liens/lbdh.png" },  -- logo blanc
        -- Les deux Discord de camp sont visibles pour tout le monde, quel que soit le camp (choix du 09/11).
        { groupe = "discord", id = "all",        titre = "Discord allemand",      sous = "Salons du camp allemand",        url = URL.DiscordALL,  ico = "discord-logo", image = "lbdh_menu_c/liens/all.png", badge = "ALL" },
        { groupe = "discord", id = "us",         titre = "Discord US",            sous = "Salons du camp US",              url = URL.DiscordUS,   ico = "discord-logo", image = "lbdh_menu_c/liens/us.png",  badge = "US" },
        -- fond / teinte / style : rond de couleur et icône assortie (or LBDH ; boutique : chariot crème sur vert armée).
        -- style : regular, bold ou fill (défaut fill).
        -- Steam : logo officiel rond (bleu nuit dégradé, piston blanc, refait le 22/11) ; tant que le PNG n'est pas
        -- arrivé chez le joueur, rond blanc et logo foncé (fond / teinte).
        { groupe = "site", id = "reglement",  titre = "Règlement",             sous = "Le document officiel",           url = URL.Reglement,   ico = "scales",               fond = Color(210, 160, 50),  teinte = Color(42, 31, 5) },
        { groupe = "site", id = "collection", titre = "Collection Workshop",   sous = "Le contenu à installer",         url = URL.Collection,  ico = "steam-logo",           fond = Color(245, 246, 247), teinte = Color(23, 26, 33), image = "lbdh_menu_c/liens/steam.png" },
        { groupe = "site", id = "boutique",   titre = "Boutique",              sous = "la-bataille-des-haies.tebex.io", url = URL.Boutique,    ico = "shopping-cart-simple", fond = Color(75, 93, 42),    teinte = Color(236, 230, 206), style = "bold" },
    },

    -- Mesures (px à 1080p, passées par Limule.UI.S)
    Marge = 32,          -- bord de l'écran
    Tuile = { w = 88, h = 64, gap = 4 },  -- 88 : « Spécialités » tient en entier dans la police de 13
    Bord = 6,            -- marge intérieure des blocs (barre des tuiles, colonne de liens, panneau)
    LargeurVolet = 232,  -- volet « Réglages »
    LargeurPanneau = 360,
    Rond = 40,           -- icône de lien
    EcartRonds = 6,
}

