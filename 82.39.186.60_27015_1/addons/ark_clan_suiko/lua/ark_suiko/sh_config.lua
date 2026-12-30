-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/sh_config.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CLAN SUIKO : les cinq techniques (arbre du clan, ou SUB_JUTSU_TREE), le clan, et les libelles du panel.
--
-- ARK_SUIKO.Declarer() est appele par sh_subjutsu_config_2.lua juste avant ARK_EQ.RegisterTree (le registre des
-- parchemins, sh_scroll_config.lua, lit SUB_JUTSU_TREE juste apres) ; ARK_SUIKO.DeclarerClan() par sh_clans_config.lua
-- juste avant ARK_EQ.RegisterClans. Toutes les valeurs de jeu vivent dans `levels` (panel : <cle>_<stat>_lv<n>).
--
-- ARBRE DU CLAN (Slayn, 10/12/2026 : « comme un vrai clan, comme les autres clans ») : en mode classique, les quatre
-- techniques sont dans ARK_CLANS.Suiko.jutsu_tree (onglet CLAN, achetees aux points, en chaine), sans parchemin comme
-- les autres techniques de clan. Le dōjutsu suit l'exception des pupilles (`no_scroll`) : il se donne par le staff ou
-- le hub, ou se greffe.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO

-- Signes des mudras V2 (ARK_MUDRAS_NV2.Faire, style par rang : E/D vif, A/S ample, sinon classique).
-- Le rang S en a six : la plus longue suite du clan, jouee en style ample.
local SIGNES = {
    sub_suiko_ronces   = { "serpent", "tigre" },
    sub_suiko_pollen   = { "lievre", "chien", "chevre" },
    sub_suiko_bourgeon = { "rat", "chevre", "serpent", "coq" },
    sub_suiko_jardin   = { "serpent", "chevre", "dragon", "lievre", "coq", "tigre" },
}
S.SIGNES = SIGNES

