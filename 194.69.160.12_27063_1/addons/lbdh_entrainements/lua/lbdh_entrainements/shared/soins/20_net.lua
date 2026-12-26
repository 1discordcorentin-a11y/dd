-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/soins/20_net.lua
-- shared/soins/20_net.lua : messages réseau du poste de secours (noms complets lbdh_entr.soins.*), même schéma des
-- deux côtés. Les largeurs ne sont plus écrites à la main : listes bornées par les tables (zones, mesures), masques
-- de gestes en u32 (10_donnees.lua refuse une catégorie de plus de 31 gestes : bit.lshift(1, 31) est négatif). Les textes partent déjà traduits dans
-- la langue du médecin. Chaque message client a un débit et une taille bornés ; le serveur revérifie tout (lit,
-- médecin attitré, distance, état du blessé) dans server/soins/20_poste.lua et refuse par Limule.Net.Reject.
local E = LBDH_ENTR
local A = E.A
local B = E.Soins

B.MESURES = { "pouls", "fr", "ta", "consc", "temp", "doul" }
B.MesureIndex = {}
for i, k in ipairs(B.MESURES) do B.MesureIndex[k] = i end

B.JournalParEnvoi = 60   -- lignes de journal au plus par message d'état
B.TrouveesMax = 16

-- === Serveur -> client ===========================================================

-- Lit vide : fenêtre de choix du niveau. attente = secondes avant la prochaine demande permise.
A.Net.Message("soins.choix", {
    dir = "toClient",
    schema = { lit = "ent", max = "u8", attente = "u16", camp = "str(16)" },
})

-- Ouverture de l'écran du médecin (suivie d'un état complet).
A.Net.Message("soins.ouvrir", {
    dir = "toClient",
    schema = {
        lit = "ent", faction = "str(16)", nom = "str(96)", unite = "str(96)",
        arrivee = "u32", ficheAvant = "bool", niveau = "u8", diag = "str(400)",
    },
})

-- État du blessé, chaque seconde tant que l'écran est ouvert, et après chaque geste. Journal en différentiel.
A.Net.Message("soins.etat", {
    dir = "toClient",
    schema = {
        lit = "ent",
        heure = "u32",
        texte = "str(1000)",
        conscience = "u8",
        mesures = { "list", { k = "u8", v = "str(64)", age = "u16" }, #B.MESURES },
        trouvees = { "list", { zone = "u8", type = "u8", garrot = "bool", comp = "bool", soins = "str(300)" }, B.TrouveesMax },
        masquesZone = { "list", "u32", #B.Zones },
        masqueExam = "u32",
        masqueSoins = "u32",
        compression = "bool",
        enCours = "str(160)?",
        prog = "u8",
        face = "bool",
        coupe = "u32",
        position = "u8",
        couverture = "bool",
        perfusion = "bool",
        fiche = { ecrit = "bool", morph = "str(200)", garrot = "str(300)", serum = "str(32)", dispo = "u8", fin = "bool" },
        journalDe = "u16",
        journal = { "list", { h = "u32", c = "u8", t = "str(600)" }, B.JournalParEnvoi },
    },
})

-- Début d'un comptage de 15 s (pouls ou respiration). bpm sert à l'animation (enjeu faible : la justesse du
-- comptage ne compte pas dans la note, seule la mesure prise rapporte).
A.Net.Message("soins.compter", {
    dir = "toClient",
    schema = { lit = "ent", pouls = "bool", bpm = "u8" },
})

-- Le lit se libère : l'écran du médecin se ferme (jamais le débriefing, qui est une autre fenêtre).
A.Net.Message("soins.fermer", {
    dir = "toClient",
    schema = { lit = "ent" },
})

-- === Client -> serveur ===========================================================

-- Demande d'un blessé d'entraînement sur un lit vide.
A.Net.Message("soins.demander", {
    dir = "toServer", rate = 1, maxBytes = 16, alive = true,
    schema = { lit = "ent", niveau = "u8" },
})

-- Un geste (zone = 0 pour un geste général).
A.Net.Message("soins.action", {
    dir = "toServer", rate = 6, maxBytes = 16, alive = true,
    schema = { lit = "ent", action = "u8", zone = "u8" },
})

-- Fin d'un comptage : nombre compté en 15 s.
A.Net.Message("soins.compte", {
    dir = "toServer", rate = 2, maxBytes = 16, alive = true,
    schema = { lit = "ent", n = "u8" },
})

-- Fiche : op 0 = enregistrer le diagnostic, 1 = reporter les soins, 2 = changer la décision, 3 = signer.
A.Net.Message("soins.fiche", {
    dir = "toServer", rate = 4, maxBytes = 440, alive = true,
    schema = { lit = "ent", op = "u8", dispo = "u8", diag = "str(400)" },
})

-- Fermeture de l'écran (Échap, croix, distance) : le diagnostic tapé part avec.
A.Net.Message("soins.quitter", {
    dir = "toServer", rate = 3, maxBytes = 440,
    schema = { lit = "ent", diag = "str(400)" },
})

