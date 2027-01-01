-- oink.industries
-- lua source: addons/lp_autoecole/lua/lp_autoecole/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_autoecole : configuration (partagée). Prix PROVISOIRES (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPAutoEcole.Config = {
    ------------------------------------------------------------ code de la route (PC de l'auto-école)
    Code = {
        Prix       = 150,      -- payé à l'auto-école (banque puis liquide ; argent retiré du jeu)
        Questions  = 10,       -- tirées au hasard dans la banque (sv_questions.lua)
        Requis     = 8,        -- bonnes réponses pour réussir (décision du 23/10 : 10 questions, 8 bonnes)
        Duree      = 30,       -- secondes par question (au-delà : réponse fausse)
        Attente    = 0,        -- secondes avant de repasser le code après un échec (27/10 : aucune attente)
        Distance   = 120,      -- distance maximale entre le joueur et le PC
        -- 1.3.0 (28/12) : chaise déjà prise → le joueur utilise quand même le poste, debout (avant : « Ce poste est occupé »,
        -- une seule personne à la fois par poste). false = ancien comportement.
        DeboutSiOccupe = true,
    },

    ------------------------------------------------------------ examen de conduite (automatique, décision du 27/10 : pas de métier)
    Conduite = {
        Prix         = 500,    -- payé à l'auto-école (banque puis liquide ; argent retiré du jeu)
        Attente      = 0,      -- secondes avant de repasser l'examen après un échec (27/10 : aucune attente)
        Vehicule     = "lp_gl_civil_auto_ecole_peugeot_308",   -- voiture de l'examen (lp_glide)
        DureeMax     = 480,    -- secondes pour finir le parcours
        Rayon        = 260,    -- distance pour valider une étape (u)
        LimiteDefaut = 50,     -- km/h si l'étape n'a pas de limite
        Tolerance    = 5,      -- km/h au-dessus de la limite tolérés
        ExcesGrave   = 25,     -- km/h au-dessus de la limite : faute éliminatoire
        DureeExces   = 2,      -- secondes au-dessus de la limite avant de compter une faute (une par étape)
        ChocLeger    = 0.04,   -- part de la carrosserie perdue d'un coup : faute
        ChocGrave    = 0.20,   -- éliminatoire
        FautesMax    = 3,      -- à partir de ce nombre de fautes : échec
        HorsVehicule = 8,      -- secondes hors du véhicule avant l'échec
        -- 1.3.0 (28/12) : plusieurs candidats avec un seul départ
        DepartLibere = 500,    -- u (≈ 9,5 m) : dès que la voiture d'examen est plus loin que ça du départ, le suivant peut partir
        DepartMax    = 90,     -- secondes pour quitter le départ, sinon échec (le candidat bloquait les autres) ; 0 = pas de limite
    },

    -- poste du code : bureau + ordinateur (+ clavier facultatif) + chaise de bureau. Placement calculé d'après la taille
    -- du bureau (chaise sur le grand côté) ; Avant = 1 ou -1 : côté de la chaise ; *Decalage / *Lacet : réglages fins.
    -- Essai en jeu sans redémarrer : lp_autoecole_tourner <bureau|ecran|chaise|clavier> <degrés> · lp_autoecole_tourner recul <u>
    PC = {
        -- 27/10 : modèles choisis par l'utilisateur (contenu Counter-Strike / pack de la carte : doit être présent chez les joueurs)
        Bureau  = "models/props_warehouse/office_furniture_desk.mdl",
        Ecran   = "models/props/cs_office/computer.mdl",
        Clavier = "",               -- "" = pas de clavier séparé (l'ordinateur choisi a déjà le sien)
        Chaise  = "models/props/cs_office/chair_office.mdl",
        Avant   = 1,
        BureauLacet = 0,            -- rotation en plus du bureau (en jeu : lp_autoecole_tourner bureau 90)
        ChaiseRecul = 20,           -- distance entre le bord du bureau et la chaise
        SiegeHauteur = 16,          -- hauteur de l'assise (siège invisible) au-dessus du sol (en jeu : lp_autoecole_tourner hauteur 18)
        SiegeLacet = 0,             -- orientation du joueur assis (en jeu : lp_autoecole_tourner assis 90)
        EcranDecalage = Vector(0, 0, 0), EcranLacet = 0,
        ClavierDecalage = Vector(0, 0, 0), ClavierLacet = 0,
        ChaiseDecalage = Vector(0, 0, 0), ChaiseLacet = 0,
    },
}

