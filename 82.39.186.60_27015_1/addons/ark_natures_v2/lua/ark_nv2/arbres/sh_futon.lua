-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/arbres/sh_futon.lua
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

-- NATURES V2 : L'ARBRE FUTON (04/12/2026).
--
-- Renvoie les entrees que ARK_NV2.Declarer range dans JUTSU_SKILL_TREES.Futon,
-- au format des 45 techniques V1. Le kit (ark_futon_yu/) lit ses valeurs ici par
-- son raccord (ark_nv2/raccords/sv_futon.lua) : chakra_cost, cooldown, damage et
-- la duree de la prise (champ nomme, en secondes). Le panel d'equilibrage
-- (ARK_EQ) les surcharge comme pour la V1.
--
-- Valeurs : le kit de Toshi n'en a aucune (ni degats, ni cout, ni recharge) :
-- grille commune des natures V2. Grades : D genin, C chunin, B kakunin,
-- A tokubetsu_jonin, S jonin (2 points), Hiden jonin (3 points). Une seule
-- branche, chaque technique demande la precedente. Rang B = le Javelot seul
-- (Filet de vent et Courant ne sont pas livres). Hiden : rang « S » avec
-- hiden = true (le jeu ne connait que E a S, sh_grades.lua JUTSU_RANK_ORDER).
--
-- Degats : `damage` = total pour une cible qui subit toute la technique ; le
-- raccord le repartit sur les coups du kit (trois lames, coupures, prise,
-- impact, explosion). Durees de prise = celles du kit (le panel peut les
-- raccourcir ; le kit les borne a la duree de l'effet).

local function Niveaux(base, chakra, recharge, degats, champ, duree, autres)
    local t = {}
    for i = 1, 5 do
        t[i] = {
            description = string.format("%s Niveau %d : %d dégâts.", base, i, degats[i]),
            chakra_cost = chakra[i],
            cooldown = recharge[i],
            damage = degats[i],
        }
        if champ then t[i][champ] = duree end
        for k, x in pairs(autres or {}) do t[i][k] = x end
    end
    return t
end

-- 08/12 : rayon de touche du Javelot (u, de l'axe au corps de la cible ; ark_futon_yu/sorts/b.lua), au panel
ARK_EQ = ARK_EQ or {}
ARK_EQ.LibellesStats = ARK_EQ.LibellesStats or {}
ARK_EQ.BornesStats = ARK_EQ.BornesStats or {}
ARK_EQ.LibellesStats.rayon_touche = "Rayon de touche (u, de l'axe du javelot au corps)"
ARK_EQ.BornesStats.rayon_touche = { 20, 250, 5 }
-- 09/12 : portee de la Zone de levitation (point vise le plus loin, ark_futon_yu/sorts/c.lua)
ARK_EQ.LibellesStats.portee = ARK_EQ.LibellesStats.portee or "Portée max (u)"
ARK_EQ.BornesStats.portee = ARK_EQ.BornesStats.portee or { 200, 6000, 50 }

return {
    nv2_futon_balles_vide = {
        name = "Balles du vide",
        rank = "D",
        max_level = 5,
        prereq_jutsu = nil,
        prereq_grade = "genin",
        skill_point_cost = 1,
        icon = "ark_nature/futon/nv2_futon_balles_vide",
        levels = Niveaux("Trois lames de vent partent droit devant et éclatent sur la première cible ou au sol : chaque lame inflige un tiers des dégâts.",
            { 35, 38, 40, 42, 45 }, { 25, 23, 22, 20, 18 }, { 100, 110, 120, 130, 140 }),
    },
    nv2_futon_levitation = {
        name = "Zone de lévitation",
        rank = "C",
        max_level = 5,
        prereq_jutsu = "nv2_futon_balles_vide",
        prereq_grade = "chunin",
        skill_point_cost = 1,
        icon = "ark_nature/futon/nv2_futon_levitation",
        levels = Niveaux("Ouvre une zone de vent au sol devant toi : ceux qui y entrent flottent, se déplacent à peine et sont coupés par les lames qui montent du sol.",
            { 60, 64, 68, 71, 75 }, { 35, 33, 31, 29, 27 }, { 150, 160, 170, 180, 190 }, "duree_levitation", 3.2, { portee = 650 }),
    },
    nv2_futon_javelot = {
        name = "Javelot",
        rank = "B",
        max_level = 5,
        prereq_jutsu = "nv2_futon_levitation",
        prereq_grade = "kakunin",
        skill_point_cost = 1,
        icon = "ark_nature/futon/nv2_futon_javelot",
        levels = Niveaux("Charge un javelot de vent et lance-le où tu vises : il embroche tous ceux qu'il croise et les cloue au premier mur.",
            { 90, 95, 100, 105, 110 }, { 50, 48, 45, 43, 40 }, { 200, 215, 230, 245, 260 }, "duree_prise", 2.7, { rayon_touche = 90 }),
    },
    nv2_futon_point_rupture = {
        name = "Point de rupture",
        rank = "A",
        max_level = 5,
        prereq_jutsu = "nv2_futon_javelot",
        prereq_grade = "tokubetsu_jonin",
        skill_point_cost = 1,
        icon = "ark_nature/futon/nv2_futon_point_rupture",
        levels = Niveaux("Une sphère de vent aspire tout ce qui l'entoure pendant cinq secondes, puis explose et projette chacun au loin.",
            { 125, 131, 138, 144, 150 }, { 80, 76, 73, 69, 65 }, { 300, 320, 340, 360, 380 }, "duree_aspiration", 5.35),
    },
    nv2_futon_vide_total = {
        name = "Vide total",
        rank = "S",
        max_level = 5,
        prereq_jutsu = "nv2_futon_point_rupture",
        prereq_grade = "jonin",
        skill_point_cost = 2,
        icon = "ark_nature/futon/nv2_futon_vide_total",
        levels = Niveaux("Chasse l'air d'une zone immense : ceux qui s'y trouvent restent figés dans le vide, puis l'air revient d'un coup et les projette.",
            { 160, 168, 175, 183, 190 }, { 120, 115, 110, 105, 100 }, { 450, 480, 510, 540, 570 }, "duree_vide", 4.55),
    },
    nv2_futon_hiden_rasenshuriken = {
        name = "Hiden : Rasenshuriken",
        rank = "S",
        hiden = true,      -- le jeu ne connait que les rangs E a S (meme choix que les Hiden Doton et Suiton)
        max_level = 5,
        prereq_jutsu = "nv2_futon_vide_total",
        prereq_grade = "jonin",
        skill_point_cost = 3,
        icon = "ark_nature/futon/nv2_futon_hiden_rasenshuriken",
        levels = Niveaux("Tu t'élèves en formant un shuriken de vent géant et le lances : il ouvre un dôme qui aspire et coupe tous ceux qui sont dedans, puis explose.",
            { 230, 238, 246, 254, 262 }, { 150, 145, 140, 135, 130 }, { 700, 750, 800, 850, 900 }, "duree_dome", 4.98),
    },
}