-- Plafond commun des soins Suiko recus par une meme cible, toutes techniques et tous lanceurs confondus : `PLAFOND_PCT`
-- % de ses PV max par fenetre glissante de `PLAFOND_FENETRE` secondes (le bonus du dōjutsu s'applique apres).
S.PLAFOND_PCT = 35
S.PLAFOND_FENETRE = 10

-- Effets envoyes par le serveur (net ArkSuiko_Fx, 4 bits) : memes numeros des deux cotes. GENRE : soin, venin ou
-- sommeil (Pollen) d'une aura.
-- (le 4 etait le Bourgeon v1 : la v2 passe par son entite, il sert a la jauge de sommeil du Pollen v2)
S.OP = { RONCES_SAISIE = 2, POLLEN_SOUFFLE = 3, POLLEN_JAUGE = 4, JARDIN = 5, YEUX_SOIN = 6, FANER = 7, POLLEN_SOMMEIL = 8,
    YEUX_FIN = 9 }
S.GENRE = { SOIN = 1, VENIN = 2, SOMMEIL = 3 }
-- etats de l'entite du Bourgeon (ent_ark_suiko_bourgeon, NetworkVar Etat) : les petales se ferment sur l'allie, il voyage
-- sous terre, le bourgeon a fane sans l'emporter (coupe ou refuse), l'allie est sorti du lotus
S.BOURGEON = { OUVRE = 0, VOYAGE = 1, FANE = 2, SORTI = 3 }

-- Coupe-circuit des effets (repliquee, JAMAIS archivee : un 0 oublie resterait dans server.vdf). A 0, les clients ne
-- dessinent plus que le minimum lisible : anneaux, maillages, quelques petales. Le jeu, lui, ne change pas.
S.CV_FX = CreateConVar("ark_suiko_fx", "1", FCVAR_REPLICATED, "Effets du clan Suiko (0 = minimum lisible)", 0, 1)

local function N(t) return t end   -- lisibilite : une ligne par niveau

local ENTREES = {}

ENTREES.sub_suiko_ronces = {
    name = "Suiko : Ronces du Renouveau",
    rank = "D",
    prereq_grade = "genin_confirme",
    icon = "ark_clans_hd/suiko_ronces",
    -- la haie a toujours la meme taille (arc de 14 m, haut de 4,5 m) : les niveaux ne changent que sa force et sa duree
    levels = {
        N{ description = "Le sol se fend en arc devant vous et une haie de ronces géantes en jaillit. Elle reconnaît les vôtres : devant un allié, elle s'ouvre en arche et se referme derrière lui. L'ennemi qui la touche est saisi, cloué sur place, puis repart ralenti et empoisonné.\n[PvP] Haie de 14 m, non solide. Un ennemi qui la touche est immobilisé, puis ralenti et empoisonné ; la même haie ne le reprend qu'après un délai. Les alliés la traversent. Le Katon la consume plus vite.",
            chakra_cost = 45, cooldown = 18, portee = 900, duree = 8, entrave_duree = 1, ronces_rappel = 4,
            vitesse_ennemis = 0.7, ronces_ralenti = 2, venin_tick = 6, venin_duree = 4 },
        N{ description = "Les épines s'allongent, le poison mord davantage.",
            chakra_cost = 48, cooldown = 17, portee = 925, duree = 9, entrave_duree = 1.1, ronces_rappel = 4,
            vitesse_ennemis = 0.68, ronces_ralenti = 2.1, venin_tick = 7, venin_duree = 4.25 },
        N{ description = "La haie tient plus longtemps et serre plus fort.",
            chakra_cost = 52, cooldown = 16, portee = 950, duree = 10, entrave_duree = 1.2, ronces_rappel = 4,
            vitesse_ennemis = 0.65, ronces_ralenti = 2.2, venin_tick = 9, venin_duree = 4.5 },
        N{ description = "Ronces de maître : nul ne franchit la haie sans le payer.",
            chakra_cost = 56, cooldown = 15, portee = 975, duree = 11, entrave_duree = 1.3, ronces_rappel = 4,
            vitesse_ennemis = 0.62, ronces_ralenti = 2.35, venin_tick = 10, venin_duree = 4.75 },
        N{ description = "Les Ronces du Renouveau parfaites : le sol du clan se ferme à ses ennemis et s'ouvre aux siens.",
            chakra_cost = 60, cooldown = 14, portee = 1000, duree = 12, entrave_duree = 1.4, ronces_rappel = 4,
            vitesse_ennemis = 0.6, ronces_ralenti = 2.5, venin_tick = 12, venin_duree = 5 },
    },
}

-- v2 (10/12) : cinq fleurs geantes, jauge de sommeil, plus de venin (un poison reveillerait aussitot). La fleur garde sa
-- taille (3,8 m) ; le rayon du nuage va de 8,5 a 10 m.
ENTREES.sub_suiko_pollen = {
    name = "Suiko : Pollen du Sommeil",
    rank = "C",
    prereq_grade = "chunin",
    icon = "ark_clans_hd/suiko_pollen",
    levels = {
        N{ description = "Cinq corolles géantes percent le sol autour du point visé et soufflent un pollen lourd. L'ennemi qui y reste sent ses paupières tomber et ses signes ralentir, puis s'endort. Les alliés y sont soignés doucement.\n[PvP] Zone de cinq fleurs : jauge de sommeil chez l'ennemi (signes ralentis, puis sommeil ; un coup le réveille, sortir vide la jauge), ralenti ; alliés soignés (pas le lanceur). Chaque fleur détruite réduit la zone. Rien à travers un mur.",
            chakra_cost = 60, cooldown = 20, portee = 900, rayon = 340, duree = 6, vitesse_ennemis = 0.75, soin_pct_s = 1.5,
            temps_sommeil = 3, sommeil = 1.5, repit = 4, signes_lents = 0.3, fleur_vie = 300 },
        N{ description = "Les corolles s'élargissent, le sommeil vient plus vite.",
            chakra_cost = 65, cooldown = 19, portee = 950, rayon = 355, duree = 6.5, vitesse_ennemis = 0.72, soin_pct_s = 1.75,
            temps_sommeil = 2.75, sommeil = 1.5, repit = 4, signes_lents = 0.35, fleur_vie = 340 },
        N{ description = "Le pollen alourdit les mains : les signes peinent.",
            chakra_cost = 72, cooldown = 18, portee = 1000, rayon = 370, duree = 7, vitesse_ennemis = 0.69, soin_pct_s = 2,
            temps_sommeil = 2.5, sommeil = 1.5, repit = 4, signes_lents = 0.4, fleur_vie = 380 },
        N{ description = "Nuage de maître : il tient longtemps et endort vite.",
            chakra_cost = 78, cooldown = 17, portee = 1050, rayon = 385, duree = 7.5, vitesse_ennemis = 0.66, soin_pct_s = 2.25,
            temps_sommeil = 2.25, sommeil = 1.5, repit = 4, signes_lents = 0.45, fleur_vie = 420 },
        N{ description = "Pollen du Sommeil parfait : un printemps entier dans un souffle.",
            chakra_cost = 85, cooldown = 16, portee = 1100, rayon = 400, duree = 8, vitesse_ennemis = 0.62, soin_pct_s = 2.5,
            temps_sommeil = 2, sommeil = 1.5, repit = 4, signes_lents = 0.5, fleur_vie = 460 },
    },
}

ENTREES.sub_suiko_bourgeon = {
    name = "Suiko : Bourgeon de renaissance",
    rank = "B",
    prereq_grade = "kakunin",
    icon = "ark_clans_hd/suiko_bourgeon",
    -- le bourgeon, la vague et le lotus ont toujours la meme taille, et la portee reste de 30 m : les niveaux ne changent
    -- que la protection a la sortie, le cout et la recharge
    levels = {
        N{ description = "Le sol se fend sous l'allié visé et un bourgeon géant se referme sur lui. Il l'emporte sous terre, sous les murs et sous les ennemis ; une vague de terre court jusqu'à vous, et il renaît dans un lotus à vos côtés, hors d'atteinte des étourdissements quelques secondes.\n[PvP] Allié du village ou de l'escouade, à 30 m au plus. Intouchable dès que le bourgeon est fermé. Un étourdissement sur vous avant la fermeture l'arrête ; l'allié peut refuser en sautant.",
            chakra_cost = 80, cooldown = 45, portee = 1200, protection_duree = 3, refus_recharge = 5 },
        N{ description = "Le lotus le garde plus longtemps à l'abri.",
            chakra_cost = 84, cooldown = 43, portee = 1200, protection_duree = 3.5, refus_recharge = 5 },
        N{ description = "La terre vous rend les vôtres plus souvent.",
            chakra_cost = 88, cooldown = 41, portee = 1200, protection_duree = 4, refus_recharge = 5 },
        N{ description = "Bourgeon de maître : la renaissance est une armure.",
            chakra_cost = 92, cooldown = 39, portee = 1200, protection_duree = 4.5, refus_recharge = 5 },
        N{ description = "Bourgeon de renaissance parfait : nul allié n'est trop loin pour le clan Suiko.",
            chakra_cost = 96, cooldown = 37, portee = 1200, protection_duree = 5, refus_recharge = 5 },
    },
}

ENTREES.sub_suiko_jardin = {
    name = "Suiko : Le Jardin du Renouveau",
    rank = "S",
    prereq_grade = "commandant_jonin",
    icon = "ark_clans_hd/suiko_jardin",
    -- l'arbre a toujours la meme taille (31 m de haut, rayon 1 200 u sous la couronne) : les niveaux ne changent que sa
    -- force, sa duree et sa recharge
    levels = {
        N{ description = "Le secret du clan. La terre se fend, cinq troncs en jaillissent et se tressent en une glycine géante, haute comme une tour. Tant qu'elle fleurit, elle prend sur elle une part des coups portés aux vôtres. Puis elle se défait en une tempête de pétales qui leur rend ce qu'elle a souffert.\n[PvP] À ciel ouvert. Sous la couronne, l'arbre encaisse une part des dégâts de vos alliés et de vous-même ; ses grappes tombent à mesure. À la fin, ou s'il est abattu, ce qu'il a encaissé soigne vos alliés et empoisonne vos ennemis. Un étourdissement pendant la pousse l'arrête.",
            chakra_cost = 220, cooldown = 120, rayon = 1200, duree = 10, part_absorbee = 30, arbre_vie = 1800, tempete_part = 40,
            tempete_soin_max = 10, tempete_venin_max = 120, tempete_venin_duree = 5, jardin_annonce = 1, jardin_montee = 3.5 },
        N{ description = "Les racines plongent plus profond : l'arbre encaisse davantage.",
            chakra_cost = 240, cooldown = 113, rayon = 1200, duree = 10.5, part_absorbee = 34, arbre_vie = 2200, tempete_part = 45,
            tempete_soin_max = 12, tempete_venin_max = 140, tempete_venin_duree = 5, jardin_annonce = 1, jardin_montee = 3.5 },
        N{ description = "La couronne s'épaissit, et la tempête se fait plus vive.",
            chakra_cost = 260, cooldown = 105, rayon = 1200, duree = 11, part_absorbee = 38, arbre_vie = 2600, tempete_part = 50,
            tempete_soin_max = 14, tempete_venin_max = 160, tempete_venin_duree = 5, jardin_annonce = 1, jardin_montee = 3.5 },
        N{ description = "Jardin de maître : sa floraison couvre le champ de bataille.",
            chakra_cost = 280, cooldown = 98, rayon = 1200, duree = 11.5, part_absorbee = 42, arbre_vie = 3000, tempete_part = 55,
            tempete_soin_max = 16, tempete_venin_max = 180, tempete_venin_duree = 5, jardin_annonce = 1, jardin_montee = 3.5 },
        N{ description = "Le Jardin du Renouveau parfait : là où il fleurit, le clan Suiko ne tombe pas.",
            chakra_cost = 300, cooldown = 90, rayon = 1200, duree = 12, part_absorbee = 45, arbre_vie = 3400, tempete_part = 60,
            tempete_soin_max = 18, tempete_venin_max = 200, tempete_venin_duree = 5, jardin_annonce = 1, jardin_montee = 3.5 },
    },
}

ENTREES.sub_suiko_yeux = {
    name = "Suiko : Les Yeux du Renouveau",
    rank = "A",
    prereq_grade = "jonin",
    icon = "ark_sub_hd/sub_suiko_yeux",
    category = "Dojutsu",
    no_scroll = true,
    -- consignes au-dessus de la barre (cl_combat_instructions.lua), comme le Taiyogan : la relance ferme
    -- (sv_combat_menu, isActiveToggle), l'action de pupille envoie le soin (cl_yeux)
    consignes = {
        { "touche:MOUSE2", "Fermer les yeux" },
        { "bind:pupille_special", "Soin à distance" },
    },
    levels = {
        N{ description = "Le dōjutsu caché du clan Suiko. Vos pupilles s'ouvrent en fleurs violettes et le monde s'assombrit : chaque être vivant devient une fleur à cinq pétales, même derrière un mur. Un pétale vaut un cinquième de sa vie : violet pour l'ennemi, vert pour l'allié, rouge pour l'ennemi au dernier pétale. Vos soins gagnent en force, et d'un regard une racine de lumière court au sol soigner un allié au loin, mais elle mène tout droit à vous. Les pétales de l'iris tombent un à un : c'est le temps qui reste. Refermés, vos yeux voient flou un moment.\n[PvP] Bascule. Vie de chaque être à portée, à travers les murs. Soins donnés renforcés, soin à distance [touche de pupille] dont la racine se voit. Chakra en continu, fatigue progressive, vue brouillée à la fermeture.",
            chakra_cost = 40, chakra_par_seconde = 6, cooldown = 10, soins_bonus = 15, vue_portee = 2400, flou_fin = 6,
            soin_portee = 1500, cone = 5, soin_pct = 6, soin_chakra = 30, soin_cooldown = 7,
            fatigue_seuil = 20, fatigue_hausse = 5, fatigue_max = 45, fatigue_repos = 30 },
        N{ description = "Les fleurs des pupilles s'ouvrent plus grand.",
            chakra_cost = 38, chakra_par_seconde = 5.5, cooldown = 10, soins_bonus = 18, vue_portee = 2600, flou_fin = 6,
            soin_portee = 1650, cone = 5, soin_pct = 7, soin_chakra = 29, soin_cooldown = 6.5,
            fatigue_seuil = 25, fatigue_hausse = 4.5, fatigue_max = 53, fatigue_repos = 27 },
        N{ description = "Le regard porte loin et se fatigue moins vite.",
            chakra_cost = 35, chakra_par_seconde = 5, cooldown = 10, soins_bonus = 22, vue_portee = 2800, flou_fin = 6,
            soin_portee = 1850, cone = 5.5, soin_pct = 8, soin_chakra = 28, soin_cooldown = 6,
            fatigue_seuil = 30, fatigue_hausse = 4, fatigue_max = 62, fatigue_repos = 25 },
        N{ description = "Yeux de maître : la fleur des pupilles ne fane presque plus.",
            chakra_cost = 32, chakra_par_seconde = 4.5, cooldown = 10, soins_bonus = 26, vue_portee = 3000, flou_fin = 6,
            soin_portee = 2000, cone = 5.5, soin_pct = 9, soin_chakra = 26, soin_cooldown = 5.5,
            fatigue_seuil = 35, fatigue_hausse = 3.5, fatigue_max = 71, fatigue_repos = 22 },
        N{ description = "Les Yeux du Renouveau parfaits : à soixante mètres, rien de ce qui vit n'échappe à votre regard.",
            chakra_cost = 30, chakra_par_seconde = 4, cooldown = 10, soins_bonus = 30, vue_portee = 3150, flou_fin = 6,
            soin_portee = 2200, cone = 6, soin_pct = 10, soin_chakra = 25, soin_cooldown = 5,
            fatigue_seuil = 40, fatigue_hausse = 3, fatigue_max = 80, fatigue_repos = 20 },
    },
}
S.ENTREES = ENTREES

-- Libelles et bornes du panel (lus par ARK_EQ.RegisterTree, donc poses avant). ATTENTION : ARK_EQ.LibellesStats et
-- ARK_EQ.BornesStats s'indexent par le NOM NU de la stat, pour TOUTES les techniques (sh_equilibrage.lua, Libelle et
-- GuessRange) : seuls des noms qu'aucune autre technique ne porte sont donc poses ici (verifie le 09/12/2026). Les noms
-- communs (portee, cone, rayon, duree, chakra_par_seconde...) gardent les libelles et bornes du jeu.
local LIBELLES = {
    soin_pct = { "Soin immédiat (% des PV max de la cible)", 0, 50, 0.5 },
    soin_pct_s = { "Soin de zone (% des PV max par seconde)", 0, 20, 0.05 },
    venin_tick = { "Poison : dégâts par seconde", 0, 200, 1 },
    venin_duree = { "Poison : durée (sec)", 0, 30, 0.5 },
    entrave_duree = { "Ronces : durée d'immobilisation (sec)", 0, 6, 0.1 },
    ronces_rappel = { "Ronces : la même haie ne reprend un ennemi qu'après (sec)", 0.5, 30, 0.5 },
    ronces_ralenti = { "Ronces : ralenti après l'immobilisation (sec)", 0, 15, 0.1 },
    vitesse_ennemis = { "Vitesse des ennemis touchés (multiplicateur, 1 = aucun ralenti)", 0.1, 1, 0.01 },
    protection_duree = { "Bourgeon : à la sortie du lotus, étourdissements refusés pendant (sec)", 0, 15, 0.5 },
    refus_recharge = { "Bourgeon : recharge quand l'allié refuse (sec)", 0, 60, 0.5 },
    jardin_annonce = { "Jardin : annonce (sec)", 0.3, 3, 0.1 },
    jardin_montee = { "Jardin : pousse de l'arbre, éclosion comprise (sec)", 2, 6, 0.1 },
    part_absorbee = { "Jardin : part des coups prise par l'arbre (%)", 0, 90, 1 },
    arbre_vie = { "Jardin : vie de l'arbre (PV)", 100, 20000, 50 },
    tempete_part = { "Tempête : part rendue de ce que l'arbre a encaissé (%)", 0, 200, 5 },
    tempete_soin_max = { "Tempête : soin au plus par allié (% de ses PV max)", 0, 50, 1 },
    tempete_venin_max = { "Tempête : poison au plus par ennemi (dégâts en tout)", 0, 2000, 10 },
    tempete_venin_duree = { "Tempête : durée du poison (sec)", 1, 30, 0.5 },
    soins_bonus = { "Soins donnés renforcés (%)", 0, 100, 1 },
    vue_portee = { "Yeux : portée des fleurs, à travers les murs (unités)", 0, 6000, 50 },
    flou_fin = { "Yeux : vue brouillée à la fermeture (sec)", 0, 12, 0.5 },
    soin_portee = { "Soin à distance : portée (unités)", 0, 6000, 50 },
    soin_chakra = { "Soin à distance : chakra", 0, 300, 1 },
    soin_cooldown = { "Soin à distance : recharge (sec)", 0, 60, 0.5 },
    fatigue_seuil = { "Fatigue : commence après (sec ouverts)", 0, 600, 1 },
    fatigue_hausse = { "Fatigue : hausse du coût (% par seconde)", 0, 50, 0.5 },
    fatigue_max = { "Fatigue : les yeux se ferment après (sec ouverts)", 5, 900, 1 },
    fatigue_repos = { "Fatigue : repos forcé (sec)", 0, 300, 1 },
}

