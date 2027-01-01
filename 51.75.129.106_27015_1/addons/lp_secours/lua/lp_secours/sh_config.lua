-- oink.industries
-- lua source: addons/lp_secours/lua/lp_secours/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_secours : configuration (partagée). Montants PROVISOIRES (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPSecours.Config = {
    -- soignants : métiers de cette catégorie DarkRP (même matériel pour tous, décision du 27/10)
    CategorieSoignants = "Sapeurs-pompiers",

    -- coma (Advanced Medic Mod) : secondes avant de pouvoir réapparaître
    Coma = {
        SansSoignant = 30,       -- aucun pompier en service
        AvecSoignant = 300,      -- au moins un pompier en service : 5 min (29/12 ; 2 min avant), le temps qu'un témoin appelle le 18 et que les secours arrivent
        Stabilise = 360,         -- après stabilisation (bandage, défibrillateur…) : le temps du transport
        EnCellule = 5,           -- mort en cellule (lp_police) : pas de coma
        -- 1.2.0 (10/12) : réapparition en MAINTENANT une touche, plus au clic (un clic pour revenir sur la fenêtre
        -- du jeu faisait réapparaître pendant une réanimation). Touche = action du jeu : IN_RELOAD (« Recharger », R par
        -- défaut), IN_USE (E), IN_ATTACK2 (clic droit)… ; false = comportement d'origine (clic gauche / droit / saut).
        Touche = IN_RELOAD,
        Maintien = 1.5,          -- secondes à garder la touche enfoncée
    },

    -- réglages imposés à l'addon
    Medic = {
        Commande = "secours",            -- !secours : boutique des soignants (au lieu de !medic)
        PrixSoinParPV = 2,               -- PNJ hôpital : prix d'un point de vie
        PrixFracture = 150,              -- PNJ hôpital : par fracture
        DureeOperation = 15,
        DegatsMinFracture = 20,
        DegatsMinHemorragie = 20,
        SoignesAuChangementDeMetier = true,
    },

    -- boutique des soignants (!secours) : noms en français, prix en €. Chimie retirée (décision du 27/10).
    Boutique = {
        Entites = {
            firstaidkit_medicmod = { name = "Trousse de secours", price = 100, model = "models/medicmod/firstaidkit/firstaidkit.mdl", max = 1 },
            bloodbag_medicmod    = { name = "Poche de sang",                  price = 40,  model = "models/medicmod/bloodbag/bloodbag.mdl", max = 2 },
            drip_medicmod        = { name = "Pied à perfusion",               price = 120, model = "models/medicmod/medical_stand/medical_stand.mdl", max = 1 },
        },
        Armes = {
            bandage          = { name = "Bandage",              price = 20,  model = "models/medicmod/bandage/w_bandage.mdl" },
            syringe_antidote = { name = "Seringue d'antidote",  price = 50,  model = "models/medicmod/syringe/w_syringe.mdl" },
            syringe_morphine = { name = "Seringue de morphine", price = 150, model = "models/medicmod/syringe/w_syringe.mdl" },
            defibrillator    = { name = "Défibrillateur",       price = 200, model = "models/medicmod/defib/w_defib.mdl" },
        },
    },
    -- terminal médical de l'hôpital (tout le monde) : bandages seulement (1.0.4)
    Terminal = { Bandage = { nom = "Bandage", prix = 75 } },
    -- trousse de secours donnée à la prise de service : charges
    Trousse = { Bandage = 3, Antidote = 1, Morphine = 2 },

    -- seringue de poison : F4 des métiers illégaux (catégorie DarkRP « Illégal »)
    Poison = { CategorieMetiers = "Illégal", Prix = 2500 },

    -- témoins : un joueur (non pompier) qui VOIT un blessé est invité à composer le 18 (une fois par blessé)
    Temoins = { Actif = true, Distance = 1200, Intervalle = 3 },

    -- ambulances Glide (brancard). Positions calculées sur la boîte du véhicule ; à corriger ici si besoin
    -- (repère local du véhicule : x avant, y gauche, z haut) : bouton, brancard (dedans), arriere (sortie).
    Ambulances = {
        lp_gl_pompier_vsav = {},
        lp_gl_pompier_ar = {},
    },

    -- terminal de l'hôpital : interface 3D dessinée seulement à moins de cette distance
    DistanceTerminal = 500,

    -- 1.1.0 (29/10) : argent liquide perdu à la VRAIE mort (comme le sac de mort : pas pendant le coma, rien si réanimé).
    -- Un pourcentage tiré au hasard entre Min et Max tombe en liasse à l'endroit du corps. La banque n'est jamais touchée.
    ArgentMort = { Actif = true, Min = 20, Max = 50 },
}

