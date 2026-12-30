-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/sh_creator_marques.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ══════════════════════════════════════════════════════════════
--  ARK_MARQUES — cicatrices du visage
-- ══════════════════════════════════════════════════════════════
--
-- Une marque n'est pas un modele colle sur la tete : c'est un dessin applique
-- DANS la texture. Le visage est deja un sous-materiau reconstruit a la volee
-- (ARK_ApplyHeadSkinColor) ; on peint la plaque de peau puis les marques
-- par-dessus dans une cible de rendu, et cette cible devient la texture de
-- base. Le personnage garde UN materiau, UNE passe de rendu, ZERO entite en
-- plus.
--
-- Ce fichier ne dessine rien. Il ne contient que des DONNEES et le rebornage.
-- C'est lui que le serveur lit pour transformer un indice envoye par le client
-- en image reelle : un indice falsifie ne peut designer qu'une autre marque de
-- la meme liste, jamais un chemin arbitraire.

ARK_MARQUES = ARK_MARQUES or {}
local M = ARK_MARQUES

-- ── LE REPERE ────────────────────────────────────────────────────────
--
-- La plaque du visage fait 2048 px de cote, et elle est UNIFORME : aucun detail
-- n'y est peint, le modele vient de la geometrie et du phong. Il n'y a donc
-- rien pour se reperer a l'oeil — d'ou les chiffres ci-dessous, releves sur les
-- UV du maillage du visage (materiau 2 de head_01.mdl ET head_02.mdl, qui
-- partagent exactement le meme depliage).
--
-- L'ilot du visage occupe un carre de 298 x 300 px en haut a droite de la
-- plaque. C'est la, et nulle part ailleurs, qu'une marque doit atterrir.
M.PLAQUE = 2048
M.ZONE   = { x = 1410, y = 372, w = 298, h = 300 }

-- LA FENETRE. Le visage n'occupe que 2 % de la plaque : une cible de rendu qui
-- la recopie en entier ne lui donne que 298 texels, quelle que soit sa taille.
-- On fait donc representer a la cible la SEULE fenetre du visage, et on decale
-- la lecture du materiau ($basetexturetransform) pour qu'il aille la chercher
-- la. Les 2048 texels vont alors tous au visage.
--
-- La marge est indispensable : hors de la fenetre, le materiau echantillonne
-- au-dela de [0,1] et la cible, en CLAMP, lui rend ses texels de BORD. Ce bord
-- doit rester blanc comme la plaque d'origine — sans marge, une marque posee
-- au bord se retrouverait etiree sur toute la nuque.
M.MARGE = 0.08

function M.Fenetre()
    local P = M.PLAQUE
    local u0, v0 = M.ZONE.x / P, M.ZONE.y / P
    local u1, v1 = (M.ZONE.x + M.ZONE.w) / P, (M.ZONE.y + M.ZONE.h) / P
    local mu, mv = (u1 - u0) * M.MARGE, (v1 - v0) * M.MARGE
    return u0 - mu, v0 - mv, u1 + mu, v1 + mv
end

-- Ce que le materiau du visage doit porter pour lire la cible par la fenetre.
-- Sous forme de CHAINE et pose a la CONSTRUCTION du materiau : c'est la syntaxe
-- des .vmt, que CreateMaterial sait analyser. La poser apres coup sur un
-- materiau deja bati ne serait pas relu.
function M.ParamsVisage(head, params)
    if not IsValid(head) or not istable(params) then return end
    if not head._ArkMqFen then return end
    local u0, v0, u1, v1 = M.Fenetre()
    local su, sv = 1 / (u1 - u0), 1 / (v1 - v0)
    params["$basetexturetransform"] = string.format(
        "center 0 0 scale %.6f %.6f rotate 0 translate %.6f %.6f",
        su, sv, -u0 * su, -v0 * sv)
end

-- L'atlas : les 55 cicatrices dans UNE texture 2048, cellules de 256 px. Les
-- sources font jusqu'a 1200 px, soit ~5 Mio de memoire video chacune une fois
-- decompressees ; les charger separement couterait plus de 100 Mio pour une
-- bande de vignettes.
--
-- CHAQUE DESSIN EST RECADRE SUR LUI-MEME et remplit sa case a 99 %, proportions
-- gardees. Les sources ont beaucoup de vide autour du trait — une balafre n'en
-- occupait que 13 % — et ce vide, une fois l'atlas fabrique, ce sont des pixels
-- de definition perdus pour de bon. C'est aussi ce qui permet a une marque de
-- se dessiner dans un simple carre : son cadrage porte deja ses proportions.
M.ATLAS      = "ark_creator/ark_cr_marques.png"
M.ATLAS_COLS = 8
M.ATLAS_CELL = 1 / 8

-- Le second atlas : les 136 tatouages, cellules de 256 sur douze colonnes.
-- Il n'est charge qu'a la premiere marque de cette famille reellement dessinee
-- — un serveur ou personne n'en porte n'en paie pas un octet.
M.ATLAS_T      = "ark_creator/ark_cr_tatouages.png"
M.ATLAS_T_COLS = 12
M.ATLAS_T_CELL = 1 / 12

-- Le troisieme : les 61 peintures de visage, cellules de 256 sur huit colonnes.
M.ATLAS_P      = "ark_creator/ark_cr_peintures.png"
M.ATLAS_P_COLS = 8
M.ATLAS_P_CELL = 1 / 8

M.ATLAS_D      = "ark_creator/ark_cr_details.png"
M.ATLAS_D_COLS = 6
M.ATLAS_D_CELL = 1 / 6

-- Bornes de taille, en pixels de la plaque, mesurees sur le PLUS GRAND COTE de
-- la marque. Le visage fait 298 px de large : une marque de 220 le barre en
-- entier, une de 18 est un grain de beaute.
M.TAILLE_MIN = 18
M.TAILLE_MAX = 220
M.TAILLE_DEF = 62