S.LIBELLES = LIBELLES

local function PoserLibelles()
    if not ARK_EQ then return end
    ARK_EQ.LibellesStats = ARK_EQ.LibellesStats or {}
    ARK_EQ.BornesStats = ARK_EQ.BornesStats or {}
    for stat, def in pairs(LIBELLES) do
        -- jamais par-dessus un libelle ou des bornes qu'un autre addon aurait deja poses pour ce nom
        if ARK_EQ.LibellesStats[stat] == nil then ARK_EQ.LibellesStats[stat] = def[1] end
        if ARK_EQ.BornesStats[stat] == nil then ARK_EQ.BornesStats[stat] = { def[2], def[3], def[4] } end
    end
end

-- En mode classique, les quatre techniques vivent dans l'arbre du clan, comme chez les autres clans (Slayn, 10/12/2026 :
-- « comme un vrai clan, comme les autres clans ») : onglet CLAN des menus, achetees aux points, en chaine. Leurs cles
-- ne changent pas (le panel range ses valeurs par cle). Le dōjutsu reste une pupille de SUB_JUTSU_TREE, comme le
-- Byakugan ou le Sharingan, qui ne sont pas non plus dans l'arbre de leur clan.
local ARBRE = {
    { "sub_suiko_ronces", nil },
    { "sub_suiko_pollen", "sub_suiko_ronces" },
    { "sub_suiko_bourgeon", "sub_suiko_pollen" },
    { "sub_suiko_jardin", "sub_suiko_bourgeon" },
}
S.DOJUTSU = "sub_suiko_yeux"

