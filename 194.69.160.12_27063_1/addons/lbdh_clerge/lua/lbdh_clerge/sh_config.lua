-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/sh_config.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · configuration
    ---------------------------------------------------------------------------
    Le seul fichier à éditer pour régler l'addon. Partagé : le client lit les
    mêmes valeurs pour griser un bouton ou afficher une portée, mais le serveur
    reste seul juge de tout ce qui compte (droits, distances, délais, argent).
-----------------------------------------------------------------------------]]

LBDH_Clerge = LBDH_Clerge or {}

local C = {}
LBDH_Clerge.Config = C

--[[---------------------------------------------------------------------------
    GRADES ET DROITS
    ---------------------------------------------------------------------------
    Un job appartient au clergé s'il porte `clergy = true` dans jobs.lua ; son
    grade est `clergyRank` (1 par défaut). Aucun nom de job n'est codé en dur :
    renommer un job ne casse rien, en ajouter un (aumônier militaire…) se fait
    en posant ces deux champs.
-----------------------------------------------------------------------------]]

C.Rangs = {
    [1] = "Sacristain",
    [2] = "Prêtre",
    [3] = "Curé",
    [4] = "Évêque",
}

-- Grade minimal par action.
C.Droits = {
    cloche         = 1, -- sonner la cloche
    cierge         = 1, -- éteindre un cierge (l'allumer est ouvert à tous)
    encens         = 1, -- encensoir
    lecture        = 1, -- lire à voix haute (Bible, prières)
    benir          = 2, -- bénédiction
    onction        = 2, -- extrême-onction
    messe          = 2, -- célébrer / annoncer la messe
    registre       = 2, -- inscrire au registre paroissial
    tombe          = 2, -- graver une tombe
    registre_suppr = 3, -- rayer une ligne du registre
}

-- Jobs reconnus SANS le drapeau `clergy` (commande DarkRP -> grade). Filet pour
-- un job qu'on ne veut pas toucher dans jobs.lua. Vide par défaut.
C.JobsParCommande = {
    -- ["aumonier_us"] = 2,
}

-- Les superadmins passent tous les contrôles de grade (installation, tests).
-- Jamais les récompenses : un admin qui célèbre une messe ne touche rien.
C.SuperAdminsPassent = true

--[[---------------------------------------------------------------------------
    PAROISSE ET CALENDRIER
-----------------------------------------------------------------------------]]

-- Nom de l'église selon la carte : premier motif trouvé dans game.GetMap().
C.Paroisses = {
    { motif = "coutances", nom = "la cathédrale Notre-Dame de Coutances" },
    { motif = "carentan",  nom = "l'église Notre-Dame de Carentan" },
    { motif = "cavigny",   nom = "l'église de Cavigny" },
    { motif = "falaise",   nom = "l'église de Falaise" },
}
C.ParoisseParDefaut = "l'église du village"

-- Date RP : jour et mois réels, année figée (« le 12 septembre 1944 »).
C.AnneeRP = 1944

--[[---------------------------------------------------------------------------
    BÉNÉDICTION ET EXTRÊME-ONCTION
    ---------------------------------------------------------------------------
    La bénédiction réconforte, elle ne soigne pas une blessure : elle ne rend
    rien à un joueur qui saigne (seuil d'hémorragie de lbdh_blessures) et ne
    fait jamais franchir un seuil. C'est le rôle du médecin.
-----------------------------------------------------------------------------]]

C.Benediction = {
    Soin            = 1,    -- PV rendus à un fidèle en bonne santé
    Portee          = 110,  -- bénédiction ciblée
    Rayon           = 300,  -- bénédiction de zone
    DelaiCible      = 8,    -- secondes entre deux bénédictions ciblées (la formule dure 7,5 s)
    DelaiZone       = 30,   -- secondes entre deux bénédictions de zone
    DelaiParFidele  = 60,   -- un même fidèle ne reçoit des PV qu'une fois par minute
}

C.Onction = {
    Bonus  = 60,   -- secondes ajoutées au chrono d'agonie (0 = geste purement RP)
    Portee = 110,
    Delai  = 20,   -- secondes entre deux onctions pour un même prêtre
}

--[[---------------------------------------------------------------------------
    LECTURE À VOIX HAUTE (Bible, prières)
-----------------------------------------------------------------------------]]

C.Lecture = {
    Rayon     = 650,  -- les joueurs dans ce rayon voient le texte
    Delai     = 8,    -- secondes entre deux lectures
    MaxVersets = 6,
}

C.Bible = {
    -- Modèle Workshop « Bible Mod Compressed ». Sans lui, la bible reste
    -- utilisable : un livre de repli s'affiche à la place.
    Workshop      = "3014684206",
    VueModele     = "models/weapons/c_bible.mdl",
    MondeModele   = "models/weapons/w_bible.mdl",
    DemandesMax   = 8,   -- chapitres demandés au serveur par fenêtre de 4 s
    CacheLivres   = 12,  -- livres gardés en mémoire côté serveur
}

--[[---------------------------------------------------------------------------
    MESSE
-----------------------------------------------------------------------------]]

C.Messe = {
    Rayon              = 1600, -- autour du missel : l'assemblée
    DureeMin           = 300,  -- secondes minimum pour une messe « valable »
    Echantillon        = 15,   -- secondes entre deux relevés de présence
    PresenceMin        = 0.6,  -- part des relevés où le fidèle doit être là
    Recompense         = 40,   -- $ par fidèle présent jusqu'au bout
    PretreParFidele    = 15,   -- $ pour le célébrant, par fidèle récompensé
    PretreMax          = 150,
    DelaiFidele        = 2700, -- un fidèle n'est récompensé qu'une fois toutes les 45 min
    DelaiMissel        = 900,  -- repos du missel après une messe complète
    DelaiAnnonce       = 600,  -- entre deux annonces d'un même prêtre
    AnnonceMinutes     = 5,    -- « la messe sera célébrée dans 5 minutes »
    DistanceCloche     = 5000, -- la volée d'annonce part de la cloche la plus proche dans ce rayon
    ConsignerRegistre  = true, -- une ligne « Messe » au registre à chaque messe complète
}

--[[---------------------------------------------------------------------------
    CLOCHE
-----------------------------------------------------------------------------]]

C.Cloche = {
    Portee      = 140,   -- distance d'usage (touche E)
    Audible     = 16000, -- rayon d'envoi de la sonnerie aux clients
    OuverteATous = false,
    -- Repos entre deux sonneries d'une même cloche (secondes), par motif.
    Repos = { angelus = 240, messe = 120, glas = 180, tocsin = 60 },
}

--[[---------------------------------------------------------------------------
    CIERGES
-----------------------------------------------------------------------------]]

C.Cierge = {
    Combustion      = 1200, -- secondes avant qu'un cierge acheté ne s'éteigne (0 = jamais)
    RetraitApres    = 60,   -- secondes avant de retirer un cierge consumé
    LumiereDistance = 900,  -- au-delà, pas de lumière dynamique
    LumieresMax     = 8,    -- cierges éclairant en même temps (les plus proches)
}

--[[---------------------------------------------------------------------------
    REGISTRE PAROISSIAL
-----------------------------------------------------------------------------]]

C.Registre = {
    Max   = 500, -- lignes conservées (les plus anciennes partent)
    Envoi = 200, -- lignes envoyées à l'ouverture
    Types = {
        "Baptême", "Première communion", "Confirmation", "Mariage",
        "Obsèques", "Derniers sacrements", "Messe", "Autre",
    },
}

--[[---------------------------------------------------------------------------
    TOMBES
-----------------------------------------------------------------------------]]

C.Tombe = {
    Permanentes = true, -- une tombe gravée par le clergé reste sur la carte
    MaxParCarte = 40,   -- plafond des tombes permanentes par carte
    Distance    = 450,  -- distance d'affichage de l'inscription
    ConsignerRegistre = true, -- une ligne « Obsèques » à la première gravure
}

--[[---------------------------------------------------------------------------
    MODÈLES (premier modèle valide de chaque liste ; le dernier est toujours
    un modèle de base de HL2, présent chez tout le monde)
-----------------------------------------------------------------------------]]

C.Modeles = {
    cloche   = { "models/props_church/sme_bell01.mdl", "models/props_c17/light_industrialbell01_on.mdl" },
    -- registres de bureau de la campagne de Paris (LBDH PROPS PACK), pas le livre allemand
    registre = { "models/codww2/auto/par_office_binder_book_02.mdl", "models/codww2/auto/par_office_binder_book_01.mdl",
        "models/props_lab/binderblue.mdl" },
    missel   = { "models/codww2/auto/dun_belongings_book_03_opened.mdl", "models/props_lab/bindergreen.mdl" },
}

