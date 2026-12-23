-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/sh_config.lua








KavenCapital.Config = {




    CreerMetier = true,
    Metier = {
        nom = "Entrepreneur",
        commande = "entrepreneur",
        couleur = Color(34, 201, 190),
        modeles = {
            "models/player/gman_high.mdl",
            "models/player/breen.mdl",
            "models/player/mossman.mdl",
        },
        max = 6,
        salaire = 0,
        categorie = "Citizens",
        description = [[Tu rachètes des affaires en ville et tu les fais tourner depuis ta tablette.

Trois affaires au plus : un café pour commencer, un palace si tu tiens la distance.
Sans marchandise, rien ne se vend : tu vas la chercher au dépôt, et on peut te la voler en route.

Pas de salaire. Tout ce que tu gagnes, c'est toi qui l'as construit.]],
    },


    Places = 3,
    Multiplicateur = 1.0,
    MultiplicateurPrix = 1.0,




    Impots = 0,
    ImpotsCalibrage = 0.10,



    BonusNiveau = 0.15,
    StockNiveau = 10,
    StockBase = 60,
    StockInitial = 0.5,



    CoutNiveaux = { 0.2, 0.4, 0.6, 0.8 },
    CoutSpeciale = 0.6,
    RachatBanque = 0.70,
    CommissionVente = 0.05,
    AnnoncePrix = { 0.5, 3.0 },
    BornesEffets = { 0.4, 1.6 },



    BonusVIP = 0.20,
    ModuleVIP = "farm",


    Tick = 60,
    PauseAFK = 600,
    Historique = 72,


    Dossiers = {
        MTTH = 8,
        MaxEnAttente = 2,
        EcartMin = 150,
        Premier = 4,



        MenaceBase = 0.12,
        MenaceMax = 0.30,
    },


    Missions = {
        VolPossible = true,

        AnnonceConvois = true,
        PartReceleur = 0.35,
        SurcoutExpress = 0.50,
        DelaiExpress = 3,
        SurcoutFlotte = 0.15,
        LotsAPied = 2,
        RayonZone = 180,
        SecondesParLot = 5,
        DureeMax = 25,
        RalentiPorteur = 0.8,
        DureeCaisse = 600,
    },


    Rangs = {
        { nom = "Auto-entrepreneur", xp = 0 },
        { nom = "Patron",            xp = 400000 },
        { nom = "Investisseur",      xp = 2000000 },
        { nom = "Magnat",            xp = 6000000 },
        { nom = "Baron de Kaven",    xp = 12000000 },
    },



    PolicesJeu = { titre = "Kaven Titre", fort = "Kaven Texte Fort", moyen = "Kaven Texte Moyen", gras = "Kaven Texte Gras" },



    ContenuWorkshop = nil,
    Gazette = true,
    GazetteSeuil = 4000000,
    AnnoncesChat = true,


    EstAdmin = function(ply)
        return IsValid(ply) and ply:IsSuperAdmin()
    end,
}

