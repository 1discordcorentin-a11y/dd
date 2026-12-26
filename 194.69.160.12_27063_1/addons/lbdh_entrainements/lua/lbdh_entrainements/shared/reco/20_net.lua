-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/reco/20_net.lua
-- shared/reco/20_net.lua : messages réseau du stand de tir et du repérage (noms complets lbdh_entr.reco.*).
-- Même schéma des deux côtés (fichier shared). Le client ne déclare jamais un résultat : il demande un exercice,
-- remet un rapport (case, distance, nature) que le serveur juge, ou (staff) teste les cibles.
local E = LBDH_ENTR
local A = E.A

-- S -> C : ouvrir la fenêtre du stand. Distances dans l'unité du stand (yards si unite : stand américain).
-- `poste` est l'entité du stand (lbdh_entr_stand_us / _all).
A.Net.Message("reco.ouvrir", {
    dir = "toClient",
    schema = {
        poste = "ent",
        staff = "bool",
        enCours = "bool",        -- ce joueur a un exercice reco en cours
        unite = "bool",          -- true = yards / pouces
        camp = "u8",             -- 1 = stand américain, 2 = stand allemand
        occupant = "str(96)?",   -- le poste sert déjà à quelqu'un d'autre
        stand = { "list", { d = "u16", modele = "u8" }, 48 },
        secteur = "u8",          -- emplacements possibles de cibles cachées (0 = pas de repérage ici) ; les cibles
                                 -- elles-mêmes sont tirées au lancement : ni distance ni modèle, ce sont les réponses
    },
})

-- C -> S : commencer un exercice au poste (mode 1 stand, 2 repérage, 3 épreuve ; niveau 1..3).
A.Net.Message("reco.lancer", {
    dir = "toServer", rate = 1, maxBytes = 16, alive = true,
    schema = { poste = "ent", mode = "u8", niveau = "u8" },
})

-- C -> S (staff, perm lbdh_entr.placer) : 1 = essai de levée des silhouettes, 2 = aperçu de cibles cachées,
-- 3 = recalculer le couloir, 4 = retirer le stand.
A.Net.Message("reco.reglage", {
    dir = "toServer", perm = "placer", rate = 1, maxBytes = 16, alive = true,
    schema = { poste = "ent", action = "u8" },
})

-- S -> C : phase de l'exercice (0 aucune, 1 stand, 2 repérage). Le client masque le télémètre en repérage.
A.Net.Message("reco.phase", {
    dir = "toClient",
    schema = { phase = "u8", unite = "bool", niveau = "u8" },
})

-- S -> C : début (actif) ou fin d'une exposition. forme 1 silhouette, 2 cible ronde ; h, w : taille du panneau et
-- dist dans l'unité du joueur (cm/pouces, m/yards).
A.Net.Message("reco.expo", {
    dir = "toClient",
    schema = { i = "u8", n = "u8", actif = "bool", forme = "u8", h = "u16", w = "u16", visee = "u8", dist = "u16", coups = "u8" },
})

-- S -> C : un coup observé par le moniteur. res = LBDH_ENTR.Reco.RES ; dx (droite +), dy (haut +) depuis le point
-- visé, en cm ou pouces ; annonce déjà traduite.
A.Net.Message("reco.tir", {
    dir = "toClient",
    schema = { i = "u8", k = "u8", res = "u8", dx = "i16", dy = "i16", obs = "bool", pts = "u8", annonce = "str(200)" },
})

-- S -> C : une cible cachée vient d'être repérée : ouvrir le rapport. Grille vue du SERVEUR (mêmes cases que le juge) :
-- maCase, cols, rows ; fx, fy = position du joueur dans sa case (0..255 depuis le coin haut-gauche) ;
-- azimut en dixièmes de degré (absent au niveau 3) ; ligne = tracer la visée (niveau 1).
A.Net.Message("reco.repere", {
    dir = "toClient",
    schema = {
        n = "u8", trouvees = "u8", total = "u8",
        maCase = "str(8)", cols = "u8", rows = "u16", fx = "u8", fy = "u8",
        caseM = "u16", azimut = "u16?", ligne = "bool",
    },
})

-- C -> S : rapport d'observation pour la cible n. Le serveur juge et répond par reco.resultat.
A.Net.Message("reco.rapport", {
    dir = "toServer", rate = 2, maxBytes = 32, alive = true,
    schema = { n = "u8", case = "str(8)", distance = "u16", nature = "u8" },
})

-- S -> C : jugement d'un rapport. qc, qd : 0 juste, 1 proche, 2 faux (qd 3 : annulée, télémètre) ; qn : nature juste.
A.Net.Message("reco.resultat", {
    dir = "toClient",
    schema = { n = "u8", qc = "u8", qd = "u8", qn = "bool", pts = "u8", texte = "str(240)" },
})

