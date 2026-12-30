-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/sh_ark_coordinates.lua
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

ARK_MAP = ARK_MAP or ((game.GetMap() == "rp_arkaia_v2") and "rp_arkaia_v2" or "arkaia_v1_1")
ARK_MAP_CONSTRUCT = ARK_MAP_CONSTRUCT or "gm_construct"

ARK_COORDS = ARK_COORDS or {}

ARK_COORDS.FactionSpawns = {
    [ARK_MAP] = {
        ["Konoha"] = {
            pos = Vector(-697.437439, 4580.166992, 11093.011719),
            ang = Angle(22.279692, 87.426987, 0.000000)
        },
        -- 07/12/2026 : nouveau point Nukenin, getpos de Slayn (avant : -13046.34, 12355.58, -2818.78).
        ["Nukenin"] = {
            pos = Vector(11906.020508, -1091.831543, -961.740845),
            ang = Angle(8.567039, -139.243683, 0.000000)
        },
        -- rp_arkaia_v2 (14/11/2026) : nouveau Kiri, getpos de Slayn.
        ["Kiri"] = {
            pos = Vector(-3766.792480, -6103.585938, -9505.321289),
            ang = Angle(15.403879, 136.935928, 0.000000)
        },
        ["Suna"] = {
            pos = Vector(-12991.857422, -8761.644531, -2346.668213),
            ang = Angle(8.465667, -69.545273, 0.000000)
        },
    },
}

-- Carte d'event du serveur DEV (09/10/2026, getpos de Slayn) : TOUTES les
-- factions apparaissent au meme point, a la selection du personnage comme a
-- la reapparition. Le getpos donne la hauteur des yeux : le teleport de
-- faction redescend au sol tout seul (trace vers le bas).
do
    local POINT = {
        pos = Vector(-8648.876953, -10443.971680, 8477.080078),
        ang = Angle(6.382234, 41.685036, 0.000000),
    }
    ARK_COORDS.FactionSpawns["rp_arkaia_bdm"] = {
        ["Konoha"] = POINT, ["Kiri"] = POINT, ["Suna"] = POINT,
        ["Nukenin"] = POINT, ["Akatsuki"] = POINT, ["Vagabond"] = POINT,
    }
end

