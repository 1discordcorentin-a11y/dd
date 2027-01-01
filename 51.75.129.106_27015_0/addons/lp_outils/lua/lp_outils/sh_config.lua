-- oink.industries
-- lua source: addons/lp_outils/lua/lp_outils/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_outils : configuration (partagé)
---------------------------------------------------------------------------]]
LPOutils.Config = {
    Taser = {
        Modele    = "models/libertyparis/outils/lp_taser.mdl",
        Portee    = 380,        -- unités (≈ 7,2 m, portée d'une cartouche réelle)
        Dispersion = 0.012,     -- imprécision du tir (radians)
        Duree     = 6,          -- secondes au sol (lp_reddition, état « tasé »)
        DelaiTir  = 1.2,
        Munition  = "lp_taser_cartouche",
        FilsDuree = 6,          -- secondes d'affichage des fils (s'ils ont touché)
        -- position : le point Ancre du modèle est posé sur la bouche du pistolet que la main tient (invisible),
        -- comme une arme ordinaire. Vue / Monde : petites corrections (lp_outils_reglage).
        -- x avant, y gauche, z haut ; angles en degrés.
        -- modèle : « Taser X26 Low Poly » de Mox (Sketchfab), CC BY 4.0, adapté (voir le pack de contenu)
        Ancre  = Vector(5.98, 0, 0.55),
        Bouche = Vector(5.98, 0, 0.55),        -- départ des dards : façade de la cartouche (repère du modèle)
        -- les attaches « muzzle » des pistolets sont tournées d'un quart de tour (roulis ±90) ;
        -- le X26 a une poignée plus courte qu'un pistolet : il descend un peu pour être dans le poing
        Vue   = { x = -1, y = 0, z = -2, tangage = 0, lacet = 0, roulis = -90 },
        Monde = { x = -1, y = 0, z = -1.5, tangage = 0, lacet = 0, roulis = -90 },
        ReserveAgents = true,   -- seuls les agents en service (lp_police) peuvent tirer
        ExclureStaff  = true,   -- un membre du staff en service (lp_moderation) n'est pas touché
        Sons = {
            Tir = "libertyparis/outils/taser_tir.wav",
            Arc = "libertyparis/outils/taser_arc.wav",
            ArcCourt = "libertyparis/outils/taser_arc_court.wav",
            Vide = "libertyparis/outils/taser_vide.wav",
            Recharge = "libertyparis/outils/taser_recharge.wav",
        },
    },
    Megaphone = {
        Modele   = "models/libertyparis/outils/lp_megaphone.mdl",
        Facteur  = 3,           -- la voix porte N fois plus loin que la portée normale (DarkRP voiceDistance)
        PorteeBase = 550,       -- si DarkRP ne donne pas sa portée de voix
        DelaiSirene = 10,
        Ancre = Vector(6.0, 0, 0.9),
        Vue   = { x = 0, y = 0, z = 0, tangage = 0, lacet = 0, roulis = -90 },   -- l'attache du pistolet de vue est tournée d'un quart de tour
        Monde = { x = 0, y = 0, z = 0, tangage = 0, lacet = 0, roulis = -90 },
        Sons = {
            On = "libertyparis/outils/megaphone_on.wav",
            Off = "libertyparis/outils/megaphone_off.wav",
            Sirene = "libertyparis/outils/megaphone_sirene.wav",
        },
    },
}

