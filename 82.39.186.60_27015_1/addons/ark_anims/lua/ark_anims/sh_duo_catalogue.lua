-- oink.industries
-- lua source: addons/ark_anims/lua/ark_anims/sh_duo_catalogue.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── CATALOGUE DES ANIMATIONS EN DUO ──────────────────────────────────────────
--
--  Une animation = une entrée de `duos`. Tout le reste (roue, page Duo, placement, lecture, arrêt) la lit d'ici.
--
--  ON N'AJOUTE QU'À LA FIN. La roue et les favoris des joueurs gardent le NUMÉRO de l'entrée : en insérer une au milieu
--  ou en retirer une changerait leurs raccourcis. Une animation abandonnée garde sa place, avec `retire = true`.
--
--  nom, pack   ce que le joueur lit ; `pack` renvoie à la liste `packs` (vip = true y réserve tout le pack)
--  anim        animation d'une traite : { a = séquence de celui qui propose, b = de l'autre, duree = secondes }
--  debut, boucle, fin   à la place de `anim` : on entre, on tient jusqu'à ce que l'un des deux arrête, on sort
--              tout = durée entière de la séquence quand la phase s'arrête avant : les débuts et fins d'origine de
--              l'article 6 sont marqués « en boucle », leur dernière image revient d'un coup à la première.
--              duree = (images - 2) / 30, tout = (images - 1) / 30
--  max         durée maximale de la boucle (s, 120 par défaut)
--  tours       { de, à } : la boucle se joue ce nombre de fois, tiré par le serveur, puis la sortie part seule (bras de fer)
--  issues      plusieurs fins possibles, tirées au sort par le serveur à chaque fois : une liste de tables qui remplacent
--              ce qu'elles nomment (anim, fin, sons, contacts...). Partir avant la fin ne donne la victoire à personne.
--  sens        face (l'un face à l'autre), dos (dos à dos), cote (côte à côte), derriere (A derrière B)
--  dA, dB      part de chacun dans la distance entre les deux, à taille 1 : distance = dA x taille de A + dB x taille de B
--  allonge     { za, zb } : hauteurs, à taille 1, de l'épaule de A et de ce que sa main touche. Les deux se rapprochent
--              quand leurs tailles diffèrent, pour que le bras arrive au but ; refusé s'il est trop court. b = true quand
--              les deux tendent le bras (za et zb = les deux épaules) ; sinon seul dA compte comme bras.
--  cote        décalage de B vers la droite de A, à taille 1 (accolade : les bustes ne se prennent pas de plein front)
--  avance      l'animation part ce temps (s) avant l'arrivée en place : les bras s'ouvrent pendant les derniers pas
--  large       corps contre corps : écart ajouté (u) par unité de différence de tailles (7 = 2,1 u entre 0,85 et 1,15)
--  ecart       rapport de tailles maximal (1,6 par défaut) ; au-delà, l'animation est refusée avec la raison
--  libre       animation d'une traite : instant où marcher l'arrête (avant, seuls le saut et la touche d'arrêt)
--  recul       { de, à } dans la dernière phase : les deux s'écartent jusqu'à ne plus se toucher
--  sons        { ph = phase, t = instant, son = fichier, vol = , pitch = }
--  contacts    les mains à raccorder quand les deux n'ont pas la même taille ou le même bras (il change avec la tenue) :
--                main contre main  { ph, t0, t1, m0, m1, a = "R", b = "R" }
--                main sur un os    { ph, t0, t1, m0, m1, r = "a", main = "R", os = "...",
--                                    haut = part de la montée quand l'os est plus haut que la main (1 par défaut ; moins
--                                    pour une accolade : le petit serre à la taille). Une main descend toujours en entier }
--              m0 / m1 : montée avant t0, descente après t1 (0 = le contact continue dans la phase voisine).
--              cale = { avant, droite, haut } : retouche l'écart (u, vu de A, à taille 1) quand l'animation laisse les mains
--              loin l'une de l'autre. Négatif en haut = la main de B descend vers celle de A.
--              L'écart entre la main et sa cible se lit dans les deux poses : il n'y a rien à mesurer. Plusieurs contacts
--              rapprochés de la même main = une seule ligne, sinon la main monte et descend entre chaque.
--              `python scripts/duo_fiche.py <fiche_duo.json>` écrit ces lignes depuis la fiche de l'Atelier.