local function Copie(cle)
    local d = {}
    for k, v in pairs(ENTREES[cle]) do d[k] = v end
    d.max_level = 5
    d.skill_point_cost = d.skill_point_cost or 1
    d.signes = SIGNES[cle]
    return d
end

--- `jid` est-il une technique de l'arbre du clan (mode classique) ? Sinon, elle vit dans SUB_JUTSU_TREE.
function S.EstDeClan(jid)
    return S.MODE == 2 and jid ~= S.DOJUTSU and ENTREES[jid] ~= nil
end

--- L'entree d'une technique du clan, la ou elle vit (arbre du clan ou SUB_JUTSU_TREE).
function S.Entree(jid)
    if S.EstDeClan(jid) then
        local c = ARK_CLANS and ARK_CLANS[S.CLAN]
        return c and istable(c.jutsu_tree) and c.jutsu_tree[jid] or nil
    end
    return SUB_JUTSU_TREE and SUB_JUTSU_TREE[jid] or nil
end

--- Ecrit dans SUB_JUTSU_TREE ce qui n'est pas dans l'arbre du clan : le dōjutsu ; en mode dev, les cinq (appele par
--- sh_subjutsu_config_2.lua, avant RegisterTree).
function S.Declarer()
    if not SUB_JUTSU_TREE then return end
    PoserLibelles()
    for cle in pairs(ENTREES) do
        if S.EstDeClan(cle) then
            SUB_JUTSU_TREE[cle] = nil
        else
            local d = Copie(cle)
            d.clan = S.CLAN
            d.category = d.category or "Suiko"
            d.hidden = true
            -- mode dev : rien n'en sort (le registre des parchemins ne connait pas `dev`) ; en classique, il ne reste ici
            -- que le dōjutsu, sans parchemin (`no_scroll`)
            if S.MODE == 1 then d.dev = true end
            SUB_JUTSU_TREE[cle] = d
        end
    end
end

--- Le clan et son arbre (Ronces D -> Pollen C -> Bourgeon B -> Jardin S). Mode classique seulement.
function S.DeclarerClan()
    if S.MODE ~= 2 or not ARK_CLANS then return end
    PoserLibelles()
    local arbre = {}
    for i = 1, #ARBRE do
        local cle, avant = ARBRE[i][1], ARBRE[i][2]
        local d = Copie(cle)
        d.prereq_jutsu = avant
        arbre[cle] = d
    end
    ARK_CLANS[S.CLAN] = {
        name = S.CLAN,
        description = "Fleurs, Médecine, Poison. Le clan de la glycine soigne les siens et empoisonne ses ennemis.",
        jutsu_tree = arbre,
    }
end