ARK_COORDS.FlagPoints = {
    [ARK_MAP] = {

        [1] = {
            name = "Point diplomatique",
            pos = Vector(14402.233398, -4414.113281, -911.407471),
            ang = Angle(26.915386, -85.713219, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        [2] = {
            name = "Grotte Serpent",
            pos = Vector(29.139706, -14868.602539, -990.968750),
            ang = Angle(1.789940, 96.203629, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        [3] = {
            name = "Statue pleureuse",
            pos = Vector(-12556.557617, -78.328354, -2849.579102),
            ang = Angle(1.392150, 13.320477, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        -- [4] etait le drapeau de la Vallee sans loi, retire le 2026-09-07. Le
        -- numero reste LIBRE, on ne renumerote pas : il est la cle de
        -- ark_flag_ownership, des recompenses du panel et des timers. Le
        -- reattribuer a un autre lieu lui ferait heriter du proprietaire, des
        -- reglages et de l'historique de la Vallee.
        [5] = {
            name = "Foret",
            pos = Vector(-4612.598633, 12769.834961, -2636.801514),
            ang = Angle(6.563024, -76.474258, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        [6] = {
            name = "Bastion Konoha",
            pos = Vector(-14122.588867, 6925.353027, -2019.002563),
            ang = Angle(27.815790, -31.428152, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        [7] = {
            name = "Oasis",
            pos = Vector(10853.427734, 12990.447266, -4407.471680),
            ang = Angle(7.507685, -113.438599, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },

        [8] = {
            name = "AP Konoha",
            pos = Vector(-5222.034180, -29.483013, 10029.690430),
            ang = Angle(-14.097244, 156.382675, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        [9] = {
            name = "Hameau",
            pos = Vector(9008.821289, 9142.147461, 11720.531250),
            ang = Angle(62.825272, 119.820595, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        [10] = {
            name = "Foret du Feu",
            pos = Vector(-9468.896484, -7933.782715, 10007.079102),
            ang = Angle(16.333124, 124.173279, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },

        -- [11] Montagne Brumeuse, [12] Moulin, [13] Poste Kiri 3 : retires le 14/11/2026
        -- (rp_arkaia_v2, Kiri refait). Les numeros restent libres : tout parcourt en pairs.
        -- rp_arkaia_v2 (14/11/2026) : le seul drapeau de Kiri, getpos de Slayn.
        [14] = {
            name = "Domaine Isolé",
            pos = Vector(-7787.051758, 9127.427734, -9586.007812),
            ang = Angle(13.564369, -139.533203, 2.311825),
            rewards = { xp = 500, ryo = 500 }
        },

        [15] = {
            name = "Bastion Kiri",
            pos = Vector(8579.105469, -12688.601562, -960.694885),
            ang = Angle(18.197493, 37.203331, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
        [16] = {
            name = "Horizon",
            pos = Vector(-3400.436768, 8026.704102, -955.844543),
            ang = Angle(12.097795, -161.743362, 0.000000),
            rewards = { xp = 500, ryo = 500 }
        },
    },
}

ARK_COORDS.TrainingZones = {
    [ARK_MAP] = {
        -- ─── Konoha ────────────────────────────────────────────────────────
        -- Coins releves en jeu (getpos) par le proprietaire. Ils sont ecrits tels
        -- quels : GetBounds/NormalizeBox les remet dans l'ordre, un coin "max"
        -- plus petit que le "min" sur un axe ne cree donc pas de boite vide.
        --
        -- `village` : rattache le terrain a une faction, ce qui permet a son Kage
        -- de le fermer depuis le bureau. Chaque terrain se ferme INDIVIDUELLEMENT
        -- (un sur deux, ou les deux) — c'est le nom qui sert de cle, pas le village.
        -- BG / HG = bas gradés / hauts gradés. Chaque village a les deux, et
        -- chacun se ferme separement depuis le bureau des Kages.
        {
            name    = "Terrain d'entraînement BG Konoha",
            village = "Konoha",
            -- 08/12/2026 : terrain encore agrandi par Slayn. Coins releves au getpos : (5098.80, -2632.56, 10441.90)
            -- et (16560.79, 11195.04, 14586.56) ; plancher descendu de 200 sous le plus bas (getpos = camera, la
            -- protection teste les pieds). Avant : min (10925.75, 5228.67, 10525.32) max (6075.75, -90.69, 12111.58).
            -- Le drapeau « Hameau » (FlagPoints [9], 9008.82 9142.15 11720.53) est DANS cette boite.
            min = Vector( 5098.797852, -2632.564697, 10241.900391),
            max = Vector(16560.792969, 11195.044922, 14586.559570),
            -- 07/12/2026 (Slayn : agrandir les terrains pour le rework des natures de chakra) : le terrain
            -- est fusionne avec le plateau est, jusqu'au fond (riviere et crete comprises). Map : les
            -- troncons de rempart entre l'ovale et le plateau sont retires, un seul rempart (W) ferme le
            -- village, de la courbe du bas jusque dans la crete d'en face, puis un mur de ciel jusqu'au
            -- bord de la map. Plus de clip sur la rive. La zone n'est plus un rectangle : boites EN PLUS de
            -- min/max, meme nom donc une seule fermeture (ARK_TerrainContient, ark_training_zone/sh_config).
            -- Calculees sur le trace construit (Mapping_Arkaia, te_zones_konoha.py) : tout ce qu'on
            -- atteint depuis le terrain sans franchir un mur (W, remparts gardes, crete, ciel nord, bord
            -- est) ; chaque boite ne contient que le terrain, les murs ou la boite ci-dessus, jamais le
            -- village. Z : sol le plus bas - 244, sol le plus haut + 1342 (ecarts de la boite de l'ovale).
            boites = {
                { min = Vector(11104, 1248, 10523), max = Vector(14080, 7712, 12542) },
                { min = Vector(14944, 1824, 10523), max = Vector(15424, 7968, 12543) },
                { min = Vector(10912, 2880, 10523), max = Vector(14656, 5632, 13287) },
                { min = Vector(13376, 9056, 10072), max = Vector(15424, 9536, 12543) },
                { min = Vector(10912,  800, 10523), max = Vector(12512, 5664, 12438) },
                { min = Vector(12064, 1152, 10523), max = Vector(13600, 8064, 13338) },
                { min = Vector(14656, 3424, 10523), max = Vector(14912, 5120, 13272) },
                { min = Vector(13024, 8256, 10523), max = Vector(13664, 8928, 13328) },
                { min = Vector(14688, 5856, 10523), max = Vector(14944, 7392, 12538) },
                { min = Vector(14560, 1728, 10523), max = Vector(15072, 2560, 12542) },
                { min = Vector(14080, 2336, 10523), max = Vector(14176, 7680, 12772) },
                { min = Vector(13248, 8640, 10094), max = Vector(14048, 9184, 13268) },
                { min = Vector(14176, 2624, 10523), max = Vector(14464, 5952, 12822) },
                { min = Vector(14176, 7264, 10523), max = Vector(14560, 7680, 13274) },
                { min = Vector(11424, 7712, 10523), max = Vector(13856, 7840, 12543) },
                { min = Vector(12608, 8224, 10523), max = Vector(13632, 8448, 13338) },
                { min = Vector(14976, 8832, 10523), max = Vector(15424, 9056, 12543) },
                { min = Vector(12288, 8064, 10523), max = Vector(13056, 8192, 13294) },
                { min = Vector(14816, 5568, 10523), max = Vector(14944, 7776, 12539) },
                { min = Vector(12800, 8448, 10523), max = Vector(13856, 8640, 13308) },
            },
        },
        {
            -- Coins RELEVES AU SOL. Les precedents avaient leur plancher a
            -- 5046.53, soit 362 unites AU-DESSUS du terrain : debout dessus on
            -- etait sous la boite, donc hors zone, donc sans protection — d'ou
            -- des morts pour de vrai sur un terrain d'entrainement ouvert.
            -- Relever un coin en vol ou depuis une plateforme reproduit ca.
            name    = "Terrain d'entraînement HG Konoha",
            village = "Konoha",
            min = Vector( 1553.152222, 16949.894531, 4684.293457),
            max = Vector(-2380.432617,  9910.103516, 6204.576660),
        },
        {
            -- A l'est du bastion, contre la zone « Bastion Konoha » plus bas
            -- (elles se touchent sur ~100 unites en X, sans consequence).
            -- Coins releves au getpos : (-13736.81, 9109.38, -2971.04) et
            -- (-10491.27, 11125.98, -1589.73). Le getpos rend la position de la
            -- CAMERA, pas celle des pieds, alors que la protection teste les
            -- pieds (GetPos) : le plancher est descendu de 200 sous le coin
            -- releve, sinon on se tiendrait sous la boite, donc hors zone.
            -- Bien sous le plancher de la barriere de Konoha (2400) : aucun
            -- trou a percer.
            name    = "Terrain d'entraînement Bastion Konoha",
            village = "Konoha",
            min = Vector(-13736.810547,  9109.376953, -3171.036865),
            max = Vector(-10491.265625, 11125.984375, -1589.731445),
        },
        {
            -- 01/12/2026 : quartier Uchiha (Slayn, pose a chaud puis ici). Coins releves au getpos :
            -- (-7347.35, 7628.88, 6754.67) et (-8128.99, 6296.99, 7150.80). Plancher descendu de 200 sous
            -- le coin le plus bas (getpos = camera, la protection teste les pieds).
            name    = "Terrain d'entraînement Uchiha",
            village = "Konoha",
            min = Vector(-8128.990723, 6296.986328, 6554.666016),
            max = Vector(-7347.350586, 7628.879395, 7150.802246),
        },
        {
            -- 08/12/2026 : terrain des Nukenin, autour de leur point d'apparition (FactionSpawns « Nukenin »).
            -- Coins releves au getpos par Slayn : (16042.50, 993.53, -1267.92) et (10847.08, -5832.16, 422.95) ;
            -- plancher descendu de 200 sous le plus bas (getpos = camera, la protection teste les pieds).
            -- Le drapeau « Point diplomatique » (FlagPoints [1], 14402.23 -4414.11 -911.41) est DANS cette boite.
            name    = "Terrain d'entraînement Nukenin",
            village = "Nukenin",
            min = Vector(10847.077148, -5832.161133, -1467.919800),
            max = Vector(16042.504883,   993.529602,   422.945709),
        },
        -- ─── Kiri ──────────────────────────────────────────────────────────
        -- rp_arkaia_v2 (14/11/2026) : Kiri a change de geometrie, UN SEUL terrain.
        -- Coins releves au getpos par Slayn : (-3376.88, -10888.09, -9741.06) et
        -- (-5554.38, -6072.44, -8584.31). Le getpos rend la CAMERA, la protection
        -- teste les pieds : plancher descendu de 200 sous le coin le plus bas.
        -- Les anciens « BG Kiri » et « HG Kiri » sont retires.
        {
            name    = "Terrain d'entraînement Kiri",
            village = "Kiri",
            min = Vector(-5554.377930, -10888.090820, -9941.058594),
            max = Vector(-3376.880371,  -6072.441406, -8584.314453),
        },
        -- 22/11/2026 : salle des hauts grades (« lac des brumes », par la porte contre le palais).
        -- 07/12/2026 : salle AGRANDIE (Slayn : agrandir les terrains pour le rework des natures de chakra) :
        -- 4 288 x 7 168 au lieu de 3 584 x 4 608, mur ouest recule de 704, mur nord de 2 560, murs est et
        -- sud fixes. Boite = l'interieur de la salle (te_kiri_salle.py, Mapping_Arkaia) : x -15 936..-11 648,
        -- y 1 024..8 192, plafond -12 256 ; plancher 200 sous le fond du lac (-15 852). L'ancienne boite
        -- (getpos : -15 551..-11 063, 664..6 068) debordait de 320 a 590 hors des murs de l'ancienne salle.
        {
            name    = "Terrain d'entraînement HG Kiri",
            village = "Kiri",
            min = Vector(-15936, 1024, -16052),
            max = Vector(-11648, 8192, -12256),
        },
        -- ─── Suna ──────────────────────────────────────────────────────────
        -- 23/12/2026 : nouveau terrain (Slayn, pose a chaud puis ici), au sud-est du point d'apparition
        -- de Suna (FactionSpawns « Suna »). Coins releves au getpos : (-6927.56, -15874.30, -2115.33) et
        -- (-9968.98, -10776.71, -487.31) ; plancher descendu de 200 sous le plus bas (getpos = camera,
        -- la protection teste les pieds).
        {
            name    = "Terrain d'entraînement Suna",
            village = "Suna",
            min = Vector(-9968.975586, -15874.299805, -2315.326416),
            max = Vector(-6927.555176, -10776.708984,  -487.313507),
        },

        -- ─── Sans village : personne ne peut les fermer ─────────────────────
        {
            name = "Zone Staff",
            min  = Vector( -718.138794, -892.771301, 2483.970215),
            max  = Vector( 3140.722900, 2938.838867, 3318.713623),
        },
        -- "Zone d'entraînement Bastion" SUPPRIMEE : terrain fantome.
        --
        -- Sa boite mesurait EXACTEMENT 5000 x 5000 x 2000 unites, centree sur un
        -- point rond — une boite generee, pas des coins releves en jeu comme
        -- tous les autres terrains de cette liste. Elle couvrait 50 millions
        -- d'unites cubes de decor ordinaire autour de (-11428, -328, -2855),
        -- ou aucun terrain n'a jamais ete construit.
        --
        -- Consequence : dans tout ce volume, les joueurs etaient consideres en
        -- entrainement — donc proteges des degats reels — sans aucun panneau ni
        -- indice, et sans qu'aucun Kage puisse fermer la zone (pas de `village`).
        --
        -- Les vrais terrains du secteur restent : "Bastion Konoha" et
        -- "Bastion Kiri" ci-dessous, dont les coins sont bien releves.
        -- Verifie avant retrait : aucun autre fichier ne cite ce nom.

        -- "Zone d'entrainement Village", "Village 2" et "Arene Konoha"
        -- SUPPRIMEES : remplacees par les deux terrains Konoha ci-dessus,
        -- releves a neuf. Les garder aurait laisse des zones fantomes, dont
        -- une ("Arene Konoha") recouvrait la nouvelle Zone HG et aurait donc
        -- continue de proteger les joueurs malgre sa fermeture.
        {
            name = "Zone d'entraînement Bastion Konoha",
            min = Vector(-14804.931641,  5504.889160, -2997.384521),
            max = Vector(-13632.404297, 11442.964844, -1563.952271),
        },
        {
            name = "Zone d'entraînement Bastion Kiri",
            min = Vector(4311.733398, -15342.950195, -1237.226196),
            max = Vector(9660.410156, -12956.663086,  -108.818832),
        },
    },
    [ARK_MAP_CONSTRUCT] = {
        {
            name = "Zone d'entraînement gm_construct",
            min = Vector(-999999, -999999, -999999),
            max = Vector(999999, 999999, 999999),
        },
    },
}

ARK_COORDS.StaffZones = {
    [ARK_MAP] = {
        Pos = Vector(-19.311058, 4479.702637, 13955.614258),
        Ang = Angle(34.087967, -14.841145, 0.000000),
    },
}

-- Une zone est soit une boite (min, max), soit un polygone vu de dessus (poly = { x1, y1, x2, y2, ... })
-- entre zmin et zmax. Test sans allocation : appele au Think client et a chaque coup mortel.
local function ZonePolygone(z)
    local p = z.poly
    z.xmin, z.xmax, z.ymin, z.ymax = math.huge, -math.huge, math.huge, -math.huge
    for i = 1, #p, 2 do
        z.xmin = math.min(z.xmin, p[i]);     z.xmax = math.max(z.xmax, p[i])
        z.ymin = math.min(z.ymin, p[i + 1]); z.ymax = math.max(z.ymax, p[i + 1])
    end
    return z
end

function ARK_ZoneContient(z, pos)
    if not z or not pos then return false end
    local px, py, pz = pos.x, pos.y, pos.z
    local p = z.poly
    if p then
        if pz < z.zmin or pz > z.zmax or px < z.xmin or px > z.xmax or py < z.ymin or py > z.ymax then
            return false
        end
        local dedans = false
        local n = #p
        local jx, jy = p[n - 1], p[n]
        for i = 1, n, 2 do
            local ix, iy = p[i], p[i + 1]
            if (iy > py) ~= (jy > py) and px < (jx - ix) * (py - iy) / (jy - iy) + ix then
                dedans = not dedans
            end
            jx, jy = ix, iy
        end
        return dedans
    end
    local a, b = z.min, z.max
    if not (a and b) then return false end
    return px >= math.min(a.x, b.x) and px <= math.max(a.x, b.x)
       and py >= math.min(a.y, b.y) and py <= math.max(a.y, b.y)
       and pz >= math.min(a.z, b.z) and pz <= math.max(a.z, b.z)
end

-- Vallée sans loi (30/11/2026, report #60 : « à côté de la vallée on reste aussi à 0 PV »).
-- L'ancienne boite (x -15962 a -7200, y -16515 a -6655) debordait sur le plateau au nord-est, la bande
-- au nord, et derriere les murs sud et ouest. Contour du bassin sur rp_arkaia_v2.bsp (article 7 du 27/11) :
-- sol parcouru depuis l'ancien drapeau de la vallee (-13231, -13192, -1812) sans pente de plus de 40 u par
-- 48 u, colline interieure comprise, elargi de 48 u, simplifie a 80 u pres. Sol du bassin : z -1993 a -1603.
-- Le meme contour sert a la releve (ReviveZones) et a l'etat « a terre » (LawlessZones).
ARK_COORDS.ValleeSansLoi = ZonePolygone({
    name = "Vallée sans loi",
    zmin = -2260.023193,
    zmax =  1775.694580,
    poly = {
        -7692, -15512, -7524, -15488, -7620, -14768, -7332, -13280, -8292, -12512, -8892, -11528,
        -9372, -11384, -10284, -10616, -11244, -10376, -12012, -9752, -12876, -9368, -13836, -7880,
        -14460, -7688, -14988, -7736, -15540, -8240, -15540, -9680, -15252, -10976, -15204, -11888,
        -15036, -11912, -14652, -11624, -14124, -11768, -13260, -11192, -12996, -11312, -13212, -11576,
        -13500, -11528, -13980, -11720, -14148, -11888, -14100, -12224, -14316, -12536, -14916, -12608,
        -14724, -13280, -13788, -14456, -13212, -14840, -12492, -15032, -9276, -15176,
    },
})

-- 23/12/2026, Slayn : « Il n'y a plus de vallée sans loi sur le serveur » (son bassin est devenu le
-- terrain d'entraînement de Suna). Plus d'alerte, plus de chute « à terre 10 minutes », plus de relève :
-- les deux listes sont vides. Le contour ValleeSansLoi reste défini (rappel du resserrement plus bas),
-- il ne sert plus à rien ; le remettre dans ces listes rendrait la vallée.
-- Zone de relève : aucune (c'était UNIQUEMENT la Vallée sans loi).
ARK_COORDS.ReviveZones = {
    [ARK_MAP] = {},
}

----------------------------------------------------------------------------------------

-- Zone "Vallée sans loi" : retirée le 23/12/2026 (voir plus haut), sv_vallee_a_terre.lua supprimé.
ARK_COORDS.LawlessZones = {
    [ARK_MAP] = {},
}

----------------------------------------------------------------------------------------

-- Zones de barriere par village (addon ark_barriere : alerte d'intrusion).
-- Indexe par map, puis par NOM DE VILLAGE (la valeur de la NWString CharacterFaction).
-- Ajouter un village ici suffit : la detection ET le dropdown de la commande SAM lisent
-- cette table, il n'y a aucune liste ecrite en dur cote code.
--
-- Champs d'une zone :
--   corner_a / corner_b : les deux coins bruts releves en jeu (ordre indifferent)
--   z_margin_down / z_margin_up : marges verticales ajoutees a la tranche Z brute
--   exclude       : liste de boites AABB RETIREES de la zone (des trous). Une
--                   position dans un trou n'est jamais "dans la barriere", meme si
--                   elle est dans le rectangle X/Y et dans la bande Z.
--   alert_label   : nom de la barriere, injecte dans le message d'alerte
--   allies        : villages amis qui ne declenchent RIEN (le proprietaire est
--                   implicitement ami ; laisser vide s'il n'y a pas d'alliance)
--
-- ─── Pourquoi une bande Z et pas un test 2D pur ────────────────────────────────────
-- La map est EMPILEE verticalement (spawns de faction : Konoha z 11093.01, Suna
-- z -2346.67, Nukenin z -2818.78, Kiri z -13602.09) et le camp Nukenin tombe DANS le
-- rectangle X/Y de Konoha. En 2D pur, un Nukenin tranquillement chez lui, 14000 unites
-- plus bas, ferait sonner la barriere de Konoha en boucle. La bande Z est donc
-- structurellement necessaire ; il faut juste la calibrer sur des chiffres reels.
--
-- ─── Releve complet des altitudes du rectangle X/Y de Konoha ───────────────────────
-- Rectangle : X [-13682.56, 11293.66], Y [-2000.87, 18182.39]. Les deux coins ont ete
-- releves depuis une camera en vol : leur tranche brute (11184.64 -> 13617.06) est
-- AU-DESSUS du sol jouable, d'ou les marges. Tout ce que le depot declare a l'interieur
-- de ce rectangle, verifie boite par boite (recoupement AABB, pas juste les coins) :
--
--   Strate Konoha (doit etre COUVERTE) :
--      5046.53 -> 6447.42   Terrain entr. HG Konoha (ARK_COORDS.TrainingZones)
--     10029.69              drapeau "AP Konoha"    (ARK_COORDS.FlagPoints)
--     10241.90 -> 14586.56  Terrain entr. BG Konoha (ARK_COORDS.TrainingZones, agrandi le 08/12)
--     10650.00 -> 11120.00  poste de police        (ark_police/sh_police_config)
--     11093.01              spawn de faction       (ARK_COORDS.FactionSpawns)
--     11720.53              drapeau "Hameau"       (ARK_COORDS.FlagPoints)
--     12363.42              camera creation perso  (ARK_COORDS.CharacterCreationCamera)
--     13955.61              ARK_COORDS.StaffZones
--     14131.69              zone staff tickets     (ark_staff/sh_ticket_config)
--
--   Strates ETRANGERES sous Konoha, dans le meme rectangle X/Y :
--      2791.61 -> 3881.27   Terrain entr. HG Kiri  <- percee, voir `exclude`
--      2483.97 -> 3318.71   Zone Staff             <- percee, voir `exclude`
--      6855    -> 8583      Mine (pays neutre)     <- percee, voir `exclude`
--       -955.84             drapeau "Horizon"      (ARK_COORDS.FlagPoints)
--      -1563.95 (plafond)   Zone entr. Bastion Konoha
--      -1589.73 (plafond)   Terrain entr. Bastion Konoha
--      -1855.81 (plafond)   Zone entr. Bastion
--      -2818.78             spawn Nukenin
--     -12110.60 (plafond)   Terrain entr. BG Kiri
--   La Vallee sans loi (plafond 1775.69) ne recoupe PAS ce rectangle : son Y va de
--   -16514.57 a -6654.94, le rectangle commence a Y -2000.87. Idem pour la Zone entr.
--   Bastion Kiri (plafond -108.82, Y -15342.95 -> -12956.66).
--
-- ─── Les deux contraintes sont INCOMPATIBLES en Z seul ─────────────────────────────
-- Couvrir le plancher de l'Arene Konoha impose un plancher <= 4714.26 ; rester
-- au-dessus de la strate inferieure impose un plancher > 4078.65 (plafond de l'Arene
-- Kiri). Fenetre disponible : 635.61 unites. Or un saut chakra pleine charge vaut
-- 1875 unites de montee (CHAKRA.Power 1500 et sv_gravity 600 : 1500^2 / (2 * 600),
-- cf. ark_core/saut_chakra/sv_saut_chakra.lua). AUCUN plancher ne peut donc a la fois
-- couvrir l'arene de Konoha et rester hors de portee d'un joueur Kiri qui saute
-- au-dessus de la sienne : le Z seul ne suffit pas, ce n'est pas un reglage a trouver.
-- Solution retenue, la plus sure : on PERCE le rectangle. Les deux zones etrangeres
-- genantes sont declarees dans `exclude` ; la bande Z n'a plus a passer par un chas
-- d'aiguille et le plancher peut descendre franchement.
--
-- ─── Marges retenues (chiffres verifies) ───────────────────────────────────────────
--   plancher = 11184.64 - 8784.64 = 2400.00
--     . 2314.26 SOUS le point le plus bas du sol jouable de Konoha (Arene Konoha,
--       4714.26) : tout le sol de Konoha, arene comprise, est couvert.
--     . 3355.84 AU-DESSUS du plus haut point NON EXCLU de la strate inferieure
--       (drapeau "Horizon", -955.84). Meme avec un saut chakra pleine charge
--       (+1875) on y plafonne a 919.16, soit 1480.84 sous le plancher.
--     . 5218.78 au-dessus du spawn Nukenin (-2818.78), qui reste donc muet chez lui.
--   plafond  = 13617.06 + 3000 = 16617.06
--     . 2485.37 au-dessus du plus haut point releve dans le rectangle (14131.69).
--     . Rien a exclure au-dessus : Konoha est la strate la plus haute de la map.
ARK_COORDS.BarrierZones = {
    [ARK_MAP] = {
        ["Konoha"] = {
            name          = "Barriere de Konoha",
            -- RELEVE DU 07/10/2026 (getpos de Slayn, en jeu) : les anciens coins
            -- X [-13682.56, 11293.66] Y [-2000.87, 18182.39] n'etaient pas bons.
            -- Le rectangle couvre desormais X [-14639.86, 15287.04] et
            -- Y [-15269.91, 14630.23]. La partie AJOUTEE a ete passee au crible de
            -- toutes les coordonnees du depot entre le plancher et le plafond : un
            -- seul point, la « Foret du Feu » (z 10007), du niveau de Konoha. Aucune
            -- strate etrangere nouvelle ; les deux trous ci-dessous restent valables.
            --
            -- RELEVE DU 09/10/2026 (getpos de Slayn : coin haut-gauche, puis coin
            -- bas-droit) : la boite du village, et RIEN D'AUTRE. Le calibrage
            -- ci-dessus (plancher a 2400) ne vaut plus : il datait d'une ancienne
            -- carte ou l'arene et le terrain HG de Konoha etaient plus bas. Avec
            -- les cartes suivantes, ce plancher englobait le SPAWN GENERAL (16
            -- info_player_start a z 4023) et d'autres strates basses : la barriere
            -- sonnait pour des joueurs au spawn (SHADOW, S.O.A.P, KEBAB...).
            --   . X [-15100.90, 14848.67]  Y [-14996.06, 16898.13]
            --   . Z [10331.66, 16920.93] : 400 de marge en bas (getpos donne la
            --     hauteur des YEUX, et le sol de Konoha a des creux), soit un
            --     plancher a 9931.66, 1149.66 au-dessus de la plus haute strate
            --     etrangere connue (repaire du serpent, plafond 8782).
            -- Les trous ci-dessous sont tous sous ce plancher : sans effet, gardes
            -- au cas ou le plancher redescendrait un jour.
            corner_a      = Vector( 14848.667969,  16898.130859, 16920.929688),
            corner_b      = Vector(-15100.898438, -14996.063477, 10331.661133),
            z_margin_down = 400,
            z_margin_up   = 3000,

            -- Dome visible tant que l'alerte du village est armee. Purement
            -- decoratif : aucune collision, il ne participe PAS a la detection
            -- (celle-ci reste le rectangle + la bande Z ci-dessus).
            -- PAS DE TAILLE ICI, volontairement : le dome permanent doit etre
            -- exactement celui du sort. Sa taille vient donc de la config du
            -- jutsu sub_sceau_barriere (sphere_model_scale, reglable au panneau
            -- d'equilibrage). Une surcharge locale existait ici (400 contre 260
            -- pour le sort) : le dome permanent depassait la map.
            visual = {
                -- Point releve en jeu par le proprietaire : c'est de LA que la
                -- barriere doit paraitre lancee. Ce n'est pas le centre
                -- geometrique du rectangle de detection, et c'est voulu.
                pos   = Vector(71.06, 4070.38, 10898.82),
                -- Sur 255. PLEINE OPACITE, comme le dome du rituel : c'est la
                -- seule difference visuelle qui restait entre les deux, et le
                -- dome permanent etait invisible alors que le client le dessinait
                -- bien (2195 rendus mesures, bonne echelle, bonne position).
                -- A baisser seulement une fois qu'on le voit.
                alpha = 255,
            },

            -- Trous : les strates etrangeres qui tombent dans le rectangle X/Y et que
            -- la bande Z ne peut pas separer. X/Y = boite relevee elargie de 300
            -- unites (les boites d'entrainement sont tracees au plus juste, le decor
            -- deborde). Z = 2000 -> 6000 pour les deux :
            --   . 2000 est SOUS le plancher de la barriere (2400), la borne basse
            --     n'a donc aucun effet de bord ;
            --   . 6000 couvre un saut chakra pleine charge (+1875) depuis le plus
            --     haut des deux plafonds (3881.27 -> 5756.27), tout en restant
            --     4273.42 unites sous le premier point de Konoha (10029.69) et sans
            --     jamais toucher le terrain HG de Konoha, disjoint en X et en Z.
            exclude = {
                {
                    -- Suit le « Terrain d'entraînement HG Kiri » de TrainingZones :
                    -- releve X [-9770.74, -6263.22], Y [2815.04, 9452.45], + 300.
                    --
                    -- Ce trou a deja du etre redecoupe DEUX fois a la suite d'un
                    -- nouveau releve du terrain : a chaque fois il en depassait
                    -- (40 puis 238 unites), et ces bordures faisaient sonner la
                    -- barriere de Konoha pour des Kiri qui s'entrainaient chez
                    -- eux. Redecouper le terrain sans redecouper ce trou
                    -- reproduit le probleme a coup sur.
                    --
                    -- Plafond porte a 6100 : 4148.22 (haut du terrain) + 1875
                    -- (saut chakra pleine charge) = 6023.22, que 6000 ne
                    -- couvrait plus. On reste 3929 unites sous le premier point
                    -- de Konoha (10029.69), et disjoint en X du terrain HG de
                    -- Konoha qui commence a -2380.43.
                    name = "Terrain HG Kiri",
                    min  = Vector(-10070.74, 2515.04, 2000),
                    max  = Vector( -5963.22, 9752.45, 6100),
                },
                {
                    name = "Zone Staff",   -- relevee : X [-718.14, 3140.72], Y [-892.77, 2938.84]
                    min  = Vector(-1018.14, -1192.77, 2000),
                    max  = Vector( 3440.72,  3238.84, 6000),
                },
                -- Le suivant ne vient pas d'un getpos : c'est l'etendue EXACTE de
                -- la piece close, lue dans le .bsp (feuilles vides reliees entre
                -- elles), + 100 unites. Verifie : aucune autre piece de la map,
                -- Konoha compris, ne touche cette boite.
                {
                    name = "Mine (pays neutre)",      -- teleport neutre_mine
                    min  = Vector(-2030, 10062, 6755),
                    max  = Vector( 1562, 13910, 8683),
                },
                {
                    -- Ajoute avec le releve du 07/10 : le rectangle descend
                    -- desormais au sud jusqu'a Y -15270 et englobe cette piece
                    -- close, sous Konoha. Meme methode (feuilles vides du .bsp,
                    -- 137 feuilles : X [-5055, 5200], Y [-11012, -2379],
                    -- Z [8265, 8682]) + 100. Verifie : aucun autre espace vide de
                    -- la map ne touche cette boite.
                    name = "Repaire du serpent (pays neutre)",   -- teleport neutre_serpent
                    min  = Vector(-5155, -11112, 8165),
                    max  = Vector( 5300,  -2279, 8782),
                },
            },

            alert_label   = "Yamanaka",
            allies        = {},
        },
    },
}

----------------------------------------------------------------------------------------

ARK_COORDS.FrontierZones = {}

----------------------------------------------------------------------------------------
--
--  LES ZONES PAISIBLES — la ou on ne se bat pas.
--
--  Elles N'EMPECHENT RIEN : les coups passent, les degats aussi. Elles
--  PREVIENNENT, et c'est tout — le RP et le staff font le reste. C'est le choix
--  de Slayn du 4 septembre, et il a une consequence a garder en tete : une zone
--  paisible ne protege pas, elle informe.
--
--  LES COINS SE RELEVENT AU `getpos`, comme pour les terrains d'entrainement,
--  et dans le meme ordre : deux coins opposes, peu importe lequel est le plus
--  grand. La detection les remet dans l'ordre.
--
--  ⚠️ RELEVER LES COINS AU SOL, PAS EN VOL. Les terrains d'entrainement ont eu
--  le probleme : un plancher pose 362 unites trop haut, et debout dessus on
--  etait SOUS la boite, donc hors zone. Ici, ca donnerait un message qui ne
--  s'affiche jamais.
--
--  `message` est facultatif : sans lui, la zone affiche la phrase par defaut.
ARK_COORDS.ZonesPaisibles = {
    [ARK_MAP] = {
        -- Exemple, a remplacer par de vrais releves :
        --
        -- {
        --     name    = "Place du village de Konoha",
        --     min     = Vector(10925.75, 5228.67, 10525.31),
        --     max     = Vector( 6075.74,  -90.68, 12111.58),
        --     message = "Les combats sont interdits sur la place.",
        -- },
    },
}

ARK_COORDS.CharacterCreationCamera = {
    [ARK_MAP] = {
        pos = Vector(3431.079590, 1865.004517, 12363.415039),
        ang = Angle(-0.049878, 124.260223, 0.000000)
    },
}

-- resserrement (lot pc3, repère ark_resserrement_v1) : la Zone Staff monte de 1 000 ; la Vallée sans loi garde
-- toute sa colonne d'air (jusqu'au ciel du neutre, 2 700). Les trous de la barrière (Terrain HG Kiri, Zone Staff,
-- z 2 000..6 000) restent sous son plancher (9 931) : sans effet, inchangés.
ARK_RESSERRE = ARK_RESSERRE or { rappels = {} }
ARK_RESSERRE.rappels.coordonnees = function()
    if ARK_MAP ~= "rp_arkaia_v2" then return end
    for _, z in ipairs(ARK_COORDS.TrainingZones[ARK_MAP] or {}) do
        if z.name == "Zone Staff" then
            z.min = Vector( -718.138794, -892.771301, 3483.970215)
            z.max = Vector( 3140.722900, 2938.838867, 4318.713623)
        end
    end
    ARK_COORDS.ValleeSansLoi.zmax = 2700
end
if ARK_RESSERRE._fait then ARK_RESSERRE.rappels.coordonnees() end

print("[ARK] Coordonnées centralisées chargées pour: " .. game.GetMap())