-- pierre (gu), feuille (pa), ciseaux (choki)
local function Signes()
    local l = {}
    for _, a in ipairs({ "gu", "pa", "choki" }) do
        for _, b in ipairs({ "gu", "pa", "choki" }) do
            l[#l + 1] = { fin = { a = "arkaia_lobby_etc_emotion_janken_" .. a, b = "arkaia_lobby_etc_emotion_janken_" .. b, duree = 2.467, tout = 2.5 } }
        end
    end
    return l
end

return {
    packs = {
        { cle = "saluts",   nom = "Saluts" },
        { cle = "proches",  nom = "Proches" },
        { cle = "tension",  nom = "Tension" },
        { cle = "entraide", nom = "Entraide" },
        { cle = "rire",     nom = "Pour rire" },
    },

    duos = {
        -- 1
        {
            nom = "Check", pack = "saluts", sens = "face", dA = 22, dB = 22,
            anim = { a = "arkaia_atelier_duo_check_a", b = "arkaia_atelier_duo_check_b", duree = 2.3 },
            libre = 1.6, allonge = { za = 57, zb = 57, b = true },
            contacts = {
                { ph = "anim", t0 = 0.567, t1 = 1.567, m0 = 0.35, m1 = 0.35, a = "R", b = "R" },
            },
            sons = {
                { ph = "anim", t = 0.56, son = "physics/flesh/flesh_impact_hard2.wav", vol = 0.35, pitch = 150 },
                { ph = "anim", t = 0.96, son = "physics/flesh/flesh_impact_hard3.wav", vol = 0.25, pitch = 165 },
                { ph = "anim", t = 1.40, son = "physics/body/body_medium_impact_soft5.wav", vol = 0.55, pitch = 120 },
            },
        },
        -- 2
        {
            nom = "Accolade", pack = "proches", sens = "face", dA = 8, dB = 8, cote = 1, large = 7, avance = 0.35,
            debut  = { a = "arkaia_atelier_duo_accolade_debut_a",  b = "arkaia_atelier_duo_accolade_debut_b",  duree = 1.1 },
            boucle = { a = "arkaia_atelier_duo_accolade_boucle_a", b = "arkaia_atelier_duo_accolade_boucle_b", duree = 4.0 },
            fin    = { a = "arkaia_atelier_duo_accolade_fin_a",    b = "arkaia_atelier_duo_accolade_fin_b",    duree = 1.0 },
            recul = { 0.30, 0.85 },
            contacts = {
                { ph = "debut", t0 = 0.8, t1 = 1.1, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4", haut = 0 },
                { ph = "boucle", t0 = 0, t1 = 4, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4", haut = 0 },
                { ph = "fin", t0 = 0, t1 = 0.25, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4", haut = 0 },
                { ph = "debut", t0 = 0.8, t1 = 1.1, m0 = 0.35, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_Spine2", haut = 0.5 },
                { ph = "boucle", t0 = 0, t1 = 4, m0 = 0, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_Spine2", haut = 0.5 },
                { ph = "fin", t0 = 0, t1 = 0.25, m0 = 0, m1 = 0.35, r = "a", main = "L", os = "ValveBiped.Bip01_Spine2", haut = 0.5 },
                { ph = "debut", t0 = 0.8, t1 = 1.1, m0 = 0.35, m1 = 0, r = "b", main = "R", os = "ValveBiped.Bip01_Spine4", haut = 0 },
                { ph = "boucle", t0 = 0, t1 = 4, m0 = 0, m1 = 0, r = "b", main = "R", os = "ValveBiped.Bip01_Spine4", haut = 0 },
                { ph = "fin", t0 = 0, t1 = 0.25, m0 = 0, m1 = 0.35, r = "b", main = "R", os = "ValveBiped.Bip01_Spine4", haut = 0 },
                { ph = "debut", t0 = 0.8, t1 = 1.1, m0 = 0.35, m1 = 0, r = "b", main = "L", os = "ValveBiped.Bip01_Spine2", haut = 0.5 },
                { ph = "boucle", t0 = 0, t1 = 4, m0 = 0, m1 = 0, r = "b", main = "L", os = "ValveBiped.Bip01_Spine2", haut = 0.5 },
                { ph = "fin", t0 = 0, t1 = 0.25, m0 = 0, m1 = 0.35, r = "b", main = "L", os = "ValveBiped.Bip01_Spine2", haut = 0.5 },
            },
            sons = {
                { ph = "debut", t = 0.80, son = "slayn/arkaia/arkaia_ermite_01/jiraiyaoilbombs/tissu_atterrissage_1.wav", vol = 0.4, pitch = 95 },
            },
        },
        -- 3
        {
            nom = "Étranglement", pack = "tension", sens = "face", dA = 20, dB = 7,
            debut  = { a = "arkaia_atelier_duo_etrangle_debut_a",  b = "arkaia_atelier_duo_etrangle_debut_b",  duree = 0.9 },
            boucle = { a = "arkaia_atelier_duo_etrangle_boucle_a", b = "arkaia_atelier_duo_etrangle_boucle_b", duree = 2.4 },
            fin    = { a = "arkaia_atelier_duo_etrangle_fin_a",    b = "arkaia_atelier_duo_etrangle_fin_b",    duree = 1.6 },
            recul = { 0.20, 0.80 },
            max = 60, allonge = { za = 57, zb = 59 },
            contacts = {
                { ph = "debut", t0 = 0.367, t1 = 0.9, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Neck1" },
                { ph = "boucle", t0 = 0, t1 = 2.4, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Neck1" },
                { ph = "fin", t0 = 0, t1 = 0.2, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Neck1" },
                { ph = "debut", t0 = 0.6, t1 = 0.9, m0 = 0.35, m1 = 0, r = "b", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "boucle", t0 = 0, t1 = 2.4, m0 = 0, m1 = 0, r = "b", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "fin", t0 = 0, t1 = 0.16, m0 = 0, m1 = 0.35, r = "b", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "debut", t0 = 0.667, t1 = 0.9, m0 = 0.35, m1 = 0, r = "b", main = "L", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "boucle", t0 = 0, t1 = 2.4, m0 = 0, m1 = 0, r = "b", main = "L", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "fin", t0 = 0, t1 = 0.12, m0 = 0, m1 = 0.35, r = "b", main = "L", os = "ValveBiped.Bip01_R_Forearm" },
            },
            sons = {
                { ph = "debut", t = 0.35, son = "physics/body/body_medium_impact_soft2.wav", vol = 0.6, pitch = 105 },
            },
        },
        -- 4 : mains jointes en haut, coudes en bas ; les deux moitiés étaient déjà dans la roue, chacune de son côté
        {
            nom = "Cœur à deux", pack = "proches", sens = "cote", dA = 13, dB = 13, ecart = 1.35, recul = { 0.40, 0.95 },
            debut  = { a = "arkaia_lobby_etc_emotion_combination_type02_left_start", b = "arkaia_lobby_etc_emotion_combination_type02_right_start", duree = 1.833, tout = 1.867 },
            boucle = { a = "arkaia_lobby_etc_emotion_combination_type02_left_loop",  b = "arkaia_lobby_etc_emotion_combination_type02_right_loop",  duree = 4.4 },
            fin    = { a = "arkaia_lobby_etc_emotion_combination_type02_left_end",   b = "arkaia_lobby_etc_emotion_combination_type02_right_end",   duree = 1.433, tout = 1.467 },
            contacts = {
                { ph = "debut", t0 = 1.12, t1 = 1.833, m0 = 0.35, m1 = 0, a = "L", b = "R" },
                { ph = "boucle", t0 = 0, t1 = 4.4, m0 = 0, m1 = 0, a = "L", b = "R" },
                { ph = "fin", t0 = 0, t1 = 0.3, m0 = 0, m1 = 0.3, a = "L", b = "R" },
            },
        },
        -- 5
        {
            nom = "Tape dans la main", pack = "saluts", sens = "face", dA = 27, dB = 27, cote = 4.5,
            anim = { a = "arkaia_lobby_etc_emotion_hightouch", b = "arkaia_lobby_etc_emotion_hightouch", duree = 3.2, tout = 4.0 },
            libre = 1.7, allonge = { za = 64, zb = 64, b = true },
            contacts = {
                { ph = "anim", t0 = 1.30, t1 = 1.36, m0 = 0.30, m1 = 0.30, a = "R", b = "R", cale = { 0.5, 0, 0 } },
            },
            sons = {
                { ph = "anim", t = 1.33, son = "physics/flesh/flesh_impact_hard2.wav", vol = 0.45, pitch = 140 },
            },
        },
        -- 6
        {
            nom = "Poing contre poing", pack = "saluts", sens = "face", dA = 25, dB = 25, cote = 4.8, tours = { 1, 1 },
            debut  = { a = "arkaia_lobby_etc_emotion_bee_fistbump_start", b = "arkaia_lobby_etc_emotion_bee_fistbump_start", duree = 1.633, tout = 1.667 },
            boucle = { a = "arkaia_lobby_etc_emotion_bee_fistbump_loop",  b = "arkaia_lobby_etc_emotion_bee_fistbump_loop",  duree = 2.0 },
            fin    = { a = "arkaia_lobby_etc_emotion_bee_fistbump_end",   b = "arkaia_lobby_etc_emotion_bee_fistbump_end",   duree = 2.133, tout = 2.167 },
            allonge = { za = 62, zb = 62, b = true },
            contacts = {
                { ph = "debut", t0 = 1.30, t1 = 1.633, m0 = 0.35, m1 = 0, a = "R", b = "R", cale = { 1.7, 0, 0 } },
                { ph = "boucle", t0 = 0, t1 = 2.0, m0 = 0, m1 = 0, a = "R", b = "R", cale = { 1.7, 0, 0 } },
                { ph = "fin", t0 = 0, t1 = 0.30, m0 = 0, m1 = 0.35, a = "R", b = "R", cale = { 1.7, 0, 0 } },
            },
            sons = {
                { ph = "debut", t = 1.30, son = "physics/body/body_medium_impact_soft5.wav", vol = 0.55, pitch = 120 },
            },
        },
        -- 7 : A tend la main, B y pose la sienne
        {
            nom = "Main tendue", pack = "proches", sens = "face", dA = 14, dB = 16, cote = 0.3,
            debut  = { a = "arkaia_lobby_etc_emotion_combination_type03_a_start", b = "arkaia_lobby_etc_emotion_combination_type03_b_start", duree = 1.633, tout = 1.667 },
            boucle = { a = "arkaia_lobby_etc_emotion_combination_type03_a_loop",  b = "arkaia_lobby_etc_emotion_combination_type03_b_loop",  duree = 3.0 },
            fin    = { a = "arkaia_lobby_etc_emotion_combination_type03_a_end",   b = "arkaia_lobby_etc_emotion_combination_type03_b_end",   duree = 0.967, tout = 1.0 },
            allonge = { za = 61, zb = 62, b = true },
            contacts = {
                { ph = "debut", t0 = 0.90, t1 = 1.633, m0 = 0.35, m1 = 0, a = "R", b = "L" },
                { ph = "boucle", t0 = 0, t1 = 3.0, m0 = 0, m1 = 0, a = "R", b = "L" },
                { ph = "fin", t0 = 0, t1 = 0.08, m0 = 0, m1 = 0.35, a = "R", b = "L" },
            },
        },
        -- 8 : A, un genou à terre, offre ce qu'il tient ; B le prend et le regarde à la lumière
        {
            nom = "Demande à genoux", pack = "proches", sens = "face", dA = 21, dB = 20, cote = 1.7,
            debut  = { a = "arkaia_lobby_etc_emotion_combination_type05_b_start", b = "arkaia_lobby_etc_emotion_combination_type05_a_start", duree = 2.3, tout = 2.333 },
            boucle = { a = "arkaia_lobby_etc_emotion_combination_type05_b_loop",  b = "arkaia_lobby_etc_emotion_combination_type05_a_loop",  duree = 3.0 },
            fin    = { a = "arkaia_lobby_etc_emotion_combination_type05_b_end",   b = "arkaia_lobby_etc_emotion_combination_type05_a_end",   duree = 3.3, tout = 3.333 },
            recul = { 2.60, 3.20 }, allonge = { za = 43, zb = 61, b = true },
            contacts = {
                { ph = "debut", t0 = 1.20, t1 = 2.3, m0 = 0.35, m1 = 0, a = "R", b = "R", cale = { 0, 0, -5.5 } },
                { ph = "boucle", t0 = 0, t1 = 3.0, m0 = 0, m1 = 0, a = "R", b = "R", cale = { 0, 0, -5.5 } },
                { ph = "fin", t0 = 0, t1 = 0.50, m0 = 0, m1 = 0.40, a = "R", b = "R", cale = { 0, 0, -5.5 } },
            },
        },
        -- 9 : neuf fins, une par paire de signes, tirées par le serveur
        {
            nom = "Pierre-feuille-ciseaux", pack = "rire", sens = "face", dA = 36, dB = 36, tours = { 1, 1 },
            debut  = { a = "arkaia_lobby_etc_emotion_janken_start", b = "arkaia_lobby_etc_emotion_janken_start", duree = 0.8, tout = 0.833 },
            boucle = { a = "arkaia_lobby_etc_emotion_janken_loop",  b = "arkaia_lobby_etc_emotion_janken_loop",  duree = 2.0 },
            issues = Signes(),
        },
        -- 10 : poignée ferme, deux secousses ; B pose la main gauche par-dessus
        {
            nom = "Poignée de main", pack = "saluts", sens = "face", dA = 20, dB = 20,
            anim   = { a = "arkaia_atelier_duo_poignee_a", b = "arkaia_atelier_duo_poignee_b", duree = 2.4 },
            libre = 1.7, allonge = { za = 58, zb = 58, b = true },
            contacts = {
                { ph = "anim", t0 = 0.5, t1 = 1.7, m0 = 0.35, m1 = 0.35, a = "R", b = "R" },
                { ph = "anim", t0 = 1.1, t1 = 1.5, m0 = 0.35, m1 = 0.35, a = "R", b = "L" },
            },
        },
        -- 11 : salut respectueux, l'un face à l'autre
        {
            nom = "S'incliner", pack = "saluts", sens = "face", dA = 33, dB = 33,
            anim   = { a = "arkaia_atelier_duo_incliner_a", b = "arkaia_atelier_duo_incliner_b", duree = 2.8 },
            libre = 1.45,
        },
        -- 12 : les deux se toisent, prêts à en découdre
        {
            nom = "Défi", pack = "tension", sens = "face", dA = 33, dB = 33,
            debut  = { a = "arkaia_atelier_duo_defi_debut_a", b = "arkaia_atelier_duo_defi_debut_b", duree = 0.7 },
            boucle = { a = "arkaia_atelier_duo_defi_boucle_a", b = "arkaia_atelier_duo_defi_boucle_b", duree = 3 },
            fin    = { a = "arkaia_atelier_duo_defi_fin_a", b = "arkaia_atelier_duo_defi_fin_b", duree = 0.7 },
        },
        -- 13 : on fait la paix, doigts accrochés
        {
            nom = "Réconciliation", pack = "proches", sens = "face", dA = 21, dB = 21,
            anim   = { a = "arkaia_atelier_duo_reconcilier_a", b = "arkaia_atelier_duo_reconcilier_b", duree = 3.4 },
            libre = 2.55, allonge = { za = 58, zb = 58, b = true },
            contacts = {
                { ph = "anim", t0 = 1.35, t1 = 2.55, m0 = 0.35, m1 = 0.35, a = "R", b = "R" },
            },
        },
        -- 14 : petits doigts accrochés
        {
            nom = "Promesse", pack = "proches", sens = "face", dA = 20, dB = 20,
            anim   = { a = "arkaia_atelier_duo_promesse_a", b = "arkaia_atelier_duo_promesse_b", duree = 3 },
            libre = 2.1, allonge = { za = 58, zb = 58, b = true },
            contacts = {
                { ph = "anim", t0 = 0.7, t1 = 2.1, m0 = 0.35, m1 = 0.35, a = "R", b = "R" },
            },
        },
        -- 15 : A pose la main sur l'épaule de B et la garde
        {
            nom = "Main sur l'épaule", pack = "entraide", sens = "face", dA = 22.4, dB = -1.9,
            debut  = { a = "arkaia_atelier_duo_epaule_debut_a", b = "arkaia_atelier_duo_epaule_debut_b", duree = 0.7 },
            boucle = { a = "arkaia_atelier_duo_epaule_boucle_a", b = "arkaia_atelier_duo_epaule_boucle_b", duree = 3.6 },
            fin    = { a = "arkaia_atelier_duo_epaule_fin_a", b = "arkaia_atelier_duo_epaule_fin_b", duree = 0.8 },
            allonge = { za = 58.6, zb = 62.1 },
            contacts = {
                { ph = "debut", t0 = 0.45, t1 = 0.7, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_L_Clavicle" },
                { ph = "boucle", t0 = 0, t1 = 3.6, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_L_Clavicle" },
                { ph = "fin", t0 = 0, t1 = 0.133, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_L_Clavicle" },
            },
        },
        -- 16 : A fait signe d'approcher et pichenette sur le front de B
        {
            nom = "Pichenette", pack = "rire", sens = "face", dA = 16.4, dB = 6.6,
            anim   = { a = "arkaia_atelier_duo_pichenette_a", b = "arkaia_atelier_duo_pichenette_b", duree = 2.8 },
            libre = 1.96, allonge = { za = 58.7, zb = 70.2 },
            contacts = {
                { ph = "anim", t0 = 0.85, t1 = 0.95, m0 = 0.35, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Head1" },
            },
        },
        -- 17 : A ébouriffe B, qui se recoiffe
        {
            nom = "Ébouriffer", pack = "rire", sens = "face", dA = 14.4, dB = 15.6,
            anim   = { a = "arkaia_atelier_duo_ebouriffer_a", b = "arkaia_atelier_duo_ebouriffer_b", duree = 2.9 },
            libre = 1.6, allonge = { za = 58.7, zb = 70.3 },
            contacts = {
                { ph = "anim", t0 = 0.5, t1 = 1.55, m0 = 0.35, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Head1" },
            },
        },
        -- 18 : A relève B à terre ; B tapote la main de A
        {
            nom = "Relever", pack = "entraide", sens = "face", dA = 17, dB = 11,
            anim   = { a = "arkaia_atelier_duo_relever_a", b = "arkaia_atelier_duo_relever_b", duree = 3.4 },
            libre = 2.6, allonge = { za = 56, zb = 40 },
            contacts = {
                { ph = "anim", t0 = 0.85, t1 = 2.6, m0 = 0.35, m1 = 0.35, a = "R", b = "R" },
            },
        },
        -- 19 : A empoigne B par le col, visages proches
        {
            nom = "Tirer par le col", pack = "tension", sens = "face", dA = 16.6, dB = 7.4,
            debut  = { a = "arkaia_atelier_duo_col_debut_a", b = "arkaia_atelier_duo_col_debut_b", duree = 0.7 },
            boucle = { a = "arkaia_atelier_duo_col_boucle_a", b = "arkaia_atelier_duo_col_boucle_b", duree = 2.8 },
            fin    = { a = "arkaia_atelier_duo_col_fin_a", b = "arkaia_atelier_duo_col_fin_b", duree = 0.9 },
            allonge = { za = 58.7, zb = 62, b = true },
            contacts = {
                { ph = "debut", t0 = 0.32, t1 = 0.7, m0 = 0.32, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4" },
                { ph = "debut", t0 = 0.32, t1 = 0.7, m0 = 0.32, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_Spine4" },
                { ph = "boucle", t0 = 0, t1 = 2.8, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4" },
                { ph = "boucle", t0 = 0, t1 = 2.8, m0 = 0, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_Spine4" },
                { ph = "fin", t0 = 0, t1 = 0.2, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4" },
                { ph = "fin", t0 = 0, t1 = 0.2, m0 = 0, m1 = 0.35, r = "a", main = "L", os = "ValveBiped.Bip01_Spine4" },
                { ph = "debut", t0 = 0.55, t1 = 0.7, m0 = 0.35, m1 = 0, r = "b", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "boucle", t0 = 0, t1 = 2.8, m0 = 0, m1 = 0, r = "b", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "fin", t0 = 0, t1 = 0.12, m0 = 0, m1 = 0.35, r = "b", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
            },
        },
        -- 20 : B pleure contre l'épaule de A, qui lui frotte le dos
        {
            nom = "Consoler", pack = "entraide", sens = "face", dA = 16, dB = -2, cote = -3,
            debut  = { a = "arkaia_atelier_duo_consoler_debut_a", b = "arkaia_atelier_duo_consoler_debut_b", duree = 1.2 },
            boucle = { a = "arkaia_atelier_duo_consoler_boucle_a", b = "arkaia_atelier_duo_consoler_boucle_b", duree = 4.8 },
            fin    = { a = "arkaia_atelier_duo_consoler_fin_a", b = "arkaia_atelier_duo_consoler_fin_b", duree = 1.4 },
            recul = { 0.3, 0.9 }, allonge = { za = 58, zb = 60 },
            contacts = {
                { ph = "debut", t0 = 0.85, t1 = 1.2, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4" },
                { ph = "boucle", t0 = 0, t1 = 4.8, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4" },
                { ph = "fin", t0 = 0, t1 = 0.15, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Spine4" },
                { ph = "debut", t0 = 0.85, t1 = 1.2, m0 = 0.35, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_Head1" },
                { ph = "boucle", t0 = 0, t1 = 4.8, m0 = 0, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_Head1" },
                { ph = "fin", t0 = 0, t1 = 0.1, m0 = 0, m1 = 0.35, r = "a", main = "L", os = "ValveBiped.Bip01_Head1" },
            },
        },
        -- 21 : les deux poings joints, salut du ninja
        {
            nom = "Salut ninja", pack = "saluts", sens = "face", dA = 30, dB = 30,
            anim   = { a = "arkaia_atelier_duo_salut_ninja_a", b = "arkaia_atelier_duo_salut_ninja_b", duree = 2.8 },
            libre = 1.26,
        },
        -- 22 : A sermonne B, l'index leve ; B baisse la tete
        {
            nom = "Gronder", pack = "tension", sens = "face", dA = 22, dB = 22,
            anim   = { a = "arkaia_atelier_duo_gronder_a", b = "arkaia_atelier_duo_gronder_b", duree = 3.2 },
            libre = 1.44,
        },
        -- 23 : A montre B du doigt et se plie de rire
        {
            nom = "Se moquer", pack = "rire", sens = "face", dA = 25, dB = 25,
            anim   = { a = "arkaia_atelier_duo_moquer_a", b = "arkaia_atelier_duo_moquer_b", duree = 3.2 },
            libre = 1.44,
        },
        -- 24 : grande reverence, l'un apres l'autre
        {
            nom = "Révérence", pack = "saluts", sens = "face", dA = 28, dB = 28,
            anim   = { a = "arkaia_atelier_duo_reverence_a", b = "arkaia_atelier_duo_reverence_b", duree = 3.4 },
            libre = 1.53,
        },
        -- 25 : mise en scene consentie : la main passe, B tourne la tete
        {
            nom = "Gifle", pack = "tension", sens = "face", dA = 20.4, dB = 3.6,
            anim   = { a = "arkaia_atelier_duo_gifle_a", b = "arkaia_atelier_duo_gifle_b", duree = 2.4 },
            libre = 0.7, allonge = { za = 58.7, zb = 66 },
            contacts = {
                { ph = "anim", t0 = 0.633, t1 = 0.7, m0 = 0.35, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Head1" },
            },
        },
        -- 26 : dos a dos, bras croises, un regard complice par-dessus l'epaule
        {
            nom = "Dos à dos", pack = "tension", sens = "dos", dA = 8.25, dB = 8.25,
            debut  = { a = "arkaia_atelier_duo_dos_debut_a", b = "arkaia_atelier_duo_dos_debut_b", duree = 0.9 },
            boucle = { a = "arkaia_atelier_duo_dos_boucle_a", b = "arkaia_atelier_duo_dos_boucle_b", duree = 4 },
            fin    = { a = "arkaia_atelier_duo_dos_fin_a", b = "arkaia_atelier_duo_dos_fin_b", duree = 0.9 },
        },
        -- 27 : face a face, les deux mains tenues, balance d'un pied sur l'autre
        {
            nom = "Danse à deux", pack = "proches", sens = "face", dA = 13, dB = 13,
            debut  = { a = "arkaia_atelier_duo_danse_debut_a", b = "arkaia_atelier_duo_danse_debut_b", duree = 1 },
            boucle = { a = "arkaia_atelier_duo_danse_boucle_a", b = "arkaia_atelier_duo_danse_boucle_b", duree = 8 },
            fin    = { a = "arkaia_atelier_duo_danse_fin_a", b = "arkaia_atelier_duo_danse_fin_b", duree = 1 },
            allonge = { za = 58.5, zb = 58.5, b = true },
            contacts = {
                { ph = "debut", t0 = 0.6, t1 = 1, m0 = 0.35, m1 = 0, a = "R", b = "L" },
                { ph = "debut", t0 = 0.6, t1 = 1, m0 = 0.35, m1 = 0, a = "L", b = "R" },
                { ph = "boucle", t0 = 0, t1 = 8, m0 = 0, m1 = 0, a = "R", b = "L" },
                { ph = "boucle", t0 = 0, t1 = 8, m0 = 0, m1 = 0, a = "L", b = "R" },
                { ph = "fin", t0 = 0, t1 = 0.3, m0 = 0, m1 = 0.35, a = "R", b = "L" },
                { ph = "fin", t0 = 0, t1 = 0.3, m0 = 0, m1 = 0.35, a = "L", b = "R" },
            },
        },
        -- 28 : cote a cote : A tient B par la taille et porte son poids
        {
            nom = "Soutenir un blessé", pack = "entraide", sens = "cote", dA = 13, dB = 13,
            debut  = { a = "arkaia_atelier_duo_soutenir_debut_a", b = "arkaia_atelier_duo_soutenir_debut_b", duree = 1.4 },
            boucle = { a = "arkaia_atelier_duo_soutenir_boucle_a", b = "arkaia_atelier_duo_soutenir_boucle_b", duree = 4 },
            fin    = { a = "arkaia_atelier_duo_soutenir_fin_a", b = "arkaia_atelier_duo_soutenir_fin_b", duree = 1.3 },
            contacts = {
                { ph = "debut", t0 = 0.85, t1 = 1.4, m0 = 0.35, m1 = 0, r = "b", main = "L", os = "ValveBiped.Bip01_Spine1" },
                { ph = "boucle", t0 = 0, t1 = 4, m0 = 0, m1 = 0, r = "b", main = "L", os = "ValveBiped.Bip01_Spine1" },
                { ph = "fin", t0 = 0, t1 = 0.2, m0 = 0, m1 = 0.35, r = "b", main = "L", os = "ValveBiped.Bip01_Spine1" },
                { ph = "debut", t0 = 0.95, t1 = 1.4, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine1" },
                { ph = "boucle", t0 = 0, t1 = 4, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_Spine1" },
                { ph = "fin", t0 = 0, t1 = 0.15, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Spine1" },
            },
        },
        -- 29 : mise en scene consentie : A tient le bras de B replie dans son dos
        {
            nom = "Clé de bras", pack = "tension", sens = "derriere", dA = 9.5, dB = 6.5, cote = 4,
            debut  = { a = "arkaia_atelier_duo_cle_debut_a", b = "arkaia_atelier_duo_cle_debut_b", duree = 1 },
            boucle = { a = "arkaia_atelier_duo_cle_boucle_a", b = "arkaia_atelier_duo_cle_boucle_b", duree = 2.6 },
            fin    = { a = "arkaia_atelier_duo_cle_fin_a", b = "arkaia_atelier_duo_cle_fin_b", duree = 0.9 },
            contacts = {
                { ph = "debut", t0 = 0.75, t1 = 1, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "boucle", t0 = 0, t1 = 2.6, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "fin", t0 = 0, t1 = 0.167, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "debut", t0 = 0.667, t1 = 1, m0 = 0.35, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_L_Clavicle" },
                { ph = "boucle", t0 = 0, t1 = 2.6, m0 = 0, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_L_Clavicle" },
                { ph = "fin", t0 = 0, t1 = 0.133, m0 = 0, m1 = 0.35, r = "a", main = "L", os = "ValveBiped.Bip01_L_Clavicle" },
            },
        },
        -- 30 : debout, mains droites serrees ; le serveur tire le gagnant
        {
            nom = "Bras de fer", pack = "rire", sens = "face", dA = 12.5, dB = 12.5, cote = 6, tours = { 2, 4 },
            debut  = { a = "arkaia_atelier_duo_bras_debut_a", b = "arkaia_atelier_duo_bras_debut_b", duree = 1 },
            boucle = { a = "arkaia_atelier_duo_bras_boucle_a", b = "arkaia_atelier_duo_bras_boucle_b", duree = 1.6 },
            issues = {
                { fin = { a = "arkaia_atelier_duo_bras_victoire_a_a", b = "arkaia_atelier_duo_bras_victoire_a_b", duree = 2 } },
                { fin = { a = "arkaia_atelier_duo_bras_victoire_b_a", b = "arkaia_atelier_duo_bras_victoire_b_b", duree = 2 } },
            },
            allonge = { za = 58.5, zb = 58.5, b = true },
            contacts = {
                { ph = "debut", t0 = 0.7, t1 = 1, m0 = 0.35, m1 = 0, a = "R", b = "R" },
                { ph = "boucle", t0 = 0, t1 = 1.6, m0 = 0, m1 = 0, a = "R", b = "R" },
                { ph = "fin", t0 = 0, t1 = 0.7, m0 = 0, m1 = 0.35, a = "R", b = "R" },
            },
        },
        -- 31 : A enroule une bande autour de l'avant-bras de B
        {
            nom = "Bander un bras", pack = "entraide", sens = "face", dA = 15, dB = 10.5, cote = -3,
            debut  = { a = "arkaia_atelier_duo_bander_debut_a", b = "arkaia_atelier_duo_bander_debut_b", duree = 0.9 },
            boucle = { a = "arkaia_atelier_duo_bander_boucle_a", b = "arkaia_atelier_duo_bander_boucle_b", duree = 3.6 },
            fin    = { a = "arkaia_atelier_duo_bander_fin_a", b = "arkaia_atelier_duo_bander_fin_b", duree = 1.3 },
            allonge = { za = 58.5, zb = 49 },
            contacts = {
                { ph = "debut", t0 = 0.45, t1 = 0.9, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_L_Forearm" },
                { ph = "boucle", t0 = 0, t1 = 3.6, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_L_Forearm" },
                { ph = "fin", t0 = 0, t1 = 0.45, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_L_Forearm" },
            },
        },
        -- 32 : A attrape B par les epaules et le secoue
        {
            nom = "Secouer", pack = "tension", sens = "face", dA = 21.4, dB = -1.9,
            anim   = { a = "arkaia_atelier_duo_secouer_a", b = "arkaia_atelier_duo_secouer_b", duree = 3 },
            libre = 2.3, allonge = { za = 58.6, zb = 62.1, b = true },
            contacts = {
                { ph = "anim", t0 = 0.5, t1 = 2.3, m0 = 0.35, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_L_Clavicle" },
                { ph = "anim", t0 = 0.533, t1 = 2.3, m0 = 0.35, m1 = 0.35, r = "a", main = "L", os = "ValveBiped.Bip01_R_Clavicle" },
            },
        },
        -- 33 : A pose les mains sur B et fait circuler le chakra
        {
            nom = "Soigner", pack = "entraide", sens = "face", dA = 15, dB = 8.5,
            debut  = { a = "arkaia_atelier_duo_soigner_debut_a", b = "arkaia_atelier_duo_soigner_debut_b", duree = 0.9 },
            boucle = { a = "arkaia_atelier_duo_soigner_boucle_a", b = "arkaia_atelier_duo_soigner_boucle_b", duree = 3.6 },
            fin    = { a = "arkaia_atelier_duo_soigner_fin_a", b = "arkaia_atelier_duo_soigner_fin_b", duree = 0.9 },
        },
        -- 34 : A pince l'oreille de B et tire vers le haut
        {
            nom = "Tirer l'oreille", pack = "rire", sens = "face", dA = 14.5, dB = 3,
            anim   = { a = "arkaia_atelier_duo_oreille_a", b = "arkaia_atelier_duo_oreille_b", duree = 3.2 },
            libre = 2, allonge = { za = 58.7, zb = 68 },
            contacts = {
                { ph = "anim", t0 = 0.7, t1 = 2, m0 = 0.35, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_Head1" },
            },
        },
        -- 35 : A pousse l'epaule de B pour rire ; B lui rend une tape
        {
            nom = "Bousculer", pack = "rire", sens = "face", dA = 20, dB = 4,
            anim   = { a = "arkaia_atelier_duo_bousculer_a", b = "arkaia_atelier_duo_bousculer_b", duree = 2.6 },
            libre = 0.6, allonge = { za = 58.7, zb = 61 },
            contacts = {
                { ph = "anim", t0 = 0.533, t1 = 0.6, m0 = 0.35, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_L_Clavicle" },
            },
        },
        -- 36 : cote a cote, A passe le bras par-dessus les epaules de B
        {
            nom = "Bras dessus", pack = "proches", sens = "cote", dA = 13, dB = 13, cote = -5,
            debut  = { a = "arkaia_atelier_duo_camarades_debut_a", b = "arkaia_atelier_duo_camarades_debut_b", duree = 0.8 },
            boucle = { a = "arkaia_atelier_duo_camarades_boucle_a", b = "arkaia_atelier_duo_camarades_boucle_b", duree = 3.2 },
            fin    = { a = "arkaia_atelier_duo_camarades_fin_a", b = "arkaia_atelier_duo_camarades_fin_b", duree = 0.8 },
            contacts = {
                { ph = "debut", t0 = 0.55, t1 = 0.8, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_R_Clavicle" },
                { ph = "boucle", t0 = 0, t1 = 3.2, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_R_Clavicle" },
                { ph = "fin", t0 = 0, t1 = 0.15, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_R_Clavicle" },
            },
        },
        -- 37 : cote a cote, main dans la main
        {
            nom = "Main dans la main", pack = "proches", sens = "cote", dA = 10, dB = 10,
            debut  = { a = "arkaia_atelier_duo_main_dans_main_debut_a", b = "arkaia_atelier_duo_main_dans_main_debut_b", duree = 0.7 },
            boucle = { a = "arkaia_atelier_duo_main_dans_main_boucle_a", b = "arkaia_atelier_duo_main_dans_main_boucle_b", duree = 4.5 },
            fin    = { a = "arkaia_atelier_duo_main_dans_main_fin_a", b = "arkaia_atelier_duo_main_dans_main_fin_b", duree = 0.7 },
            allonge = { za = 58.5, zb = 58.5, b = true },
            contacts = {
                { ph = "debut", t0 = 0.45, t1 = 0.7, m0 = 0.35, m1 = 0, a = "R", b = "L" },
                { ph = "boucle", t0 = 0, t1 = 4.5, m0 = 0, m1 = 0, a = "R", b = "L" },
                { ph = "fin", t0 = 0, t1 = 0.2, m0 = 0, m1 = 0.35, a = "R", b = "L" },
            },
        },
        -- 38 : A frappe, B pare : enchainement d'entrainement
        {
            nom = "Entraînement au taijutsu", pack = "tension", sens = "face", dA = 15, dB = 15,
            debut  = { a = "arkaia_atelier_duo_taijutsu_debut_a", b = "arkaia_atelier_duo_taijutsu_debut_b", duree = 0.8 },
            boucle = { a = "arkaia_atelier_duo_taijutsu_boucle_a", b = "arkaia_atelier_duo_taijutsu_boucle_b", duree = 3.2 },
            fin    = { a = "arkaia_atelier_duo_taijutsu_fin_a", b = "arkaia_atelier_duo_taijutsu_fin_b", duree = 0.8 },
        },
        -- 39 : mise en scene consentie : A tient les poignets de B dans son dos
        {
            nom = "Arrestation", pack = "tension", sens = "derriere", dA = 10.5, dB = 7.5, cote = -4,
            debut  = { a = "arkaia_atelier_duo_arrestation_debut_a", b = "arkaia_atelier_duo_arrestation_debut_b", duree = 1 },
            boucle = { a = "arkaia_atelier_duo_arrestation_boucle_a", b = "arkaia_atelier_duo_arrestation_boucle_b", duree = 3 },
            fin    = { a = "arkaia_atelier_duo_arrestation_fin_a", b = "arkaia_atelier_duo_arrestation_fin_b", duree = 1.3 },
            contacts = {
                { ph = "debut", t0 = 0.72, t1 = 1, m0 = 0.35, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "boucle", t0 = 0, t1 = 3, m0 = 0, m1 = 0, r = "a", main = "L", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "fin", t0 = 0, t1 = 0.15, m0 = 0, m1 = 0.35, r = "a", main = "L", os = "ValveBiped.Bip01_R_Forearm" },
                { ph = "debut", t0 = 0.75, t1 = 1, m0 = 0.35, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_R_Clavicle" },
                { ph = "boucle", t0 = 0, t1 = 3, m0 = 0, m1 = 0, r = "a", main = "R", os = "ValveBiped.Bip01_R_Clavicle" },
                { ph = "fin", t0 = 0, t1 = 0.15, m0 = 0, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_R_Clavicle" },
            },
        },
        -- 40 : on leve sa coupe, on trinque, on boit
        {
            nom = "Trinquer", pack = "proches", sens = "face", dA = 18, dB = 18,
            anim   = { a = "arkaia_atelier_duo_trinquer_a", b = "arkaia_atelier_duo_trinquer_b", duree = 3.4 },
            libre = 1.53,
        },
        -- 41 : A tend un rouleau des deux mains, B le recoit
        {
            nom = "Remettre un parchemin", pack = "saluts", sens = "face", dA = 18, dB = 18,
            anim   = { a = "arkaia_atelier_duo_parchemin_a", b = "arkaia_atelier_duo_parchemin_b", duree = 3.6 },
            libre = 1.62,
        },
        -- 42 : A prend la main de B et s'incline
        {
            nom = "Baisemain", pack = "saluts", sens = "face", dA = 15.5, dB = 15.5,
            anim   = { a = "arkaia_atelier_duo_baisemain_a", b = "arkaia_atelier_duo_baisemain_b", duree = 3.6 },
            libre = 2.45, allonge = { za = 58.5, zb = 58.5, b = true },
            contacts = {
                { ph = "anim", t0 = 0.8, t1 = 2.45, m0 = 0.35, m1 = 0.35, a = "R", b = "R" },
            },
        },
        -- 43 : signe de la main, main sur le coeur, inclinaison
        {
            nom = "Adieu", pack = "saluts", sens = "face", dA = 20, dB = 20,
            anim   = { a = "arkaia_atelier_duo_adieu_a", b = "arkaia_atelier_duo_adieu_b", duree = 3.8 },
            libre = 1.71,
        },
        -- 44 : cote a cote : A montre au loin, B met la main en visiere
        {
            nom = "Indiquer le chemin", pack = "entraide", sens = "cote", dA = 13, dB = 13,
            anim   = { a = "arkaia_atelier_duo_indiquer_a", b = "arkaia_atelier_duo_indiquer_b", duree = 3.6 },
            libre = 1.62,
        },
        -- 45 : cote a cote : A leve le bras de B
        {
            nom = "Désigner le vainqueur", pack = "tension", sens = "cote", dA = 13, dB = 13,
            anim   = { a = "arkaia_atelier_duo_vainqueur_a", b = "arkaia_atelier_duo_vainqueur_b", duree = 4 },
            libre = 3, allonge = { za = 58.7, zb = 58.7 },
            contacts = {
                { ph = "anim", t0 = 1, t1 = 3, m0 = 0.35, m1 = 0.35, a = "R", b = "L" },
            },
        },
        -- 46 : cote a cote : poing sur le coeur, puis poings leves
        {
            nom = "Serment", pack = "proches", sens = "cote", dA = 13, dB = 13,
            anim   = { a = "arkaia_atelier_duo_serment_a", b = "arkaia_atelier_duo_serment_b", duree = 3.6 },
            libre = 1.62,
        },
        -- 47 : face a face : trois signes des mains ensemble
        {
            nom = "Mudras à deux", pack = "saluts", sens = "face", dA = 20, dB = 20,
            anim   = { a = "arkaia_atelier_duo_mudras_a", b = "arkaia_atelier_duo_mudras_b", duree = 3.6 },
            libre = 1.62,
        },
        -- 48 : A applaudit puis tape l'epaule de B
        {
            nom = "Féliciter", pack = "entraide", sens = "face", dA = 19, dB = 7,
            anim   = { a = "arkaia_atelier_duo_feliciter_a", b = "arkaia_atelier_duo_feliciter_b", duree = 3.4 },
            libre = 2.25, allonge = { za = 58.7, zb = 58.7 },
            contacts = {
                { ph = "anim", t0 = 1.4, t1 = 2.25, m0 = 0.35, m1 = 0.35, r = "a", main = "R", os = "ValveBiped.Bip01_L_Clavicle" },
            },
        },
    },
}

