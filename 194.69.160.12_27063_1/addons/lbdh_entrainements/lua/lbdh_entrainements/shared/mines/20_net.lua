-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/mines/20_net.lua
-- shared/mines/20_net.lua : messages réseau du champ de mines (noms complets lbdh_entr.mines.*), même schéma des
-- deux côtés. Le serveur décide de tout : position des mines (jamais envoyée tant qu'elles sont cachées), signal
-- du détecteur (une intensité, pas de position), résultat de chaque geste de neutralisation, note.
-- Messages client -> serveur : schéma serré, débit bas, vérifiés dans le handler (session, bon champ, bonne mine,
-- distance, délai, bornes) avec Limule.Net.Reject en cas de refus.
local E = LBDH_ENTR
local A = E.A

-- S -> C : ouvrir la fenêtre du panneau (choix du niveau, réglages staff, ou exercice en cours).
A.Net.Message("mines.poste", {
    dir = "toClient",
    schema = {
        champ = "ent",
        largeur = "u8",
        profondeur = "u8",
        staff = "bool",
        occupe = "str(128)?",      -- pseudo de l'élève qui occupe le champ
        camp = "str(8)",           -- "us" | "german" : outils et mines de l'élève
        speOk = "bool",            -- la spécialité de l'élève reçoit l'XP de spécialité
        enCours = "bool",          -- l'élève a déjà l'exercice en cours sur ce champ
        session = "u32",           -- id de sa session (0 sans exercice), renvoyé par mines.rendre
        niveau = "u8",
        trouvees = "u8",
        traitees = "u8",
        total = "u8",              -- 0 = nombre de mines non annoncé
        reste = "u16",             -- s restantes
    },
})

-- C -> S : commencer l'exercice sur ce champ, au niveau choisi.
A.Net.Message("mines.commencer", {
    dir = "toServer", rate = 1, maxBytes = 32, alive = true,
    schema = { champ = "ent", niveau = "u8" },
})

-- C -> S : réglages du champ par le staff (perm lbdh_entr.placer, vérifiée avant lecture).
A.Net.Message("mines.regler", {
    dir = "toServer", rate = 2, maxBytes = 32, perm = "placer",
    schema = { champ = "ent", largeur = "u8", profondeur = "u8" },
})

-- C -> S : rendre le champ (terminer avant la fin du temps ; les mines non trouvées comptent comme manquées).
A.Net.Message("mines.rendre", {
    dir = "toServer", rate = 1, maxBytes = 16, alive = true,
    schema = { session = "u32" },
})

-- S -> C : intensité du détecteur (0..100), 5 fois par seconde au plus, seulement en session ; 255 = bobine hors
-- de la parcelle (le cadran le dit au lieu de se taire sans explication).
A.Net.Message("mines.signal", {
    dir = "toClient", unreliable = true,
    schema = { i = "u8" },
})

-- S -> C : l'exercice est fini (mines manquées montrées, débriefing dans quelques secondes) : la fenêtre de
-- neutralisation se ferme, les jalons s'effacent.
A.Net.Message("mines.fin", {
    dir = "toClient",
    schema = { session = "u32" },
})

-- S -> C : fenêtre de neutralisation d'une mine dégagée (état complet, textes déjà traduits).
A.Net.Message("mines.mine", {
    dir = "toClient",
    schema = {
        session = "u32",
        id = "u8",
        ouvrir = "bool",           -- true : ouvrir la fenêtre ; false : mettre à jour si elle est ouverte
        niveau = "u8",
        case = "str(8)",
        ident = "u8",              -- type choisi par l'élève (0 = pas encore)
        vrai = "u8",               -- vrai type, connu après l'identification (0 sinon)
        etat = "u8",               -- LBDH_ENTR.Mines.ETAT
        faits = { "list", "u8", 8 },          -- actions déjà faites (indices)
        journal = { "list", { t = "str(300)", ton = "u8" }, 24 },
    },
})

-- C -> S : identification de la mine (une fois).
A.Net.Message("mines.identifier", {
    dir = "toServer", rate = 2, maxBytes = 32, alive = true,
    schema = { session = "u32", id = "u8", type = "u8" },
})

-- C -> S : un geste de neutralisation.
A.Net.Message("mines.action", {
    dir = "toServer", rate = 4, maxBytes = 32, alive = true,
    schema = { session = "u32", id = "u8", action = "u8" },
})

