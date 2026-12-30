-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/arbres/sh_katon.lua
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

-- NATURES V2 : L'ARBRE KATON (04/12/2026).
--
-- Renvoie les entrees que ARK_NV2.Declarer range dans JUTSU_SKILL_TREES.Katon,
-- au format des 45 techniques V1. Les kits (ark_katon_kt/, ark_katon_hiden/)
-- lisent leurs valeurs ici par leur raccord (ark_nv2/raccords/sv_katon.lua) :
-- chakra_cost, cooldown, damage, et les durees de controle nommees. Le panel
-- d'equilibrage (ARK_EQ) les surcharge comme pour la V1.
--
-- Valeurs : la grille commune des natures V2 (les kits de Toshi n'en ont pas :
-- ni chakra, ni recharge, et le D et le C ne faisaient aucun degat).
--   · damage = ce qu'encaisse au plus une cible restee dans la zone tout du long.
--     Le D et le C frappent une fois ; le A et le Hiden repartissent ce total
--     comme le kit (touches du souffle et brulure, impact puis zone de feu et
--     brulure). Le B (Endan, 06/12) : damage = l'explosion seule, car elle
--     projette la cible hors du feu au sol ; degats_sol = un tic de ce feu.
--   · duree_immobilisation (D) : plafond du fil qui retient la cible jusqu'a
--     l'explosion (1,9 s = le kit a portee maximale) ; duree_projection (D, C, B) :
--     signes bloques apres une projection (2 s du kit). Les deux passent par
--     ARK_CC (tenacite, immunites).
-- Grades : D genin, C chunin, B kakunin, A tokubetsu_jonin, S jonin (2 points),
-- Hiden jonin (3 points). Une seule branche, chaque technique demande la
-- precedente : depuis le 12/12 le Hiden demande le S (Destruction supreme, kit
-- ark_katon_s/ ; avant : pas de Katon S, le Hiden demandait le A).
--   · S : damage = passage du mur (une fois par cible) ; degats_sol = un tic du
--     feu au sol (0,5 s, 4 s au plus) ; degats_brulure = un tic de brulure (1 s,
--     ~4 s). Total d'une cible restee dans le feu : la grille S (450 a 570).

-- 08/12 : Endan, vitesse de la boule au panel (rayon_explosion a deja son libelle dans sh_equilibrage.lua)
ARK_EQ = ARK_EQ or {}
ARK_EQ.LibellesStats = ARK_EQ.LibellesStats or {}
ARK_EQ.BornesStats = ARK_EQ.BornesStats or {}
ARK_EQ.LibellesStats.vitesse_boule = "Vitesse de la boule (u/s)"
ARK_EQ.BornesStats.vitesse_boule = { 200, 4000, 50 }
ARK_EQ.BornesStats.rayon_explosion = ARK_EQ.BornesStats.rayon_explosion or { 50, 3000, 10 }
-- 09/12 : Fil du dragon, rayon de verrouillage autour du viseur (meme cle que le filet Raiton)
ARK_EQ.LibellesStats.rayon_visee = ARK_EQ.LibellesStats.rayon_visee or "Rayon autour du viseur pour verrouiller une cible (u)"
ARK_EQ.BornesStats.rayon_visee = ARK_EQ.BornesStats.rayon_visee or { 0, 400, 5 }
ARK_EQ.LibellesStats.portee = ARK_EQ.LibellesStats.portee or "Portée max (u)"
ARK_EQ.BornesStats.portee = ARK_EQ.BornesStats.portee or { 200, 6000, 50 }

local function Niveaux(base, format, chakra, recharge, degats, controles)
    local t = {}
    for i = 1, 5 do
        local n = {
            description = string.format("%s Niveau %d : " .. format, base, i, degats[i]),
            chakra_cost = chakra[i],
            cooldown = recharge[i],
            damage = degats[i],
        }
        -- une valeur par niveau (table de 5) ou la meme partout
        for k, v in pairs(controles or {}) do n[k] = istable(v) and v[i] or v end
        t[i] = n
    end
    return t
end

