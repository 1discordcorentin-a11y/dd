-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/20_net.lua
-- shared/20_net.lua : messages réseau de la BASE, déclarés des deux côtés avec le même schéma (les champs voyagent
-- triés par nom). Les jeux déclarent les leurs dans shared/<jeu>/ par LBDH_ENTR.A.Net.Message.
-- Noms complets : lbdh_entr.bandeau (S->C), lbdh_entr.debrief (S->C), lbdh_entr.abandon (C->S).
-- Les textes partent DÉJÀ traduits dans la langue du joueur (LBDH_ENTR.Texte(x, ply) côté serveur) : chaînes
-- courtes, pas de variables sur le réseau (un débriefing de 80 lignes reste sous 30 Ko).
local E = LBDH_ENTR
local A = E.A

-- Bandeau d'exercice en haut de l'écran. session = une session est ouverte ; actif = false : bandeau caché (les
-- autres champs sont alors ignorés).
-- reste / total : secondes (relatif, insensible à l'écart d'horloge client-serveur) ; total sert à l'anneau.
A.Net.Message("bandeau", {
    dir = "toClient",
    schema = {
        session = "bool",
        actif = "bool",
        jeu = "str(32)",
        titre = "str(200)",
        consigne = "str(400)",
        reste = "f32?",
        total = "f32?",
        compteur = "str(32)?",
    },
})

-- Débriefing de fin d'exercice (note, bilan, récompenses). Tout est calculé par le serveur.
A.Net.Message("debrief", {
    dir = "toClient",
    schema = {
        jeu = "str(32)",
        note = "u8",
        reussi = "bool",
        titre = "str(200)",
        duree = "u16",
        lignes = { "list", {
            texte = "str(300)",
            points = "i16?",
            ok = "bool?",
            entete = "bool?",
        }, E.Config.LignesMax },
        xpSpe = "u32",
        xp = "u32",
        points = "u16",
        plafonne = "bool",
        plafondPoints = "bool",
        sousSeuil = "bool",
        seuil = "u8",
        parHeure = "u8",
    },
})

-- Client -> serveur : abandonner l'exercice en cours. Ouvert à tous (le handler vérifie la session) ; débit bas.
A.Net.Message("abandon", {
    dir = "toServer", rate = 2, maxBytes = 16, public = true,
    schema = {},
})

