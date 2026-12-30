-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/arbres/sh_suiton.lua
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

-- NATURES V2 : L'ARBRE SUITON (04/12/2026).
--
-- Renvoie les entrees que ARK_NV2.Declarer range dans JUTSU_SKILL_TREES.Suiton,
-- au format des 45 techniques V1. Le kit (ark_suiton/) lit ses valeurs ici par
-- son raccord (ark_nv2/raccords/sv_suiton.lua) : chakra_cost, cooldown, damage,
-- radius, duree_prison. Le panel d'equilibrage (ARK_EQ) les surcharge comme pour la V1.
--
-- Valeurs : celles du kit de Toshi (ARK_SUITON_RANGS, marquees PROVISOIRES par
-- lui), reprises telles quelles et DANS SES UNITES :
--   · Bruine : `damage` = degats d'un lancer, repartis en 10 jets (chaque jet fait
--     le dixieme, arrondi au-dessus) ;
--   · Megido : `damage` = degats PAR TRAIT, 4 traits au plus par cible (ne pas
--     multiplier : le kit le fait) ;
--   · Hiden : une seule valeur dans le kit (provisoire) : passe a 5 niveaux sur la
--     grille des Hiden ; `damage` = total au plus par cible (le kit en tire
--     l'ecrasement et les tics de zone).
--   · Requins en orbite (B, 12/12/2026) : kit a part de Toshi (ark_suitonb/, valide
--     par lui le 10/12), raccord ark_nv2/raccords/sv_suiton_requin.lua ; `damage` =
--     degats PAR requin (4 requins), `radius` = rayon de chaque explosion.
-- Grades et points : D genin 1, C chunin 1, B kakunin 1, A tokubetsu_jonin 1,
-- S jonin 2, Hiden jonin 3. Le A demande le B depuis le 12/12 (avant : pas de rang B,
-- Requin aqueux du 03/12 mis de cote, le A demandait le C). La Coupe aqueuse (ancien D)
-- n'est pas livree.

local function Niveaux(base, chakra, recharge, degats, texte, extra)
    local t = {}
    for i = 1, 5 do
        t[i] = {
            description = string.format("%s Niveau %d : %s.", base, i, texte(degats[i])),
            chakra_cost = chakra[i],
            cooldown = recharge[i],
            damage = degats[i],
        }
        for k, v in pairs(extra or {}) do t[i][k] = v end
    end
    return t
end

return {
    nv2_suiton_bruine = {
        name = "Bruine d'eau",
        rank = "D",
        max_level = 5,
        prereq_jutsu = nil,
        prereq_grade = "genin",
        skill_point_cost = 1,
        icon = "ark_nature/suiton/nv2_suiton_bruine",
        levels = Niveaux("Une bulle d'eau se forme puis éclate en dix jets guidés sur la cible visée et les adversaires proches : chaque jet qui touche fait chuter.",
            { 35, 38, 40, 42, 45 }, { 25, 23, 22, 20, 18 }, { 35, 38, 41, 44, 47 },
            function(d) return string.format("%d dégâts répartis en 10 jets (%d par jet), zone de 150", d, math.ceil(d / 10)) end,
            { radius = 150 }),
    },
    nv2_suiton_prison = {
        name = "Prison aqueuse",
        rank = "C",
        max_level = 5,
        prereq_jutsu = "nv2_suiton_bruine",
        prereq_grade = "chunin",
        skill_point_cost = 1,
        icon = "ark_nature/suiton/nv2_suiton_prison",
        levels = Niveaux("Une poussée d'eau enferme la première cible touchée dans une bulle qui la soulève et la retient, puis éclate et la fait chuter.",
            { 50, 53, 56, 58, 60 }, { 30, 28, 27, 25, 23 }, { 50, 54, 58, 62, 66 },
            function(d) return string.format("%d dégâts, prison de 3 s", d) end,
            { duree_prison = 3 }),
    },
    nv2_suiton_requin = {
        name = "Requins en orbite",
        rank = "B",
        max_level = 5,
        prereq_jutsu = "nv2_suiton_prison",
        prereq_grade = "kakunin",
        skill_point_cost = 1,
        icon = "ark_nature/suiton/nv2_suiton_requin",
        levels = Niveaux("Quatre requins d'eau tournent autour de toi, puis foncent sur le point visé.",
            { 70, 74, 78, 82, 86 }, { 30, 29, 28, 27, 26 }, { 22, 24, 26, 28, 30 },
            function(d) return string.format("%d dégâts par requin", d) end,
            { radius = 100 }),
    },
    nv2_suiton_miroir = {
        name = "Miroir d'eau",
        rank = "A",
        max_level = 5,
        prereq_jutsu = "nv2_suiton_requin",
        prereq_grade = "tokubetsu_jonin",
        skill_point_cost = 1,
        icon = "ark_nature/suiton/nv2_suiton_miroir",
        levels = Niveaux("Un miroir d'eau géant se forme au-dessus du point visé puis s'abat : les cibles sous l'impact sont projetées.",
            { 90, 95, 100, 105, 110 }, { 45, 43, 41, 39, 37 }, { 120, 129, 138, 147, 156 },
            function(d) return string.format("%d dégâts à l'impact", d) end),
    },
    nv2_suiton_megido = {
        name = "Megido",
        rank = "S",
        max_level = 5,
        prereq_jutsu = "nv2_suiton_miroir",
        prereq_grade = "jonin",
        skill_point_cost = 2,
        icon = "ark_nature/suiton/nv2_suiton_megido",
        levels = Niveaux("Des lentilles d'eau se forment dans le ciel et criblent la zone visée de traits d'eau ; un abri arrête les traits.",
            { 160, 167, 175, 182, 190 }, { 120, 115, 110, 105, 100 }, { 60, 64, 68, 72, 76 },
            function(d) return string.format("%d dégâts par trait, 4 traits au plus par cible (%d au total)", d, 4 * d) end),
    },
    nv2_suiton_hiden_dragon = {
        name = "Furie du Dragon Aqueux",
        rank = "S",
        hiden = true,      -- le jeu ne connait que les rangs E a S (meme choix que le Hiden Doton)
        max_level = 5,
        prereq_jutsu = "nv2_suiton_megido",
        prereq_grade = "jonin",
        skill_point_cost = 3,
        icon = "ark_nature/suiton/nv2_suiton_hiden_dragon",
        levels = Niveaux("Une sphère d'eau projette les cibles en l'air et les y retient, puis un dragon d'eau s'abat et les écrase ; la zone frappe encore ensuite.",
            { 230, 238, 246, 254, 262 }, { 150, 145, 140, 135, 130 }, { 700, 750, 800, 850, 900 },
            function(d) return string.format("%d dégâts au plus par cible, écrasement et zone compris", d) end),
    },
}

