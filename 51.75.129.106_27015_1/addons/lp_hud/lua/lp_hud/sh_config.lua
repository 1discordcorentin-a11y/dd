-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/sh_config.lua
--[[-------------------------------------------------------------------------
    LP HUD : configuration (partagée). Toutes les couleurs sont OPAQUES.
---------------------------------------------------------------------------]]

LPHud.Config = {
    Echelle = 1.0,          -- taille générale (1.0 = référence 1080p, adaptée automatiquement à la hauteur d'écran)

    -- Polices du pack « Liberty Paris - Polices » (Roboto si le pack n'est pas installé)
    Polices = {
        [500] = "LP Manrope Medium", [600] = "LP Manrope SemiBold",
        [700] = "LP Manrope Bold",   [800] = "LP Manrope ExtraBold",
    },
    PoliceIcones = "LP Icones",

    -- Palette Liberty Paris. Les couleurs de statut restent distinctes des actions.
    Couleurs = {
        Fond      = { 11, 20, 40 },     -- capsule, alertes, notifications
        Bord      = { 34, 48, 77 },     -- contour 1 px
        Separateur= { 34, 48, 77 },
        Texte     = { 243, 239, 227 },
        TexteGris = { 155, 164, 185 },
        TexteDoux = { 155, 164, 185 },
        Vie       = { 229, 72, 77 },
        Armure    = { 91, 141, 239 },
        Faim      = { 224, 162, 74 },
        Soif      = { 96, 170, 232 },   -- 2.3.17 : soif (lp_bar)
        Vert      = { 70, 190, 110 },
        Rouge     = { 229, 72, 77 },
        -- F4
        F4Fond    = { 11, 20, 40 },
        F4Bord    = { 34, 48, 77 },
        F4Ligne   = { 34, 48, 77 },
        Carte     = { 19, 30, 54 },     -- carte de métier / d'objet
        CarteBord = { 34, 48, 77 },
        Survol    = { 27, 41, 66 },
        Actif     = { 38, 55, 83 },     -- carte sélectionnée, onglet actif
        ActifBord = { 49, 67, 97 },
        Champ     = { 19, 30, 54 },     -- recherche, pastilles de l'en-tête
        Apercu    = { 19, 30, 54 },
        Bouton    = { 243, 239, 227 },
        BoutonTexte = { 11, 20, 40 },
        -- F4 et sélecteur d'armes (v2.0) : couleurs du logo Liberty Paris (bleu nuit, ivoire, or)
        Accent    = { 198, 163, 94 },
        AccentTexte = { 11, 20, 40 },
        F4Fond2   = { 11, 20, 40 },
        Marine    = { 11, 20, 40 },     -- fond du F4 (bleu nuit du logo)
        MarineCarte = { 19, 30, 54 },   -- cartes, pastilles
        MarineBord  = { 34, 48, 77 },   -- contours
        Ivoire    = { 243, 239, 227 },  -- texte principal, bouton principal
        Or        = { 198, 163, 94 },   -- accent (or du logo)
        TexteMarine = { 155, 164, 185 },-- texte secondaire sur le bleu nuit
        DouxMarine  = { 155, 164, 185 },-- étiquettes
    },

    Capsule = {
        Style     = "minimap", -- 3.0 : "minimap" (minimap + barres en bas à gauche, munitions en bas à droite) ou "capsule" (ancien HUD)
        Marge     = 28,     -- distance au bas de l'écran
        VieBasse  = 25,     -- vie en rouge en dessous
        FaimBasse = 20,     -- faim en rouge en dessous
        SoifBasse = 20,     -- 2.3.17 : soif en rouge en dessous
    },

    -- 3.0 : minimap (maquette « Minimap rectangle style GTA 6 » validée le 18/12)
    Minimap = {
        Largeur = 330, Hauteur = 200,   -- taille de la carte en 1080p
        Marge   = 40,                   -- distance aux bords gauche et bas
        Rayon   = 17,                   -- coins arrondis
        Rotation = true,                -- true : la carte tourne avec le joueur (le N bouge) ; false : nord toujours en haut
        UnitesParPixel = 9,             -- zoom à pied (unités du jeu par pixel, en 1080p)
        UnitesParPixelVehicule = 17,    -- zoom à pleine vitesse en véhicule
        VitesseZoom = 1400,             -- vitesse (u/s) à laquelle le zoom véhicule est atteint
        AssombrirInterieur = true,      -- carte à moitié éteinte sous un toit / un tunnel
        Collegues = false,              -- 3.3.1 (28/12) : plus aucun autre joueur sur la minimap, même du même métier (true : points des collègues)
        BanqueRafraichir = 60,          -- secondes entre deux demandes de solde bancaire (lecture seule, 1 / 3 s max côté serveur)
        -- Plans disponibles (tuiles générées à partir de la BSP) : nom de la map → repère du plan
        Cartes = {
            rp_pinescity_parislibertyrp = { x0 = -16384, y0 = -16384, taille = 32768, grille = 8 },
        },
        -- Lieux affichés sur la carte. Relever une position en jeu : lp_minimap_ici <nom>
        -- (la ligne à coller ici est copiée dans le presse-papier et affichée en console).
        -- couleur : { r, g, b }
        -- 3.2 : lieux de rp_pinescity_parislibertyrp, positions lues dans la BSP (portes et bâtiments nommés).
        -- Affichés sur la minimap et dans la grande carte (touche P) ; double-clic = GPS.
        --   type : marqueur illustré (mairie, police, hopital, pompiers, banque, agence, fastfood, concession, cite,
        --          dir, decheterie, depannage, station, garage, lieu). couleur / icone : secours si l'image manque.
        --   pos = nil : le lieu est ignoré (à relever en jeu avec la commande lp_minimap_ici <nom>).
        Lieux = {
            { nom = "Mairie",            type = "mairie",     pos = Vector(-8600, 8692, 0),   couleur = { 198, 163, 94 },  icone = "users" },
            { nom = "Police nationale",  type = "police",     pos = Vector(-8993, 11024, 0),  couleur = { 62, 108, 232 },  icone = "police" },
            { nom = "Hôpital",           type = "hopital",    pos = Vector(-10890, 2314, 0),  couleur = { 58, 176, 110 },  icone = "health" },
            { nom = "Pompiers",          type = "pompiers",   pos = Vector(-3344, 13240, 0),  couleur = { 222, 66, 60 },   icone = "siren" },
            { nom = "Banque de France",  type = "banque",     pos = Vector(-5760, 9480, 0),   couleur = { 40, 130, 120 },  icone = "money" },
            { nom = "Agence bancaire (centre)", type = "agence", pos = Vector(-3564, 325, 0),  couleur = { 48, 150, 140 },  icone = "card" },
            { nom = "Agence bancaire (sud)",    type = "agence", pos = Vector(4850, -9279, 0), couleur = { 48, 150, 140 },  icone = "card" },
            { nom = "Fast-food",         type = "fastfood",   pos = Vector(-10622, 10886, 0), couleur = { 236, 150, 44 },  icone = "hunger" },
            { nom = "Concessionnaire",   type = "concession", pos = Vector(-8576, 7278, 0),   couleur = { 150, 104, 226 }, icone = "cube" },
            { nom = "Cité",              type = "cite",       pos = Vector(-11900, -8500, 0), couleur = { 118, 128, 146 }, icone = "users" },
            { nom = "DIR",               type = "dir",        pos = Vector(2272, 12614, 0),   couleur = { 240, 172, 40 },  icone = "warning" },
            { nom = "Déchèterie",        type = "decheterie", pos = Vector(9692, 9808, 0),    couleur = { 112, 158, 72 },  icone = "box" },
            { nom = "Station-service (ouest)", type = "station", pos = Vector(-11300, 9130, 0), couleur = { 214, 62, 92 }, icone = "cube" },
            { nom = "Station-service (sud)",   type = "station", pos = Vector(5900, -7100, 0),  couleur = { 214, 62, 92 }, icone = "cube" },
            { nom = "Dépanneur",         type = "depannage",  pos = Vector(-11870, -1786, 0), couleur = { 226, 118, 48 },  icone = "cube" },   -- 3.2.1 : à la place de « Garage »
            { nom = "Garages (boxes)",   type = "garage",     pos = Vector(-12104, -4618, 0), couleur = { 70, 136, 200 },  icone = "cube" },
        },
        PorteeBord = 5000,     -- 3.2 : un lieu hors de la vue n'est rappelé au bord de la minimap que s'il est à moins de cette distance (u)
        -- 3.2 : soif (lp_bar). Barre verticale à droite de la minimap, visible seulement quand un barman est en ville. false = jamais.
        Soif = { Metier = "Barman", Largeur = 7, Basse = 20 },
        -- Noms de rues / quartiers affichés au-dessus de la carte : boîtes min / max (z ignoré).
        -- Relever : lp_minimap_zone 1 (premier coin), puis lp_minimap_zone 2 <nom> (coin opposé).
        Zones = {
            -- { nom = "Rue de Rivoli · 1er", min = Vector(0, 0, 0), max = Vector(0, 0, 0) },
        },
    },

    -- 3.1 : grande carte (nord en haut, glisser pour déplacer, molette pour zoomer, double-clic = GPS)
    Carte = {
        Touche    = KEY_P,     -- constante KEY_*
        NomTouche = "P",
        ZoomMin   = 2.5,       -- zoom le plus proche (unités du jeu par pixel)
        ZoomOuverture = 14,    -- zoom à l'ouverture, centré sur le joueur
        Collegues = false,     -- 3.3.1 (28/12) : plus aucun autre joueur sur la grande carte non plus (true : points des collègues)
        RepereRetireArrivee = true,   -- 3.2.1 : un repère personnel est retiré de la carte quand on y arrive en GPS (false : il reste)
        ReperesMax = 20,       -- 3.2 : repères personnels (clic molette sur la carte), gardés sur l'ordinateur du joueur
    },

    -- 3.1 : GPS (itinéraire qui suit les routes, calculé chez le joueur, aucun message réseau)
    GPS = {
        Couleur  = { 111, 168, 255 },   -- tracé
        Contour  = { 14, 17, 22 },
        ArriveeRoute = 220,    -- 3.2.1 : arrivé aussi au bout de la route (à cette distance du dernier point sur route)…
        ArriveeFin   = 900,    --         …si ce point est à moins de cette distance de la destination (bâtiment, cour)
        Arrivee  = 300,        -- distance (u) à laquelle la destination est atteinte : le tracé s'efface
        Ecart    = 600,        -- distance (u) au tracé au-delà de laquelle l'itinéraire est recalculé
        Arrondi  = 110,        -- rayon (u) des angles du tracé
        BudgetMs = 2.5,        -- temps de calcul par image pendant la recherche d'un itinéraire
        RayonRoute = 48,       -- cellules (64 u) : distance maximale à une route pour partir ou arriver
    },

    -- Éléments natifs masqués. Les noms au-dessus des têtes (DarkRP_EntityDisplay) sont conservés.
    Masquer = {
        CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true,
        DarkRP_LocalPlayerHUD = true, DarkRP_Hungermod = true,
        DarkRP_LockdownHUD = true, DarkRP_ArrestedHUD = true,
        DarkRP_VoiceChat = true,          -- icône haut-parleur rouge (la capsule affiche « Micro ouvert »)
        DarkRP_ChatReceivers = true,      -- « No-one can hear you speak! » / liste de qui entend
        CHudDeathNotice = true,           -- liste des morts en haut à droite (kill feed)
    },

    -- Actions contextuelles : maintenir la touche en visant un joueur, une porte ou un objet
    Actions = {
        Touche    = KEY_G,     -- constante KEY_*
        NomTouche = "G",
        Distance  = 140,       -- unités entre les yeux et la cible
        Delai     = 0.5,       -- secondes minimum entre deux actions (vérifié par le serveur)
    },

    -- Menu C (maintenir C). action : "stopsound", "thirdperson", "calladmin",
    -- "url" (url = …), "command" (command = …), "chat" (text = …). Vide = « non configuré ».
    MenuC = {
        Items = {
            { label = "3e personne",          icone = "camera", action = "thirdperson" },
            { label = "Couper les sons",      icone = "mute",   action = "stopsound" },
            { label = "Changer de vêtements", icone = "shirt",  action = "command", command = "" },
            { label = "Appeler un admin",     icone = "admin",  action = "calladmin" },
            { label = "Mes raccourcis", icone = "settings", action = "command", command = "lp_raccourci" },
            { label = "Boutique",             icone = "bag",    action = "chat", text = "!boutique" },
            { label = "Mes achats",           icone = "box",    action = "chat", text = "!achats" },
            { label = "Récupérer mon VIP",    icone = "star",   action = "chat", text = "!vip" },
            { label = "Discord",              icone = "chat",   action = "url", url = "https://discord.gg/84r3jhpkEY" },
        },
        AppelAdmin = {
            Delai = 60, MinLongueur = 5, MaxLongueur = 200,       -- vérifiés par le serveur
            Groupes = { superadmin = true, supermodo = true, admin = true, moderator = true, operator = true },
        },
    },

    TroisiemePersonne = {
        Autorisee = true,      -- false : l'option refuse de s'activer
        Distance  = 85, Cote = 16, Hauteur = 6,
        -- 2.3.7 : 1re personne forcée arme en main (la 3e personne revient toute seule quand l'arme est rangée)
        ForcerPremiereArme = true,
        -- est une « arme » : toute arme qui utilise des munitions (TFA, M9K, HL2, taser…) + les classes / préfixes ci-dessous
        ArmesEnPlus     = { weapon_crowbar = true, weapon_stunstick = true, stunstick = true },
        PrefixesArmes   = { "tfa_", "m9k_", "arccw_", "arc9_", "cw_", "fas2_", "mg_" },
        -- jamais considérées comme des armes (même si elles ont des munitions)
        PasDesArmes     = { weapon_physgun = true, gmod_tool = true, gmod_camera = true, keys = true, pocket = true,
                            weapon_bugbait = true, lp_pipi = true },
    },

    Tab = {
        TrierPar = "job",       -- tri par défaut : "job" (métier puis nom), "name", "rank" ou "time" (chacun peut cliquer sur les colonnes)
        RemplacerAutres = true, -- retire les autres tableaux (FAdmin, etc.)
        Largeur = 1500,         -- largeur maximale (référence 1080p)
        -- notes privées dans la fiche d'un joueur (enregistrées sur le PC de celui qui écrit, data/lp_hud/notes.json) :
        -- "staff" (groupes de MenuC.AppelAdmin.Groupes ou admins), "tous", ou false
        Notes = "staff",
        Grades = { user = "Joueur" },   -- nom affiché dans la colonne Grade (sinon F4.Groupes, sinon le nom du groupe ULX)
        -- 3.4.0 (29/12) : true = un joueur ne voit plus le métier des AUTRES dans le TAB (anti-métagaming) : colonne
        -- Métier retirée, bande de couleur neutre, plus de tri ni de recherche par métier, pas de portrait 3D des autres.
        -- Le staff (admins + MenuC.AppelAdmin.Groupes) voit tout comme avant. false = TAB d'avant pour tout le monde.
        MasquerMetiers = true,
        -- Effectifs affichés dans le titre, sans dire qui : { "Libellé", { catégories ou noms de métiers comptés } },
        -- écrits comme dans jobs.lua (category = "…" ou le nom du métier). Exemples à ajouter :
        --     { "Cuisiniers", { "Cuisinier" } }, { "Barmans", { "Barman" } }, { "Dépanneurs", { "Dépannage" } },
        Effectifs = {
            { "Police", { "Police nationale", "RAID" } },
            { "Pompiers", { "Sapeurs-pompiers" } },
        },
    },

    -- Rien au-dessus de la tête des joueurs (nom, métier, vie, « recherché »).
    -- Les infos des portes (propriétaire, titre) restent affichées.
    MasquerInfosTete = true,
    MasquerIconeVoix = true,   -- retire le haut-parleur affiché au-dessus des joueurs qui parlent (mp_show_voice_icons 0)

    -- Salon textuel
    Chat = {
        Largeur = 500,                 -- largeur (référence 1080p)
        HauteurMax = 300,              -- hauteur maximale de la zone des messages (chat ouvert)
        MargeBas = 100,                -- distance au bas de l'écran
        Duree = 10,                    -- secondes d'affichage d'un message quand le chat est fermé
        MessagesMax = 7,               -- messages visibles quand le chat est fermé
        Historique = 200,              -- messages gardés
        MaxCaracteres = 126,           -- budget en octets UTF-8, préfixe /ooc compris
        -- La teinte 0 conserve la couleur de DarkRP. Garder les indices stables.
        Palette = {
            { "Azur", 135, 199, 255 }, { "Menthe", 112, 231, 191 },
            { "Citron", 217, 236, 133 }, { "Miel", 255, 213, 122 },
            { "Pêche", 255, 175, 139 }, { "Rose", 255, 161, 206 },
            { "Lilas", 203, 176, 255 }, { "Glace", 154, 233, 247 },
        },
        ConnexionsMasquees = false,    -- true : cache « X a rejoint / quitté la partie »

        -- 2.2.0 (29/10) : messages des joueurs « Grade | Nom : texte » (texte simple, sans encadré), aussi utilisé par le TAB.
        -- Grade du staff (groupe ULX → texte, couleur hex). Prioritaire sur le VIP.
        GradesStaff = {
            superadmin = { "Fondateur",              "621712" },
            resp_staff = { "Responsable Staff",      "992d22" },
            supermodo  = { "Superadmin",             "a03c3c" },   -- 2.3.10 : grade ULX « supermodo », affiché Superadmin
            admin      = { "Administrateur",         "b14b45" },
            resp_modo  = { "Responsable Modérateur", "111138" },
            moderateur = { "Modérateur",             "1e2269" },
            modo_test  = { "Modérateur-Test",        "0082ff" },
        },
        -- VIP (lp_personnages, NW2Int LP_VIP_Niveau : 1 = VIP, 2 = VIP+) pour les joueurs qui ne sont pas staff
        GradesVIP = {
            [1] = { "VIP",  "e0be41" },     -- 2.3.8 : couleur demandée (05/11)
            [2] = { "VIP+", "459bff" },
        },
        -- Grade de métier (police / RAID : lp_police ; pompiers : lp_pompiers) : couleur hex ; abrégé (MAJ, SGT…) ou nom complet
        CouleurGradePolice  = "04036b",
        CouleurGradePompier = "e20000",
        GradeMetierAbrege   = false,  -- true : abréviations ci-dessous ; false : nom complet du grade (05/11 : nom complet demandé)
        -- Abréviations (nom complet du grade → texte affiché). Grade absent de la liste : nom complet.
        GradesAbreges = {
            -- Police nationale
            ["ADS"] = "ADS", ["Gardien de la paix"] = "Gardien", ["Sous-brigadier"] = "S-Brig", ["Brigadier-chef"] = "Brig-C",
            ["Major"] = "Major", ["Élève lieutenant"] = "Élv-Lt", ["Lieutenant"] = "Lt", ["Capitaine"] = "Capt",
            ["Commandant"] = "Cdt", ["Commissaire"] = "Com", ["Commissaire divisionnaire"] = "Com-div",
            ["Commissaire général"] = "Com-géné",
            -- RAID
            ["Opérateur"] = "Opé", ["Chef du RAID"] = "Chef-RAID",
            -- Sapeurs-pompiers (Lieutenant, Capitaine, Commandant : mêmes abréviations que la police)
            ["Sapeur de 2e classe"] = "Sap-2", ["Sapeur de 1re classe"] = "Sap-1", ["Caporal"] = "Cpl", ["Caporal-chef"] = "Cpl-C",
            ["Sergent"] = "Sgt", ["Sergent-chef"] = "Sgt-C", ["Adjudant"] = "Adj", ["Adjudant-chef"] = "Adj-C",
            ["Lieutenant-colonel"] = "Lt-Col", ["Colonel"] = "Col",
            ["Médecin aspirant"] = "Méd-Asp", ["Médecin lieutenant"] = "Méd-Lt", ["Médecin capitaine"] = "Méd-Capt",
            ["Médecin commandant"] = "Méd-Cdt", ["Médecin lieutenant-colonel"] = "Méd-LtCol", ["Médecin colonel"] = "Méd-Col",
        },
        Separateur = "  ·  ",
        -- Couleur du nom par catégorie DarkRP (hex), aussi dans le TAB. Catégorie absente : couleur du métier.
        -- « Illégal » en couleur civile : sinon le chat et le TAB révéleraient qui fait un métier illégal.
        CouleursNoms = {
            ["Civils"] = "546e7a", ["Illégal"] = "546e7a",
            ["Police nationale"] = "04036b", ["RAID"] = "04036b",
            ["Sapeurs-pompiers"] = "e20000",
        },
        -- true : couleurs trop sombres éclaircies dans le chat (lisibilité) ; false : couleurs exactes
        NomsLisibles = true,

        -- 2.3.16 (10/12) : suggestions de commandes en tapant « / » ou « ! » dans le chat (comme Discord) ;
        -- F1 ouvre le chat sur « / » au lieu du menu d'aide DarkRP (liste anglaise + wiki).
        Commandes = {
            Actif = true,
            F1 = true,               -- F1 : ouvre le chat avec « / » (false : menu F1 de DarkRP)
            Max = 6,                 -- commandes visibles d'un coup (molette / flèches pour le reste)
            AutresDarkRP = false,    -- true : ajoute en « Autres » les commandes DarkRP absentes de la liste (descriptions en anglais)
            -- { commande, arguments, description, catégorie, darkrp = commande DarkRP (cachée si absente ou interdite
            --   à ce joueur), si = table globale requise (addon installé), staff = true (staff seulement) }
            Liste = {
                { "/me",         "<action>",          "Décrire une action de ton personnage",           "Discussion", darkrp = "me" },
                { "/w",          "<texte>",           "Chuchoter (seuls les joueurs tout près entendent)", "Discussion", darkrp = "w" },
                { "/y",          "<texte>",           "Crier (portée plus grande)",                     "Discussion", darkrp = "y" },
                { "/ooc",        "<texte>",           "Message hors RP à tout le serveur",              "Discussion", darkrp = "ooc" },
                { "/g",          "<texte>",           "Message à ton équipe",                           "Discussion", darkrp = "g" },
                { "/pm",         "[nom RP]",          "Ouvrir les messages privés",                    "Discussion" },
                { "/broadcast",  "<texte>",           "Annonce officielle du maire à toute la ville",   "Discussion", darkrp = "broadcast" },
                { "/give",       "<montant>",         "Donner de l'argent à la personne que tu regardes", "Argent",   darkrp = "give" },
                { "/dropmoney",  "<montant>",         "Poser de l'argent par terre",                    "Argent",     darkrp = "dropmoney" },
                -- weapon_cs_base2 déclare /drop côté serveur uniquement. DarkRP vérifie canDropWeapon à l'envoi.
                { "/drop",       "",                  "Poser l’arme tenue au sol",                      "Inventaire" },
                { "/poses",      "",                  "Poses et animations",                            "Personnage", si = "LPPoses" },
                { "/afk",        "",                  "Te mettre absent (AFK)",                         "Personnage", darkrp = "afk" },
                { "!raccourci",  "", "Voir et modifier tes touches", "Serveur" },
                { "!boutique",   "",                  "Ouvrir la boutique",                             "Serveur",    si = "LPBoutique" },
                { "!achats",     "",                  "Consulter tes achats",                           "Serveur",    si = "Prometheus" },
                { "!vip",        "",                  "Récupérer ton rang VIP",                         "Serveur",    si = "Prometheus" },
                { "/presse",     "",                  "Lire le journal de la ville",                    "Serveur",    si = "LPPresse" },
                { "/voter",      "",                  "Voter pour le serveur et gagner des points",     "Serveur",    si = "LPVotes" },
                { "/calendrier", "",                  "Calendrier de l'Avent",                          "Serveur",    si = "LPAvent" },
                { "!warn",       "",                  "Voir tes avertissements et sanctions",           "Serveur",    si = "LPMod" },
                { "!ticket",     "",                  "Contacter le staff (ticket)",                    "Serveur",    si = "LPMod" },
                { "!staff",      "",                  "Panneau staff",                       "Staff",      si = "LPMod", staff = true, acces = "panel" },
                { "!service",    "",                  "Prendre ou quitter le service staff",            "Staff",      si = "LPMod", staff = true, acces = "service" },
            },
        },
    },

    -- Sélecteur d'armes (molette, touches 1 à 6) : remplace celui du jeu
    Selecteur = {
        Actif = true,
        Delai = 3,          -- secondes sans action avant de se refermer sans changer d'arme
        Haut  = 26,         -- distance au haut de l'écran (référence 1080p)
    },

    Notifications = {
        Largeur = 360,
        Duree   = 5,        -- si la notification n'indique pas de durée
        Max     = 5,
    },

    F4 = {
        LogoA = "LIBERTY", LogoB = "PARIS",
        LogoTuile = "LP",                -- (ancien F4) lettres de la tuile du logo
        SousLogo = "ROLEPLAY · FRANCE",
        Logo = { Embleme = "lp_hud/embleme.png", Texte = "lp_hud/texte.png" },   -- images du logo (materials/)
        Intro = "session",               -- animation du logo à l'ouverture : "session" (1re fois), "toujours" ou false
        Ville = "Paris",                 -- pied de page : ville · heure en jeu · météo (lp_meteo)
        Largeur = 1720, Hauteur = 928,
        SousTitres = {
            jobs = "Choisis ta place dans la ville.",
            entities = "Équipement et objets liés à ton métier.",
            weapons = "Armes et cargaisons disponibles pour ton métier.",
        },
        Aide = { titre = "Besoin d'un coup de main ?", texte = "Un membre du staff peut t'accompagner.", commande = "Tape !ticket dans le chat" },
        Accroche = { tag = "TA VILLE, TES CHOIX", titre = "Une ville. Mille histoires.",
            texte = "Rejoins un service, lance ton commerce ou suis ta propre voie. La prochaine scène commence avec toi." },
        MasquerIndisponibles = false,   -- true : masque les métiers inaccessibles au lieu de les griser
        MasquerAutresMetiers = true,    -- entités / armes réservées à d'autres métiers : masquées (pas « Indispo. »)
        -- 2.3.5 (05/11) : onglet Entités, seulement ce dont le métier a besoin
        -- catégories jamais affichées : « Other » = objets ajoutés par des addons sans catégorie (Advanced Medic Mod : Beaker,
        -- Drug pot, Blood bag, Drip, Computer…), vendus ailleurs (!secours) ou inutiles ici
        CategoriesMasquees = { Other = true },
        -- 2.3.6 : entités retirées de la vente pour tout le monde (nom affiché au F4) : cachées ET achat refusé par le serveur
        EntitesRetirees = { Computer = true },
        -- catégories réservées : affichées seulement si la fonction renvoie true pour le joueur
        CategoriesReservees = {
            ["Dépannage"] = function(ply) return LPDep ~= nil and LPDep.EstDepanneur ~= nil and LPDep.EstDepanneur(ply) end,
        },
        Pages = { jobs = "Métiers", entities = "Entités", weapons = "Armement", profile = "Profil", rules = "Règlement" },
        BoutiqueURL = "https://boutique.libertyparis-rp.fr/",
        DiscordURL  = "https://discord.gg/84r3jhpkEY",
        WorkshopURL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3818454504",   -- onglet « Workshop » (2.3.14)
        ReglementURL = "https://libertyparis-rp.fr/reglement",
        Groupes = { superadmin = "Fondateur", supermodo = "Superadmin", admin = "Admin", moderator = "Modérateur", user = "Citoyen" },
    },
}