-- DOUZE EMPLACEMENTS (huit jusqu'au 12/12). Chaque emplacement porte ce qu'on
-- veut : une balafre, un sceau, des taches de rousseur. Le nombre n'est borne
-- que par le fil (une marque tient en une trentaine d'octets) et par le nombre
-- de passes de dessin dans la cuisson, faite une fois par visage.
M.NB_MARQUES = 12

-- LE PENDANT d'une marque de l'autre cote du visage, pour le bouton Miroir :
-- « Patte d'oie droite » <-> « Patte d'oie gauche », « Sillon droit » <->
-- « Sillon gauche ». Sans pendant, la meme marque (rendue telle quelle).
local function Cote(nom)
    local base = string.match(nom, "^(.-)%s+droite?$")
    if base then return base, "d" end
    base = string.match(nom, "^(.-)%s+gauche$")
    if base then return base, "g" end
end

function M.Pendant(f, id)
    local fam = M.Famille(f)
    local e = fam and fam.liste[id]
    if not e then return id end
    local base, c = Cote(e.nom)
    if not base then return id end
    for i, x in ipairs(fam.liste) do
        local b2, c2 = Cote(x.nom)
        if b2 == base and c2 ~= c then return i end
    end
    return id
end

-- ── LES TEINTES ──────────────────────────────────────────────────────
--
-- HUIT RACCOURCIS, pas une liste fermee : la couleur elle-meme est libre, le
-- joueur la regle en teinte / saturation / luminosite. Ces huit-la sont les
-- depuis lesquelles on part — les tons de chair et de sang qui couvrent la
-- quasi-totalite des cas — pour ne pas obliger a construire un beige a la main.
M.TEINTES = {
    { nom = "Nacre",      r = 232, g = 224, b = 207 },
    { nom = "Chair pale", r = 216, g = 189, b = 166 },
    { nom = "Chair",      r = 192, g = 143, b = 120 },
    { nom = "Rougeaud",   r = 168, g =  98, b =  76 },
    { nom = "Sang seche", r = 124, g =  63, b =  48 },
    { nom = "Brun",       r =  74, g =  43, b =  35 },
    { nom = "Encre",      r =  43, g =  43, b =  43 },
    { nom = "Violine",    r = 143, g =  79, b = 107 },
}

-- Le nom a donner a une couleur : celui du raccourci quand elle en est un,
-- sinon « Libre ». Sert d'etiquette a l'ecran, refabriquee au changement.
function M.NomTeinte(r, g, b)
    for i = 1, #M.TEINTES do
        local t = M.TEINTES[i]
        if t.r == r and t.g == g and t.b == b then return t.nom, i end
    end
    return "Libre", 0
end

-- ── LES CICATRICES ──────────────────────────────────────────────────
--
-- L'ordre de cette liste EST l'identifiant stocke en base, ET le numero de case
-- dans l'atlas. On ajoute a la fin, on ne reordonne jamais : un decalage
-- repeindrait le visage de tout le monde et decalerait toutes les vignettes.
--
-- L'atlas est fabrique depuis materials/slayn/arkaia/arkaia_cicatrices/, par
-- ordre alphabetique de fichier, huit cases par rangee de 256 px.
--
-- Un seul reglage par entree : `teinte`, la couleur de depart — nacre pour les
-- images deja colorees (elles portent leur propre chair), chair pour les
-- blanches. Le cadrage et les proportions vivent dans l'atlas.
M.CICATRICES = {
    { nom = "Taches de rousseur",       teinte = 3 },  -- case 1
    { nom = "Rousseur large",           teinte = 3 },  -- case 2
    { nom = "Entaille courbe",          teinte = 3 },  -- case 3
    { nom = "Griffure triple",          teinte = 3 },  -- case 4
    { nom = "Estafilade fine",          teinte = 3 },  -- case 5
    { nom = "Etoile",                   teinte = 3 },  -- case 6
    { nom = "Entaille verticale",       teinte = 3 },  -- case 7
    { nom = "Eclair",                   teinte = 3 },  -- case 8
    { nom = "Griffure large",           teinte = 3 },  -- case 9
    { nom = "Entaille dentelee",        teinte = 3 },  -- case 10
    { nom = "Balafre dentelee",         teinte = 3 },  -- case 11
    { nom = "Balafre large",            teinte = 3 },  -- case 12
    { nom = "Entaille droite",          teinte = 3 },  -- case 13
    { nom = "Balafre profonde",         teinte = 3 },  -- case 14
    { nom = "Plaie etoilee",            teinte = 1 },  -- case 15
    { nom = "Ecorchure",                teinte = 1 },  -- case 16
    { nom = "Plaie fine",               teinte = 1 },  -- case 17
    { nom = "Plaie etoilee large",      teinte = 1 },  -- case 18
    { nom = "Plaie recousue",           teinte = 1 },  -- case 19
    { nom = "Plaie oblique",            teinte = 1 },  -- case 20
    { nom = "Plaie courbe",             teinte = 1 },  -- case 21
    { nom = "Plaie en croissant",       teinte = 1 },  -- case 22
    { nom = "Plaie ovale",              teinte = 1 },  -- case 23
    { nom = "Plaie allongee",           teinte = 1 },  -- case 24
    { nom = "Plaie ronde",              teinte = 1 },  -- case 25
    { nom = "Coupure nette",            teinte = 1 },  -- case 26
    { nom = "Petite dechirure",         teinte = 1 },  -- case 27
    { nom = "Chair a vif",              teinte = 1 },  -- case 28
    { nom = "Plaie recourbee",          teinte = 1 },  -- case 29
    { nom = "Brulure",                  teinte = 1 },  -- case 30
    { nom = "Griffures multiples",      teinte = 1 },  -- case 31
    { nom = "Longue entaille",          teinte = 1 },  -- case 32
    { nom = "Coupure seche",            teinte = 1 },  -- case 33
    { nom = "Eraflures",                teinte = 1 },  -- case 34
    { nom = "Coutures jumelles",        teinte = 3 },  -- case 35
    { nom = "Traits de joue",           teinte = 3 },  -- case 36
    { nom = "Arcs fins",                teinte = 3 },  -- case 37
    { nom = "Arcs larges",              teinte = 3 },  -- case 38
    { nom = "Etoile a quatre branches", teinte = 3 },  -- case 39
    { nom = "Entaille du nez",          teinte = 3 },  -- case 40
    { nom = "Ride de fatigue",          teinte = 3 },  -- case 41
    { nom = "Rides de fatigue",         teinte = 3 },  -- case 42
    { nom = "Cicatrice de l oeil",      teinte = 3 },  -- case 43
    { nom = "Traits de renard",         teinte = 3 },  -- case 44
    { nom = "Traits de renard larges",  teinte = 3 },  -- case 45
    { nom = "Etoiles jumelles",         teinte = 3 },  -- case 46
    { nom = "Etoiles jumelles larges",  teinte = 3 },  -- case 47
    { nom = "Croix",                    teinte = 3 },  -- case 48
    { nom = "Entaille en arc",          teinte = 3 },  -- case 49
    { nom = "Points de suture",         teinte = 3 },  -- case 50
    { nom = "Points de suture longs",   teinte = 3 },  -- case 51
    { nom = "Marque en pointe",         teinte = 3 },  -- case 52
    { nom = "Petites sutures",          teinte = 3 },  -- case 53
    { nom = "Ephelides",                teinte = 3 },  -- case 54
    { nom = "Suture en echelle",        teinte = 3 },  -- case 55
    -- 12/12 : les pansements. Leur vraie couleur (sparadrap, gaze) et leur
    -- place naturelle, comme les details : la premiere pose tombe juste.
    { nom = "Pansement croisé",  teinte = 1, r = 210, g = 162, b = 128, x = 0.40, y = 0.395, t = 54 },  -- case 56
    { nom = "Sparadrap",         teinte = 1, r = 214, g = 168, b = 134, x = 0.33, y = 0.610, t = 64 },  -- case 57
    { nom = "Compresse",         teinte = 1, r = 246, g = 243, b = 236, x = 0.67, y = 0.630, t = 54 },  -- case 58
}

-- ── LES TATOUAGES ──────────────────────────────────────────────────────────
--
-- Meme mecanique, meme repere, meme atlas recadre : seule la liste change. Les
-- 136 dessins etaient sur le workshop depuis le lot des cicatrices, personne ne
-- les avait jamais branches.
--
-- Ils partent en ENCRE par defaut, la ou une cicatrice part en chair : un
-- tatouage se lit parce qu'il tranche sur la peau. Les 32 dessins deja colores
-- partent en nacre, comme les plaies, pour garder leurs couleurs propres.
M.TATOUAGES = {
    { nom = "Motif",                       teinte = 7 },  -- case 1
    { nom = "Croix",                       teinte = 7 },  -- case 2
    { nom = "Contour d'oeil",              teinte = 7 },  -- case 3
    { nom = "Contour d'oeil 2",            teinte = 7 },  -- case 4
    { nom = "Contour d'oeil 3",            teinte = 7 },  -- case 5
    { nom = "Contour d'oeil 4",            teinte = 7 },  -- case 6
    { nom = "Contour d'oeil 5",            teinte = 7 },  -- case 7
    { nom = "Contour d'oeil 6",            teinte = 7 },  -- case 8
    { nom = "Contour d'oeil 7",            teinte = 7 },  -- case 9
    { nom = "Contour d'oeil 8",            teinte = 7 },  -- case 10
    { nom = "Marque maudite",              teinte = 7 },  -- case 11
    { nom = "Sceau de reconstruction",     teinte = 1 },  -- case 12
    { nom = "Rose",                        teinte = 7 },  -- case 13
    { nom = "Sceau maudit",                teinte = 7 },  -- case 14
    { nom = "Araignee",                    teinte = 7 },  -- case 15
    { nom = "Etoiles",                     teinte = 7 },  -- case 16
    { nom = "Cercles",                     teinte = 1 },  -- case 17
    { nom = "Signe",                       teinte = 7 },  -- case 18
    { nom = "Arcs jumeaux",                teinte = 7 },  -- case 19
    { nom = "Crane grave",                 teinte = 7 },  -- case 20
    { nom = "Arcs de joue",                teinte = 7 },  -- case 21
    { nom = "Point et cercle",             teinte = 1 },  -- case 22
    { nom = "Traits de renard",            teinte = 7 },  -- case 23
    { nom = "Motif abstrait",              teinte = 7 },  -- case 24
    { nom = "Code-barres",                 teinte = 7 },  -- case 25
    { nom = "Embleme",                     teinte = 1 },  -- case 26
    { nom = "Abeille",                     teinte = 7 },  -- case 27
    { nom = "Abeille 2",                   teinte = 7 },  -- case 28
    { nom = "Empreinte",                   teinte = 1 },  -- case 29
    { nom = "Coulure",                     teinte = 1 },  -- case 30
    { nom = "Coussinets",                  teinte = 7 },  -- case 31
    { nom = "Fleurs de cerisier",          teinte = 1 },  -- case 32
    { nom = "Fete",                        teinte = 7 },  -- case 33
    { nom = "Fete 2",                      teinte = 7 },  -- case 34
    { nom = "Sceau maudit 2",              teinte = 7 },  -- case 35
    { nom = "Motif 2",                     teinte = 7 },  -- case 36
    { nom = "Motif de front",              teinte = 7 },  -- case 37
    { nom = "Souris",                      teinte = 7 },  -- case 38
    { nom = "Fard a paupieres",            teinte = 7 },  -- case 39
    { nom = "Grosse moustache",            teinte = 7 },  -- case 40
    { nom = "Grosse moustache 2",          teinte = 7 },  -- case 41
    { nom = "Kanji",                       teinte = 7 },  -- case 42
    { nom = "Fantome",                     teinte = 7 },  -- case 43
    { nom = "Halloween",                   teinte = 7 },  -- case 44
    { nom = "Halloween 2",                 teinte = 7 },  -- case 45
    { nom = "Halloween 3",                 teinte = 7 },  -- case 46
    { nom = "Halloween 4",                 teinte = 7 },  -- case 47
    { nom = "Halloween 5",                 teinte = 7 },  -- case 48
    { nom = "Goutte au nez",               teinte = 7 },  -- case 49
    { nom = "Volant",                      teinte = 1 },  -- case 50
    { nom = "Faucon",                      teinte = 7 },  -- case 51
    { nom = "Lettrage",                    teinte = 1 },  -- case 52
    { nom = "Moustache",                   teinte = 7 },  -- case 53
    { nom = "Moustache 2",                 teinte = 7 },  -- case 54
    { nom = "Kanji lumiere",               teinte = 7 },  -- case 55
    { nom = "Grain de beaute",             teinte = 7 },  -- case 56
    { nom = "Chien",                       teinte = 1 },  -- case 57
    { nom = "Traits de joue",              teinte = 7 },  -- case 58
    { nom = "Traits de joue 2",            teinte = 7 },  -- case 59
    { nom = "Citrouille",                  teinte = 1 },  -- case 60
    { nom = "Verres",                      teinte = 7 },  -- case 61
    { nom = "Verres 2",                    teinte = 7 },  -- case 62
    { nom = "Motif de front 2",            teinte = 7 },  -- case 63
    { nom = "Motif de front 3",            teinte = 7 },  -- case 64
    { nom = "Peinture de guerre",          teinte = 7 },  -- case 65
    { nom = "Peinture de guerre 2",        teinte = 7 },  -- case 66
    { nom = "Serrure",                     teinte = 7 },  -- case 67
    { nom = "Crocs",                       teinte = 7 },  -- case 68
    { nom = "Crocs 2",                     teinte = 7 },  -- case 69
    { nom = "Masque de demon",             teinte = 1 },  -- case 70
    { nom = "Points de front",             teinte = 7 },  -- case 71
    { nom = "Points de front 2",           teinte = 7 },  -- case 72
    { nom = "Pointilles",                  teinte = 7 },  -- case 73
    { nom = "Chauve-souris",               teinte = 7 },  -- case 74
    { nom = "Toile d'araignee",            teinte = 7 },  -- case 75
    { nom = "Sceau en chaine",             teinte = 7 },  -- case 76
    { nom = "Sceau en chaine 2",           teinte = 7 },  -- case 77
    { nom = "Bouche",                      teinte = 7 },  -- case 78
    { nom = "Eclair",                      teinte = 1 },  -- case 79
    { nom = "Maquillage de scene",         teinte = 7 },  -- case 80
    { nom = "Maquillage",                  teinte = 1 },  -- case 81
    { nom = "Maquillage 2",                teinte = 7 },  -- case 82
    { nom = "Maquillage 3",                teinte = 1 },  -- case 83
    { nom = "Camouflage",                  teinte = 1 },  -- case 84
    { nom = "Trois etoiles",               teinte = 1 },  -- case 85
    { nom = "Motif de joue",               teinte = 7 },  -- case 86
    { nom = "Erable",                      teinte = 7 },  -- case 87
    { nom = "Lune",                        teinte = 1 },  -- case 88
    { nom = "Traits de renard 2",          teinte = 7 },  -- case 89
    { nom = "Traits de renard 3",          teinte = 7 },  -- case 90
    { nom = "Traits de renard 4",          teinte = 7 },  -- case 91
    { nom = "Chat",                        teinte = 7 },  -- case 92
    { nom = "Nouvel an",                   teinte = 1 },  -- case 93
    { nom = "Nouvel an 2",                 teinte = 1 },  -- case 94
    { nom = "Nouvel an 3",                 teinte = 7 },  -- case 95
    { nom = "Nouvel an 4",                 teinte = 7 },  -- case 96
    { nom = "Points de suture",            teinte = 1 },  -- case 97
    { nom = "Trait d'oeil",                teinte = 7 },  -- case 98
    { nom = "Trait d'oeil 2",              teinte = 7 },  -- case 99
    { nom = "Oiseau",                      teinte = 1 },  -- case 100
    { nom = "Meute",                       teinte = 1 },  -- case 101
    { nom = "Peinture de guerre 3",        teinte = 7 },  -- case 102
    { nom = "Peinture de guerre 4",        teinte = 7 },  -- case 103
    { nom = "Peinture de guerre 5",        teinte = 7 },  -- case 104
    { nom = "Peinture de guerre 6",        teinte = 7 },  -- case 105
    { nom = "Peinture de guerre 7",        teinte = 7 },  -- case 106
    { nom = "Peinture de guerre 8",        teinte = 7 },  -- case 107
    { nom = "Peinture de guerre 9",        teinte = 7 },  -- case 108
    { nom = "Peinture de guerre 10",       teinte = 7 },  -- case 109
    { nom = "Peinture de guerre 11",       teinte = 7 },  -- case 110
    { nom = "Papillon",                    teinte = 1 },  -- case 111
    { nom = "Lapin",                       teinte = 7 },  -- case 112
    { nom = "Marques de joue",             teinte = 7 },  -- case 113
    { nom = "Marques de joue 2",           teinte = 7 },  -- case 114
    { nom = "Rose 2",                      teinte = 1 },  -- case 115
    { nom = "Rouge a levres",              teinte = 1 },  -- case 116
    { nom = "Balafre",                     teinte = 7 },  -- case 117
    { nom = "Balafre 2",                   teinte = 7 },  -- case 118
    { nom = "Balafre 3",                   teinte = 7 },  -- case 119
    { nom = "Goutte",                      teinte = 1 },  -- case 120
    { nom = "Crane",                       teinte = 7 },  -- case 121
    { nom = "Costume",                     teinte = 1 },  -- case 122
    { nom = "Deguisement",                 teinte = 7 },  -- case 123
    { nom = "Soleil",                      teinte = 7 },  -- case 124
    { nom = "Soleil 2",                    teinte = 7 },  -- case 125
    { nom = "Tournesol",                   teinte = 1 },  -- case 126
    { nom = "Cerf-volant",                 teinte = 1 },  -- case 127
    { nom = "Traits de menton",            teinte = 7 },  -- case 128
    { nom = "Traits de menton 2",          teinte = 7 },  -- case 129
    { nom = "Tigre",                       teinte = 7 },  -- case 130
    { nom = "Triangle",                    teinte = 7 },  -- case 131
    { nom = "Spirale",                     teinte = 1 },  -- case 132
    { nom = "Bandeau",                     teinte = 7 },  -- case 133
    { nom = "Bandeau 2",                   teinte = 7 },  -- case 134
    { nom = "Foudre",                      teinte = 7 },  -- case 135
    { nom = "Sceau",                       teinte = 1 },  -- case 136
}

-- ── LES PEINTURES DE VISAGE ────────────────────────────────────────────────
--
-- Soixante-et-un dessins qui dormaient en .vtf dans le contenu, sans le moindre
-- .vmt pour les rendre utilisables : traits de guerre, balafres, kanji, masques,
-- taches de rousseur, fard. Ils entrent par la meme porte que les deux autres
-- familles — decoupes au plus juste, poses ou on veut, teintes librement.
--
-- Les balafres de la serie partent en chair, tout le reste en nacre : une
-- peinture de visage est blanche avant d'etre autre chose.
M.PEINTURES = {
    { nom = "Crochet",                   teinte = 1 },  -- case 1
    { nom = "Blason",                    teinte = 1 },  -- case 2
    { nom = "Ailes",                     teinte = 1 },  -- case 3
    { nom = "Griffures",                 teinte = 1 },  -- case 4
    { nom = "Flocon",                    teinte = 1 },  -- case 5
    { nom = "Trait croise",              teinte = 1 },  -- case 6
    { nom = "Etoile a quatre branches",  teinte = 1 },  -- case 7
    { nom = "Fissures",                  teinte = 1 },  -- case 8
    { nom = "Barres",                    teinte = 1 },  -- case 9
    { nom = "Kanji amour",               teinte = 1 },  -- case 10
    { nom = "Fantome",                   teinte = 1 },  -- case 11
    { nom = "Rustine",                   teinte = 1 },  -- case 12
    { nom = "Petites moustaches",        teinte = 1 },  -- case 13
    { nom = "Hachures",                  teinte = 1 },  -- case 14
    { nom = "Grain de beaute",           teinte = 1 },  -- case 15
    { nom = "Arc de nez",                teinte = 1 },  -- case 16
    { nom = "Trait oblique",             teinte = 1 },  -- case 17
    { nom = "Larmes",                    teinte = 1 },  -- case 18
    { nom = "Citrouille",                teinte = 1 },  -- case 19
    { nom = "Eclats",                    teinte = 1 },  -- case 20
    { nom = "Zigzag",                    teinte = 1 },  -- case 21
    { nom = "Estafilade",                teinte = 1 },  -- case 22
    { nom = "Peinture de guerre",        teinte = 1 },  -- case 23
    { nom = "Croc",                      teinte = 1 },  -- case 24
    { nom = "Masque de demon",           teinte = 1 },  -- case 25
    { nom = "Point et courbe",           teinte = 1 },  -- case 26
    { nom = "Pointilles",                teinte = 1 },  -- case 27
    { nom = "Chevrons",                  teinte = 1 },  -- case 28
    { nom = "Visage farde",              teinte = 1 },  -- case 29
    { nom = "Fard et levres",            teinte = 1 },  -- case 30
    { nom = "Trait de fard",             teinte = 1 },  -- case 31
    { nom = "Ovale",                     teinte = 1 },  -- case 32
    { nom = "Spirale",                   teinte = 1 },  -- case 33
    { nom = "Traits de joue",            teinte = 1 },  -- case 34
    { nom = "Kanji nouvel an",           teinte = 1 },  -- case 35
    { nom = "Angle",                     teinte = 1 },  -- case 36
    { nom = "Trace geometrique",         teinte = 1 },  -- case 37
    { nom = "Crochet et pointe",         teinte = 1 },  -- case 38
    { nom = "Coups de pinceau",          teinte = 1 },  -- case 39
    { nom = "Volute",                    teinte = 1 },  -- case 40
    { nom = "Double diagonale",          teinte = 1 },  -- case 41
    { nom = "Arcs jumeaux",              teinte = 1 },  -- case 42
    { nom = "Bande",                     teinte = 1 },  -- case 43
    { nom = "Etoile",                    teinte = 3 },  -- case 44
    { nom = "Croix",                     teinte = 3 },  -- case 45
    { nom = "Deux entailles",            teinte = 3 },  -- case 46
    { nom = "Eventail d'entailles",      teinte = 3 },  -- case 47
    { nom = "Balafre cousue",            teinte = 3 },  -- case 48
    { nom = "Double entaille",           teinte = 3 },  -- case 49
    { nom = "Brulure",                   teinte = 3 },  -- case 50
    { nom = "Sutures",                   teinte = 3 },  -- case 51
    { nom = "Motif colore",              teinte = 1 },  -- case 52
    { nom = "Taches de rousseur",        teinte = 1 },  -- case 53
    { nom = "Taches",                    teinte = 1 },  -- case 54
    { nom = "Tache",                     teinte = 1 },  -- case 55
    { nom = "Soleil",                    teinte = 1 },  -- case 56
    { nom = "Shuriken",                  teinte = 1 },  -- case 57
    { nom = "Trois traits",              teinte = 1 },  -- case 58
    { nom = "Rayures",                   teinte = 1 },  -- case 59
    { nom = "Triangle",                  teinte = 1 },  -- case 60
    { nom = "Couture",                   teinte = 1 },  -- case 61
}

-- ── LES PETITS DETAILS : grains de beaute, rousseurs, rides, cernes ─────────
--
-- r, g, b MULTIPLIENT la peau (voir `peau` dans FAMILLES) : un grain de beaute
-- fonce avec la carnation au lieu de rester du meme brun sur tout le monde.
-- x, y et t sont la place et la taille NATURELLES, relevees sur le depliage du
-- modele : une ride du front se pose sur le front, le joueur n'a qu'a ajuster.
M.DETAILS = {
    { nom = "Grain de beauté",         r =  92, g =  60, b =  52, x = 0.628, y = 0.672, t =  24 },  -- case 0
    { nom = "Grain ovale",             r =  92, g =  60, b =  52, x = 0.345, y = 0.585, t =  24 },  -- case 1
    { nom = "Deux grains",             r =  92, g =  60, b =  52, x = 0.340, y = 0.600, t =  36 },  -- case 2
    { nom = "Trois grains",            r =  92, g =  60, b =  52, x = 0.665, y = 0.600, t =  46 },  -- case 3
    { nom = "Constellation",           r =  92, g =  60, b =  52, x = 0.340, y = 0.600, t =  64 },  -- case 4
    { nom = "Rousseurs légères",       r = 178, g = 120, b =  92, x = 0.500, y = 0.585, t = 150 },  -- case 5
    { nom = "Rousseurs",               r = 178, g = 120, b =  92, x = 0.500, y = 0.585, t = 150 },  -- case 6
    { nom = "Rousseurs denses",        r = 178, g = 120, b =  92, x = 0.500, y = 0.585, t = 156 },  -- case 7
    { nom = "Rousseurs d'une joue",    r = 178, g = 120, b =  92, x = 0.325, y = 0.595, t =  58 },  -- case 8
    { nom = "Rousseurs éparses",       r = 178, g = 120, b =  92, x = 0.500, y = 0.590, t = 160 },  -- case 9
    { nom = "Tache de naissance",      r = 196, g = 120, b = 112, x = 0.335, y = 0.610, t =  46 },  -- case 10
    { nom = "Tache étirée",            r = 196, g = 120, b = 112, x = 0.640, y = 0.405, t =  50 },  -- case 11
    { nom = "Ride du front",           r =  40, g =  32, b =  32, x = 0.500, y = 0.392, t =  84 },  -- case 12
    { nom = "Deux rides du front",     r =  40, g =  32, b =  32, x = 0.500, y = 0.392, t =  84 },  -- case 13
    { nom = "Trois rides du front",    r =  40, g =  32, b =  32, x = 0.500, y = 0.394, t =  84 },  -- case 14
    { nom = "Rides du lion",           r =  40, g =  32, b =  32, x = 0.500, y = 0.440, t =  26 },  -- case 15
    { nom = "Patte d'oie droite",      r =  40, g =  32, b =  32, x = 0.778, y = 0.532, t =  28 },  -- case 16
    { nom = "Patte d'oie gauche",      r =  40, g =  32, b =  32, x = 0.222, y = 0.532, t =  28 },  -- case 17
    { nom = "Sillon gauche",           r =  40, g =  32, b =  32, x = 0.410, y = 0.655, t =  38 },  -- case 18
    { nom = "Sillon droit",            r =  40, g =  32, b =  32, x = 0.590, y = 0.655, t =  38 },  -- case 19
    { nom = "Cernes",                  r = 176, g = 146, b = 160, x = 0.500, y = 0.538, t = 116 },  -- case 20
    { nom = "Cernes marqués",          r = 176, g = 146, b = 160, x = 0.500, y = 0.538, t = 116 },  -- case 21
    { nom = "Fossette droite",         r =  40, g =  32, b =  32, x = 0.640, y = 0.696, t =  18 },  -- case 22
    { nom = "Fossette gauche",         r =  40, g =  32, b =  32, x = 0.360, y = 0.696, t =  18 },  -- case 23
    { nom = "Fossette du menton",      r =  40, g =  32, b =  32, x = 0.500, y = 0.766, t =  18 },  -- case 24
    { nom = "Joues hachurées",         r = 190, g = 104, b =  96, x = 0.500, y = 0.590, t = 170 },  -- case 25
    { nom = "Joues rosées",            r = 255, g = 168, b = 160, x = 0.500, y = 0.592, t = 170 },  -- case 26
    -- 12/12/2026 : neuf de plus, la planche est pleine (6 x 6)
    { nom = "Nez rougi",               r = 205, g =  95, b =  90, x = 0.500, y = 0.574, t =  34 },  -- case 27
    { nom = "Coup de soleil",          r = 215, g = 110, b =  88, x = 0.500, y = 0.585, t = 156 },  -- case 28
    { nom = "Rousseurs du nez",        r = 178, g = 120, b =  92, x = 0.500, y = 0.565, t =  46 },  -- case 29
    { nom = "Taches de vieillesse",    r = 150, g = 112, b =  82, x = 0.800, y = 0.430, t =  52 },  -- case 30
    { nom = "Ombres des pommettes",    r =  96, g =  72, b =  68, x = 0.500, y = 0.632, t = 200 },  -- case 31
    { nom = "Œil au beurre noir droit",  r = 112, g = 78, b = 118, x = 0.648, y = 0.512, t =  78 },  -- case 32
    { nom = "Œil au beurre noir gauche", r = 112, g = 78, b = 118, x = 0.352, y = 0.512, t =  78 },  -- case 33
    { nom = "Veines de tempe droite",  r = 118, g = 108, b = 168, x = 0.795, y = 0.462, t =  40 },  -- case 34
    { nom = "Veines de tempe gauche",  r = 118, g = 108, b = 168, x = 0.205, y = 0.462, t =  40 },  -- case 35
}

-- LES FAMILLES. L'ecran n'en connait que le nom et le nombre ; tout le reste —
-- quelle liste, quel atlas, combien de colonnes, quelle image de vignette —
-- vit ici. Ajouter une quatrieme famille ne demande qu'une ligne de plus.
M.FAMILLES = {
    { nom = "Cicatrices", liste = M.CICATRICES, atlas = M.ATLAS,
      cols = M.ATLAS_COLS,   cell = M.ATLAS_CELL,   img = "ark_cr_marques" },
    { nom = "Tatouages",  liste = M.TATOUAGES,  atlas = M.ATLAS_T,
      cols = M.ATLAS_T_COLS, cell = M.ATLAS_T_CELL, img = "ark_cr_tatouages" },
    { nom = "Peintures",  liste = M.PEINTURES,  atlas = M.ATLAS_P,
      cols = M.ATLAS_P_COLS, cell = M.ATLAS_P_CELL, img = "ark_cr_peintures" },
    -- peau : la marque garde la teinte de la peau au lieu de la masquer.
    { nom = "Détails",    liste = M.DETAILS,    atlas = M.ATLAS_D, peau = true,
      cols = M.ATLAS_D_COLS, cell = M.ATLAS_D_CELL, img = "ark_cr_details" },
}

-- Combien de familles l'ecran propose. Une planche pas encore telechargee ne
-- s'affiche pas en onglet : on n'y choisirait que des cases vides.
-- L'ecran le demande a chaque image : une reussite est gardee, un echec revu
-- toutes les cinq secondes.
local planche, prochain = false, 0
function M.NbFamilles()
    if CLIENT and not planche and RealTime() >= prochain then
        planche  = file.Exists("materials/" .. M.ATLAS_D, "GAME")
        prochain = RealTime() + 5
    end
    return (SERVER or planche) and #M.FAMILLES or #M.FAMILLES - 1
end

-- Chaque entree retient sa famille et son rang : Coins() en a besoin pour
-- trouver sa cellule, et le couple (famille, rang) EST l'identifiant stocke en
-- base. On ajoute a la fin d'une liste, on ne reordonne jamais.
for f, fam in ipairs(M.FAMILLES) do
    for i = 1, #fam.liste do
        fam.liste[i].__f, fam.liste[i].__id = f, i
    end
end

function M.Famille(f)
    return M.FAMILLES[math.Clamp(math.floor(tonumber(f) or 1), 1, #M.FAMILLES)]
end

function M.Entree(f, i)
    local fam = M.Famille(f)
    return fam.liste[i], fam
end

function M.Cicatrice(i)
    return M.CICATRICES[i]
end

function M.Teinte(i)
    return M.TEINTES[i] or M.TEINTES[1]
end

-- Les coordonnees de la cellule d'une marque dans l'atlas de SA famille.
function M.CelluleUV(f, i)
    local fam = M.Famille(f)
    local c = fam.cell
    local u = ((i - 1) % fam.cols) * c
    local v = math.floor((i - 1) / fam.cols) * c
    return u, v, u + c, v + c
end

-- ── LA GEOMETRIE D'UNE MARQUE ───────────────────────────────────────
--
-- Les quatre coins du quad a dessiner, avec leurs coordonnees dans l'atlas.
-- DEUX endroits s'en servent : la cuisson dans la texture du visage et
-- l'apercu du createur. Un seul calcul, pour qu'ils ne divergent jamais — si
-- l'apercu mentait d'un pixel sur la rotation, le joueur reglerait sa balafre
-- sur une image et en obtiendrait une autre.
--
-- surface.DrawTexturedRectRotated ne sait pas lire une cellule d'atlas : il n'en
-- existe pas de variante UV. DrawPoly, si — chaque sommet porte sa propre
-- coordonnee de texture, donc rotation et atlas passent dans le meme appel.
--
--   cat     l'entree de catalogue (pour son rang dans l'atlas)
--   taille  la taille voulue, en pixels de plaque
--   angle   en degres
--   px, py  le point vise, DEJA dans le repere de destination
--   ech     facteur pixels de plaque -> repere de destination
--   poly    table de 4 sommets, remplie sur place
--
-- Zero allocation : l'ecran l'appelle depuis son Paint, et une table par image
-- est une allocation par image (OPTIMISATION.md §2). Les quatre tables de
-- travail sont donc des constantes du fichier, reecrites a chaque appel — la
-- fonction n'est jamais reentrante.
local C_EX, C_EY, C_UU, C_VV = {0,0,0,0}, {0,0,0,0}, {0,0,0,0}, {0,0,0,0}

function M.Coins(cat, taille, angle, px, py, ech, poly)
    if not cat then return end

    -- Un carre suffit : le dessin est deja centre dans sa case et y tient
    -- proportions comprises, donc il ressort a ses vraies proportions.
    local h = taille * ech * 0.5

    local rad    = math.rad(angle or 0)
    local ca, sa = math.cos(rad), math.sin(rad)

    C_EX[1], C_EX[2], C_EX[3], C_EX[4] = -h,  h,  h, -h
    C_EY[1], C_EY[2], C_EY[3], C_EY[4] = -h, -h,  h,  h

    local u0, v0, u1, v1 = M.CelluleUV(cat.__f or 1, cat.__id or 1)
    C_UU[1], C_UU[2], C_UU[3], C_UU[4] = u0, u1, u1, u0
    C_VV[1], C_VV[2], C_VV[3], C_VV[4] = v0, v0, v1, v1

    for k = 1, 4 do
        local s = poly[k]
        s.x = px + C_EX[k] * ca - C_EY[k] * sa
        s.y = py + C_EX[k] * sa + C_EY[k] * ca
        s.u = C_UU[k]
        s.v = C_VV[k]
    end
end


-- ── LE FORMAT DE STOCKAGE ────────────────────────────────────────────
--
-- Une marque tient en cinq nombres, et TOUS sont rebornes ici — c'est la seule
-- porte d'entree. Le client propose, cette fonction dispose : un indice hors
-- liste, une position hors du visage ou une taille absurde ressortent corriges,
-- jamais tels quels.
--
-- x et y sont exprimes de 0 a 1 DANS LA ZONE DU VISAGE, pas sur la plaque. Une
-- marque ne peut donc pas atterrir sur la nuque, meme envoyee a la main.
--
-- `tonumber` accepte "nan" et "inf" — LuaJIT les reconnait explicitement. Or
-- TOUTE comparaison avec NaN est fausse : un `if v < 1 or v > 55` laisse passer
-- NaN, et la liste blanche echoue OUVERTE. D'ou ce filtre, avant tout borne.
local function Nombre(v, defaut)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then return defaut end
    return n
end

-- Teinte et saturation se manipulent bien mieux que trois canaux : le joueur
-- regle une couleur, pas un melange. Ces deux conversions sont la reference,
-- partagees par l'ecran et par la relecture d'un personnage existant.
--   h 0..360, s 0..1, v 0..1  <->  r/g/b 0..255, sans allocation
function M.HSVversRGB(h, s, v)
    h = (h % 360) / 60
    local c = v * s
    local x = c * (1 - math.abs(h % 2 - 1))
    local m = v - c
    local r, g, b = 0, 0, 0
    if     h < 1 then r, g, b = c, x, 0
    elseif h < 2 then r, g, b = x, c, 0
    elseif h < 3 then r, g, b = 0, c, x
    elseif h < 4 then r, g, b = 0, x, c
    elseif h < 5 then r, g, b = x, 0, c
    else              r, g, b = c, 0, x end
    return math.floor((r + m) * 255 + 0.5),
           math.floor((g + m) * 255 + 0.5),
           math.floor((b + m) * 255 + 0.5)
end

function M.RGBversHSV(r, g, b)
    r, g, b = r / 255, g / 255, b / 255
    local mx, mn = math.max(r, g, b), math.min(r, g, b)
    local d = mx - mn
    local h = 0
    if d > 0 then
        if     mx == r then h = 60 * (((g - b) / d) % 6)
        elseif mx == g then h = 60 * ((b - r) / d + 2)
        else                h = 60 * ((r - g) / d + 4) end
    end
    return h, (mx > 0) and (d / mx) or 0, mx
end

-- LA COULEUR EST LIBRE. La palette n'est plus qu'un jeu de raccourcis : ce qui
-- est stocke, ce sont trois canaux. Il n'y a rien a proteger la-dedans — une
-- couleur ne donne aucun pouvoir — seulement a borner.
--
-- Les personnages crees avant ce changement portent un INDICE de palette : on
-- le traduit ici, pour qu'ils gardent exactement leur couleur.
function M.Nettoyer(m)
    if not istable(m) then return nil end
    -- La famille : absente pour les marques d'avant les tatouages, qui sont
    -- toutes des cicatrices.
    local f = math.Clamp(math.floor(Nombre(m.f, 1)), 1, #M.FAMILLES)
    local id = math.floor(Nombre(m.id, 0))
    if id < 1 or id > #M.FAMILLES[f].liste then return nil end

    local r, g, b
    if m.r ~= nil or m.g ~= nil or m.b ~= nil then
        r, g, b = Nombre(m.r, 255), Nombre(m.g, 255), Nombre(m.b, 255)
    else
        local t = M.Teinte(math.Clamp(math.floor(Nombre(m.teinte, 1)), 1, #M.TEINTES))
        r, g, b = t.r, t.g, t.b
    end

    return {
        f      = f,
        id     = id,
        x      = math.Clamp(Nombre(m.x, 0.5), 0, 1),
        y      = math.Clamp(Nombre(m.y, 0.5), 0, 1),
        taille = math.Clamp(math.floor(Nombre(m.taille, M.TAILLE_DEF)), M.TAILLE_MIN, M.TAILLE_MAX),
        angle  = math.floor(Nombre(m.angle, 0)) % 360,
        r      = math.Clamp(math.floor(r), 0, 255),
        g      = math.Clamp(math.floor(g), 0, 255),
        b      = math.Clamp(math.floor(b), 0, 255),
    }
end

-- Rend une liste propre d'au plus NB_MARQUES marques, sans trou.
function M.NettoyerListe(liste)
    local out = {}
    if not istable(liste) then return out end
    for i = 1, M.NB_MARQUES do
        local m = M.Nettoyer(liste[i] or liste[tostring(i)])
        if m then out[#out + 1] = m end
    end
    return out
end

-- Ce qui part en base et sur le reseau. Chaine vide = aucune marque, et c'est
-- le cas le plus frequent : inutile de stocker un « [] » pour tout le serveur.
function M.Encoder(liste)
    local propre = M.NettoyerListe(liste)
    if #propre == 0 then return "" end
    return util.TableToJSON(propre)
end

function M.Decoder(json)
    if not isstring(json) or json == "" then return {} end
    local ok, t = pcall(util.JSONToTable, json)
    if not ok or not istable(t) then return {} end
    return M.NettoyerListe(t)
end

-- Deux listes se comparent souvent (dedup reseau, garde de recomposition).
-- Une signature courte evite de retenir la table entiere.
function M.Signature(liste)
    local propre = M.NettoyerListe(liste)
    if #propre == 0 then return "" end
    local p = {}
    for i = 1, #propre do
        local m = propre[i]
        p[i] = string.format("%d.%d:%.3f:%.3f:%d:%d:%d:%d:%d",
            m.f, m.id, m.x, m.y, m.taille, m.angle, m.r, m.g, m.b)
    end
    return table.concat(p, "|")
end

