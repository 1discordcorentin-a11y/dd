-- oink.industries
-- lua source: addons/lp_illegal/lua/lp_illegal/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_illegal : configuration (partagée)

    DROGUE (Zero's GrowOP 2) — « parcours simplifié » (décisions du 20/10/2026)
    Un cycle complet ≈ 8 min : planter → pousse ≈ 5 min 30 → sécher 30 s → découper → vendre.
    Seulement la vente au PNJ (pas d'export / marchés). Le Dealer est l'intermédiaire :
      Producteur → PNJ : 50 % du prix ; Dealer → PNJ : 100 % (il rachète les bocaux aux producteurs).

    ÉCONOMIE — décision de l'utilisateur (20/10/2026, après test) : « ≈ 8 000 € par cycle pour un producteur,
    tu adapteras toute l'économie après ». Le 1er réglage (≈ 500 €/cycle) était jugé pas rentable du tout.
    - Valeur d'une plante (prix PNJ à 100 %) ≈ 4 000 € (OG Kush 3 400, Iccy / Dark Devil 5 300).
      · Producteur seul, 4 pots, PNJ 50 % : ≈ 8 000 € par cycle (≈ 10 min réelles) → ≈ 40 000 €/h.
      · Dealer : revend 100 % → ≈ 16 000 € par cycle d'un producteur ; le rachat se négocie entre eux.
      · VIP : 6 pots (≈ 12 000 €/cycle), pousse 20 % plus rapide.
    ⚠ ≈ 13 × la référence des métiers légaux actifs (≈ 3 000 €/h) : TOUTE l'économie (salaires, prix, amendes,
      véhicules) doit être remise à l'échelle, sinon la drogue écrase les autres métiers et l'argent perd sa valeur.
    - 1 branche par plante (au lieu de 3) : 4 découpes et 4 bocaux par cycle.
    Ces chiffres restent des POINTS DE DÉPART, à recaler avec le modèle économique global.
---------------------------------------------------------------------------]]
LPIllegal.Config = {
    Drogue = {
        -- vente au PNJ : % du prix selon le métier (les autres métiers ne peuvent pas vendre)
        TauxProducteur = 15,     -- 1.7.5 (07/11, échelle 4 000 €/h) : 50 → 15 (producteur / chimiste ≈ 10 000 €/h)
        TauxDealer     = 20,     -- 1.7.5 : 50 → 20 (sinon revente au PNJ plus rentable que la rue) ; 1.6.0 (05/11) : le PNJ fixe est un grossiste à prix cassé ; le Dealer vend au détail dans la rue (Config.Deal)
        AttentePNJ     = 120,    -- s entre deux ventes au même PNJ (zgo2 : 600, pour tous les joueurs)
        DelaiExProducteur = 900, -- s : un ex-producteur devenu Dealer vend au taux producteur pendant 15 min

        -- variétés : nom EXACT dans zgo2 → durée de pousse (s) et valeur d'une plante entière (€ au PNJ à 100 %)
        Varietes = {
            ["OG Kush"]     = { temps = 270, valeur = 3400 },  -- rapide
            ["Lemon Kush"]  = { temps = 330, valeur = 4000 },
            ["Purple Haze"] = { temps = 330, valeur = 4000 },  -- (« Purble Haze » dans zgo2, renommée)
            ["Iccy Kush"]   = { temps = 420, valeur = 5300 },  -- longue, un peu plus rentable à la minute
            ["Dark Devil"]  = { temps = 420, valeur = 5300 },
        },
        -- variété réservée aux VIP (copie du style d'une variété, couleurs à part) : même rendement
        VarieteVIP = { nom = "Liberty Gold", base = "OG Kush", uniqueid = "lp_liberty_gold", temps = 330, valeur = 4000,
            bourgeon = Color(255, 196, 64), poils = Color(255, 230, 140), feuille = Color(96, 150, 70) },

        Eau          = 1000,     -- eau nécessaire pendant toute la pousse (minimum de zgo2)
        PotEau       = 1200,     -- capacité du pot → UN arrosage suffit
        Arrosage     = 1200,     -- eau versée par utilisation du réservoir (zgo2 : 200)
        ReservoirEau = 5000,     -- capacité du petit réservoir (zgo2 : 2000)
        Sechage      = 30,       -- s (zgo2 : 60)
        Batterie     = 2400,     -- énergie d'une batterie : ≈ 40 min de lampe LED (zgo2 : 300 = 5 min)
        CordeParUnite = 2,       -- € par unité de corde de séchage (zgo2 : 25)
        Branches     = 1,        -- branches par plante à la récolte (zgo2 : 3) → 1 découpe, 1 bocal par plante
        CapaciteBocal = 5000,    -- g (zgo2 : 1000) : une plante entière (jusqu'à 2000 g) tient dans un bocal
        LimiteBocaux  = 20,      -- bocaux posés au sol par joueur (zgo2 : 10) ; ceux du sac ne comptent pas
        LimiteBranches = 12,     -- branches au sol par joueur (zgo2 : 12)

        Pots     = 4,
        PotsVIP  = 6,
        CroissanceVIP = 1.25,    -- vitesse de pousse VIP (1,25 = durée × 0,8 : 20 % plus rapide)
        ReductionVIP  = 15,      -- % remboursé sur chaque achat à la tablette

        -- boutique de la tablette : SEULS ces objets restent (classe [+ uniqueid zgo2]) ; nom affiché et prix
        Boutique = {
            { classe = "zgo2_seed" },                                                    -- prix = 10 % de la valeur (zgo2)
            { classe = "zgo2_soil",      nom = "Sac de terre",          prix = 30 },
            { classe = "zgo2_pot",       uid = "fsk48ffsf588",  nom = "Pot",              prix = 150 },
            { classe = "zgo2_lamp",      uid = "fkf9848fhfg84", nom = "Lampe LED",        prix = 500 },
            { classe = "zgo2_battery",   nom = "Batterie",              prix = 40 },
            { classe = "zgo2_watertank", uid = "4z24zhdafdasf", nom = "Réservoir d'eau",  prix = 250 },
            { classe = "zgo2_dryline",   nom = "Corde de séchage",      prix = 200 },
        },
        MasquerVente = false,

        -- TÉMOIN (décision du 20/10) : après une vente au PNJ, un témoin peut appeler le 17.
        -- L'appel arrive dans le CAD police (tablette, « Appels 17 », ligne Anonyme) avec une zone approximative,
        -- et le vendeur est prévenu au moment où le témoin appelle. Nécessite lp_telephone 1.4.2+.
        Temoin = {
            Actif = true,
            Chance = 15,             -- % de base à chaque vente
            ParKilo = 2.5,           -- % en plus par kilo vendu (1 plante ≈ 1,5 kg ; 4 plantes ≈ 30 %)
            Max = 50,                -- % maximum
            DelaiMin = 20,           -- s avant l'appel (le temps de s'éloigner… ou pas)
            DelaiMax = 45,
            Flou = { 150, 450 },     -- unités : le lieu signalé est décalé au hasard (≈ 3 à 9 m)
            SiPoliceEnService = true,-- pas d'appel si aucun agent n'est en service
            PrevenirVendeur = true,  -- notification au vendeur : « Un témoin a appelé la police »
            Categorie = "Stupéfiants",
            Textes = {
                "Je viens de voir un échange louche dans la rue : des sachets contre de l'argent.",
                "Il y a quelqu'un qui deale juste en bas de chez moi, ça sent l'herbe à plein nez.",
                "Un type vient de vendre quelque chose en douce, je pense que c'est de la drogue.",
                "Trafic de drogue en ce moment même, ils sont plusieurs à traîner dans le coin.",
            },
        },    -- true : retire l'onglet « revendre son matériel » de la tablette
    },

    ---------------------------------------------------------------- MÉTHAMPHÉTAMINE (Zero's Methlab 2) — 1.4.0
    -- Décisions du 28/10/2026 : nouveau métier « Chimiste » (le Producteur garde la weed, le Dealer revend les deux) ;
    -- fournée complète ≈ 10 min ; ≈ 10 000 € pour un Chimiste qui vend lui-même au PNJ (qualité 100 %) ;
    -- 3 variétés dont 1 VIP. Vente au PNJ seulement (caisses posées près de lui), comme la weed :
    -- Chimiste 50 %, Dealer 100 % (mêmes taux que Config.Drogue) ; témoin qui appelle le 17.
    Meth = {
        -- variétés : index d'origine dans zmlab2 (1 Meth, 2 Blue Sky, 3 Kalaxienne) → réglages
        -- prix = € par gramme à 100 % de qualité ; lot = grammes produits par fournée (= 1 caisse)
        Varietes = {
            [1] = { nom = "Meth", desc = "Meth de rue, la plus simple à cuisiner.", prix = 10, lot = 2000, difficulte = 3,
                    recette_baril = 1, recette_alu = 2, melange = 30, ventilation = 30, filtre = 90 },
            [2] = { nom = "Blue Sky", desc = "La formule pure, bleue et très recherchée : plus longue et plus délicate.", prix = 13, lot = 2000, difficulte = 6,
                    recette_baril = 2, recette_alu = 1, melange = 45, ventilation = 45, filtre = 150 },
            [3] = { nom = "Kalaxienne", desc = "Cristaux roses rares. Réservée aux VIP.", prix = 10, lot = 2000, difficulte = 4,
                    recette_baril = 1, recette_alu = 2, melange = 30, ventilation = 20, filtre = 90, vip = true },
        },
        Four       = 45,       -- s de chauffe de l'acide (zmlab2 : 60) ; qualité = temps passé entre 25 et 75 °
        Plateau    = 500,      -- g par plateau (zmlab2 : 250) → 4 plateaux par fournée, une seule congélation
        Congelation = 60,      -- s
        Caisse     = 2500,     -- g par caisse de transport : une fournée tient dans une caisse
        Nettoyage  = 1,        -- appuis sur E pour nettoyer une machine (zmlab2 : 3 à 10)
        MiniJeux   = 1,        -- fréquence des incidents (zmlab2 : 1) ; ils font la qualité
        FeuDifficulte = 5,     -- un incident raté peut mettre le feu à la machine à partir de cette difficulté
        -- machines de la caisse d'équipement (une de chaque ; ventilation retirée : pollution coupée)
        Machines = {
            { classe = "zmlab2_storage",          cle = "storage",      prix = 500 },
            { classe = "zmlab2_machine_furnace",  cle = "furnace",      prix = 1500 },
            { classe = "zmlab2_machine_mixer",    cle = "mixer",        prix = 1500 },
            { classe = "zmlab2_machine_filter",   cle = "filter",       prix = 1500 },
            { classe = "zmlab2_machine_filler",   cle = "filler",       prix = 1000 },
            { classe = "zmlab2_machine_frezzer",  cle = "frezzer",      prix = 1500 },
            { classe = "zmlab2_table",            cle = "packingtable", prix = 1000 },
        },
        -- produits du stockage : classe → prix, limite (objets posés en même temps)
        Produits = {
            { classe = "zmlab2_item_acid",        cle = "acid",        prix = 50,   limite = 6 },
            { classe = "zmlab2_item_methylamine", cle = "methylamine", prix = 150,  limite = 2 },
            { classe = "zmlab2_item_aluminium",   cle = "aluminum",    prix = 50,   limite = 4 },
            { classe = "zmlab2_item_lox",         cle = "lox",         prix = 100,  limite = 2 },
            { classe = "zmlab2_item_crate",       cle = "crate",       prix = 20,   limite = 2 },
            { classe = "zmlab2_item_autobreaker", cle = "crusher",     prix = 3000, limite = 1 },
        },
        -- tentes (la petite ne contient que 6 machines : retirée) : clé de langue zmlab2 → prix
        Tentes = { { cle = "tent02", prix = 1000 }, { cle = "tent05", prix = 1000 }, { cle = "tent03", prix = 2500 } },
        Remboursement = 0.5,   -- part rendue quand on démonte une machine / la tente (zmlab2 : 0,5)
        ReductionVIP  = 15,    -- % remboursés aux VIP sur chaque achat (tente, machines, produits)
        -- effets de la meth consommée : plus de réduction des dégâts (avantage en combat), vitesse modérée
        Effets = { [1] = { vitesse = 1.3 }, [2] = { vitesse = 1.4 }, [3] = { vitesse = 1.3, saut = 150 } },
        PNJ = "Acheteur de meth",   -- nom affiché au-dessus du PNJ
        PNJSousTitre = "Posez vos caisses à côté de lui, puis E",
        PNJVisible = 800,      -- u : distance à laquelle le nom s'affiche (zmlab2 : 500)
        Distance = 250,        -- u : caisses vendues autour du PNJ (zmlab2)
    },

    ---------------------------------------------------------------- DEAL DE RUE (1.6.0, 05/11/2026) — voir conception_deal_rue.md
    -- Le Dealer vend au détail à des clients PNJ, là où il ouvre son « four » (téléphone jetable). Le PNJ fixe devient un
    -- grossiste à prix cassé (Drogue.TauxDealer = 50). Montants PROVISOIRES, à recaler avec la remise à l'échelle.
    Deal = {
        Actif       = true,
        Rayon       = 150,          -- u (≈ 3 m) : zone du four autour du point d'installation (1.6.4 : 300 → 150)
        PoliceMin   = 2,            -- policiers (métiers de police) connectés nécessaires pour ouvrir / garder un four ouvert
        Prix        = 1.30,         -- prix de rue = valeur à 100 % × Prix
        Demande     = { weed = { 30, 70 }, meth = { 8, 15 } },   -- grammes demandés par un client
        Echange     = 3,            -- s : durée de l'échange (dealer immobile)
        Premier     = { 8, 15 },    -- s avant le premier client (1.6.2 : plus rapide, demande du 05/11)
        Intervalle  = { 20, 40 },   -- s entre deux clients, compté quand le précédent repart (1.6.2 : 50-90 → 20-40)
        Attente     = 30,           -- s : le client attend une réponse, puis repart
        ApparitionDevant = 525,     -- u (≈ 10 m) : le client apparaît devant le dealer et marche droit vers lui (1.6.5)
        MaxFours    = 3,            -- fours ouverts en même temps sur le serveur (performances, 1.6.5)
        PlafondHeure = 60,          -- ventes par heure glissante et par dealer (1.6.2 : 35 → 60)
        PoliceProche = 1600,        -- u (≈ 30 m) : aucun client si un policier en service est plus près
        -- zones interdites automatiques (rayon en u) : autour des PNJ et armureries de la police, des points d'apparition
        ZonesAuto   = { Police = 1500, Apparition = 800 },
        -- point de deal d'une organisation (lp_organisations) : clients plus fréquents, meilleur prix (+ taxe de l'organisation)
        Point       = { Intervalle = 0.8, Prix = 1.10 },
        -- nuit (lp_meteo) : clients plus fréquents, moins de témoins
        Nuit        = { Debut = 21, Fin = 6, Intervalle = 0.8, Temoin = 0.6 },
        -- risque de témoin à chaque vente : Base + chaleur du coin (case de Case u de côté)
        Temoin      = { Base = 4, ParVente = 3, Max = 40, BaisseMinute = 1, Case = 1500 },
        -- policier infiltré : Chance % des clients ; FauxIndice % des vrais clients disent aussi une phrase louche
        Infiltre    = { Chance = 10, FauxIndice = 15, Delai = 10 },   -- 1.6.7 : 3,3 → 10 % (≈ 1 client sur 10), faux indices 10 → 15 %
        Stock       = { weed = 5000, meth = 1000 },   -- g maximum portés (sachets)
        -- 1.9.0 — pochons faits à la main (lp_dealer) : vrais objets du sac, vendus au four comme l'ancien stock.
        -- Prix = € par pochon bien dosé (parfait ou correct) ; un pochon mal dosé vaut Prix × Rate. Les bien dosés partent d'abord.
        -- Prix calés sur ≈ 20 000 €/h de gain net pour un dealer (≈ 60 pochons vendus par heure) : À CONFIRMER, avec le prix des colis.
        -- 1.11.0 : repère du fournisseur demandé au téléphone (clic droit → « Localiser »). Duree en s ; il s'efface à Arrivee u du PNJ.
        Repere = { Duree = 300, Arrivee = 200 },
        Pochons = {
            Actif   = true,
            Demande = { 1, 3 },       -- pochons demandés par un client
            Prix    = { weed = 400, resine = 450, meth = 550, cocaine = 700 },
            Rate    = 0.6,
            -- 1.9.1 : prix d'un colis (10 pochons) chez le fournisseur PNJ, ≈ 40 % de sa valeur de rue. Délai entre deux achats : Fournisseur.Delai.
            Colis   = { weed = 1600, resine = 1800, meth = 2200, cocaine = 2800 },
            Unite   = { defaut = { "un pochon", "%d pochons" }, resine = { "une barrette", "%d barrettes" } },
        },
        PerteMort   = true,         -- le stock de rue est perdu à la mort
        -- fournisseur PNJ (1.6.2) : la weed arrive en BOCAL dans le sac à dos (weed) (variété ci-dessous), la meth en CAISSE
        -- posée à côté du dealer (type zmlab2, qualité 100 %) ; prix = valeur réelle × Cout (valeur : repli si l'addon manque)
        Fournisseur = {
            weed = { lot = 500, valeur = 2.3, nom = "Weed", variete = "OG Kush" },
            meth = { lot = 100, valeur = 10,  nom = "Meth", type = 1 },
            Cout = 0.70,            -- 1.7.5 : 0,95 → 0,70 (marge de rue ≈ 5 000 €/h sans producteur)
            Delai = 30,             -- s entre deux achats
            Modele = "models/player/Group03/male_07.mdl",
        },
        ConditionnerDistance = 120, -- u : caisses de meth prises autour du dealer
        Modeles = {                 -- tenues des clients (contenu du jeu de base)
            "models/player/Group01/male_01.mdl", "models/player/Group01/male_02.mdl", "models/player/Group01/male_03.mdl",
            "models/player/Group01/male_04.mdl", "models/player/Group01/male_05.mdl", "models/player/Group01/male_06.mdl",
            "models/player/Group01/male_07.mdl", "models/player/Group01/male_08.mdl", "models/player/Group01/male_09.mdl",
            "models/player/Group01/female_01.mdl", "models/player/Group01/female_02.mdl", "models/player/Group01/female_03.mdl",
            "models/player/Group01/female_04.mdl", "models/player/Group01/female_06.mdl",
            "models/player/Group02/male_02.mdl", "models/player/Group02/male_04.mdl", "models/player/Group02/male_06.mdl",
            "models/player/Group02/male_08.mdl",
        },
        -- 1.6.7 : beaucoup plus de phrases (jamais deux fois la même d'affilée pour un même dealer) ; %d = grammes
        Phrases = {
            weed = {
                "Salut… t'aurais %d g de beuh ?", "Bonsoir. %d g, discrètement s'il te plaît.", "On m'a dit que je te trouverais ici. %d g ?",
                "Mets-moi %d g, je suis pressé.", "C'est toi qui as de la verte ? Il m'en faut %d g.", "Hé, %d g pour ce soir, c'est faisable ?",
                "Je cherche %d g, un pote m'a filé ton contact.", "Bon, %d g et je disparais.", "T'as de la bonne ? Je prends %d g.",
                "Excuse-moi… tu vends de l'herbe ? %d g.", "Pour une soirée chez moi : %d g, s'il te plaît.", "Comme d'hab', %d g.",
                "Je suis pas d'ici, mais il paraît que t'en as. %d g ?", "Vite fait : %d g, j'ai le liquide sur moi.",
                "T'as quoi comme beuh ? Je vais te prendre %d g.", "Mon frère m'envoie, il veut %d g.", "Psst… %d g, on fait ça vite.",
                "J'ai eu une semaine de fou. %d g, pitié.", "Tu me fais %d g ? Je reviendrai, promis.",
            },
            meth = {
                "T'as de la glace ? %d g.", "Il me faut %d g de cristal, vite.", "%d g de meth, c'est possible ?", "Un pote m'envoie. %d g de cristal ?",
                "Je tremble, là… %d g, s'il te plaît.", "T'as du bleu ? %d g.", "%d g de cristal, et je ne t'ai jamais vu.",
                "Je bosse de nuit, il me faut %d g pour tenir.", "Du cristal, %d g, j'ai l'argent.", "On m'a dit que t'avais de la glace. %d g ?",
                "Dépêche, %d g de meth, je suis suivi… nan je rigole.", "%d g. Ta came, elle est propre ?",
            },
            -- 1.9.0 — pochons : %s = « un pochon », « 2 pochons », « une barrette »…
            pochon_weed = {
                "Salut… t'aurais %s de beuh ?", "Mets-moi %s de verte, je suis pressé.", "On m'a dit que je te trouverais ici. %s d'herbe ?",
                "C'est toi qui as de la bonne ? Je prends %s.", "Comme d'hab' : %s de beuh.", "Psst… %s de weed, on fait ça vite.",
                "Pour une soirée chez moi : %s d'herbe, s'il te plaît.", "Vite fait : %s de beuh, j'ai le liquide sur moi.",
                "J'ai eu une semaine de fou. %s de verte, pitié.", "Mon frère m'envoie, il veut %s de weed.",
            },
            pochon_resine = {
                "T'as du shit ? Il m'en faut %s.", "Salut, %s de résine, c'est faisable ?", "Je cherche %s, un pote m'a filé ton contact.",
                "Mets-moi %s, et du bon, pas du pneu.", "Comme d'hab', %s.", "T'as du marron ? Je prends %s.",
                "Bonsoir. %s, discrètement s'il te plaît.", "On partage à plusieurs ce soir : %s.",
            },
            pochon_meth = {
                "T'as de la glace ? %s.", "Il me faut %s de cristal, vite.", "Un pote m'envoie. %s de cristal ?",
                "Je tremble, là… %s, s'il te plaît.", "T'as du bleu ? %s.", "%s de cristal, et je ne t'ai jamais vu.",
                "Je bosse de nuit, il me faut %s de meth pour tenir.", "Du cristal, %s, j'ai l'argent.",
            },
            pochon_cocaine = {
                "T'as de la blanche ? %s.", "Bonsoir. %s de coke, c'est pour une soirée.", "Il me faut %s de C, je paie tout de suite.",
                "On m'a dit que t'avais de la bonne poudre. %s ?", "%s de coke, et on ne s'est jamais vus.", "Vite, %s de blanche, mon taxi attend.",
                "C'est pour fêter un contrat : %s de coke.", "T'as de la neige ? Je prends %s.",
            },
            pochon_defaut = { "Salut, il m'en faudrait %s.", "T'as ce qu'il faut ? %s.", "Mets-moi %s, je suis pressé." },
            pochon_louche = {
                "Salut… euh, t'as de la bonne ? Ça vient d'où, ta marchandise ? %s.",
                "Bonjour monsieur, je voudrais %s de… produit. Vous en vendez souvent ici ?",
                "Tranquille ? %s. Tu bosses pour qui, au fait ?", "%s. Et sinon, t'as un fournisseur régulier ?",
                "Je prendrais bien %s. Tu fais ça depuis longtemps ?", "%s s'il vous plaît. Vous êtes là tous les soirs ?",
                "%s. Tu les prépares toi-même, tes pochons ?", "Il me faudrait %s. C'est quoi ton nom, déjà ?",
                "%s. Tu peux me montrer d'où tu sors tout ça ?", "Bonsoir, %s. On peut se revoir demain, même heure ?",
            },
            louche = {
                "Salut… euh, t'as de la bonne ? Ça vient d'où, ta marchandise ? %d g.",
                "Bonjour monsieur, je voudrais %d g de… produit. Vous en vendez souvent ici ?",
                "Tranquille ? %d g. Tu bosses pour qui, au fait ?", "%d g. Et sinon, t'as un fournisseur régulier ?",
                "Je prendrais bien %d g. Tu fais ça depuis longtemps ?", "%d g s'il vous plaît. Vous êtes là tous les soirs ?",
                "Il me faudrait %d g. C'est quoi ton nom, déjà ?", "%d g. Tu en as beaucoup, en stock ?",
                "Je cherche %d g… et éventuellement plus, si ton patron est d'accord.", "Bonsoir, %d g. On peut se revoir demain, même heure ?",
                "%d g. Tu peux me montrer d'où tu sors tout ça ?", "Salut l'ami, %d g. Tu connais du monde dans le quartier ?",
            },
        },
        -- 1.7.3 : échange en 1re personne. Sachet (construit par le script) et billets (modèle d'argent DarkRP) tenus entre le pouce et
        -- l'index de la main droite (modèle de vue c_grenade), orientés comme le bras : pos = { avant, droite, haut } depuis la pince,
        -- ang = { pitch, yaw, roll }. Réglage en jeu : lp_deal_vue_test [meth] (aperçu), lp_deal_vue_reglage, lp_deal_vue_debug 1.
        Vue = {
            sachet  = { pos = { 0.6, 0, -1.6 }, ang = { 0, -12, 6 }, taille = 1 },     -- pendu sous la pince, tenu par le zip
            billets = { pos = { 0.5, -1.4, -0.6 }, ang = { 0, -15, 10 }, taille = 1 }, -- taille 1 = liasse de ≈ 6 u de long
            -- 1.9.0 : vrai modèle du pochon (lp_dealer), pendu sous la pince ; longueur = taille à l'écran (u) quel que soit le produit.
            -- Aperçu : lp_deal_vue_test pochon weed|meth|cocaine|resine ; réglage : lp_deal_vue_reglage pochon …
            pochon  = { pos = { 0.6, 0, -1.6 }, ang = { 0, -12, 6 }, taille = 1, longueur = 3.6, dos = false },   -- dos = true si le pochon montre son envers
            Camera  = { tangage = 2.5, fov = 5 },    -- 1.10.0 : le regard descend (degrés) et la vue se resserre (degrés de champ) pendant l'échange ; 0 = désactivé
            lache = 0.52, momentBillets = 0.60, rangeBillets = 0.97,
            -- Geste (3 s) : { moment 0-1, avant, droite, haut, tangage, lacet, roulis } (unités / degrés autour de l'œil).
            -- Rotations surtout (lacet + = vers le centre, tangage + = vers le haut), translations ≤ 3 u (au-delà : bout de manche visible).
            -- monte (léger dépassement) → présente vers le centre → tend vers le client → il tire, la main suit puis se retire →
            -- attend, reçoit les billets → les ramène → les range (descend).
            Cles = {
                { 0.00, 0,   0, -1.5, -24, -4,   0 },
                { 0.12, 0,   0,  0.2, 1.5, 0.5,  0 },
                { 0.18, 0,   0,    0,   0,   0,  0 },
                { 0.23, 0.2, 0,  0.1,   1,   1,  5 },      -- 1.10.0 : il montre le pochon (petit quart de tour du poignet, aller…
                { 0.27, 0.3, 0,  0.2, 1.5,   2, -5 },      -- …et retour)
                { 0.30, 0.5, 0,  0.3,   2,   3, -2 },
                { 0.44, 2.5, 0,  0.6,   6,  11, -4 },
                { 0.49, 3.2, 0,  0.7, 6.5,  12, -4 },
                { 0.53, 2.2, 0,  0.6,   6,  12, -5 },
                { 0.57, 2.2, 0,  0.6,   5,  11, -6 },
                { 0.64, 2.7, 0,  0.6, 5.5, 11.5, -6 },
                { 0.76, 0.6, 0,  0.2,   2,   4, -2 },
                { 0.84, 0,   0,    0,   0,   0,  0 },
                { 1.00, 0,   0, -1.5, -24, -6,   0 },
            },
        },
    },

    ---------------------------------------------------------------- VOL DE MARCHANDISE (1.8.0, 21/12/2026)
    -- Décisions de l'utilisateur (21/12) : on vole la marchandise FINIE (caisses / sachets de meth, bocaux de weed),
    -- on la revend à un receleur PNJ à prix cassé ; le propriétaire doit être connecté. Pas de délai, pas de policiers.
    Vol = {
        Actif    = true,
        Taux     = 30,            -- % de la valeur pleine (qualité comprise) payé par le receleur
        Distance = 220,           -- u : marchandise posée à moins de cette distance du receleur
        Delai    = 3,             -- s entre deux ventes d'un même joueur
        Modele   = "models/player/Group03/male_09.mdl",
        Nom      = "Receleur",
        Classes  = { zmlab2_item_crate = "meth", zmlab2_item_meth = "meth", zgo2_jar = "weed" },
        PrevenirProprietaire = true,   -- le volé reçoit une notification quand sa marchandise est revendue
    },
}

-- 1.12.0 — le Dealer ne fait plus que le nouveau parcours (colis du fournisseur → pochons sur sa table → four) quand lp_dealer
-- est installé : il ne revend plus les bocaux des producteurs ni la meth des chimistes aux PNJ grossistes.
function LPIllegal.DealerPochons()
    local k = LPIllegal.Config.Deal.Pochons
    return LPDealer ~= nil and k ~= nil and k.Actif == true
end