return {
    nv2_katon_fil_dragon = {
        name = "Fil du dragon",
        rank = "D",
        max_level = 5,
        prereq_jutsu = nil,
        prereq_grade = "genin",
        skill_point_cost = 1,
        icon = "ark_nature/katon/nv2_katon_fil_dragon",
        levels = Niveaux("Lance un kunai relié à un fil : la cible touchée est retenue, le feu file le long du fil, l'embrase et la projette.",
            "%d dégâts.", { 35, 38, 40, 42, 45 }, { 25, 23, 22, 20, 18 }, { 100, 110, 120, 130, 140 },
            { duree_immobilisation = 1.9, duree_projection = 2, rayon_visee = 80, portee = 1600 }),
    },
    nv2_katon_nuee_ardente = {
        name = "Nuée ardente",
        rank = "C",
        max_level = 5,
        prereq_jutsu = "nv2_katon_fil_dragon",
        prereq_grade = "chunin",
        skill_point_cost = 1,
        icon = "ark_nature/katon/nv2_katon_nuee_ardente",
        levels = Niveaux("Souffle une nuée de cendres brûlantes devant toi : tout s'embrase d'un coup et ceux qui sont dedans sont projetés.",
            "%d dégâts.", { 60, 64, 68, 72, 75 }, { 35, 33, 31, 29, 27 }, { 150, 160, 170, 180, 190 },
            { duree_projection = 2 }),
    },
    nv2_katon_endan = {
        name = "Endan",
        rank = "B",
        max_level = 5,
        prereq_jutsu = "nv2_katon_nuee_ardente",
        prereq_grade = "kakunin",
        skill_point_cost = 1,
        icon = "ark_nature/katon/nv2_katon_endan",
        -- 06/12 : damage = l'explosion (la cible touchee est projetee hors du feu) ; degats_sol = un tic du feu au sol
        -- (0,5 s, 3,3 s). Avant : damage = total explosion + feu, la cible n'en prenait que 55 % (ARKA, panel).
        levels = Niveaux("Crache une grosse balle de feu vers le point visé : l'explosion projette, puis le feu reste au sol et brûle.",
            "%d dégâts à l'explosion, puis le feu au sol brûle.", { 90, 95, 100, 105, 110 }, { 50, 48, 45, 43, 40 },
            { 200, 215, 230, 245, 260 },
            { duree_projection = 2, degats_sol = { 15, 16, 17, 18, 19 }, rayon_explosion = 230, vitesse_boule = 850 }),      -- 08/12 : rayon et vitesse au panel
    },
    nv2_katon_embrasement = {
        name = "Embrasement suprême",
        rank = "A",
        max_level = 5,
        prereq_jutsu = "nv2_katon_endan",
        prereq_grade = "tokubetsu_jonin",
        skill_point_cost = 1,
        icon = "ark_nature/katon/nv2_katon_embrasement",
        levels = Niveaux("Grand souffle de feu tenu cinq secondes, qui suit ta visée : il brûle tout sur sa ligne, puis une vaste zone au bout.",
            "jusqu'à %d dégâts au total.", { 125, 131, 137, 143, 150 }, { 80, 76, 72, 69, 65 }, { 300, 320, 340, 360, 380 }),
    },
    -- 12/12/2026 : kit de Toshi du 10/12, mis en ligne a la demande de Slayn. Valeurs = grille S des natures V2 : une cible restee
    -- dans le feu prend 452 (niv 1) a 567 (niv 5) : mur + 8 tics au sol + 4 tics de brulure.
    nv2_katon_destruction = {
        name = "Destruction suprême",
        rank = "S",
        max_level = 5,
        prereq_jutsu = "nv2_katon_embrasement",
        prereq_grade = "jonin",
        skill_point_cost = 2,
        icon = "ark_nature/katon/nv2_katon_destruction",
        levels = Niveaux("Un immense mur de feu balaie la zone devant toi, puis le sol brûle.",
            "%d dégâts au passage du mur.", { 160, 167, 175, 182, 190 }, { 120, 115, 110, 105, 100 },
            { 180, 190, 202, 214, 227 },
            { degats_sol = { 24, 25, 27, 28, 30 }, degats_brulure = { 20, 21, 22, 24, 25 } }),
    },
    nv2_katon_hiden_dragon = {
        name = "Dragon de feu",
        rank = "S",
        hiden = true,      -- le jeu ne connait que les rangs E a S (meme choix que les Hiden Doton, Suiton et Futon)
        max_level = 5,
        prereq_jutsu = "nv2_katon_destruction",      -- 12/12 : avant, nv2_katon_embrasement (pas de Katon S)
        prereq_grade = "jonin",
        skill_point_cost = 3,
        icon = "ark_nature/katon/nv2_katon_hiden_dragon",
        levels = Niveaux("Hiden. Un dragon de feu sort d'un portail, monte au ciel puis pique sur le point visé : impact, puis zone de feu.",
            "jusqu'à %d dégâts au total.", { 230, 238, 246, 254, 262 }, { 150, 145, 140, 135, 130 }, { 700, 750, 800, 850, 900 },
            { portee = 3500, rayon_visee = 80 }),      -- 10/12 : portee du point vise et verrou autour du viseur au panel
    },
}

