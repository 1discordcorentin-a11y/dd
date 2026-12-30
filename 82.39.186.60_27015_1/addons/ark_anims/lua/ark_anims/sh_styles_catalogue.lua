-- oink.industries
-- lua source: addons/ark_anims/lua/ark_anims/sh_styles_catalogue.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- CATALOGUE DES STYLES D'ANIMATION (sh_styles_anim.lua).
--
-- Toutes ces séquences sont DÉJÀ sur les modèles de joueur (anim_base.mdl et ses extensions, article 6) :
-- aucun téléchargement de plus pour les joueurs. Inventaire complet et aperçus : labo Styles_Animation.
--
-- RÈGLES :
--  - `id` est sauvegardé en base par personnage : ne JAMAIS renuméroter ni réutiliser l'id d'un style retiré
--    (un id inconnu est simplement oublié : le joueur retrouve l'animation par défaut).
--  - `seq` : séquence (en boucle) ; les déplacements « 9 directions » (move_x/move_y) suivent les sens tout seuls.
--  - `sens` : les sens où la séquence tient au sol, en lettres : f avant, d diagonale avant, c côté, e diagonale
--    arrière, b arrière (8 secteurs de 45° autour de la vue). Hors de ces sens, le jeu reprend SA séquence (le pied
--    ne glisse pas). Sans `sens` : « fcb ». Mesuré au banc le 13/12 (diagonales : presque toutes les démarches jouent
--    l'avant en biais, le pied d'appui glisse de 70 à 100 u/s ; côtés : certaines n'avancent que de 25 u/s par cycle).
--  - `avant_seul` : ancien drapeau, = `sens = "f"`.
--  - `dirs` : une séquence par sens { f, b, l, r } (avant, arrière, gauche, droite) ; jamais en diagonale.
--  - `attente` (accroupi) : la pose à l'arrêt, `dirs`/`seq` le déplacement.
--  - `C.VSOL[séquence]` (en bas) : vitesse au sol à cadence 1 et taille 1 (u/s, mesurée au banc sur le pied d'appui) ;
--    un nombre, ou une table par sens { f =, d =, c =, e =, b = } (sens absent = celui de l'avant). La cadence suit la
--    vitesse réelle du joueur ET sa taille (un perso à 0,8 fait des pas 20 % plus courts). Sans valeur, cadence =
--    vitesse / vitesse de déplacement normale.
--  - `boucle = true` : séquence sans drapeau de boucle dont la fin rejoint le début : on la relance (sinon figée).
--  - `genre = "F"` : allure plutôt féminine (affichée dans la page, permise à tous).
local C = {}

-- Les emplois suivent le moteur : MARCHE = touche marcher (100 u/s, sous le seuil de 150 du moteur), COURSE = le
-- déplacement normal (200 à 300 u/s selon le grade), SPRINT = touche de sprint (400 u/s).
C.EMPLOIS = {
    { cle = "attente",  code = "a", nom = "Posture",  aide = "Debout, à l'arrêt, hors combat." },
    { cle = "marche",   code = "m", nom = "Marche",   aide = "Avec la touche marcher (pas lent), hors combat." },
    { cle = "course",   code = "c", nom = "Course",   aide = "Déplacement normal, hors combat." },
    { cle = "sprint",   code = "s", nom = "Sprint",   aide = "Touche de sprint. Par défaut : comme la course." },
    { cle = "accroupi", code = "k", nom = "Accroupi", aide = "Accroupi, à l'arrêt et en déplacement." },
}

-- ce que le jeu joue quand aucun style n'est choisi (aperçu de « Par défaut »)
C.DEFAUT = {
    attente = { seq = "arkaia_idle_pose_custom" },
    marche = { seq = "walk_all" },
    course = { seq = "run_all_01" },
    sprint = { seq = "run_all_01", cadence = 1.1 },
    accroupi = { attente = "cidle_all", seq = "cwalk_all" },
}

local function MHA(n) return n == 0 and "" or string.format("_%03d", n) end

C.STYLES = {}

-- Tri du 28/11 sur planches (labo Styles_Animation/planches) : retirés car cassés (marche « féminine » à 8 blends :
-- personnage couché), redondants (gardes de classe en double) ou hors sujet (pose de victoire, invocation au sol).

-- ── POSTURES D'ATTENTE ─────────────────────────────────────────────────────
C.STYLES.attente = {
    -- séquence sans drapeau de boucle mais dont la fin rejoint le début (mesuré) : on la fait boucler
    { id = 1,  nom = "Bras croisés",            seq = "arkaia_act_bras_croise_idle", boucle = true },
    { id = 2,  nom = "Mains sur les hanches",   seq = "arkaia_lobby_etc_emotion_pose_type02_loop" },
    -- id 3 « Mains derrière la tête » (arkaia_idle_glad) retirée le 13/12 : en couche de fondu elle ne porte que le haut
    -- du corps (bassin et jambes sautent d'un coup, à-coup 14-22 contre 1-3 pour les autres postures, mesuré au banc)
    { id = 22, nom = "Garde-à-vous",            seq = "arkaia_idle_aot" },
    { id = 17, nom = "Décontractée",            seq = "arkaia_lobby_idle_loop" },
    { id = 25, nom = "Calme",                   seq = "idle_all_02" },
    { id = 18, nom = "Prête",                   seq = "arkaia_base_charaselect_idle" },
    { id = 15, nom = "Imposante",               seq = "arkaia_lobby_d26styleman_getset_loop" },
    { id = 16, nom = "Poing serré",             seq = "arkaia_lobby_defendman_getset_loop" },
    { id = 23, nom = "Nerveuse",                seq = "idle_all_scared" },
    { id = 24, nom = "Agacée",                  seq = "idle_all_angry" },
    { id = 20, nom = "Essoufflée",              seq = "arkaia_naruto_juk_a_stancea_idle_tired" },
    { id = 9,  nom = "Féminine",                seq = "arkaia_female_idle_seq", genre = "F" },
    { id = 10, nom = "Féminine droite",         seq = "arkaia_female_idle_stand_seq", genre = "F" },
    { id = 11, nom = "Assurée",                 seq = "arkaia_lobby_attackwoman_getset_loop", genre = "F" },
    { id = 12, nom = "Élégante",                seq = "arkaia_lobby_d26stylewoman_getset_loop", genre = "F" },
    { id = 13, nom = "Main sur la hanche",      seq = "arkaia_lobby_defendwoman_getset_loop", genre = "F" },
    { id = 14, nom = "Main sur le cœur",        seq = "arkaia_lobby_healwoman_win_loop", genre = "F" },
    { id = 4,  nom = "Garde Hyûga",             seq = "arkaia_hyuga_idle" },
    { id = 8,  nom = "Garde de combat",         seq = "arkaia_combatant_idle" },
    { id = 19, nom = "Fauve",                   seq = "arkaia_v3_jugoidle" },
}
-- attentes du pack héros retenues (une par personnage d'origine ; les autres sont des gardes de combat)
for _, n in ipairs({ 0, 1, 3, 7, 8, 11, 12, 17, 22 }) do
    table.insert(C.STYLES.attente, { id = 100 + n, nom = "Héros " .. (n + 1), seq = "arkaia_kb_mha3_co000_idle" .. MHA(n) })
end

-- ── MARCHES (touche marcher) ───────────────────────────────────────────────
C.STYLES.marche = {
    { id = 12, nom = "Souple",          seq = "arkaia_walk", sens = "fdcbe" },
    { id = 1,  nom = "Garde Hyûga",     seq = "arkaia_naruto_hyuga_walk", sens = "fcb" },
    { id = 7,  nom = "Garde de combat", seq = "arkaia_naruto_combatant_walk", sens = "fcb" },
}
-- les démarches, une par personnage du pack héros ; la 6 garde les deux pieds en l'air tout le cycle (mesuré) :
-- retirée. « Bras croisés (marche) » est une pose fixe à mi-pas (pieds immobiles), pas une marche : retirée.
-- 13/12 : 8, 14 et 23 retirées (même en ligne droite, le pied d'appui part de travers à 35-45 u/s : aucune cadence
-- ne le rattrape). Sens tenus, mesurés au banc (aucune ne tient la diagonale ; côté refusé quand le pas latéral fait
-- moins de 45 u/s par cycle, arrière refusé quand le pied part de travers) :
local SENS_DEMARCHE = {
    [1] = "fcb", [2] = "fb", [3] = "fcb", [4] = "fb", [5] = "fb", [7] = "f", [9] = "fb", [10] = "fb",
    [11] = "fcb", [12] = "fcb", [13] = "fcb", [15] = "f", [16] = "fcb", [17] = "fb", [18] = "fb", [19] = "f",
    [20] = "f", [21] = "fb", [22] = "fcb", [24] = "fb", [25] = "fcb", [26] = "fcb",
}
-- (15, 20 et 21 : côté retiré après la mesure « après » du 13/12, pied qui part de travers à 27-42 u/s contre 6-8
-- pour la marche du jeu)
for n = 1, 26 do
    if SENS_DEMARCHE[n] then
        table.insert(C.STYLES.marche, { id = 100 + n, nom = "Démarche " .. n, seq = string.format("arkaia_demarches_%02d", n),
            sens = SENS_DEMARCHE[n] })
    end
end

-- ── COURSES (déplacement normal) et SPRINT ─────────────────────────────────
-- « Ninja » et « Fauve » : courses très penchées, à l'horizontale en marche arrière (vu au banc) -> vers l'avant seulement
-- 13/12 : « Ninja » et « Fauve » tiennent aussi la diagonale avant (mesuré), pas le côté ni l'arrière
C.STYLES.course = {
    { id = 7,  nom = "Ninja",          seq = "arkaia_naruto_run", sens = "fd" },
    { id = 9,  nom = "Souple",         seq = "arkaia_run", sens = "fdcbe" },
    { id = 17, nom = "Classique 2",    seq = "run_all_02", sens = "fdcbe" },
    { id = 16, nom = "Charge",         seq = "run_all_charging", sens = "fdcbe" },
    { id = 15, nom = "Protégée",       seq = "run_all_protected", sens = "fdcbe" },
    { id = 14, nom = "Paniquée",       seq = "run_all_panicked_01", sens = "fdcbe" },
    { id = 13, nom = "Fauve",          seq = "arkaia_v3_jugo_run", sens = "fd" },
}
-- courses du pack héros retenues (vers l'avant seulement : de côté, en diagonale et en arrière, la course du jeu
-- reprend) ; 6, 11 et 16 retirées (pied d'appui qui avance ou aucun appui : glissent au sol, mesuré).
-- 13/12 : 2, 4, 13, 15, 17, 18, 19, 20, 23, 24 et 25 retirées (mesuré à 250, 300 et 400 u/s : le pied d'appui part de
-- travers à 50-250 u/s en ligne droite, ou ne se pose presque jamais), puis 7, 8, 10 et 12 (glissent encore de 55 à
-- 580 u/s à une vitesse sur deux une fois la cadence recalée, et à-coup de 2 à 7 fois la course au tour de boucle).
-- Restent Héros 1 et 5.
for _, n in ipairs({ 0, 4 }) do
    table.insert(C.STYLES.course, { id = 100 + n, nom = "Héros " .. (n + 1), seq = "arkaia_kb_mha3_co041_dashloop" .. MHA(n),
        sens = "f" })
end
-- le sprint choisit dans les mêmes allures que la course (mêmes id)
C.STYLES.sprint = C.STYLES.course

-- ── ACCROUPI ───────────────────────────────────────────────────────────────
C.STYLES.accroupi = {
    { id = 1, nom = "Ninja (garde)", attente = "arkaia_naruto_juk_a_crouch_idle", seq = "cwalk_all", sens = "fdcbe" },
}
for n = 0, 4 do
    local s = MHA(n)
    local l, r = "arkaia_kb_mha3_co155_crouchleft" .. s, "arkaia_kb_mha3_co156_crouchright" .. s
    -- variante 2 : gauche et droite inversées dans le pack (mesuré : la « gauche » part à droite)
    if n == 2 then l, r = r, l end
    table.insert(C.STYLES.accroupi, { id = 100 + n, nom = "Héros " .. (n + 1), attente = "arkaia_kb_mha3_co150_crouchidle" .. s,
        dirs = { f = "arkaia_kb_mha3_co153_crouchfront" .. s, b = "arkaia_kb_mha3_co154_crouchback" .. s, l = l, r = r } })
end

-- VITESSE AU SOL de chaque séquence de déplacement (u/s à cadence 1, taille 1). 28/11 : mesurée sur le clip seul
-- (labo Styles_Animation). 13/12 : remesurée EN JEU, par sens, sur le pied posé (contact franc, sous 0,8 u de son plus
-- bas ; banc Atelier_Animations, outils/styles_analyse.py + styles_decision.py) : les valeurs du 28/11 faisaient
-- piétiner (cadence 10 à 25 % trop vive en avant) et glisser de côté (pas latéral bien plus court que l'avant).
-- Cadence = vitesse réelle / (vsol du sens x taille du perso).
C.VSOL = {
    ["arkaia_demarches_01"] = { f = 82, c = 54, b = 82 }, ["arkaia_demarches_02"] = { f = 70, b = 55 },
    ["arkaia_demarches_03"] = { f = 94, c = 74, b = 88 }, ["arkaia_demarches_04"] = { f = 71, b = 50 },
    ["arkaia_demarches_05"] = { f = 69, b = 50 }, ["arkaia_demarches_07"] = 55,
    ["arkaia_demarches_09"] = { f = 62, b = 56 }, ["arkaia_demarches_10"] = { f = 77, b = 57 },
    ["arkaia_demarches_11"] = { f = 92, c = 60, b = 88 }, ["arkaia_demarches_12"] = { f = 87, c = 67, b = 88 },
    ["arkaia_demarches_13"] = { f = 72, c = 57, b = 73 }, ["arkaia_demarches_15"] = 138,
    ["arkaia_demarches_16"] = { f = 80, c = 55, b = 89 }, ["arkaia_demarches_17"] = { f = 66, b = 65 },
    ["arkaia_demarches_18"] = { f = 72, b = 66 }, ["arkaia_demarches_19"] = 86,
    ["arkaia_demarches_20"] = 75, ["arkaia_demarches_21"] = { f = 92, b = 93 },
    ["arkaia_demarches_22"] = { f = 83, c = 52, b = 81 }, ["arkaia_demarches_24"] = { f = 80, b = 58 },
    ["arkaia_demarches_25"] = { f = 80, c = 59, b = 83 }, ["arkaia_demarches_26"] = { f = 62, c = 57, b = 63 },
    ["arkaia_kb_mha3_co041_dashloop"] = 333, ["arkaia_kb_mha3_co041_dashloop_004"] = 376,
    ["arkaia_kb_mha3_co153_crouchfront"] = 110, ["arkaia_kb_mha3_co153_crouchfront_001"] = 129,
    ["arkaia_kb_mha3_co153_crouchfront_002"] = 53, ["arkaia_kb_mha3_co153_crouchfront_003"] = 97,
    ["arkaia_kb_mha3_co153_crouchfront_004"] = 146,
    ["arkaia_kb_mha3_co154_crouchback"] = 99, ["arkaia_kb_mha3_co154_crouchback_001"] = 99,
    ["arkaia_kb_mha3_co154_crouchback_002"] = 51, ["arkaia_kb_mha3_co154_crouchback_003"] = 96,
    ["arkaia_kb_mha3_co154_crouchback_004"] = 109,
    ["arkaia_kb_mha3_co155_crouchleft"] = 79, ["arkaia_kb_mha3_co155_crouchleft_001"] = 72,
    ["arkaia_kb_mha3_co155_crouchleft_002"] = 55, ["arkaia_kb_mha3_co155_crouchleft_003"] = 71,
    ["arkaia_kb_mha3_co155_crouchleft_004"] = 85,
    ["arkaia_kb_mha3_co156_crouchright"] = 76, ["arkaia_kb_mha3_co156_crouchright_001"] = 72,
    ["arkaia_kb_mha3_co156_crouchright_002"] = 56, ["arkaia_kb_mha3_co156_crouchright_003"] = 71,
    ["arkaia_kb_mha3_co156_crouchright_004"] = 85,
    ["arkaia_naruto_combatant_walk"] = { f = 90, c = 93, b = 91 }, ["arkaia_naruto_hyuga_walk"] = { f = 90, c = 92, b = 95 },
    ["arkaia_naruto_run"] = { f = 320, d = 399 }, ["arkaia_run"] = { f = 172, d = 171, c = 176, e = 167, b = 159 },
    ["arkaia_v3_jugo_run"] = { f = 172, d = 175 }, ["arkaia_walk"] = 73, ["cwalk_all"] = 58,
    ["run_all_02"] = { f = 223, d = 195, c = 145, e = 153, b = 162 },
    ["run_all_charging"] = { f = 209, d = 196, c = 147, e = 156, b = 166 },
    ["run_all_panicked_01"] = { f = 211, d = 196, c = 147, e = 154, b = 161 },
    ["run_all_protected"] = { f = 207, d = 196, c = 146, e = 156, b = 167 },
}

return C

