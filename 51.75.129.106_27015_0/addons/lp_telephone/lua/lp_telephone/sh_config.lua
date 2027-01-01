-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_telephone : réglages (partagés)
---------------------------------------------------------------------------]]
LPTel.Config = {
    Modele = "models/libertyparis/telephone/lp_telephone.mdl",

    -- Touche pour sortir / ranger le téléphone (chaque joueur peut la changer : lp_tel_touche <touche>)
    ToucheDefaut = "UPARROW",

    -- Numéros : préfixe + 8 chiffres, jamais réattribués
    Prefixes = { "06", "07" },

    MaxPortes   = 3,      -- téléphones qu'on peut avoir sur soi (ramassés compris)
    MaxContacts = 100,
    MaxMessage  = 300,    -- octets par message
    MaxNom      = 32,     -- octets par nom de contact
    PageMessages = 40,    -- messages chargés à l'ouverture d'une conversation
    MaxConversations = 30,

    Conservation = 30,    -- jours : messages, puis données des téléphones inactifs (rachat)

    -- Au sol
    SolRetour = 1800,          -- secondes avant de revenir à son propriétaire
    SolEtiquetteNom = true,    -- étiquette « Téléphone de <propriétaire> » (décision du 17/10)
    SolDistance = 180,         -- distance d'affichage de l'étiquette

    -- Code de verrouillage
    CodeEssais  = 5,
    CodeBlocage = 300,         -- secondes de blocage après les essais ratés

    -- Délais anti-abus (secondes), vérifiés par le serveur
    Delais = {
        Global = 0.08,   -- entre deux actions quelconques
        Lecture = 0.25,  -- listes, conversations
        Ecriture = 0.5,  -- contacts, réglages
        Envoi = 1,       -- un message
        EnvoiParMinute = 20,
        Sortir = 0.4,
        Poser = 2,
        Code = 1,
    },

    -- Fonds d'écran (interface + écran visible en main par les autres)
    Fonds = {
        { nom = "Toits de Paris", couleur = { 27, 42, 66 } },
        { nom = "Nuit",           couleur = { 20, 20, 28 } },
        { nom = "Aube",           couleur = { 59, 46, 62 } },
        { nom = "Seine",          couleur = { 29, 58, 58 } },
    },
    -- Coques : même ordre que les skins du modèle
    Coques = {
        { nom = "Bleu nuit", couleur = { 28, 39, 64 } },
        { nom = "Noir",      couleur = { 27, 28, 31 } },
        { nom = "Blanc",     couleur = { 232, 230, 225 } },
        { nom = "Bordeaux",  couleur = { 90, 28, 40 } },
        { nom = "Or",        couleur = { 216, 199, 154 } },
        { nom = "Sauge",     couleur = { 125, 143, 127 } },
        { nom = "Titane",    couleur = { 138, 138, 134 } },
    },

    Sons = {
        Notif    = "libertyparis/telephone/notif.wav",     -- message reçu (entendu autour)
        Vibreur  = "libertyparis/telephone/vibreur.wav",
        Toucher  = "libertyparis/telephone/toucher.wav",   -- interface (pour soi seulement)
        Ouvrir   = "libertyparis/telephone/ouvrir.wav",
        Fermer   = "libertyparis/telephone/fermer.wav",
        Verrou   = "libertyparis/telephone/verrou.wav",
        Deverrou = "libertyparis/telephone/deverrou.wav",
        Envoi    = "libertyparis/telephone/envoi.wav",
        Sonnerie  = "libertyparis/telephone/sonnerie.wav",  -- sonnerie classique, audible à proximité
        Tonalite  = "libertyparis/telephone/tonalite.wav",  -- l'appelant attend (pour lui seulement)
        Occupe    = "libertyparis/telephone/occupe.wav",
        Raccroche = "libertyparis/telephone/raccroche.wav",
    },

    -- Les identifiants sont enregistrés avec le téléphone. 0 désigne Sons.Sonnerie.
    Sonneries = {
        { nom = "Clochette", son = "buttons/bell1.wav" },
        { nom = "Bip numérique", son = "buttons/blip2.wav" },
        { nom = "Signal rétro", son = "buttons/button9.wav" },
        { nom = "Carillon", son = "libertyparis/telephone/sonneries/carillon.wav", incluse = true },
        { nom = "Cascade", son = "libertyparis/telephone/sonneries/cascade.wav", incluse = true },
        { nom = "Bip rétro", son = "libertyparis/telephone/sonneries/bip_retro.wav", incluse = true },
        { nom = "Double carillon", son = "libertyparis/telephone/sonneries/double_carillon.wav", incluse = true },
        { nom = "Mélodie", son = "libertyparis/telephone/sonneries/melodie.wav", incluse = true },
        { nom = "Double sonnerie", son = "libertyparis/telephone/sonneries/double_sonnerie.wav", incluse = true },
        { nom = "Bip ancien", son = "libertyparis/telephone/sonneries/bip_ancien.wav", incluse = true },
    },

    -- Appels (gratuits, décision du 19/10)
    Appels = {
        Sonnerie = 30,            -- secondes de sonnerie avant « appel manqué »
        Repetition = 3.5,         -- laisse la sonnerie la plus longue (3,372 s) se terminer
        ParMinute = 8,            -- appels lancés au plus par minute et par joueur
        HautParleur = 220,        -- distance (unités) à laquelle on entend le correspondant en haut-parleur
        Historique = 50,          -- appels récents affichés
    },

    -- Urgences 17 / 18 / 16 (dépannage) : message + position, suivi en direct, réponse des services en service
    Urgences = {
        DelaiPosition = 30, -- secondes entre deux demandes pour le même appelant
        Services = {
            -- ordre = numéro réseau (1, 2)
            { id = "police", demandePosition = true, numero = "17", nom = "Police", service = "Police nationale", couleur = { 229, 72, 77 },
              icone = "shield", puces = { "Agression", "Vol", "Rixe", "Accident", "Coups de feu", "Autre" } },
            { id = "pompiers", demandePosition = true, numero = "18", nom = "Pompiers", service = "Sapeurs-pompiers", couleur = { 224, 128, 44 },
              icone = "siren", puces = { "Incendie", "Blessé", "Accident", "Malaise", "Autre" },
              categories = { "Sapeurs-pompiers" } }, -- catégories de métiers DarkRP qui reçoivent les appels 18
            -- 1.5.0 (23/10) : dépanneurs (lp_depannage) ; intervenant / repondre : textes propres au service
            { id = "depannage", numero = "16", nom = "Dépannage", service = "Dépannage Liberty", couleur = { 235, 160, 60 },
              icone = "settings", puces = { "Panne", "Accident", "Crevaison", "Panne sèche", "Autre" },
              categories = { "Dépannage" }, intervenant = "dépanneur", repondre = "Répondre au dépanneur…" },
        },
        MaxTexte = 300,
        EntreDeux = 30,          -- secondes entre deux nouveaux signalements d'un même joueur
        SurPlace = 400,          -- unités : l'intervenant est « sur place » à cette distance
        Expiration = 1800,       -- secondes sans activité avant clôture automatique « sans suite »
        MaxMessages = 40,        -- messages par signalement
        Recents = 5,             -- signalements clos gardés par téléphone pour « Mes signalements »
    },

    -- Annonces : visibles par toute la ville (décision du 19/10 : 50 €, anonyme possible et plus chère)
    Annonces = {
        Prix = 50,
        PrixAnonyme = 150,       -- le staff voit toujours l'auteur (journal + base)
        Duree = 86400,           -- secondes d'affichage (24 h)
        Max = 40,                -- annonces affichées
        MaxTexte = 200,
        EntreDeux = 300,         -- secondes entre deux annonces d'un même joueur
        Chat = true,             -- chaque annonce publiée s'affiche aussi dans le chat de tous (comme une pub)
        CouleurAnonyme = { 235, 72, 72 },   -- texte d'une annonce anonyme dans le chat
        Categories = {
            { nom = "Commerce",  fond = { 74, 58, 34 },  texte = { 235, 196, 138 } },
            { nom = "Emploi",    fond = { 31, 58, 44 },  texte = { 143, 214, 168 } },
            { nom = "Vente",     fond = { 34, 56, 95 },  texte = { 169, 194, 246 } },
            { nom = "Événement", fond = { 58, 42, 79 },  texte = { 201, 174, 242 } },
            { nom = "Autre",     fond = { 42, 50, 69 },  texte = { 201, 209, 222 } },
        },
    },

    -- GPS : lieux placés par le staff en jeu (lp_tel_gps_ajouter), un fichier par carte
    GPS = {
        Categories = {
            { id = "public",   nom = "Services publics", icone = "shield",   couleur = { 91, 141, 239 } },
            { id = "sante",    nom = "Santé et secours", icone = "plus",     couleur = { 229, 72, 77 } },
            { id = "commerce", nom = "Commerces",        icone = "wallet",   couleur = { 235, 196, 138 } },
            { id = "garage",   nom = "Garages et auto",  icone = "settings", couleur = { 160, 170, 190 } },
            { id = "banque",   nom = "Banques",          icone = "bank",     couleur = { 18, 150, 132 } },
            { id = "loisir",   nom = "Loisirs",          icone = "etoile",   couleur = { 201, 174, 242 } },
            { id = "autre",    nom = "Autres",           icone = "map",      couleur = { 120, 130, 150 } },
        },
        Arrivee = 200,           -- unités : destination atteinte
        Permission = "lp_telephone_gerer", -- permission ULX pour placer les lieux (sinon superadmin)
    },

    -- Partage de numéro avec la personne en face
    Partage = {
        Distance = 120,                       -- partage de numéro : personne visée à moins de 2 m
        CouleurPosition = { 255, 99, 71 },    -- pastille des positions partagées en message (distincte du GPS)
    },

    -- Téléphone tenu devant soi, main droite (réglable en jeu : lp_tel_main_editeur, superadmin)
    -- Pos : x = devant le torse, y = vers la droite, z = hauteur par rapport aux épaules
    -- Ang : p = inclinaison vers le visage, y = rotation, r = roulis
    Main = {
        Os = "ValveBiped.Bip01_R_Hand",
        Pos = Vector(13, -1.5, -13),
        Ang = Angle(0, -90, 0),  -- -90 : le compilateur de modèles tourne le téléphone d'un quart de tour
        Echelle = 1,
        -- poignet par rapport au téléphone : x = vers le haut du téléphone, y = vers son bord droit, z = derrière l'écran
        Main = Vector(-0.6, 3.1, 2.0),
        -- à l'oreille pendant un appel : Pos par rapport à la tête (x = devant, y = vers la droite, z = hauteur),
        -- Incl = le haut du téléphone penche vers l'arrière de la tête (degrés)
        Oreille = { Pos = Vector(0.8, 3.4, -1.2), Incl = 30 },
    },
    DistanceMain = 1500,  -- au-delà, le téléphone en main n'est plus dessiné

    Operateur = "LP Mobile",
}

