-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/arbres/sh_raiton.lua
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

-- NATURES V2 : L'ARBRE RAITON (04/12/2026).
--
-- Renvoie les entrees que ARK_NV2.Declarer range dans JUTSU_SKILL_TREES.Raiton,
-- au format des 45 techniques V1. Le kit (ark_raiton/) lit ses valeurs ici par
-- son raccord (ark_nv2/raccords/sv_raiton.lua) : chakra_cost, cooldown, damage,
-- radius. Le panel d'equilibrage (ARK_EQ) les surcharge comme pour la V1.
--
-- Valeurs : celles du kit de Toshi (ARK_RAITON_RANGS, marquees PROVISOIRES par
-- lui), reprises telles quelles. Grades : D genin, C chunin, B kakunin,
-- A tokubetsu_jonin, S jonin (2 points). Une seule branche, chaque technique
-- demande la precedente.
-- 12/12 : + Hiden « Cage de foudre » (jonin, 3 points, apres le rang S), kit de Toshi du 10/12.

local function Niveaux(base, chakra, recharge, degats, zone, autres)
    local t = {}
    for i = 1, 5 do
        t[i] = {
            description = string.format("%s Niveau %d : %d dégâts, zone de %d.", base, i, degats[i], zone),
            chakra_cost = chakra[i],
            cooldown = recharge[i],
            damage = degats[i],
            radius = zone,
        }
        for k, x in pairs(autres or {}) do t[i][k] = x end
    end
    return t
end

-- 08/12 : Filet electrique au panel (ark_raiton/techniques/filet.lua) : rayon autour du viseur pour verrouiller une cible, portee
ARK_EQ = ARK_EQ or {}
ARK_EQ.LibellesStats = ARK_EQ.LibellesStats or {}
ARK_EQ.BornesStats = ARK_EQ.BornesStats or {}
-- 18/12 : libelles communs a toutes les techniques qui ont cette stat (Katon, Futon...) : jamais de texte propre au Filet ici.
ARK_EQ.LibellesStats.rayon_visee = ARK_EQ.LibellesStats.rayon_visee or "Rayon autour du viseur pour verrouiller une cible (u)"
ARK_EQ.BornesStats.rayon_visee = ARK_EQ.BornesStats.rayon_visee or { 0, 400, 5 }
ARK_EQ.LibellesStats.portee = ARK_EQ.LibellesStats.portee or "Portée max (u)"
ARK_EQ.BornesStats.portee = ARK_EQ.BornesStats.portee or { 200, 6000, 50 }

-- 12/12 : Hiden, cage de foudre (moteur ark_ntc/, raccord ark_nv2/raccords/sv_raiton_cage.lua). damage = degats PAR COUP
-- (kit : 10) ; sphere : un coup toutes les 0,2 s sur la cible, mur : un coup toutes les 2 s au contact, 35 coups au plus
-- sous la sphere en 7 s. Chakra et recharge : ceux du Hiden Katon (meme rang). PROVISOIRE, a regler au panel.
local function NiveauxCage(chakra, recharge, degats)
    local t = {}
    for i = 1, 5 do
        t[i] = {
            -- courte : la fiche du menu F4 ne tient qu'environ 130 caracteres (detail des coups : libelle du panel)
            description = string.format("Hiden. Une cage de foudre t'entoure 7 s, une sphère d'éclairs la parcourt. Niveau %d : %d dégâts par coup.",
                i, degats[i]),
            chakra_cost = chakra[i],
            cooldown = recharge[i],
            damage = degats[i],
        }
    end
    return t
end

return {
    nv2_raiton_filet = {
        name = "Filet électrique",
        rank = "D",
        max_level = 5,
        prereq_jutsu = nil,
        prereq_grade = "genin",
        skill_point_cost = 1,
        icon = "ark_nature/raiton/nv2_raiton_filet",
        levels = Niveaux("Lance un filet électrique : la première cible touchée est immobilisée puis tirée jusqu'à toi.",
            { 35, 38, 40, 42, 45 }, { 25, 23, 22, 20, 18 }, { 100, 110, 120, 130, 140 }, 150, { rayon_visee = 60, portee = 3675 }),
    },
    nv2_raiton_outil = {
        name = "Décharge",
        rank = "C",
        max_level = 5,
        prereq_jutsu = "nv2_raiton_filet",
        prereq_grade = "chunin",
        skill_point_cost = 1,
        icon = "ark_nature/raiton/nv2_raiton_outil",
        levels = Niveaux("Trace une ligne de foudre droit devant, jusqu'au mur : chaque cible sur la ligne est électrocutée et immobilisée.",
            { 60, 64, 68, 71, 75 }, { 35, 33, 31, 29, 27 }, { 150, 160, 170, 180, 190 }, 250),
    },
    nv2_raiton_eclair = {
        name = "Éclair de foudre",
        rank = "B",
        max_level = 5,
        prereq_jutsu = "nv2_raiton_outil",
        prereq_grade = "kakunin",
        skill_point_cost = 1,
        icon = "ark_nature/raiton/nv2_raiton_eclair",
        levels = Niveaux("Un orage se forme sur la zone visée : dix frappes à 15 % des dégâts, puis une frappe finale à 100 %.",
            { 80, 84, 88, 92, 96 }, { 45, 43, 41, 39, 37 }, { 200, 215, 230, 245, 260 }, 520),
    },
    nv2_raiton_tonnerre = {
        name = "Tonnerre divin",
        rank = "A",
        max_level = 5,
        prereq_jutsu = "nv2_raiton_eclair",
        prereq_grade = "tokubetsu_jonin",
        skill_point_cost = 1,
        icon = "ark_nature/raiton/nv2_raiton_tonnerre",
        levels = Niveaux("Un éclair géant s'abat sur la cible : cinq touches, la dernière la projette en l'air.",
            { 110, 115, 120, 125, 130 }, { 60, 57, 54, 51, 48 }, { 300, 320, 340, 360, 380 }, 450),
    },
    nv2_raiton_kirin = {
        name = "Kirin",
        rank = "S",
        max_level = 5,
        prereq_jutsu = "nv2_raiton_tonnerre",
        prereq_grade = "jonin",
        skill_point_cost = 2,
        icon = "ark_nature/raiton/nv2_raiton_kirin",
        levels = Niveaux("Le Kirin descend de l'orage et s'abat sur la zone visée : frappe majeure qui projette, puis décharges.",
            { 160, 165, 170, 175, 180 }, { 90, 87, 84, 81, 78 }, { 450, 475, 500, 525, 550 }, 1200),
    },
    nv2_raiton_hiden_cage = {
        name = "Cage de foudre",
        rank = "S",
        hiden = true,      -- le jeu ne connait que les rangs E a S (meme choix que les autres Hiden)
        max_level = 5,
        prereq_jutsu = "nv2_raiton_kirin",
        prereq_grade = "jonin",
        skill_point_cost = 3,
        icon = "ark_nature/raiton/nv2_raiton_hiden_cage",
        levels = NiveauxCage({ 230, 238, 246, 254, 262 }, { 150, 145, 140, 135, 130 }, { 20, 21, 23, 24, 26 }),
    },
}

