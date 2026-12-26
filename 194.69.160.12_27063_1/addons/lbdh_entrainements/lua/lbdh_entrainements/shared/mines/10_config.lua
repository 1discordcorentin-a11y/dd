-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/mines/10_config.lua
-- shared/mines/10_config.lua : réglages du champ de mines d'exercice (lot « mines »), connus des deux côtés.
-- Catalogue des mines (modèles existants : Winnie's Mines 2329203078, LBDH PROPS PACK 3775318930), actions de
-- neutralisation, niveaux, barème. Sources : scratchpad/sources_mines.md (TM-E 30-451 de 1945, T&TT 1943-44).
-- Ce qui n'y est pas sourcé (angle de sondage, portées en jeu, barème) est une RÈGLE D'EXERCICE.
local E = LBDH_ENTR
E.Mines = E.Mines or {}
local M = E.Mines

M.U = 52.49                 -- unités par mètre (1 u = 1,905 cm, « 400 m = 21 000 u »)
local U = M.U

-- === Mines ======================================================================
-- classe : "at" (antichar) ou "ap" (antipersonnel) ; metal : sonne au détecteur (la Schü-mine 42 n'a que son
-- détonateur en métal : muette, sources §1 et §3) ; pression : une sonde enfoncée à la verticale la fait jouer
-- (règle d'exercice) ; rayon : rayon de contact de la sonde (u) ; taille : longueur visée en u (modèle remis à
-- l'échelle, nil = modèle tel quel) ; camp : qui la pose.
M.Types = {
    { id = "tmi35",  camp = "german", classe = "at", metal = true,  pression = false, rayon = 12,
      modele = "models/tmi_35/tmi_35.mdl" },
    { id = "tmi42",  camp = "german", classe = "at", metal = true,  pression = false, rayon = 11,
      modele = "models/bfv/gadgets/ger_tellermine42.mdl" },
    { id = "tmi43",  camp = "german", classe = "at", metal = true,  pression = false, rayon = 11,
      modele = "models/codww2/equipment/tellermine 43.mdl" },
    { id = "smi35",  camp = "german", classe = "ap", metal = true,  pression = true,  rayon = 8,
      modele = "models/bfv/gadgets/ger_s-mine.mdl" },
    -- Boîte en bois de 120 x 90 x 45 mm : petite caisse allemande du PROPS PACK remise à 12 cm (À VÉRIFIER en jeu).
    { id = "schu42", camp = "german", classe = "ap", metal = false, pression = true,  rayon = 8,
      modele = "models/codww2/auto/ger_crate_ammo_box_sm_02.mdl", taille = 0.12 * U },
    { id = "m1a1",   camp = "us",     classe = "at", metal = true,  pression = false, rayon = 10,
      modele = "models/m1a1_mine/m1a1_mine.mdl" },
    { id = "m2",     camp = "us",     classe = "ap", metal = true,  pression = true,  rayon = 8,
      modele = "models/m2a1_mine/m2a1_mine.mdl" },
}
M.TypeIndex = {}
for i, t in ipairs(M.Types) do t.n = i M.TypeIndex[t.id] = i end

-- Leurres métalliques (sources : boîtes de conserve et éclats d'obus sonnent comme une mine). Pas d'entité tant
-- qu'ils ne sont pas déterrés.
M.Leurres = {
    { id = "boite", modele = "models/props_junk/garbage_metalcan001a.mdl" },
    { id = "eclat", modele = "models/gibs/metal_gib1.mdl" },
}

-- === Actions de neutralisation ======================================================
-- Ordre attendu (règle générale du TM-E 30-451 pour les mines AT, et S-mine) : chercher les dispositifs
-- anti-manipulation, couper les fils de piège / retirer l'allumeur secondaire, mettre l'allumeur en sûreté,
-- le dévisser, retirer le détonateur. Détruire sur place : T.Mi.Z.43, Schü-mine dont la goupille a bougé.
M.Actions = {
    { id = "chercher",   icone = "magnifying-glass" },
    { id = "couper",     icone = "scissors" },
    { id = "secondaire", icone = "hand-grabbing" },
    { id = "securiser",  icone = "lock-simple" },
    { id = "allumeur",   icone = "screwdriver" },
    { id = "detonateur", icone = "push-pin" },
    { id = "detruire",   icone = "fire", danger = true },
}
M.ActionIndex = {}
for i, a in ipairs(M.Actions) do a.n = i M.ActionIndex[a.id] = i end

-- État d'une mine pour le client (u8) et pour l'entité (NetworkVar Etat).
M.ETAT = { CACHEE = 0, REVELEE = 1, NEUTRALISEE = 2, DETRUITE = 3, DETRUITE_HORS = 4, SAUTEE = 5, MANQUEE = 6,
    LEURRE = 7 }

-- Ton d'une ligne du carnet (u8) : couleur et icône côté client.
M.TON = { INFO = 0, OK = 1, MAUVAIS = 2, ALERTE = 3, CONSEIL = 4 }

-- === Niveaux ====================================================================
-- mines : nombre ; leurres : nombre ; schu : Schü-mine 42 (min, max) ; pieges : fils de piège / allumeurs
-- secondaires ; z43 : une Tellermine à T.Mi.Z.43 ; goupille : chance qu'une Schü-mine ait sa goupille déplacée ;
-- bande : bande de sol ferreux ; temps : s ; mult : multiplicateur des récompenses ; total : nombre de mines
-- annoncé à l'élève ; conseils : le carnet propose l'étape suivante.
M.Niveaux = {
    { mines = { 3, 3 }, leurres = 2, schu = { 0, 0 }, fils = 0, secondaires = 0, z43 = false, goupille = 0,
      bande = false, temps = 480, mult = 0.8, total = true, conseils = true },
    { mines = { 5, 5 }, leurres = 4, schu = { 1, 1 }, fils = 1, secondaires = 0, z43 = false, goupille = 0.35,
      bande = false, temps = 600, mult = 1.0, total = true, conseils = false },
    { mines = { 6, 7 }, leurres = 6, schu = { 1, 2 }, fils = 1, secondaires = 2, z43 = true, goupille = 0.5,
      bande = true, temps = 720, mult = 1.25, total = false, conseils = false },
}

-- Mines tirées selon le camp de l'élève et le niveau (US : mines allemandes, et M1A1 / M2 au niveau 1 ;
-- Allemands : les leurs, et des mines US au niveau 3). Schü-mine ajoutée à part (niveaux 2-3).
M.Pools = {
    us     = { { "tmi35", "tmi42", "smi35", "m1a1", "m2" }, { "tmi35", "tmi42", "tmi43", "smi35" },
               { "tmi35", "tmi42", "tmi43", "smi35" } },
    german = { { "tmi35", "tmi42", "tmi43", "smi35" }, { "tmi35", "tmi42", "tmi43", "smi35" },
               { "tmi35", "tmi42", "tmi43", "smi35", "m1a1", "m2" } },
}

-- === Champ ======================================================================
M.Champ = {
    LargeurMin = 8, LargeurMax = 20, LargeurDefaut = 12,       -- m, le long du panneau
    ProfondeurMin = 4, ProfondeurMax = 10, ProfondeurDefaut = 6, -- m, derrière le panneau
    Recul = 1.0 * U,              -- la parcelle commence à 1 m derrière le panneau
    MargeEntree = 0.8 * U,        -- pas de mine dans les 80 premiers cm
    Ecart = 1.6 * U,              -- écart minimal entre deux objets enterrés
    Enfouie = 0.45,               -- part de la hauteur du modèle sous le sol une fois dégagée
    DistanceUse = 120,            -- u, [E] sur le panneau
    DistanceMine = 150,           -- u, neutraliser : rester près de la mine
    DistanceAbandon = 25 * U,     -- au-delà (depuis le bord), l'exercice est abandonné
    DureeRevelation = 20,         -- s, mines manquées montrées après la fin, AVANT le débriefing
    EcartSol = 300,               -- u, écart vertical maximal entre le sol d'un objet et le pied du panneau
}

-- === Outils =====================================================================
M.Detecteur = {
    -- Portées de jeu : environ 3 pieds sur une mine métallique moyenne (Frankfort, T&TT n°24) ; plus court sur
    -- une petite pièce. Sensibilité basse : portée x 0,65, sol ferreux presque muet (T&TT n°39).
    Portee = { at = 0.9 * U, ap = 0.6 * U, boite = 0.55 * U, eclat = 0.4 * U },
    Poids = { at = 1.0, ap = 0.85, boite = 0.8, eclat = 0.6 },
    FacteurBas = 0.65,
    Bande = { haute = 0.40, basse = 0.10, largeur = 1.5 * U },
    ZeroFaux = 0.30,              -- Frankfurt mal réglé : sonne partout (« sonne avant le sol »)
    DureeZero = 2,                -- s, R maintenu
    PitchAir = -5,                -- bobine « en l'air » : regard au-dessus de l'horizon
    Bobine = { procheP = 70, loinP = 10, proche = 30, loin = 70 },   -- distance bobine-pieds selon le regard
    Cadence = 0.2,                -- s, timer du champ
}
M.Sonde = {
    Portee = 80,                  -- u depuis les yeux : debout on atteint ~50 u devant soi, accroupi ~75 u
    Delai = 0.6,                  -- s entre deux coups de sonde
    PitchVertical = 65,           -- au-delà : sonde à la verticale (règle d'exercice)
    Hauteur = 24,                 -- u, écart vertical toléré entre le point sondé et l'objet
}
M.Pied = { ap = 16, at = 18 }     -- u, rayon où un pied fait jouer / foule la mine

-- === Barème (règle d'exercice) ==================================================
M.Note = {
    Mines = 60, Securite = 20, Methode = 10, Temps = 10,
    ParSautee = 10, ParFoulee = 10,           -- points de sécurité perdus
    ParFauxContact = 2, ParInutile = 1, SansRecherche = 2,   -- points de méthode perdus
    ParDetruiteHors = 3,          -- points de méthode perdus par mine récupérable détruite sur place
    -- Une mine récupérable détruite ne rapporte que 30 % de sa part : tout détruire sur place, même après avoir
    -- cherché les pièges, reste sous le seuil de récompense (50) et de réussite (60).
    CreditIdentFausse = 0.7, CreditDetruiteHors = 0.3,
    TempsPlein = 0.5,             -- temps plein si fini avant la moitié du temps donné
    SeuilReussi = 60,
}

E.DeclarerJeu({
    id = "mines",
    nom = "lbdh_entr.mines.nom",
    icone = "flag-pennant",
    specialites = { "us_engineer", "all_pionnier" },
    recompenses = { XPSpecialite = 60, XPGeneral = 250, Points = 1, SeuilPoints = 80, SeuilRecompense = 50,
        ParHeure = 6, PointsParHeure = 3 },
    dureeMax = 900,
})

