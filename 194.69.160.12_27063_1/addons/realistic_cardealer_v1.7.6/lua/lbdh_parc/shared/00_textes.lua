-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/shared/00_textes.lua
--[[ LBDH : textes du parc automobile déclarés à la lib (Limule.Lang) : nom et description de l'addon, et les
     libellés que la lib affiche elle-même (permission, commande, réglages de limule_menu, Santé).
     Déclarés en français et en anglais : la lib les affiche dans la langue du joueur, et sans entrée anglaise un jeu
     en anglais verrait la clé. Les textes des écrans du parc restent dans leurs fichiers (client/), traduits par
     lbdh_langue d'après le texte français exact. Les libellés des réglages reprennent mot pour mot ceux de
     l'ancienne fenêtre « Réglages du concessionnaire ». ]]

Limule.Lang("lbdh_parc", "fr", {
    nom = "Parc automobile",
    desc = "Sortir, équiper et peindre les véhicules de ton poste.",
    perm = { gestion = "Gérer les parcs, leurs véhicules et leurs postes" },
    cmd = { gestion = "Ouvre la gestion du parc" },
    config = {
        nom = "Réglages du concessionnaire",
        enterVehicle = "Monter à bord à la sortie",
        enterVehicle_aide = "Le joueur prend le volant dès que son véhicule sort.",
        lockVehicle = "Verrouiller le véhicule à la sortie",
        lockVehicle_aide = "Le véhicule sorti est fermé à clé pour les autres joueurs.",
        cantExitModule = "Interdire de descendre en roulant",
        cantExitModule_aide = "Au-dessus de la vitesse réglée ci-dessous.",
        exitKMH = "Vitesse maximale pour descendre",
        distToReturn = "Distance pour rentrer un véhicule",
        cantReturnVehicleDestroyed = "Refuser de rentrer un véhicule détruit",
        cantReturnVehicleDestroyed_aide = "Un véhicule détruit reste sur place.",
        precacheModels = "Précharger les modèles à la connexion",
        precacheModels_aide = "Les modèles du catalogue sont chargés dès l'arrivée du joueur.",
    },
    sante = {
        catalogue = "Catalogue des véhicules chargé ({n} classes)",
        catalogue_vide = "Catalogue des véhicules vide",
        catalogue_fix = "Changer de carte : lbdh_cardealer_reinit relance le chargement du catalogue.",
        parcs = "{n} parc(s) posé(s) sur {base} en base pour cette carte",
        parcs_fix = "Changer de carte : lbdh_cardealer_reinit repose les PNJ manquants.",
        parcs_ok = "Parcs complets : plateformes, listes et postes en place",
        sans_plateforme = "Parc sans plateforme de sortie : {nom}",
        sans_liste = "Parc sans liste de véhicules : {nom}",
        poste = "Poste introuvable dans le parc {nom} : {poste}",
        postes_plus = "{n} postes introuvables en tout",
        mortes = "{n} véhicule(s) du parc absent(s) du serveur",
        gestion_fix = "À corriger dans la gestion du parc (!parc).",
    },
})

Limule.Lang("lbdh_parc", "en", {
    nom = "Motor pool",
    desc = "Take out, equip and paint the vehicles of your role.",
    perm = { gestion = "Manage motor pools, their vehicles and roles" },
    cmd = { gestion = "Opens motor pool management" },
    config = {
        nom = "Car dealer settings",
        enterVehicle = "Board the vehicle when taken out",
        enterVehicle_aide = "The player takes the wheel as soon as their vehicle comes out.",
        lockVehicle = "Lock the vehicle when taken out",
        lockVehicle_aide = "The vehicle taken out is locked for other players.",
        cantExitModule = "Forbid getting out while moving",
        cantExitModule_aide = "Above the speed set below.",
        exitKMH = "Maximum speed to get out",
        distToReturn = "Distance to return a vehicle",
        cantReturnVehicleDestroyed = "Refuse to return a destroyed vehicle",
        cantReturnVehicleDestroyed_aide = "A destroyed vehicle stays where it is.",
        precacheModels = "Preload models on connection",
        precacheModels_aide = "Catalogue models are loaded as soon as the player arrives.",
    },
    sante = {
        catalogue = "Vehicle catalogue loaded ({n} classes)",
        catalogue_vide = "Vehicle catalogue is empty",
        catalogue_fix = "Change map: lbdh_cardealer_reinit reloads the catalogue.",
        parcs = "{n} motor pool(s) placed out of {base} stored for this map",
        parcs_fix = "Change map: lbdh_cardealer_reinit places the missing NPCs again.",
        parcs_ok = "Motor pools complete: platforms, lists and roles in place",
        sans_plateforme = "Motor pool without exit platform: {nom}",
        sans_liste = "Motor pool without vehicle list: {nom}",
        poste = "Role not found in motor pool {nom}: {poste}",
        postes_plus = "{n} roles not found in total",
        mortes = "{n} motor pool vehicle(s) missing from the server",
        gestion_fix = "Fix it in motor pool management (!parc).",
    },
})

