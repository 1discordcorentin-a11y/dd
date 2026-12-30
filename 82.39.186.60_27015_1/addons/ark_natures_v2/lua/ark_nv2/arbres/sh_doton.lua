-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/arbres/sh_doton.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES V2 : L'ARBRE DOTON (04/12/2026).
--
-- Renvoie les entrees que ARK_NV2.Declarer range dans JUTSU_SKILL_TREES.Doton,
-- au format des 45 techniques V1. Le kit (ark_doton/) lit ses valeurs ici par
-- son raccord (ark_nv2/raccords/sv_doton.lua) : chakra_cost, cooldown, damage,
-- radius, duree_immobilisation. Le panel d'equilibrage (ARK_EQ) les surcharge
-- comme pour la V1.
--
-- Valeurs : celles du kit de Toshi (ARK_DOTON_RANGS, = la grille des natures V2),
-- reprises telles quelles. Hiden : degats de l'explosion du dome (700 -> 900),
-- pas ceux de la main V1 (400 -> 520). Grades : D genin, C chunin, B kakunin,
-- A tokubetsu_jonin, S jonin (2 points), Hiden jonin (3 points). Une seule
-- branche, chaque technique demande la precedente.
--
-- Zones : celles que le kit applique (Firmament : 1 200, sa version V2 active).
-- Le Hiden n'a pas de rayon ici : la taille du dome vient de la convar repliquee
-- ark_doton_hiden_rayon (le client construit la meme paroi).
-- duree_immobilisation : temps au sol que le kit impose a la victime (chute,
-- tenue) ; le raccord la fait passer par ARK_CC (tenacite, immunites).
-- Hypothese : rang « S » pour le Hiden (le jeu ne connait que E a S), avec
-- hiden = true pour le reconnaitre.

local function Niveaux(base, chakra, recharge, degats, zone, immo)
    local t = {}
    for i = 1, 5 do
        local txt = zone and string.format("%s Niveau %d : %d dégâts, zone de %d.", base, i, degats[i], zone)
            or string.format("%s Niveau %d : %d dégâts.", base, i, degats[i])
        t[i] = {
            description = txt,
            chakra_cost = chakra[i],
            cooldown = recharge[i],
            damage = degats[i],
            radius = zone,
            duree_immobilisation = immo,
        }
    end
    return t
end

return {
    nv2_doton_garde = {
        name = "Garde de pierre",
        rank = "D",
        max_level = 5,
        prereq_jutsu = nil,
        prereq_grade = "genin",
        skill_point_cost = 1,
        icon = "ark_nature/doton/nv2_doton_garde",
        levels = Niveaux("Cinq rochers sortent du sol et filent vers la cible visée : chaque impact frappe en zone et renverse.",
            { 35, 38, 40, 42, 45 }, { 25, 23, 22, 20, 18 }, { 100, 110, 120, 130, 140 }, 150, 2.1),
    },
    nv2_doton_pilon = {
        name = "Pilon de granit",
        rank = "C",
        max_level = 5,
        prereq_jutsu = "nv2_doton_garde",
        prereq_grade = "chunin",
        skill_point_cost = 1,
        icon = "ark_nature/doton/nv2_doton_pilon",
        levels = Niveaux("Un bloc de granit sort du sol derrière toi, passe au-dessus de ta tête et s'écrase devant : il renverse ceux qu'il touche.",
            { 60, 64, 68, 72, 75 }, { 35, 33, 31, 29, 27 }, { 150, 160, 170, 180, 190 }, 250, 2.1),
    },
    nv2_doton_motte = {
        name = "Motte de terre",
        rank = "B",
        max_level = 5,
        prereq_jutsu = "nv2_doton_pilon",
        prereq_grade = "kakunin",
        skill_point_cost = 1,
        icon = "ark_nature/doton/nv2_doton_motte",
        levels = Niveaux("Une motte de terre part vers l'ennemi le plus proche devant toi : à l'impact, la zone est frappée et la cible reste au sol.",
            { 90, 95, 100, 105, 110 }, { 50, 48, 45, 43, 40 }, { 200, 215, 230, 245, 260 }, 300, 2.9),
    },
    nv2_doton_machoires = {
        name = "Mâchoires de schiste",
        rank = "A",
        max_level = 5,
        prereq_jutsu = "nv2_doton_motte",
        prereq_grade = "tokubetsu_jonin",
        skill_point_cost = 1,
        icon = "ark_nature/doton/nv2_doton_machoires",
        levels = Niveaux("Trois paires de murs de schiste se referment sur la zone visée : le dernier claquement projette en l'air.",
            { 125, 131, 137, 143, 150 }, { 80, 76, 72, 69, 65 }, { 300, 320, 340, 360, 380 }, 400, 1.6),
    },
    nv2_doton_firmament = {
        name = "Tombeau du firmament",
        rank = "S",
        max_level = 5,
        prereq_jutsu = "nv2_doton_machoires",
        prereq_grade = "jonin",
        skill_point_cost = 2,
        icon = "ark_nature/doton/nv2_doton_firmament",
        levels = Niveaux("Une boule de roche géante se forme sur la zone visée, aspire les ennemis puis s'écrase et les éjecte.",
            { 160, 167, 175, 182, 190 }, { 120, 115, 110, 105, 100 }, { 450, 480, 510, 540, 570 }, 1200, 2.0),
    },
    nv2_doton_hiden_prison = {
        name = "Prison de terre",
        rank = "S",
        hiden = true,
        max_level = 5,
        prereq_jutsu = "nv2_doton_firmament",
        prereq_grade = "jonin",
        skill_point_cost = 3,
        icon = "ark_nature/doton/nv2_doton_hiden_prison",
        levels = Niveaux("Hiden. Un dôme de roche se referme sur la zone visée, puis explose : dégâts pleins dedans, 40 % autour.",
            { 230, 238, 246, 254, 262 }, { 150, 145, 140, 135, 130 }, { 700, 750, 800, 850, 900 }, nil, 2.1),
    },
}

