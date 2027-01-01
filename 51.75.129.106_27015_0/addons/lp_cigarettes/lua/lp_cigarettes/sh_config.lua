-- oink.industries
-- lua source: addons/lp_cigarettes/lua/lp_cigarettes/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_cigarettes : configuration (partagée). Prix PROVISOIRE (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPCig.Classe = "lp_cigarettes"

LPCig.Config = {
    Paquet     = 20,        -- cigarettes dans un paquet neuf
    Max        = 40,        -- cigarettes au plus sur soi (deux paquets achetés à la suite)
    Prix       = 150,       -- supérette (lp_magasin), PROVISOIRE

    Duree      = 240,       -- s : une cigarette allumée se consume seule en 4 min…
    Bouffee    = 8,         -- … et chaque bouffée en retire 8 % (≈ 8 à 10 bouffées par cigarette)
    Toux       = 6,         -- 1 chance sur 6 de tousser après une bouffée

    OffrirDistance = 80,    -- clic droit : offrir une cigarette au joueur visé, à moins de 80 u (~1,5 m)
    OffrirDelai    = 2,     -- s entre deux cigarettes offertes

    -- fumée vue par les autres joueurs : petites volutes au bout de la cigarette, seulement à moins de
    -- DistanceFumee u et seulement quand la cigarette est dessinée (aucun calcul pour une cigarette hors de vue)
    DistanceFumee = 900,
}

-- Durées des animations du modèle (reprises de l'addon d'origine, en s)
LPCig.Temps = {
    sortir = 3.2,  sortirFin = 3.3,                         -- sortir une cigarette du paquet
    allume = 1.5,  allumerFin = 6,                          -- la cigarette prend feu à 1,5 s
    briquetOuvre = 0.7, briquetFlamme = 1.24, briquetEteint = 3.9, briquetFerme = 4.08,
    rabaisser = 4, souffle = 5, toux = 6, tirerFin = 6.8,   -- bouffée
}

-- États (NetworkVar « Etat ») et actions en cours (« Action »)
LPCig.PAQUET, LPCig.ETEINTE, LPCig.ALLUMEE = 0, 1, 2
LPCig.A_RIEN, LPCig.A_SORTIR, LPCig.A_ALLUMER, LPCig.A_TIRER = 0, 1, 2, 3

