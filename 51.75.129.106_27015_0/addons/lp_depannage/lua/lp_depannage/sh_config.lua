-- oink.industries
-- lua source: addons/lp_depannage/lua/lp_depannage/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_depannage : configuration (partagée) — lot 1 (23/10/2026)
    Prix et quantités PROVISOIRES : à recaler avec l'économie (cahier_economie.md).
---------------------------------------------------------------------------]]
LPDep.Config = {
    -- catégorie DarkRP du métier (darkrp_customthings/jobs.lua) : être dans ce métier = être en service
    -- (même catégorie dans lp_garage, garage de service « depannage », et lp_telephone, service « 16 »)
    Categorie = "Dépannage",

    -- pièces détachées : « munitions » de la caisse à outils, achetées au F4 (onglet Munitions, bloc dans le README)
    Pieces = {
        Munition = "lp_pieces_auto",
        Nom      = "Pièces détachées",
        Max      = 40,             -- portées au plus
    },

    -- réparation sur place (caisse à outils, clic gauche maintenu en visant le véhicule)
    Reparation = {
        Distance  = 120,           -- joueur → point visé du véhicule
        Plafond   = 0.70,          -- carrosserie et moteur remontent au plus à 70 % sur place (100 % : atelier, lot 2)
        Vitesse   = 0.04,          -- fraction de santé rendue par seconde (0 → 70 % en ≈ 18 s)
        Tranche   = 0.10,          -- une pièce par tranche de 10 % rendus (payée au début de la tranche)
        Roue      = 45,            -- rayon autour d'une roue crevée pour la viser
        PneuDuree = 6,             -- secondes pour remonter un pneu
        PneuPieces = 2,
        Arret     = 60,            -- u/s : au-delà, le véhicule « roule » → réparation interrompue
    },

    -- atelier (lot 2) : pont élévateur posé par le staff (lp_depannage_poser pont). Véhicule vide posé sur le pont :
    -- la caisse à outils le lève puis répare jusqu'à 100 % ; le pont redescend après Descente s sans travail.
    Atelier = {
        Plafond   = 1.0,
        Vitesse   = 0.06,          -- plus rapide que sur place (0 → 100 % ≈ 17 s)
        Demi      = { 120, 62 },   -- demi-longueur (axe du pont) et demi-largeur de la zone, en unités
        Hauteur   = 42,            -- levée du véhicule
        Montee    = 1.6,           -- secondes pour monter (et pour descendre)
        Descente  = 4,             -- secondes sans réparation avant de redescendre
    },

    -- plateau + treuil (lot 3) : caisse à outils, touche R en visant un véhicule → chargé sur la dépanneuse proche ;
    -- R en visant la dépanneuse chargée → déchargé derrière. Repère Glide de la dépanneuse : x avant, y gauche, z haut.
    -- centre : x du centre du plateau ; haut : hauteur du dessus du plateau ; arriere : x de l'arrière du plateau ;
    -- treuil : point d'où part le câble. Valeurs ESTIMÉES depuis le scan (plateau Azok30 en (−80, 0, 34,5)) :
    -- à ajuster en jeu avec « lp_depannage_plateau <centre> <haut> » (staff) puis à recopier ici.
    -- 2.0.0 (lot 1 refonte) : plateau BASCULANT animé. Repère du véhicule Glide (x vers l'avant, z vers le haut, unités).
    -- Le plateau recule de « glisse », puis bascule autour de « pivot » jusqu'à ce que son bord arrière touche « sol »
    -- (angle calculé automatiquement). Le véhicule est treuillé au pied de la rampe, monte la pente, puis le plateau remonte.
    -- Réglage en jeu (superadmin) : lp_depannage_bascule <glisse> <pivotX> <pivotZ> ; essai à vide : lp_depannage_bascule_test
    Plateau = {
        Depanneuses = {
            ["lp_gl_depannage_sprinter_plateau"] = {
                centre = -48, haut = 44, arriere = -136, avant = 60,   -- dessus du plateau : centre du véhicule chargé, hauteur, bords
                treuil = Vector(48, 0, 56),                             -- treuil (avant du plateau, suit la bascule)
                glisse = 110, pivot = Vector(-118, 0, 32), sol = 0,     -- ESTIMÉS : à régler en jeu avec lp_depannage_bascule
                modele = "models/azok30_plateau_depanneuse/azok30_plateau_depanneuse.mdl",  -- accessoire animé (lp_glide)
            },
        },
        Distance    = 650,         -- véhicule ↔ arrière de la dépanneuse (longueur du câble)
        Joueur      = 350,         -- dépanneur ↔ dépanneuse
        LongueurMax = 270,         -- longueur maximale du véhicule chargé (boîte englobante), en unités
        Arret       = 30,          -- u/s : la dépanneuse doit être à l'arrêt
        Lateral     = 260,         -- le véhicule à charger doit être derrière la dépanneuse, à moins de ce décalage latéral
        DureeBascule = 5,          -- secondes : recul + bascule du plateau (et autant pour remonter)
        VitesseApproche = 130,     -- u/s : véhicule tiré au sol jusqu'au pied de la rampe (1 à 6 s)
        VitesseTreuil = 55,        -- u/s : montée (ou descente) sur la rampe
        Recul       = 110,         -- déchargement : distance parcourue au sol après la rampe
        Sangles     = 1500,        -- distance d'affichage des sangles et du crochet (client)
    },

    -- fourrière (lot 4) : un policier en service marque le véhicule (touche G → « Mettre en fourrière ») ; mission au 16 ;
    -- le dépanneur le charge (R) et le décharge (R) dans la zone de fourrière posée par le staff (lp_depannage_poser fourriere).
    -- Véhicule personnel : rangé au garage, Frais à payer pour le ressortir ; véhicule de service / sans propriétaire : supprimé.
    -- 2.0.1 (19/12) : fourrière RETIRÉE pour la police (décision de l'utilisateur : « mal faite »). La police verbalise
    -- les véhicules mal garés à la place (lp_police 1.19.0, contravention de stationnement à payer pour reprendre le
    -- véhicule). Remettre Police = true pour rétablir l'action G « Mettre en fourrière ».
    Fourriere = {
        Police   = false,         -- action G « Mettre en fourrière » proposée aux policiers
        Frais    = 500,           -- € dus par le propriétaire (PROVISOIRE)
        Prime    = 250,           -- € versés au dépanneur par la ville (PROVISOIRE)
        Expire   = 30 * 60,       -- secondes : un marquage non traité est annulé
        Demi     = { 220, 160 },  -- demi-longueur / demi-largeur de la zone de fourrière (unités)
        Immobilise = true,        -- véhicule marqué : seuls les policiers peuvent y monter
    },

    -- garagiste PNJ (1.4.0, 05/11) : posé par le staff (lp_depannage_poser garagiste). Utilisable seulement quand AUCUN
    -- dépanneur n'est en ville. Le joueur gare son véhicule devant lui, E sur le PNJ → devis → payer → réparation à 100 %
    -- (le garagiste va au véhicule, travaille avec étincelles et sons, revient). Prix PROVISOIRES, volontairement plus chers
    -- qu'un dépanneur joueur (le métier reste plus intéressant).
    Garagiste = {
        Modele        = "models/toju/hgg/adac/male_07.mdl",   -- tenue ADAC du métier (contenu déjà dans la collection)
        ModeleSecours = "models/player/Group03/male_07.mdl",
        Nom           = "Garagiste",
        Rayon         = 520,     -- véhicule (centre) ↔ garagiste
        Distance      = 200,     -- joueur ↔ garagiste (ouvrir, payer)
        Forfait       = 150,     -- € par intervention
        ParPourcent   = 12,      -- € par % manquant (le plus abîmé de carrosserie / moteur)
        ParPneu       = 120,     -- € par pneu crevé
        Feu           = 200,     -- € si le moteur est en feu
        DureeMin      = 8,       -- secondes
        DureeManque   = 14,      -- secondes en plus pour un véhicule à 0 %
        DureePneu     = 2.5,     -- secondes par pneu crevé
        DureeMax      = 30,
        Marche        = 1.6,     -- secondes de marche jusqu'au véhicule (et retour)
    },

    -- factures (clic droit avec la caisse à outils) : le client accepte ou refuse ; banque puis liquide
    Facture = {
        Min       = 1,
        Max       = 5000,          -- € par facture
        Distance  = 350,           -- dépanneur ↔ client à l'envoi et à l'acceptation
        Expire    = 90,            -- secondes pour répondre
        EntreDeux = 8,             -- secondes entre deux factures d'un même dépanneur
        MotifMax  = 80,
        Motifs    = { "Réparation sur place", "Remplacement de pneu", "Dépannage carburant", "Remorquage", "Diagnostic" },
    },
}

