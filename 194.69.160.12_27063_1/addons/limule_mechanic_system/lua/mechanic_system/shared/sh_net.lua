-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/mechanic_system/shared/sh_net.lua
-- LBDH : messages réseau du système de mécanique (LimuleLib v3, schémas typés), déclarés des deux côtés.
-- Avant : LimuleMechanic_StartRepair / _RepairSuccess / _RequestDiagnostics / _SendDiagnostics en net.* brut, et la
-- réussite était DÉCIDÉE PAR LE CLIENT (il suffisait d'envoyer RepairSuccess 4 s après StartRepair).
-- Maintenant : le serveur commence la réparation (clic de l'arme, trace serveur), tire le mini-jeu et sa
-- solution, juge chaque coup du joueur et applique la réparation. Le client n'envoie que des coups et l'abandon.
-- Noms complets : lbdh_mecano.minijeu / retour / diag (S->C), lbdh_mecano.coup / annuler (C->S).
local M = LimuleMechanic
local A = M.A

-- Mini-jeu à jouer. Tous les champs voyagent (listes vides quand le jeu n'en a pas besoin) :
--   boulons : zones (début de la zone dorée de chaque boulon, 0..1), largeur ; fautesMax = ratés qui font rater ;
--   cablage : gauche / droite (couleur de chaque borne et de chaque fil, indices de M.FILS) ;
--   diag    : manches (symptôme, organes proposés : indices de M.SYMPTOMES / M.ORGANES) — la bonne réponse ne
--             voyage pas ;
--   roue    : n écrous, maintien (s).
A.Net.Message("minijeu", {
    dir = "toClient",
    schema = {
        id = "u32",
        jeu = "u8",
        genre = "u8",
        limite = "f32",
        fautesMax = "u8",
        n = "u8",
        zones = { "list", "f32", 8 },
        largeur = "f32",
        gauche = { "list", "u8", 8 },
        droite = { "list", "u8", 8 },
        manches = { "list", { symptome = "u8", organes = { "list", "u8", 8 } }, 8 },
        maintien = "f32",
    },
})

-- Verdict du serveur sur un coup (ok, élément a/b jugé), avancement, erreurs ; fini = le mini-jeu est clos
-- (reussi, sinon raison = indice de M.RAISON). Sert aussi à fermer la fenêtre quand le serveur arrête tout.
A.Net.Message("retour", {
    dir = "toClient",
    schema = {
        id = "u32",
        ok = "bool",
        a = "u8",
        b = "u8",
        etape = "u8",
        fautes = "u8",
        fini = "bool",
        reussi = "bool",
        raison = "u8",
    },
})

-- Diagnostic (clic droit) : ce que le serveur sait VRAIMENT du véhicule (plus de composants inventés).
-- feu : 0 rien, 1 fumée, 2 feu ; rouesTotal = 0 : sans roues. LBDH : plus de « moteur » (simple redite de pv / pvMax).
A.Net.Message("diag", {
    dir = "toClient",
    schema = {
        ent = "ent",
        genre = "u8",
        pv = "f32",
        pvMax = "f32",
        carburant = "f32?",
        carburantMax = "f32?",
        roues = "u8",
        rouesTotal = "u8",
        feu = "u8",
    },
})

-- Client -> serveur : un coup du mini-jeu en cours. Sens de a, b, t selon le jeu :
--   boulons : a = boulon visé, t = temps (s) depuis le départ de l'aiguille sur le poste du joueur ;
--   cablage : a = borne, b = fil ;  diag : a = manche, b = organe proposé (1..4) ;  roue : a = écrou.
-- Ouvert à tous (le handler vérifie la session, l'id, l'étape, les bornes et le temps) ; ~8 coups/s au plus.
A.Net.Message("coup", {
    dir = "toServer", rate = 12, maxBytes = 24, alive = true, public = true,
    schema = { id = "u32", a = "u8", b = "u8", t = "f32" },
})

-- Client -> serveur : abandon du mini-jeu (croix, Échap, bouton Abandonner).
A.Net.Message("annuler", {
    dir = "toServer", rate = 3, maxBytes = 12, public = true,
    schema = { id = "u32" },
})

