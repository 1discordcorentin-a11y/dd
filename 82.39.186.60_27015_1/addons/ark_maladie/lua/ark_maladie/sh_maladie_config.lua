-- oink.industries
-- lua source: addons/ark_maladie/lua/ark_maladie/sh_maladie_config.lua
-- ───────────────────────────────────────────────────────────────
-- LA MALADIE, SES CHIFFRES. Donnees pures, aucune logique. Toutes les valeurs
-- de depart sont des propositions : le panel d'equilibrage (categorie
-- « Maladie ») et la commande maladie_regler les changent sans redemarrer.
-- ───────────────────────────────────────────────────────────────

ARK_MALADIE = ARK_MALADIE or {}

ARK_MALADIE.Config = {
    diffusion = {
        rayon        = 11811,   -- 300 m (39,37 u/m). Reglable bonbonne par bonbonne.
        rayon_min    = 500,
        rayon_max    = 16384,
        demi_hauteur = 3937,    -- 100 m au-dessus et en dessous du point de pose
        duree_totale = 1200,    -- trois vagues et deux repits. Garde-fou : la bonbonne s'arrete ici quoi qu'il arrive
        intervalle   = 60,      -- secondes de repit entre deux vagues
        vagues = {
            -- duree : secondes. intervalle : secondes entre deux tirages d'un
            -- meme joueur. chance : tomber malade (0 a 1). aggravation : un
            -- malade prend un stade (0 a 1). teinte : force du voile a l'ecran.
            { duree = 360, intervalle = 60, chance = 0.05, aggravation = 0,    teinte = 0.35 },
            { duree = 360, intervalle = 45, chance = 0.10, aggravation = 0.05, teinte = 0.55 },
            { duree = 360, intervalle = 30, chance = 0.20, aggravation = 0.10, teinte = 0.75 },
        },
    },

    bonbonne = {
        max_actives      = 3,       -- plafond strict : chaque bonbonne est transmise a tous
        modele           = "models/props_junk/propane_tank001a.mdl",
        variante_defaut  = "respiratoire",
        portee_pose      = 120,     -- le sol vise doit etre a portee de bras
        pente_max_z      = 0.7,     -- normale minimale d'un sol ou poser
        recharge_pose    = 2,       -- secondes entre deux essais de pose
        animation        = "ark_sceau_barriere_pose",
        duree_animation_defaut = 1.2,  -- seulement si l'animation ne rend aucune duree
        son_boucle       = "ambient/gas/steam_loop1.wav",
        son_niveau       = 68,
        son_pose         = "ambient/gas/steam2.wav",
    },

    contamination = {
        pas               = 2,       -- cadence du timer unique de contamination
        attente_aggravation = 600,   -- secondes minimum entre deux aggravations
        stade_initial     = 1,
    },

    symptomes = {
        pas            = 2,          -- cadence du timer unique de symptomes
        pause_globale  = 45,         -- jamais deux symptomes rapproches
        delai_premier  = 60,         -- rien juste apres la contamination
        sauvegarde     = 60,         -- progression ecrite en base, au plus souvent
        plancher_chakra = 0.15,      -- part du chakra maximum jamais retiree
        plancher_faim   = 15,        -- la faim a 0 finit par blesser : on s'arrete avant
        tremble_amplitude = 0.6,     -- degres de visee au maximum
        tremble_frequence = 7,
    },

    -- D3 : la maladie survit a tout. Mettre un de ces trois a false guerit le
    -- personnage dans ce cas precis.
    persistance = {
        garder_a_la_mort         = true,
        garder_a_la_reapparition = true,
        garder_a_la_reconnexion  = true,   -- reconnexion et redemarrage serveur
    },

    gaz = {
        cadence        = 2.5,    -- renouvellement des bouffees autour de la camera
        bouffees       = 3,      -- budget fixe, partage par toutes les bonbonnes
        duree_bouffee  = 3,
        traine_bouffee = 3,
        anneau_min     = 450,
        anneau_max     = 900,
        hauteur        = 60,
        nuage_cadence  = 5,
        nuage_duree    = 4,
        nuage_traine   = 3,
        nuage_distance = 6000,   -- le nuage du point de pose se voit de loin, pas de partout
        systeme        = "arkaia_ayatsuri_zone_poison_2",
        fx_teinte      = "maladie_gaz",
    },

    -- Numerote par nom trie (voir sh_maladie.lua) : le reseau ne porte qu'un numero.
    -- fx : entree du catalogue ARK_FX, jouee chez le malade seul.
    -- voisins : sons entendus autour de lui (EmitSound serveur, niveau modere).
    -- son_local : son pour lui seul. dsp : audition attenuee, breve.
    catalogue = {
        toux         = { fx = "maladie_secousse", voisins = { "ark_cough.wav", "ambient/voices/cough1.wav", "ambient/voices/cough3.wav" }, niveau = 65 },
        eternuement  = { fx = "maladie_secousse", voisins = { "ambient/voices/cough2.wav" }, niveau = 62, pitch = 135 },
        essoufflement = { fx = "maladie_flou", voisins = { "ambient/voices/cough4.wav" }, niveau = 55, pitch = 85, sprint = true },
        perte_chakra = { fx = "maladie_flou" },
        fatigue      = { fx = "maladie_flou", ralenti = true },
        faim         = { son_local = "npc/barnacle/barnacle_digesting1.wav" },
        vomissement  = { fx = "maladie_nausee", voisins = { "npc/barnacle/barnacle_digesting2.wav" }, niveau = 66, faim = true },
        vertige      = { fx = "maladie_nausee", vertige = true },
        flou         = { fx = "maladie_flou" },
        bourdonnement = { son_local = "ambient/atmosphere/tone_alley.wav", dsp = 15 },
        tremblement  = { tremble = true },
    },

    -- Noms montres dans le dossier medical et aux commandes staff.
    variantes = {
        chakra = {
            nom = "Fievre du reseau de chakra",
            stades = {
                { duree = 1800, cout_chakra = 1.10, symptomes = {
                    { id = "flou",         chance = 0.6, cadence = { 240, 420 }, force = 0.4, duree = 5 },
                    { id = "perte_chakra", chance = 0.5, cadence = { 300, 480 }, force = 0.5, duree = 3, part = 0.05 },
                } },
                { duree = 2700, cout_chakra = 1.20, symptomes = {
                    { id = "perte_chakra", chance = 0.7, cadence = { 200, 360 }, force = 0.6, duree = 4, part = 0.10 },
                    { id = "fatigue",      chance = 0.5, cadence = { 240, 420 }, force = 0.5, duree = 8, ralenti = 0.85 },
                    { id = "flou",         chance = 0.5, cadence = { 240, 420 }, force = 0.6, duree = 6 },
                } },
                { cout_chakra = 1.35, symptomes = {
                    { id = "perte_chakra", chance = 0.8, cadence = { 150, 300 }, force = 0.8, duree = 5, part = 0.15 },
                    { id = "fatigue",      chance = 0.6, cadence = { 200, 360 }, force = 0.7, duree = 10, ralenti = 0.75 },
                    { id = "vertige",      chance = 0.4, cadence = { 300, 600 }, force = 0.7, duree = 4 },
                } },
            },
        },
        respiratoire = {
            nom = "Fievre respiratoire",
            stades = {
                { duree = 1800, symptomes = {
                    { id = "toux",        chance = 0.7, cadence = { 180, 360 }, force = 0.3, duree = 1 },
                    { id = "eternuement", chance = 0.5, cadence = { 240, 480 }, force = 0.3, duree = 1 },
                } },
                { duree = 2700, symptomes = {
                    { id = "toux",          chance = 0.8, cadence = { 120, 240 }, force = 0.5, duree = 1 },
                    { id = "essoufflement", chance = 0.6, cadence = { 240, 420 }, force = 0.4, duree = 15 },
                    { id = "faim",          chance = 0.4, cadence = { 420, 720 }, force = 0.3, duree = 3, quantite = 8 },
                } },
                { symptomes = {
                    { id = "toux",          chance = 0.9, cadence = { 90, 180 },  force = 0.7, duree = 2 },
                    { id = "essoufflement", chance = 0.7, cadence = { 180, 360 }, force = 0.6, duree = 25 },
                    { id = "vomissement",   chance = 0.4, cadence = { 420, 720 }, force = 0.6, duree = 3, quantite = 15 },
                } },
            },
        },
        sensorielle = {
            nom = "Fievre sensorielle",
            stades = {
                { duree = 1800, symptomes = {
                    { id = "flou",          chance = 0.6, cadence = { 240, 420 }, force = 0.4, duree = 5 },
                    { id = "bourdonnement", chance = 0.5, cadence = { 300, 540 }, force = 0.4, duree = 4 },
                } },
                { duree = 2700, symptomes = {
                    { id = "bourdonnement", chance = 0.6, cadence = { 240, 420 }, force = 0.6, duree = 6 },
                    { id = "tremblement",   chance = 0.6, cadence = { 240, 420 }, force = 0.5, duree = 6 },
                    { id = "flou",          chance = 0.5, cadence = { 240, 420 }, force = 0.6, duree = 6 },
                } },
                { symptomes = {
                    { id = "vertige",       chance = 0.5, cadence = { 240, 480 }, force = 0.7, duree = 5 },
                    { id = "tremblement",   chance = 0.7, cadence = { 180, 360 }, force = 0.8, duree = 8 },
                    { id = "bourdonnement", chance = 0.6, cadence = { 200, 360 }, force = 0.8, duree = 8 },
                } },
            },
        },
    },

    textes = {
        contamine = { "Malaise", "Vous avez respire quelque chose d'anormal. Vous ne vous sentez pas bien." },
        aggrave   = { "Malaise", "Votre etat s'aggrave. Consultez un medecin." },
        stade     = { "Malaise", "Les symptomes s'accentuent. Consultez un medecin." },
        gueri     = { "Traitement", "La fievre retombe : vous etes gueri." },
    },
}

