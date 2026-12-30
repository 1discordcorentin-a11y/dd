-- oink.industries
-- lua source: addons/ark_accessories/lua/ark_accessories/sh_accessories.lua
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

ArkAccessories = ArkAccessories or {}
ArkAccessories.Config = ArkAccessories.Config or {}

-- Slots d'accessoires multiples (partages client/serveur). Tous acceptent un
-- item de type equipable "accessoire". Ordre = ordre d'affichage/priorite.
-- Pour en ajouter : completer cette liste + le set + EQUIP_SLOTS (sv_inventory_net)
-- + une position UI (cl_inventory_menu). La couche rendu est deja multi-modeles.
ARK_ACCESSORY_SLOTS    = { "accessoire", "accessoire2" }
ARK_IS_ACCESSORY_SLOT  = { accessoire = true, accessoire2 = true }

ArkAccessories.EquipableTypes = {
    ["accessoire"] = true,
    ["chapeau"]    = true,
    ["sac_a_dos"]  = true,
    ["animal"]     = true,
}

function ArkAccessories.IsAccessoryType(equipable)
    return ArkAccessories.EquipableTypes[equipable] or false
end

ArkAccessories.Config["tMaskOffsets"] = {
    -- Miniature statique : l'attache suit la clavicule, sans comportement animal.
    -- Le rendu multiplie position et taille par GetModelScale()/0.85.
    ["models/slayn/arkaia/arkaia_gama_epaule/arkaia_gama_epaule.mdl"] = {
        vecPos = Vector(4.599680, 1.726099, -0.476842),
        angAngle = Angle(77.060280, 76.986664, -39.906281),
        vecMatrix = Vector(0.85, 0.85, 0.85),
        sBoneId = "ValveBiped.Bip01_R_Clavicle",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_a.mdl"] = {
        ["vecPos"] = Vector(3.2506511211395, -2.3626670837402, 0.079027004539967),
        ["angAngle"] = Angle(181.53085327148, 100.09155273438, 90),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.94009053707123),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/2/naruto_accessories/akatsuki hat.mdl"] = {
        ["vecPos"] = Vector(3.2, 2.5, 0.07),
        ["angAngle"] = Angle(181.53085327148, 100.09155273438, 90),
        ["vecMatrix"] = Vector(0.63, 0.63, 0.63),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/lunette_aburame.mdl"] = {
        ["vecPos"] = Vector(4.10, -2.1, 0.05),
        ["angAngle"] = Angle(180, 115, 90),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_b.mdl"] = {
        ["vecPos"] = Vector(3.2506511211395, -1.9940304756165, -0.079303056001663),
        ["angAngle"] = Angle(179.31718444824, 100.09155273438, 90),
        ["vecMatrix"] = Vector(1, 0.83683866262436, 0.89255923032761),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_c.mdl"] = {
        ["vecPos"] = Vector(3.2506511211395, -1.9940304756165, -0.079303056001663),
        ["angAngle"] = Angle(179.31718444824, 100.09155273438, 90),
        ["vecMatrix"] = Vector(1, 0.83683866262436, 0.89255923032761),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_d.mdl"] = {
        ["vecPos"] = Vector(3.0585412979126, -1.9940304756165, -0.079303056001663),
        ["angAngle"] = Angle(179.31718444824, 100.09155273438, 90),
        ["vecMatrix"] = Vector(1, 0.84652572870255, 0.89255923032761),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_e.mdl"] = {
        ["vecPos"] = Vector(3.0585412979126, -2.1777975559235, -0.0016633508494124),
        ["angAngle"] = Angle(178.57955932617, 100.09155273438, 90),
        ["vecMatrix"] = Vector(1, 0.84652572870255, 0.89255923032761),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_f.mdl"] = {
        ["vecPos"] = Vector(3.0585412979126, -2.1777975559235, -0.0016633508494124),
        ["angAngle"] = Angle(178.57955932617, 100.09155273438, 90),
        ["vecMatrix"] = Vector(1, 0.84652572870255, 0.89255923032761),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_minato.mdl"] = {
        ["vecPos"] = Vector(3.729484796524, -2.1021113395691, 0.027314694598317),
        ["angAngle"] = Angle(179.42495727539, 102.88976287842, 91.158241271973),
        ["vecMatrix"] = Vector(1, 0.92106026411057, 0.89237427711487),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_kuriararekushimaru.mdl"] = {
        ["vecPos"] = Vector(3.4691548347473, -2.2634718418121, -0.013911817222834),
        ["angAngle"] = Angle(179.25021362305, 98.049736022949, 89.646995544434),
        ["vecMatrix"] = Vector(1, 1.0344277620316, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_menma.mdl"] = {
        ["vecPos"] = Vector(3.9443156719208, -2.1156344413757, -0.013911817222834),
        ["angAngle"] = Angle(179.25021362305, 98.049736022949, 89.646995544434),
        ["vecMatrix"] = Vector(1, 0.99335253238678, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sm_chr_mask_koji.mdl"] = {
        ["vecPos"] = Vector(4.6518769264221, -1.7489199638367, -0.013911817222834),
        ["angAngle"] = Angle(178.46418762207, 105.04979705811, 89.646995544434),
        ["vecMatrix"] = Vector(0.7441953420639, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/863/masque_war_tobi.mdl"] = {
        ["vecPos"] = Vector(4.5471692085266, -2.3388323783875, 0.013282123953104),
        ["angAngle"] = Angle(181.53883361816, 97.842590332031, 90),
        ["vecMatrix"] = Vector(1.1366102695465, 0.95066767930984, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/553/mask_2_xxxxxx_suna/mask_2_xxxxxx_suna.mdl"] = {
        ["vecPos"] = Vector(3.1, -1.7, 0),
        ["angAngle"] = Angle(90, 0, 0),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/553/mask_1_xxxxxx_suna/mask_1_xxxxxx_suna.mdl"] = {
        ["vecPos"] = Vector(2.8, -2.1, 0),
        ["angAngle"] = Angle(91.3, 0, 0),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/553/mask_3/mask_3.mdl"] = {
        ["vecPos"] = Vector(2.8, -2.4, 0),
        ["angAngle"] = Angle(0, 279.7, 272.1),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/553/mask_3a/mask_3a.mdl"] = {
        ["vecPos"] = Vector(2.8, -2.4, 0),
        ["angAngle"] = Angle(0, 279.7, 272.1),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/553/mask_1/mask_1.mdl"] = {
        ["vecPos"] = Vector(3.1, -1.7, 0),
        ["angAngle"] = Angle(0, 244.2, 269.6),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/553/mask_5/mask_5.mdl"] = {
        ["vecPos"] = Vector(2.3, -2.1, 0),
        ["angAngle"] = Angle(0, 273.8, 267.0),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/553/mask_8/mask_8.mdl"] = {
        ["vecPos"] = Vector(2.3, -2.4, 0),
        ["angAngle"] = Angle(180, 97.2, 90),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask_10/arkaia_mask_10.mdl"] = {
        ["vecPos"] = Vector(3.1, -1.1, 0),
        ["angAngle"] = Angle(0, 270, 270),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask_11/arkaia_mask_11.mdl"] = {
        ["vecPos"] = Vector(3.1, -1.3, 0),
        ["angAngle"] = Angle(0, 270, 270),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask_12/arkaia_mask_12.mdl"] = {
        ["vecPos"] = Vector(3.1, -1.3, 0),
        ["angAngle"] = Angle(0, 272.5, 270),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask_13/arkaia_mask_13.mdl"] = {
        ["vecPos"] = Vector(3.1, -1.3, 0),
        ["angAngle"] = Angle(0, 272.5, 270),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask_7/arkaia_mask_7.mdl"] = {
        ["vecPos"] = Vector(2.5, -2.2, 0),
        ["angAngle"] = Angle(0, 272.5, 270),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask_9/arkaia_mask_9.mdl"] = {
        ["vecPos"] = Vector(3.1, -1.3, 0),
        ["angAngle"] = Angle(0, 272.5, 270),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/kakuzumonstre1mask.mdl"] = {
        ["vecPos"] = Vector(2.3, 0, 0),
        ["angAngle"] = Angle(90, 12.7, 0),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/972/mask05.mdl"] = {
        ["vecPos"] = Vector(2.3, -2.6, 0),
        ["angAngle"] = Angle(0, 95, 90),
        ["vecMatrix"] = Vector(0.8, 0.9, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/972/mask04.mdl"] = {
        ["vecPos"] = Vector(2.3, -2.6, 0),
        ["angAngle"] = Angle(0, 95, 90),
        ["vecMatrix"] = Vector(0.8, 0.9, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask06.mdl"] = {
        ["vecPos"] = Vector(2.3, -3, 0),
        ["angAngle"] = Angle(0, 95, 90),
        ["vecMatrix"] = Vector(0.8, 0.9, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask01/arkaia_mask01.mdl"] = {
        ["vecPos"] = Vector(2.3, -1.7, 0),
        ["angAngle"] = Angle(90, 95, 90),
        ["vecMatrix"] = Vector(1, 1, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask03/arkaia_mask03.mdl"] = {
        ["vecPos"] = Vector(3.1, -0.6, 0),
        ["angAngle"] = Angle(0, 87.9, 90),
        ["vecMatrix"] = Vector(0.62, 0.74, 0.72),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_mask02/arkaia_mask02.mdl"] = {
        ["vecPos"] = Vector(3.1, -0.6, 0),
        ["angAngle"] = Angle(0, 87.9, 90),
        ["vecMatrix"] = Vector(0.62, 0.74, 0.72),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask07.mdl"] = {
        ["vecPos"] = Vector(2.5, -1.9, 0),
        ["angAngle"] = Angle(0, 97.5, 90),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask08.mdl"] = {
        ["vecPos"] = Vector(2.5, -1.9, 0),
        ["angAngle"] = Angle(0, 97.5, 90),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask09.mdl"] = {
        ["vecPos"] = Vector(3.1, 1.1, 0),
        ["angAngle"] = Angle(90, 2.0, 0),
        ["vecMatrix"] = Vector(0.7, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask10.mdl"] = {
        ["vecPos"] = Vector(2.3, -2.6, 0),
        ["angAngle"] = Angle(0, 95, 90),
        ["vecMatrix"] = Vector(1, 0.9, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask12.mdl"] = {
        ["vecPos"] = Vector(2.3, -2.6, 0),
        ["angAngle"] = Angle(0, 95, 90),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask13.mdl"] = {
        ["vecPos"] = Vector(2.6, -1.7, 0),
        ["angAngle"] = Angle(0, 95, 90),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/668/kakuzumonstre1mask2.mdl"] = {
        ["vecPos"] = Vector(2.3, -2.3, 0),
        ["angAngle"] = Angle(90, 0, 0),
        ["vecMatrix"] = Vector(0.7, 0.4, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/668/kakuzumonstre4mask.mdl"] = {
        ["vecPos"] = Vector(2.6, -2.1, 0),
        ["angAngle"] = Angle(90.3, 0.2, 0),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/668/mariomasque2.mdl"] = {
        ["vecPos"] = Vector(2, 0.7, 0),
        ["angAngle"] = Angle(89.7, 23.3, 0),
        ["vecMatrix"] = Vector(1.1, 1.2, 1.1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/668/mariomasque3.mdl"] = {
        ["vecPos"] = Vector(2.8, -0.8, 0),
        ["angAngle"] = Angle(90, -1.9, 0),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/668/mariomasque4.mdl"] = {
        ["vecPos"] = Vector(3.4, -1, 0),
        ["angAngle"] = Angle(90.6, -10.2, 0),
        ["vecMatrix"] = Vector(0.8, 0.7, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/668/mariomasque5.mdl"] = {
        ["vecPos"] = Vector(3.4, 0, 0),
        ["angAngle"] = Angle(90.6, -1.1, 0),
        ["vecMatrix"] = Vector(0.7, 0.6, 0.7),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/mariomasque1.mdl"] = {
        ["vecPos"] = Vector(2.2, -1.9, 0),
        ["angAngle"] = Angle(89.4, -3, 0),
        ["vecMatrix"] = Vector(0.9, 1.2, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/maskcorne.mdl"] = {
        ["vecPos"] = Vector(3, -2.5, 0),
        ["angAngle"] = Angle(90, 17, 0),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/maskdemis.mdl"] = {
        ["vecPos"] = Vector(4.2, -1.3, -0.4),
        ["angAngle"] = Angle(89.4, 13.3, 0),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/maskmagic.mdl"] = {
        ["vecPos"] = Vector(3.9, -1.2, 0),
        ["angAngle"] = Angle(89.4, 13.1, 0),
        ["vecMatrix"] = Vector(1.2, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/masquehitetsu.mdl"] = {
        ["vecPos"] = Vector(0.8, -2.8, 0),
        ["angAngle"] = Angle(88.6, 5.7, 0),
        ["vecMatrix"] = Vector(1, 0.9, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/masquesac.mdl"] = {
        ["vecPos"] = Vector(2.8, -0.2, 0),
        ["angAngle"] = Angle(89.4, 5.5, 0),
        ["vecMatrix"] = Vector(1, 1.2, 1.2),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/668/masuecorne2.mdl"] = {
        ["vecPos"] = Vector(4.2, -1, 0),
        ["angAngle"] = Angle(90.6, -2.1, 0),
        ["vecMatrix"] = Vector(1.1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask14.mdl"] = {
        ["vecPos"] = Vector(2.9, 0.5, 0),
        ["angAngle"] = Angle(88.3, 2.3, 0),
        ["vecMatrix"] = Vector(0.8, 0.85, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/972/mask14_black.mdl"] = {
        ["vecPos"] = Vector(2.8, 0.7, 0),
        ["angAngle"] = Angle(90, 12.9, 0),
        ["vecMatrix"] = Vector(0.85, 0.85, 0.85),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/2/naruto_accessories/mask_bs.mdl"] = {
        ["vecPos"] = Vector(3, -1.7, 0),
        ["angAngle"] = Angle(-0.7, 283.3, 267),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/2/naruto_accessories/mask_rh.mdl"] = {
        ["vecPos"] = Vector(3, -1.7, 0),
        ["angAngle"] = Angle(-0.7, 283.3, 267),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/15/naruto_accessories/sm_chr_mask_koji2.mdl"] = {
        ["vecPos"] = Vector(4.6518769264221, -1.7489199638367, -0.013911817222834),
        ["angAngle"] = Angle(178.46418762207, 105.04979705811, 89.646995544434),
        ["vecMatrix"] = Vector(0.7441953420639, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/lightningornaments_01.mdl"] = {
        ["vecPos"] = Vector(3.8213925361633, -1.9622241258621, -0.018777316436172),
        ["angAngle"] = Angle(91.285758972168, 98.608695983887, 90.969329833984),
        ["vecMatrix"] = Vector(0.87583786249161, 0.89999997615814, 0.93959540128708),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/lightningornaments_02.mdl"] = {
        ["vecPos"] = Vector(3.2152314186096, -2.1554682254791, -0.64373952150345),
        ["angAngle"] = Angle(88.701530456543, 98.114479064941, 90.747520446777),
        ["vecMatrix"] = Vector(0.9083896279335, 1, 0.92150336503983),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_itachi.mdl"] = {
        ["vecPos"] = Vector(3.2038326263428, -1.6507077217102, 0.0068304957821965),
        ["angAngle"] = Angle(89.046966552734, 101.48143005371, 93.172325134277),
        ["vecMatrix"] = Vector(0.89432591199875, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/966/mask_medic_custom.mdl"] = {
        ["vecPos"] = Vector(3.5, -2.0216112136841, 0.0068304957821965),
        ["angAngle"] = Angle(0.951573, -81.691333, -90.052745),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_kakashi.mdl"] = {
        ["vecPos"] = Vector(3.5, -2.0216112136841, 0.0068304957821965),
        ["angAngle"] = Angle(89.046966552734, 101.48143005371, 93.172325134277),
        ["vecMatrix"] = Vector(0.91894853115082, 1, 0.94387644529343),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/darkrosemask.mdl"] = {
        ["vecPos"] = Vector(3.9082496166229, 0.18130108714104, 0.050411015748978),
        ["angAngle"] = Angle(178.98643493652, 94.004623413086, 90.312202453613),
        ["vecMatrix"] = Vector(0.80000001192093, 0.80000001192093, 0.80000001192093),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_kagemasa.mdl"] = {
        ["vecPos"] = Vector(4.1047744750977, -1.9168794155121, 0.050411015748978),
        ["angAngle"] = Angle(179.05450439453, 98.053009033203, 91.042518615723),
        ["vecMatrix"] = Vector(1, 1.1404041051865, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_hanzou.mdl"] = {
        ["vecPos"] = Vector(1.7863231897354, -1.6465698480606, 0.050411015748978),
        ["angAngle"] = Angle(178.65673828125, 96.13508605957, 89.725807189941),
        ["vecMatrix"] = Vector(0.85000002384186, 0.85000002384186, 0.85000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_death_god.mdl"] = {
        ["vecPos"] = Vector(4.5710301399231, -2.2752544879913, 0.005501143168658),
        ["angAngle"] = Angle(179.8069152832, 95.246002197266, 89.71800994873),
        ["vecMatrix"] = Vector(0.94999998807907, 1.0132174491882, 0.94999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_guardian.mdl"] = {
        ["vecPos"] = Vector(0.82665002346039, -0.93916743993759, 0.049089509993792),
        ["angAngle"] = Angle(179.8069152832, 75.269653320313, 89.71800994873),
        ["vecMatrix"] = Vector(1, 0.85428875684738, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_haku.mdl"] = {
        ["vecPos"] = Vector(3.3213496208191, -2.2060079574585, 0.037344064563513),
        ["angAngle"] = Angle(181.49957275391, 106.34872436523, 90),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },["models/arkaia/slayn/15/naruto_accessories/mask_reaper.mdl"] = {
        ["vecPos"] = Vector(3.3114132881165, -2.4895231723785, -0.19148766994476),
        ["angAngle"] = Angle(180.10479736328, 101.9981918335, 89.71800994873),
        ["vecMatrix"] = Vector(0.89815777540207, 0.96925354003906, 0.93065816164017),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_sumire.mdl"] = {
        ["vecPos"] = Vector(4.7135190963745, -2.1279208660126, 0.36434736847878),
        ["angAngle"] = Angle(181.08822631836, 101.1707611084, 90.720001220703),
        ["vecMatrix"] = Vector(0.89999997615814, 0.84421050548553, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/goggles_shino.mdl"] = {
        ["vecPos"] = Vector(3.6226627826691, 0.34110739827156, 0.017550701275468),
        ["angAngle"] = Angle(89.766120910645, 105.27095031738, 90.720001220703),
        ["vecMatrix"] = Vector(0.7535428404808, 0.66767847537994, 0.84214043617249),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_20thanniv_02.mdl"] = {
        ["vecPos"] = Vector(4.454249382019, -1.5060813426971, 0.13523699343204),
        ["angAngle"] = Angle(94.050933837891, 104.51717376709, 94.924362182617),
        ["vecMatrix"] = Vector(0.92941135168076, 0.8958603143692, 0.98384910821915),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_tobi_break.mdl"] = {
        ["vecPos"] = Vector(3.0246529579163, -2.5031244754791, -0.3716599047184),
        ["angAngle"] = Angle(92.34782409668, 96.782775878906, 90),
        ["vecMatrix"] = Vector(1.009642124176, 1.5483688116074, 0.94999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_masque_cosmetique_23/arkaia_masque_cosmetique_23.mdl"] = {
        ["vecPos"] = Vector(3.0246529579163, -2.5031244754791, -0.3716599047184),
        ["angAngle"] = Angle(92.34782409668, 96.782775878906, 90),
        ["vecMatrix"] = Vector(1.009642124176, 1.5483688116074, 0.94999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_mask_halloween/arkaia_mask_halloween.mdl"] = {
        ["vecPos"] = Vector(2, 1.5, 0),
        ["angAngle"] = Angle(0, 284.8, 265.4),
        ["vecMatrix"] = Vector(0.8, 1, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/822/jackolantern_02.mdl"] = {
        ["vecPos"] = Vector(-3.4, 0.7, 0),
        ["angAngle"] = Angle(180, 88.7, 90),
        ["vecMatrix"] = Vector(0.4, 0.4, 0.3),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/822/jackolantern_01.mdl"] = {
        ["vecPos"] = Vector(-3.4, 0.7, 0),
        ["angAngle"] = Angle(180, 88.7, 90),
        ["vecMatrix"] = Vector(0.35, 0.35, 0.35),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_masque_cosmetique_15/arkaia_masque_cosmetique_15.mdl"] = {
        ["vecPos"] = Vector(4.5471692085266, -2.3388323783875, 0.013282123953104),
        ["angAngle"] = Angle(181.53883361816, 97.842590332031, 90),
        ["vecMatrix"] = Vector(1.1366102695465, 0.95066767930984, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_madara.mdl"] = {
        ["vecPos"] = Vector(4.0428242683411, -2.2053773403168, -0.0070459833368659),
        ["angAngle"] = Angle(177.43389892578, 104.85179901123, 89.056732177734),
        ["vecMatrix"] = Vector(1.6310948133469, 1.0074733495712, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_bolt.mdl"] = {
        ["vecPos"] = Vector(1.0100125074387, -2.3532836437225, -1.3877787807814e-17),
        ["angAngle"] = Angle(180.32200622559, 109.97832489014, 90),
        ["vecMatrix"] = Vector(1.0292885303497, 0.97093069553375, 0.96831470727921),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_g.mdl"] = {
        ["vecPos"] = Vector(1.3664464950562, -2.1923906803131, -0.2021716684103),
        ["angAngle"] = Angle(179.92414855957, 92.841819763184, 90),
        ["vecMatrix"] = Vector(0.89973986148834, 0.97093069553375, 0.96831470727921),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/553/mask_2/mask_2.mdl"] = {
        ["vecPos"] = Vector(3, -1.7, 0),
        ["angAngle"] = Angle(-0.7, 283.3, 267),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_masknrt_8/arkaia_masknrt_8.mdl"] = {
        ["vecPos"] = Vector(-1.0341309309006, -3.4810740947723, 0.0037866155616939),
        ["angAngle"] = Angle(179.41432189941, 102.50991821289, 88.311584472656),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/horn_momoshiki.mdl"] = {
        ["vecPos"] = Vector(9.5730075836182, 1.0069966316223, -0.034136448055506),
        ["angAngle"] = Angle(0.15263268351555, 80.639190673828, 88.311584472656),
        ["vecMatrix"] = Vector(1.1186150312424, 0.97020876407623, 1.0705078840256),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_fedora/arkaia_fedora.mdl"] = {
        ["vecPos"] = Vector(7.3755612373352, 2.8004739284515, 0.031483255326748),
        ["angAngle"] = Angle(178.68058776855, 99.917266845703, 88.311584472656),
        ["vecMatrix"] = Vector(0.87321436405182, 0.73890024423599, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/uchiha fan.mdl"] = {
        ["vecPos"] = Vector(6.1712484359741, -3.1827638149261, -0.19193959236145),
        ["angAngle"] = Angle(0, 88.785140991211, 88.311584472656),
        ["vecMatrix"] = Vector(0.20000000298023, 0.20000000298023, 0.20000000298023),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/slayn/arkaia/arkaia_hyoutan/arkaia_hyoutan.mdl"] = {
        ["vecPos"] = Vector(-0.64140927791595, -10.910750389099, 0.98798024654388),
        ["angAngle"] = Angle(1.5488489866257, 89.362525939941, 48.702781677246),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/slayn/arkaia/arkaia_hyoutan/arkaia_hyoutan.mdl"] = {
        ["vecPos"] = Vector(-0.64140927791595, -10.910750389099, 0.98798024654388),
        ["angAngle"] = Angle(1.5488489866257, 89.362525939941, 48.702781677246),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/slayn/arkaia/arkaia_jarr_haburame_1/arkaia_jarr_haburame_1.mdl"] = {
        ["vecPos"] = Vector(-0.64140927791595, -10.910750389099, 0.98798024654388),
        ["angAngle"] = Angle(1.5488489866257, 89.362525939941, 48.702781677246),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/slayn/arkaia/arkaia_hyoutan2/arkaia_hyoutan2.mdl"] = {
        ["vecPos"] = Vector(-0.64140927791595, -10.910750389099, 0.98798024654388),
        ["angAngle"] = Angle(1.5488489866257, 89.362525939941, 48.702781677246),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
        ["models/slayn/arkaia/arkaia_hyoutan_grey/arkaia_hyoutan_grey.mdl"] = {
        ["vecPos"] = Vector(-0.64140927791595, -10.910750389099, 0.98798024654388),
        ["angAngle"] = Angle(1.5488489866257, 89.362525939941, 48.702781677246),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/kankuro_dos.mdl"] = {
        ["vecPos"] = Vector(-68.6, 3, 1),
        ["angAngle"] = Angle(268.54946899414, 178.60949707031, 1.3349035978317),
        ["vecMatrix"] = Vector(1.02, 1.02, 1.02),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/668/kankuro_dos_black.mdl"] = {
        ["vecPos"] = Vector(-3.1, -3.0, 0),
        ["angAngle"] = Angle(268.54946899414, 178.60949707031, 1.3349035978317),
        ["vecMatrix"] = Vector(1.02, 1.02, 1.02),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/15/naruto_accessories/hokagehat.mdl"] = {
        ["vecPos"] = Vector(3.4211883544922, 2.2285974025726, 0),
        ["angAngle"] = Angle(89.849113464355, 20.49585723877, 0.94491493701935),
        ["vecMatrix"] = Vector(1.0042214393616, 1.0599999427795, 0.94999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/chapeauhokagedos.mdl"] = {
        ["vecPos"] = Vector(3.5077524185181, -4.7507524490356, 0.080971658229828),
        ["angAngle"] = Angle(360, 12.988368988037, 90),
        ["vecMatrix"] = Vector(1.0042214393616, 1.0599999427795, 0.94999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/2/naruto_accessories/chapeautetsudos.mdl"] = {
        ["vecPos"] = Vector(3.5077524185181, -4.7507524490356, 0.080971658229828),
        ["angAngle"] = Angle(360, 12.988368988037, 90),
        ["vecMatrix"] = Vector(1.0042214393616, 1.0599999427795, 0.94999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/slayn/arkaia/arkaia_cap_hokage/arkaia_cap_hokage.mdl"] = {
        ["vecPos"] = Vector(-45.229175567627, 0.63425415754318, 0.55344063043594),
        ["angAngle"] = Angle(180.45909118652, 271.26608276367, 270.27557373047),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/15/naruto_accessories/kazehat.mdl"] = {
        ["vecPos"] = Vector(4.0261950492859, 2.782112121582, -0.11825719475746),
        ["angAngle"] = Angle(87.612434387207, 272.9987487793, 255.95855712891),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_cap_mizukage/arkaia_cap_mizukage.mdl"] = {
        ["vecPos"] = Vector(-45.229175567627, 0.63425415754318, 0.55344063043594),
        ["angAngle"] = Angle(180.45909118652, 271.26608276367, 270.27557373047),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mizuhat.mdl"] = {
        ["vecPos"] = Vector(4.0261950492859, 2.782112121582, -0.11825719475746),
        ["angAngle"] = Angle(87.612434387207, 272.9987487793, 255.95855712891),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/raihat.mdl"] = {
        ["vecPos"] = Vector(4.0261950492859, 2.782112121582, -0.11825719475746),
        ["angAngle"] = Angle(87.612434387207, 272.9987487793, 255.95855712891),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/tsuchihat.mdl"] = {
        ["vecPos"] = Vector(4.0261950492859, 2.782112121582, -0.11825719475746),
        ["angAngle"] = Angle(87.612434387207, 272.9987487793, 255.95855712891),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/konoha.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/suna.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/kumo.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/iwa.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/kiri.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/kusa.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/taki.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/oto.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/shinobi.mdl"] = {
        ["vecPos"] = Vector(4.4685425758362, 1.7947446107864, -0.20552144944668),
        ["angAngle"] = Angle(88.393859863281, 266.23120117188, 256.40512084961),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/2/naruto_accessories/akatsuki hat.mdl"] = {
        ["vecPos"] = Vector(3.2688882350922, 2.2200238704681, -0.34261924028397),
        ["angAngle"] = Angle(184.51631164551, 103.49507141113, 90),
        ["vecMatrix"] = Vector(0.5, 0.5, 0.5),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/bag.mdl"] = {
        ["vecPos"] = Vector(3.2688882350922, -4.8227114677429, -0.34261924028397),
        ["angAngle"] = Angle(357.39852905273, 87.316825866699, 88.258369445801),
        ["vecMatrix"] = Vector(0.60000002384186, 0.60000002384186, 0.60000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/15/naruto_accessories/bag1.mdl"] = {
        ["vecPos"] = Vector(3.2688882350922, -6.8070712089539, -0.34261924028397),
        ["angAngle"] = Angle(180.05123901367, 88.662742614746, 92.350212097168),
        ["vecMatrix"] = Vector(0.60000002384186, 0.60000002384186, 0.60000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/15/naruto_accessories/windornaments_01.mdl"] = {
        ["vecPos"] = Vector(3.2688882350922, -6.8070712089539, -0.34261924028397),
        ["angAngle"] = Angle(283.85513305664, 92.702323913574, 88.069976806641),
        ["vecMatrix"] = Vector(2.2000000476837, 2.2000000476837, 2.2000000476837),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/backpack_gris.mdl"] = {
        ["vecPos"] = Vector(-3.6458098888397, -4.0538048744202, -0.29128929972649),
        ["angAngle"] = Angle(360, 89.92066192627, 88.249092102051),
        ["vecMatrix"] = Vector(0.75839161872864, 0.85000002384186, 0.85000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/backpack_jaune.mdl"] = {
        ["vecPos"] = Vector(-3.6458098888397, -4.0538048744202, -0.29128929972649),
        ["angAngle"] = Angle(360, 89.92066192627, 88.249092102051),
        ["vecMatrix"] = Vector(0.75839161872864, 0.85000002384186, 0.85000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/backpack_vert.mdl"] = {
        ["vecPos"] = Vector(-3.6458098888397, -4.0538048744202, -0.29128929972649),
        ["angAngle"] = Angle(360, 89.92066192627, 88.249092102051),
        ["vecMatrix"] = Vector(0.75839161872864, 0.85000002384186, 0.85000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/15/naruto_accessories/bag_rin.mdl"] = {
        ["vecPos"] = Vector(4.0955023765564, -4.0538048744202, -0.10535600781441),
        ["angAngle"] = Angle(360, 89.92066192627, 88.249092102051),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sacoche.mdl"] = {
        ["vecPos"] = Vector(-0.10271841287613, -3.9206349849701, -2.8428122997284),
        ["angAngle"] = Angle(327.77416992188, 95.798408508301, 91.07243347168),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/754/brassard_section_economique_oto/brassard_section_economique_oto.mdl"] = {
        ["vecPos"] = Vector(-14.3, -34.4, -17.9),
        ["angAngle"] = Angle(65.1, 45.5, 0),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_R_UpperArm",
    },
    ["models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl"] = {
        ["vecPos"] = Vector(-14.3, -34.4, -17.9),
        ["angAngle"] = Angle(65.1, 45.5, 0),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_R_UpperArm",
    },
    ["models/arkaia/slayn/15/naruto_accessories/bag2.mdl"] = {
        ["vecPos"] = Vector(-0.10271841287613, -3.9206349849701, -2.8428122997284),
        ["angAngle"] = Angle(47.403953552246, 98.239715576172, 91.07243347168),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/bag3.mdl"] = {
        ["vecPos"] = Vector(-0.10271841287613, -3.0541698932648, -2.8853409290314),
        ["angAngle"] = Angle(163.47291564941, 98.239715576172, 91.07243347168),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/slayn/arkaia/arkaia_diplomate_bag/arkaia_diplomate_bag.mdl"] = {
        ["vecPos"] = Vector(0, -5.1, 3.6),
        ["angAngle"] = Angle(180, 100, 90),
        ["vecMatrix"] = Vector(1, 1, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/bag5.mdl"] = {
        ["vecPos"] = Vector(2.727466583252, -5.5828170776367, -0.63407641649246),
        ["angAngle"] = Angle(175.72955322266, 98.793098449707, 90.37084197998),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/bandaid.mdl"] = {
        ["vecPos"] = Vector(2.5495495796204, -2.2359764575958, -1.4521547555923),
        ["angAngle"] = Angle(209.95533752441, 104.48629760742, 107.61972808838),
        ["vecMatrix"] = Vector(0.60000002384186, 0.60000002384186, 0.60000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/medicalgantai.mdl"] = {
        ["vecPos"] = Vector(3.6780858039856, -1.9455343484879, 1.4385602474213),
        ["angAngle"] = Angle(168.03189086914, 105.73416900635, 86.916625976563),
        ["vecMatrix"] = Vector(0.75, 0.75, 0.75),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/ears_cats.mdl"] = {
        ["vecPos"] = Vector(7.3565144538879, 1.2070764303207, 0.011419820599258),
        ["angAngle"] = Angle(183.28405761719, 98.125595092773, 88.932182312012),
        ["vecMatrix"] = Vector(0.85000002384186, 0.85000002384186, 0.85000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/finalgear.mdl"] = {
        ["vecPos"] = Vector(2.1667692661285, 0.51182305812836, 2.596727848053),
        ["angAngle"] = Angle(262.19903564453, 54.028697967529, 112.2940826416),
        ["vecMatrix"] = Vector(0.69612175226212, 0.87441390752792, 0.93975675106049),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_ao.mdl"] = {
        ["vecPos"] = Vector(3.7258977890015, -1.8866000175476, -1.4767594337463),
        ["angAngle"] = Angle(117.3733291626, 101.40895080566, 92.52392578125),
        ["vecMatrix"] = Vector(0.76870012283325, 0.77462041378021, 0.72232890129089),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses.mdl"] = {
        ["vecPos"] = Vector(3.6797578334808, -0.75032079219818, 0.048391841351986),
        ["angAngle"] = Angle(178.19395446777, 97.521827697754, 91.026824951172),
        ["vecMatrix"] = Vector(0.5, 0.5, 0.5),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_choujyuurou.mdl"] = {
        ["vecPos"] = Vector(3.9425580501556, -0.84945011138916, 0.048391841351986),
        ["angAngle"] = Angle(178.19395446777, 89.83374786377, 90.512069702148),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_karin.mdl"] = {
        ["vecPos"] = Vector(3.9425580501556, -0.94579273462296, 0.048391841351986),
        ["angAngle"] = Angle(88.695602416992, 90.713569641113, 85.664703369141),
        ["vecMatrix"] = Vector(0.90626764297485, 1.0136631727219, 1.1037614345551),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_sarada.mdl"] = {
        ["vecPos"] = Vector(3.8884959220886, -1.4275835752487, 0.018041735514998),
        ["angAngle"] = Angle(90.255111694336, 88.54035949707, 83.894149780273),
        ["vecMatrix"] = Vector(1.0333471298218, 1.0136631727219, 1.1037614345551),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/419/klienerglasses.mdl"] = {
        ["vecPos"] = Vector(3.4528305530548, 0.057027287781239, 0.048372842371464),
        ["angAngle"] = Angle(180.64555358887, 96.333404541016, 90.174072265625),
        ["vecMatrix"] = Vector(0.89999997615814, 0.99615675210953, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_kabuto.mdl"] = {
        ["vecPos"] = Vector(3.5120792388916, -1.1101818084717, -0.026540571823716),
        ["angAngle"] = Angle(181.40374755859, 94.903129577637, 89.713928222656),
        ["vecMatrix"] = Vector(0.89999997615814, 0.99615675210953, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_heart.mdl"] = {
        ["vecPos"] = Vector(3.7702116966248, -2.0215058326721, -0.026540571823716),
        ["angAngle"] = Angle(179.9953918457, 94.469100952148, 90.036590576172),
        ["vecMatrix"] = Vector(0.89999997615814, 1.0689814090729, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_obito.mdl"] = {
        ["vecPos"] = Vector(3.7254548072815, -1.4135389328003, -0.026540571823716),
        ["angAngle"] = Angle(178.45416259766, 94.469100952148, 90.036590576172),
        ["vecMatrix"] = Vector(0.89999997615814, 0.94478940963745, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/mask_onoki.mdl"] = {
        ["vecPos"] = Vector(0.8019385933876, -2.5144529342651, -0.0014554066583514),
        ["angAngle"] = Angle(178.45416259766, 94.469100952148, 90.036590576172),
        ["vecMatrix"] = Vector(0.64999997615814, 0.64999997615814, 0.64999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/newyear_ricecake.mdl"] = {
        ["vecPos"] = Vector(6.5011010169983, 0.70738750696182, -0.0014554066583514),
        ["angAngle"] = Angle(176.65258789063, 98.26350402832, 90),
        ["vecMatrix"] = Vector(0.85000002384186, 0.82924920320511, 0.90836483240128),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sevenheaven_white.mdl"] = {
        ["vecPos"] = Vector(0.11908511817455, -0.9441654086113, -0.01276346296072),
        ["angAngle"] = Angle(179.13848876953, 160.77520751953, 91.736259460449),
        ["vecMatrix"] = Vector(0.75, 0.57421368360519, 0.75),
        ["sBoneId"] = "ValveBiped.Bip01_Neck1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sevenheaven_blue.mdl"] = {
        ["vecPos"] = Vector(1.0110950469971, -0.66826093196869, -0.055963639169931),
        ["angAngle"] = Angle(87.975959777832, 160.47341918945, 90),
        ["vecMatrix"] = Vector(0.58318483829498, 0.75, 0.75),
        ["sBoneId"] = "ValveBiped.Bip01_Neck1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sk_chr_ears_dogsmo.mdl"] = {
        ["vecPos"] = Vector(5.904646396637, 0.86183881759644, 0.011669693514705),
        ["angAngle"] = Angle(0, 87.81078338623, 90),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sk_fan_icemo.mdl"] = {
        ["vecPos"] = Vector(7.7367534637451, 0.94343441724777, 2.619256734848),
        ["angAngle"] = Angle(164.41928100586, 104.8034362793, 30.12060546875),
        ["vecMatrix"] = Vector(0.67921870946884, 0.64707678556442, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sk_fireornaments_01mo.mdl"] = {
        ["vecPos"] = Vector(6.0244174003601, -1.0406094789505, -4.0529413223267),
        ["angAngle"] = Angle(157.56071472168, 107.91962432861, 104.44567871094),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sm_christmas_ribbon.mdl"] = {
        ["vecPos"] = Vector(0, 4.8171391487122, -7.3937993049622),
        ["angAngle"] = Angle(91.307640075684, 107.91962432861, 104.44567871094),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sm_christmas_tunakkaymo.mdl"] = {
        ["vecPos"] = Vector(8.3478260040283, 1.2249606847763, 0.2067469805479),
        ["angAngle"] = Angle(182.45405578613, 84.100425720215, 92.192108154297),
        ["vecMatrix"] = Vector(1.0054214000702, 1.0914565324783, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/goggles_naruto_boy.mdl"] = {
        ["vecPos"] = Vector(5.1496357917786, 0.054933749139309, 0.10507100075483),
        ["angAngle"] = Angle(87.896270751953, 102.6753692627, 94.301765441895),
        ["vecMatrix"] = Vector(0.72951203584671, 0.68446683883667, 0.6700000166893),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/headband_maid.mdl"] = {
        ["vecPos"] = Vector(7.8037052154541, 0.0027588505763561, -0.013381612487137),
        ["angAngle"] = Angle(87.896270751953, 102.6753692627, 94.301765441895),
        ["vecMatrix"] = Vector(1.0499999523163, 1.0499999523163, 1.0499999523163),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/trumpetshell.mdl"] = {
        ["vecPos"] = Vector(-4.6905651092529, 3.9805753231049, -7.8410491943359),
        ["angAngle"] = Angle(86.797813415527, 97.843475341797, 98.687835693359),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/windwings_01.mdl"] = {
        ["vecPos"] = Vector(3.6619997024536, 0.029455116018653, 0.065981470048428),
        ["angAngle"] = Angle(89.38215637207, 101.64629364014, 97.405281066895),
        ["vecMatrix"] = Vector(1.2410418987274, 0.98619610071182, 0.98528975248337),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_bear_hat/arkaia_bear_hat.mdl"] = {
        ["vecPos"] = Vector(6.8354091644287, 2.0483174324036, 0.065981470048428),
        ["angAngle"] = Angle(178.84487915039, 95.424476623535, 89.415740966797),
        ["vecMatrix"] = Vector(0.88282144069672, 0.80000001192093, 0.80000001192093),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_cat_hat/arkaia_cat_hat.mdl"] = {
        ["vecPos"] = Vector(5.6688537597656, 2.0721437931061, 0.065981470048428),
        ["angAngle"] = Angle(178.84487915039, 95.424476623535, 89.415740966797),
        ["vecMatrix"] = Vector(0.88282144069672, 0.80000001192093, 0.80000001192093),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_frog_hat/arkaia_frog_hat.mdl"] = {
        ["vecPos"] = Vector(6.2587547302246, 2.3345274925232, -0.039573896676302),
        ["angAngle"] = Angle(178.45812988281, 87.685897827148, 89.415740966797),
        ["vecMatrix"] = Vector(0.71788316965103, 0.64999997615814, 0.64999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/701/give_lda/barrel_candel.mdl"] = {
        ["vecPos"] = Vector(-7.2776947021484, -9.5861644744873, -0.70690733194351),
        ["angAngle"] = Angle(356.73364257813, 88.268646240234, 89.435272216797),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/barrel_candle2.mdl"] = {
        ["vecPos"] = Vector(-6.0996165275574, -9.5861644744873, -0.89286744594574),
        ["angAngle"] = Angle(356.73364257813, 88.268646240234, 89.435272216797),
        ["vecMatrix"] = Vector(0.85000002384186, 0.85000002384186, 0.85000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/barrel_stone.mdl"] = {
        ["vecPos"] = Vector(-6.0996165275574, -9.5861644744873, -0.42008697986603),
        ["angAngle"] = Angle(357.80517578125, 88.259895324707, 89.435272216797),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/barrel_stone2.mdl"] = {
        ["vecPos"] = Vector(-6.4678263664246, -9.5861644744873, -0.38583400845528),
        ["angAngle"] = Angle(357.80517578125, 88.259895324707, 89.435272216797),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/701/give_lda/casemoney.mdl"] = {
        ["vecPos"] = Vector(13.063995361328, -1.9730143547058, 1.326911687851),
        ["angAngle"] = Angle(6.366584777832, 175.873046875, 76.405654907227),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_R_Hand",
    },
    ["models/arkaia/slayn/701/give_lda/clochette.mdl"] = {
        ["vecPos"] = Vector(-3.9053564071655, 4.5201573371887, 5.3488750457764),
        ["angAngle"] = Angle(342.71237182617, 85.533088684082, 86.591239929199),
        ["vecMatrix"] = Vector(1.0499999523163, 1.0499999523163, 1.0499999523163),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/701/give_lda/helmet_naruto.mdl"] = {
        ["vecPos"] = Vector(0.61957401037216, 2.9369966983795, 0.097900703549385),
        ["angAngle"] = Angle(178.32400512695, 88.500335693359, 89.631782531738),
        ["vecMatrix"] = Vector(1.1660577058792, 1.1000000238419, 1.1000000238419),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/701/give_lda/kankuro_bonnet.mdl"] = {
        ["vecPos"] = Vector(-82, 12.5, 0.3),
        ["angAngle"] = Angle(91.7, 83, 90),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/chaporouge.mdl"] = {
        ["vecPos"] = Vector(3.2074811458588, 1.8769525289536, 0),
        ["angAngle"] = Angle(89.715637207031, 0, 345.91305541992),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/frog.mdl"] = {
        ["vecPos"] = Vector(4.6130132675171, 2.9690926074982, 0),
        ["angAngle"] = Angle(89.715637207031, 0, 345.91305541992),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/chapeauhiruzen.mdl"] = {
        ["vecPos"] = Vector(-7.9177765846252, 2.8791196346283, 0),
        ["angAngle"] = Angle(90.304153442383, 1.7376009225845, 345.33428955078),
        ["vecMatrix"] = Vector(1.0461052656174, 1.039879322052, 0.98541486263275),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/chapeaupaysan1.mdl"] = {
        ["vecPos"] = Vector(6.1544809341431, 2.2377605438232, 0),
        ["angAngle"] = Angle(174.7293548584, 99.764320373535, 90),
        ["vecMatrix"] = Vector(1, 1, 1.1355910301208),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/chapeaupaysan2.mdl"] = {
        ["vecPos"] = Vector(6.1544809341431, 2.2377605438232, 0),
        ["angAngle"] = Angle(174.7293548584, 99.764320373535, 90),
        ["vecMatrix"] = Vector(1, 1, 1.0674747228622),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/chapeaupaysan3.mdl"] = {
        ["vecPos"] = Vector(6.1544809341431, 2.2377605438232, 0.11999999731779),
        ["angAngle"] = Angle(174.7293548584, 99.764320373535, 90),
        ["vecMatrix"] = Vector(1, 1, 1.0674747228622),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/chapeaupaysan4.mdl"] = {
        ["vecPos"] = Vector(5.374755859375, 1.6681331396103, 0.11999999731779),
        ["angAngle"] = Angle(174.7293548584, 107.39506530762, 90),
        ["vecMatrix"] = Vector(1.1988507509232, 1.1051871776581, 1.1086505651474),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sairouleau.mdl"] = {
        ["vecPos"] = Vector(-0.64932006597519, -6.210497379303, -0.30043351650238),
        ["angAngle"] = Angle(174.40690612793, 103.23062133789, 87.77571105957),
        ["vecMatrix"] = Vector(2.5, 2.5199999809265, 2.5),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/scroll.mdl"] = {
        ["vecPos"] = Vector(0.4584267437458, -7.4611735343933, -0.39987745881081),
        ["angAngle"] = Angle(1.0357488393784, 2.0869524478912, 0.70475834608078),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/contract scroll.mdl"] = {
        ["vecPos"] = Vector(0.4584267437458, -6.2789144515991, 0),
        ["angAngle"] = Angle(179.98880004883, 111.07281494141, 89.291679382324),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/earth scroll.mdl"] = {
        ["vecPos"] = Vector(-0.74216830730438, 5.2294745445251, 5.8641257286072),
        ["angAngle"] = Angle(326.32775878906, 90.366638183594, 92.461479187012),
        ["vecMatrix"] = Vector(0.20000000298023, 0.20000000298023, 0.20000000298023),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/heaven scroll.mdl"] = {
        ["vecPos"] = Vector(-0.74216830730438, 5.2294745445251, 5.8641257286072),
        ["angAngle"] = Angle(326.32775878906, 90.366638183594, 92.461479187012),
        ["vecMatrix"] = Vector(0.34999999403954, 0.34999999403954, 0.34999999403954),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/naruto's scroll.mdl"] = {
        ["vecPos"] = Vector(2.3345584869385, -5.2567381858826, 0),
        ["angAngle"] = Angle(179.44816589355, 91.308349609375, 90.598602294922),
        ["vecMatrix"] = Vector(0.5, 0.5, 0.5),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/naruto's scroll 1.mdl"] = {
        ["vecPos"] = Vector(0.3393235206604, -6.4580755233765, 0),
        ["angAngle"] = Angle(178.69361877441, 90.304351806641, 89.777046203613),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/naruto's scroll 2.mdl"] = {
        ["vecPos"] = Vector(0.3393235206604, -6.4580755233765, 0),
        ["angAngle"] = Angle(178.69361877441, 90.304351806641, 89.777046203613),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/naruto's scroll 3.mdl"] = {
        ["vecPos"] = Vector(0.83542174100876, -6.4580755233765, 0),
        ["angAngle"] = Angle(181.86975097656, 360, 84.053466796875),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/three-layered scroll.mdl"] = {
        ["vecPos"] = Vector(0.91728943586349, -5.4701447486877, -0.28106173872948),
        ["angAngle"] = Angle(358.99530029297, 275.39208984375, 89.999877929688),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/cape_tsuchikage.mdl"] = {
        ["vecPos"] = Vector(-3.1653432846069, -0.13674888014793, 0),
        ["angAngle"] = Angle(0, 86.97730255127, 89.999877929688),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/arkaia/slayn/895/acc/fix/scarf01.mdl"] = {
        ["vecPos"] = Vector(-22.129570007324, -3.824369430542, -0.1571102142334),
        ["angAngle"] = Angle(357.28851318359, 101.5883026123, 89.508827209473),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Neck1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pouch_a.mdl"] = {
        ["vecPos"] = Vector(0, -3.5550615787506, -3.4102170467377),
        ["angAngle"] = Angle(172.31831359863, 295.26666259766, 257.27227783203),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/book_make.mdl"] = {
        ["vecPos"] = Vector(-6.0363721847534, -5.2978086471558, 5.041464805603),
        ["angAngle"] = Angle(222.63262939453, 266.4797668457, 277.67129516602),
        ["vecMatrix"] = Vector(1.1000000238419, 1.1000000238419, 1.1000000238419),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/slayn/arkaia/arkaia_jarre_suiken/arkaia_jarre_suiken.mdl"] = {
        ["vecPos"] = Vector(-37.7, 6.2, 0),
        ["angAngle"] = Angle(80.3, 0, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/darkroseearrings.mdl"] = {
        ["vecPos"] = Vector(-0.39954289793968, 0.38916459679604, 0.052849639207125),
        ["angAngle"] = Angle(179.64360046387, 110.83882904053, 89.087455749512),
        ["vecMatrix"] = Vector(1.0534472465515, 1.0227521657944, 1.0499999523163),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/festival fan.mdl"] = {
        ["vecPos"] = Vector(0.86044132709503, 5.2251424789429, -4.43816614151),
        ["angAngle"] = Angle(136.88163757324, 269.60406494141, 270.46368408203),
        ["vecMatrix"] = Vector(0.5, 0.5, 0.5),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/gama-chan.mdl"] = {
        ["vecPos"] = Vector(1.3853842020035, -7.9418306350708, -0.0024159320164472),
        ["angAngle"] = Angle(357.54830932617, 0, 87.489524841309),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },
    ["models/slayn/arkaia/arkaia_eto_monkey/arkaia_eto_monkey.mdl"] = {
        ["vecPos"] = Vector(3, 2.5, -0),
        ["angAngle"] = Angle(-90, 200, 90),
        ["vecMatrix"] = Vector(0.5, 0.5, 0.5),
        ["sBoneId"] = "ValveBiped.Bip01_L_Clavicle",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_bee.mdl"] = {
        ["vecPos"] = Vector(3.7527146339417, -1.9004546403885, 0),
        ["angAngle"] = Angle(179.14671325684, 106.95149993896, 90.38745880127),
        ["vecMatrix"] = Vector(1, 0.88248521089554, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_deidara.mdl"] = {
        ["vecPos"] = Vector(3.2560188770294, -1.4616991281509, -2.1585838794708),
        ["angAngle"] = Angle(183.14302062988, 98.658729553223, 87.992057800293),
        ["vecMatrix"] = Vector(0.89999997615814, 0.89999997615814, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/glasses_monocle.mdl"] = {
        ["vecPos"] = Vector(2.5438947677612, -0.61888456344604, -2.3938059806824),
        ["angAngle"] = Angle(178.62553405762, 101.75484466553, 89.879455566406),
        ["vecMatrix"] = Vector(0.89999997615814, 0.97639149427414, 0.89999997615814),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pierced_chikusyodo.mdl"] = {
        ["vecPos"] = Vector(2.2061173915863, -2.1895344257355, 0),
        ["angAngle"] = Angle(180.76129150391, 96.103439331055, 88.76091003418),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pierced_gakido.mdl"] = {
        ["vecPos"] = Vector(2.9528324604034, -0.43537485599518, 0),
        ["angAngle"] = Angle(180.09907531738, 104.92665100098, 88.76091003418),
        ["vecMatrix"] = Vector(1, 1.0404425859451, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pierced_ningendo.mdl"] = {
        ["vecPos"] = Vector(2.4504420757294, -2.1627604961395, 0),
        ["angAngle"] = Angle(88.952781677246, 89.69987487793, 88.76091003418),
        ["vecMatrix"] = Vector(1, 1.0404425859451, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pierced_syurado.mdl"] = {
        ["vecPos"] = Vector(2.8438646793365, -2.2960333824158, 0),
        ["angAngle"] = Angle(88.952781677246, 103.2341003418, 88.76091003418),
        ["vecMatrix"] = Vector(1, 1, 0.87001091241837),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pierced_tendo.mdl"] = {
        ["vecPos"] = Vector(2.4846923351288, 0.47118857502937, 0.026972807943821),
        ["angAngle"] = Angle(89.535263061523, 94.35188293457, 86.425300598145),
        ["vecMatrix"] = Vector(0.75910079479218, 0.69097882509232, 0.74428826570511),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pierced_zigokudo.mdl"] = {
        ["vecPos"] = Vector(3.0357477664948, 0.76168519258499, -0.021167388185859),
        ["angAngle"] = Angle(90.076995849609, 89.008644104004, 86.425300598145),
        ["vecMatrix"] = Vector(1.0183715820313, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pierced_ino_shika_cho.mdl"] = {
        ["vecPos"] = Vector(1.5470236539841, 1.1177786588669, 0),
        ["angAngle"] = Angle(180.45964050293, 114, 90),
        ["vecMatrix"] = Vector(1, 0.89046591520309, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sm_chr_glasses_mizukagemo.mdl"] = {
        ["vecPos"] = Vector(2.9574534893036, -0.013019383884966, -0.097873367369175),
        ["angAngle"] = Angle(182.35554504395, 102.43332672119, 90),
        ["vecMatrix"] = Vector(1, 1.0997582674026, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/sm_glasses_4thmo.mdl"] = {
        ["vecPos"] = Vector(3.6532628536224, -1.2924152612686, 0),
        ["angAngle"] = Angle(180.52792358398, 105.93751525879, 90),
        ["vecMatrix"] = Vector(0.84706002473831, 1.0144242048264, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/firewings_02.mdl"] = {
        ["vecPos"] = Vector(0.71990543603897, 0.78466701507568, 0.72466433048248),
        ["angAngle"] = Angle(90.833030700684, 112.87773132324, 92.143135070801),
        ["vecMatrix"] = Vector(0.90996313095093, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/pijamhat.mdl"] = {
        ["vecPos"] = Vector(5.2279782295227, 3.5557899475098, 0),
        ["angAngle"] = Angle(89.658309936523, 105.333152771, 87.728179931641),
        ["vecMatrix"] = Vector(0.89527732133865, 1.0815491676331, 0.89719831943512),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/capeorochimaru.mdl"] = {
        ["vecPos"] = Vector(2.789871931076, -4.1917805671692, -0.27609568834305),
        ["angAngle"] = Angle(0, 89.26953125, 90.445381164551),
        ["vecMatrix"] = Vector(0.8569740653038, 0.76595669984818, 0.85000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/ceinture_guren.mdl"] = {
        ["vecPos"] = Vector(-0.9487766623497, -3.3567299842834, -0.1558885872364),
        ["angAngle"] = Angle(0, 89.26953125, 90.445381164551),
        ["vecMatrix"] = Vector(1.0680528879166, 1.0283505916595, 0.94999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/eventailuzumaki.mdl"] = {
        ["vecPos"] = Vector(0.71881079673767, 4.7510266304016, 4.8213582038879),
        ["angAngle"] = Angle(140.76599121094, 84.676483154297, 80.286285400391),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },

    ["models/slayn/arkaia/arkaia_sasuke_cape/arkaia_sasuke_cape.mdl"] = {
        ["vecPos"] = Vector(-52.2, 17.1, 0),
        ["angAngle"] = Angle(270, 180, 345),
        ["vecMatrix"] = Vector(0.9, 1.000000238419, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },
    ["models/slayn/arkaia/arkaia_cloak_1_accessory/arkaia_cloak_1_accessory.mdl"] = {
        ["vecPos"] = Vector(-52.2, 16.3, 0),
        ["angAngle"] = Angle(270, 165.6, -2),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },
    ["models/arkaia/slayn/553/naruto_accessories/cloak_1_accessorysuna.mdl"] = {
        ["vecPos"] = Vector(-52.2, 16.3, 0),
        ["angAngle"] = Angle(270, 165.6, -2),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },
    ["models/arkaia/slayn/553/naruto_accessories/cloak_1_accessoryoto.mdl"] = {
        ["vecPos"] = Vector(-52.2, 17.1, 0),
        ["angAngle"] = Angle(270, 165.6, -2),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },
    ["models/arkaia/slayn/553/naruto_accessories/cloak_1_accessorykiri.mdl"] = {
        ["vecPos"] = Vector(-52.2, 17.1, 0),
        ["angAngle"] = Angle(270, 165.6, -2),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },
    ["models/arkaia/slayn/553/naruto_accessories/cloak_1_accessorynuke.mdl"] = {
        ["vecPos"] = Vector(-52.2, 17.1, 0),
        ["angAngle"] = Angle(270, 165.6, -2),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },

    ["models/arkaia/slayn/15/naruto_accessories/down_glasses_tobi.mdl"] = {
        ["vecPos"] = Vector(3.383900642395, 0.21368232369423, 0.00026943456032313),
        ["angAngle"] = Angle(179.76495361328, 97.009628295898, 90),
        ["vecMatrix"] = Vector(0.77973943948746, 0.82678318023682, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/15/naruto_accessories/scroll i.mdl"] = {
        ["vecPos"] = Vector(-1.5313148498535, -8.1160135269165, 0.37097659707069),
        ["angAngle"] = Angle(180.80046081543, 103.13739013672, 89.635314941406),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/scroll ii.mdl"] = {
        ["vecPos"] = Vector(-3.8843739032745, -9.7339563369751, 0.37097659707069),
        ["angAngle"] = Angle(176.25357055664, 103.13739013672, 89.635314941406),
        ["vecMatrix"] = Vector(0.69999998807907, 0.69999998807907, 0.69999998807907),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/scroll iii.mdl"] = {
        ["vecPos"] = Vector(-3.8843739032745, -9.7339563369751, 0.37097659707069),
        ["angAngle"] = Angle(176.25357055664, 103.13739013672, 89.635314941406),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/scroll iv.mdl"] = {
        ["vecPos"] = Vector(-3.8843739032745, -8.6830253601074, 0.37097659707069),
        ["angAngle"] = Angle(178.77781677246, 103.13739013672, 89.635314941406),
        ["vecMatrix"] = Vector(1.2000000476837, 1.2000000476837, 1.2000000476837),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/arkaia/slayn/15/naruto_accessories/secret scroll.mdl"] = {
        ["vecPos"] = Vector(-3.8843739032745, -7.6773529052734, 0.50895255804062),
        ["angAngle"] = Angle(179.59722900391, 104.62004089355, 179.16946411133),
        ["vecMatrix"] = Vector(1.2000000476837, 1.2000000476837, 1.2000000476837),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },
    ["models/slayn/arkaia/arkaia_mask01/arkaia_mask01.mdl"] = {
        ["vecPos"] = Vector(3.481246471405, -2.7952280044556, 0),
        ["angAngle"] = Angle(90, 360, 0),
        ["vecMatrix"] = Vector(0.86411064863205, 1.0650000572205, 0.83559286594391),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_mask02/arkaia_mask02.mdl"] = {
        ["vecPos"] = Vector(3.0612573623657, -2.7952280044556, 0),
        ["angAngle"] = Angle(90, 4.9591698646545, 0),
        ["vecMatrix"] = Vector(0.90077316761017, 0.94378018379211, 0.9617834687233),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_mask03/arkaia_mask03.mdl"] = {
        ["vecPos"] = Vector(1.0305650234222, -1.8333525657654, 0),
        ["angAngle"] = Angle(90, 5.8321599960327, 0),
        ["vecMatrix"] = Vector(0.88311702013016, 0.80000001192093, 0.80000001192093),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/966/mask_medic_custom.mdl"] = {
        ["vecPos"] = Vector(2, -0.6, 0),
        ["angAngle"] = Angle(0, 280, 269),
        ["vecMatrix"] = Vector(0.8, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/slayn/arkaia/arkaia_face_maudit_01/arkaia_face_maudit_01.mdl"] = {
        ["vecPos"] = Vector(2.7999999523163, -1.1, -0.30000001192093),
        ["angAngle"] = Angle(0, 280.17391967773, 270),
        ["vecMatrix"] = Vector(0.84, 0.84, 0.84),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },
    ["models/arkaia/slayn/553/logo_accessory/logo_accessory.mdl"] = {
        ["vecPos"] = Vector(3.2688882350922, -4.8227114677429, -0.34261924028397),
        ["angAngle"] = Angle(357.39852905273, 87.316825866699, 88.258369445801),
        ["vecMatrix"] = Vector(0.60000002384186, 0.60000002384186, 0.60000002384186),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },

    ["models/arkaia/slayn/398/sign_maudit01.mdl"] = {
        ["vecPos"] = Vector(0, 5.642646598816, 0),
        ["angAngle"] = Angle(0, 89.217391967773, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine2",
    },

    ["models/arkaia/slayn/83/marquefront/marquefront.mdl"] = {
        ["vecPos"] = Vector(0, 1, 0),
        ["angAngle"] = Angle(90, 0, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/83/moustache.mdl"] = {
        ["vecPos"] = Vector(1.4, -1.8, 0),
        ["angAngle"] = Angle(0, 271.3, 268.7),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/83/moustache_two.mdl"] = {
        ["vecPos"] = Vector(1.4, -1.8, 0),
        ["angAngle"] = Angle(0, 271.3, 268.7),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/553/logo_accessory_head/logo_accessory_head.mdl"] = {
        ["vecPos"] = Vector(3.2688882350922, -4.8227114677429, -0.34261924028397),
        ["angAngle"] = Angle(357.39852905273, 87.316825866699, 88.258369445801),
        ["vecMatrix"] = Vector(0.2, 0.2, 0.2),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/15/naruto_accessories/sm_christmas_capmo.mdl"] = {
        ["vecPos"] = Vector(7, 3, -0.3),
        ["angAngle"] = Angle(0, -80, -90),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_sword_01/arkaia_sword_01.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },

    ["models/slayn/arkaia/arkaia_engo_crown/arkaia_katana_engo_crown.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(0.4, 0.4, 0.4),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
    },

    /*

    ["katana_demo01"] = {
        ["sName"] = "KATANA ÉMOUSSÉ",
        ["sLittleName"] = "Katana Émoussé",
        ["sDesc"] = [[Un katana mal forge]],
        ["sRarity"] = "basic",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_01/arkaia_sword_01.mdl",
        ["sImgurId"] = "ga2osTY.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 500,
        ["fDamage"] = 1.35,
        ["iLength"] = 40,
    },
    ["katana_demo02"] = {
        ["sName"] = "KATANA SIMPLE",
        ["sLittleName"] = "Katana Simple",
        ["sDesc"] = [[Un katana provenant d/un modeste forgeron]],
        ["sRarity"] = "rare",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_01/arkaia_sword_01.mdl",
        ["sImgurId"] = "srvY5lp.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 1500,
        ["fDamage"] = 1.85,
        ["iLength"] = 40,
    },
    ["katana_demo03"] = {
        ["sName"] = "KATANA AFFUTÉ",
        ["sLittleName"] = "Katana Affuté",
        ["sDesc"] = [[Un katana provenant d/un noble forgeron]],
        ["sRarity"] = "epic",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_01/arkaia_sword_01.mdl",
        ["sImgurId"] = "WSuCzZt.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 3000,
        ["fDamage"] = 2.33,
        ["iLength"] = 40,
    },
    ["katana_demo04"] = {
        ["sName"] = "KATANA NOBLE",
        ["sLittleName"] = "Katana Noble",
        ["sDesc"] = [[Un katana digne des plus grands samourais]],
        ["sRarity"] = "legendary",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_10/arkaia_sword_10.mdl",
        ["sImgurId"] = "u9IRrmc.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 5000,
        ["fDamage"] = 2.85,
        ["iLength"] = 40,
    },
    ["katana_chef_hanabi"] = {
        ["sName"] = "ÉPÉE DES FLEURS",
        ["sLittleName"] = "Épee chef Hanabi",
        ["sDesc"] = [[Épée du clan Hanabi]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_19/arkaia_sword_19.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 3.4,
        ["iLength"] = 40,
    },
    ["katana_Hiramekarei"] = {
        ["sName"] = "HIREMEKAREI SOLE-LIMANDE",
        ["sLittleName"] = "Hiramekarei Sole-Limande",
        ["sDesc"] = [[Une épée massive et lourde, capable de vibrer à haute fréquence pour couper presque tout. Elle symbolise la puissance brute des Sabreurs]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_17/arkaia_sword_17.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 3.9,
        ["iLength"] = 40,
    },
     ["katana_Kabutowari"] = {
        ["sName"] = "KABUTOwARI FENDEUR DE HEAUME",
        ["sLittleName"] = "Kabutowari Fendeur de heaume",
        ["sDesc"] = [[Une épée à double fonction, avec une lame a un cote et un marteau sur l'autre. Elle est utilisee pour briser les armures et defenses ennemies]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_20/arkaia_sword_20.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 4.1,
        ["iLength"] = 40,
    },
     ["katana_Kubikiribocho"] = {
        ["sName"] = "KUBIKIRIBOCHO TRANCHANTE DE TETES",
        ["sLittleName"] = "Kubikiribocho Trancheuse de tetes",
        ["sDesc"] = [[Une épée massive capable de regenerer sa lame en absorbant le metal des ennemis qu'elle tranche]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_14/arkaia_sword_14.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 4.0,
        ["iLength"] = 40,
    },
    ["katana_Kiba"] = {
        ["sName"] = "KIBA",
        ["sLittleName"] = "Kiba Les Crocs",
        ["sDesc"] = [[Une épée à deux lames courbes, idéale pour les combats rapides. Elle est légère et permet des attaques fluides et tranchantes]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_kiba_01/arkaia_kiba_01.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 4.3,
        ["iLength"] = 40,
    },
    ["katana_Shibuki"] = {
        ["sName"] = "Shibuki",
        ["sLittleName"] = "Shibuki eclaboussure",
        ["sDesc"] = [[Une épée légère et courbe, idéale pour des attaques rapides et précises. Elle provoque de grosses explosions]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_shibuki_1/arkaia_shibuki_1.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 3.5,
        ["iLength"] = 40,
    },
    ["katana_Nuibari"] = {
        ["sName"] = "NUIBARI AIGUILLE A COUDRE",
        ["sLittleName"] = "Nuibari Aiguille a coudre",
        ["sDesc"] = [[Une épée longue avec une lame fine et pointue, utilisee pour embrocher et coudre les ennemis à distance]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_13/arkaia_sword_13.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 3.4,
        ["iLength"] = 40,
    },
    ["katana_Samehada"] = {
        ["sName"] = "SAMEHADA PEAU DE REQUIN",
        ["sLittleName"] = "Samehada Peau de Requin",
        ["sDesc"] = [[Est une épée vivante à la lame dentelée, capable d'absorber le chakra et de se lier à son utilisateur]],
        ["sRarity"] = "Unique",
        ["sModel"] = "models/slayn/arkaia/arkaia_sword_15/arkaia_sword_15.mdl",
        ["sImgurId"] = "GgCsuAK.png",
        ["sType"] = "objects",
        ["sCategory"] = "katana",
        ["sPlayerAccessory"] = "katana",
        ["iWeight"] = 1,
        ["iHealth"] = 16959,
        ["fDamage"] = 3.6,
        ["iLength"] = 40,
    },
*/

    ["models/slayn/arkaia/arkaia_sword_01/arkaia_sword_01.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_10/arkaia_sword_10.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_lame_kunai_1/arkaia_lame_kunai_1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_17/arkaia_sword_17.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_19/arkaia_sword_19.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_20/arkaia_sword_20.mdl"] = {
        ["vecPos"] = Vector(13, -10, 0),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.2, 1.2, 1.2),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["sModel"] = "models/slayn/arkaia/arkaia_sword_21/arkaia_sword_21.mdl",
            ["vecPos"] = Vector(13, -8, 0),
            ["angAngle"] = Angle(180, 90, -135),
        },
    },

    ["models/slayn/arkaia/arkaia_sword_14/arkaia_sword_14.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.2, 1.2, 1.2),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_kiba_01/arkaia_kiba_01.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["vecPos"] = Vector(13, -5, -10),
            ["angAngle"] = Angle(180, 90, -135),
        },
    },

    ["models/slayn/arkaia/arkaia_weapon_bone_sword/arkaia_weapon_bone_sword.mdl"] = {
        ["vecPos"] = Vector(0, -4, 0),
        ["angAngle"] = Angle(90, 50, -125),
        ["vecMatrix"] = Vector(0.6, 0.6, 0.6),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["vecPos"] = Vector(0, -4, -5),
            ["angAngle"] = Angle(90, 50, -125),
        },
    },

    ["models/arkaia/slayn/668/fauxdouble.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,

    },

    ["models/arkaia/slayn/668/lamehyugadroit.mdl"] = {
        ["vecPos"] = Vector(5, -4.5, 5),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["sModel"] = "models/arkaia/slayn/668/lamehyugagauche.mdl",
            ["vecPos"] = Vector(0, -2.3, 0),
            ["angAngle"] = Angle(-45, 0, 0),
        },
    },

    ["models/slayn/arkaia/arkaia_shibuki_1/arkaia_shibuki_1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.2, 1.2, 1.2),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_13/arkaia_sword_13.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.1, 1.1, 1.1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_15/arkaia_sword_15.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_1/arkaia_1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_smoke_pipe/arkaia_smoke_pipe.mdl"] = {
        ["vecPos"] = Vector(0, -5, 20),
        ["angAngle"] = Angle(130, 0, 90),
        ["vecMatrix"] = Vector(0.9, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/fourreauepeedemalade.mdl"] = {
        ["vecPos"] = Vector(6.7, -5.4, -8.7),
        ["angAngle"] = Angle(1, 259, 327.9),
        ["vecMatrix"] = Vector(1.1, 1.1, 1.1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/epeemagiquefourreau.mdl"] = {
        ["vecPos"] = Vector(-16.7, -2.8, -5.2),
        ["angAngle"] = Angle(173.4, 259, 327.9),
        ["vecMatrix"] = Vector(1.1, 1.1, 1.1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/epeemagique.mdl"] = {
        ["vecPos"] = Vector(2.8, -7.1, 4.5),
        ["angAngle"] = Angle(9.3, 76.9, 243.4),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/ninjasword.mdl"] = {
        ["vecPos"] = Vector(0, -3, -1.5),
        ["angAngle"] = Angle(176.6, 76.9, 243.4),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/snakeswordfourreau.mdl"] = {
        ["vecPos"] = Vector(-35.2, -9.6, 9),
        ["angAngle"] = Angle(0, 136.9, 0),
        ["vecMatrix"] = Vector(1.1, 1.1, 1.1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/epeebois.mdl"] = {
        ["vecPos"] = Vector(-1.2, -6.7, -0.5),
        ["angAngle"] = Angle(0, 84.5, 254.4),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/epeeboisfoureau.mdl"] = {
        ["vecPos"] = Vector(-13.8, -3.8, -1.9),
        ["angAngle"] = Angle(71.0, 0, 94.6),
        ["vecMatrix"] = Vector(1.1, 1.1, 1.1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/fourreauepeestyler.mdl"] = {
        ["vecPos"] = Vector(-6.2, -6.6, -0.9),
        ["angAngle"] = Angle(166.4, 265.4, 229.5),
        ["vecMatrix"] = Vector(1.1, 1.1, 1.1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/epeestyler.mdl"] = {
        ["vecPos"] = Vector(-0.8, -5, -2.9),
        ["angAngle"] = Angle(196.1, 90, 219.7),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_cosmetique_68/arkaia_cosmetique_68.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_cosmetique_85/arkaia_cosmetique_85.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_cosmetique_69/arkaia_cosmetique_69.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_cosmetique_66/arkaia_cosmetique_66.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_cosmetique_72/arkaia_cosmetique_72.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_71/arkaia_cosmetique_71.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_70/arkaia_cosmetique_70.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_79/arkaia_cosmetique_79.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/arkaia/slayn/668/snakesword.mdl"] = {
        ["vecPos"] = Vector(-22.3, 7.9, 7.5),
        ["angAngle"] = Angle(270.0, 47.3, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/668/epeedemalade.mdl"] = {
        ["vecPos"] = Vector(0, -3, -1.5),
        ["angAngle"] = Angle(176.6, 76.9, 243.4),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_cosmetique_sword_1/arkaia_cosmetique_sword_1.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_2/arkaia_cosmetique_sword_2.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_3/arkaia_cosmetique_sword_3.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_4/arkaia_cosmetique_sword_4.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_5/arkaia_cosmetique_sword_5.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_6/arkaia_cosmetique_sword_6.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_7/arkaia_cosmetique_sword_7.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_9/arkaia_cosmetique_sword_9.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_10/arkaia_cosmetique_sword_10.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_11/arkaia_cosmetique_sword_11.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_12/arkaia_cosmetique_sword_12.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_13/arkaia_cosmetique_sword_13.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_14/arkaia_cosmetique_sword_14.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_15/arkaia_cosmetique_sword_15.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_16/arkaia_cosmetique_sword_16.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_17/arkaia_cosmetique_sword_17.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_18/arkaia_cosmetique_sword_18.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_19/arkaia_cosmetique_sword_19.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_21/arkaia_cosmetique_sword_21.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_22/arkaia_cosmetique_sword_22.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_23/arkaia_cosmetique_sword_23.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_24/arkaia_cosmetique_sword_24.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_25/arkaia_cosmetique_sword_25.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_26/arkaia_cosmetique_sword_26.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_27/arkaia_cosmetique_sword_27.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_28/arkaia_cosmetique_sword_28.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_29/arkaia_cosmetique_sword_29.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_30/arkaia_cosmetique_sword_30.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_31/arkaia_cosmetique_sword_31.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_32/arkaia_cosmetique_sword_32.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_33/arkaia_cosmetique_sword_33.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_34/arkaia_cosmetique_sword_34.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_35/arkaia_cosmetique_sword_35.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_36/arkaia_cosmetique_sword_36.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_37/arkaia_cosmetique_sword_37.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_38/arkaia_cosmetique_sword_38.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_39/arkaia_cosmetique_sword_39.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_40/arkaia_cosmetique_sword_40.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_41/arkaia_cosmetique_sword_41.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_42/arkaia_cosmetique_sword_42.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_43/arkaia_cosmetique_sword_43.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_44/arkaia_cosmetique_sword_44.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_45/arkaia_cosmetique_sword_45.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_46/arkaia_cosmetique_sword_46.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_47/arkaia_cosmetique_sword_47.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_48/arkaia_cosmetique_sword_48.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_49/arkaia_cosmetique_sword_49.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_50/arkaia_cosmetique_sword_50.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_51/arkaia_cosmetique_sword_51.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_52/arkaia_cosmetique_sword_52.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_53/arkaia_cosmetique_sword_53.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_54/arkaia_cosmetique_sword_54.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_55/arkaia_cosmetique_sword_55.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_56/arkaia_cosmetique_sword_56.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_57/arkaia_cosmetique_sword_57.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_58/arkaia_cosmetique_sword_58.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_59/arkaia_cosmetique_sword_59.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_60/arkaia_cosmetique_sword_60.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_61/arkaia_cosmetique_sword_61.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_62/arkaia_cosmetique_sword_62.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_63/arkaia_cosmetique_sword_63.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },
    ["models/slayn/arkaia/arkaia_cosmetique_sword_64/arkaia_cosmetique_sword_64.mdl"] = {
        ["vecPos"] = Vector(8, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_faux_1/arkaia_faux_1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.4, 1.4, 1.4),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_weapon_baton_culte/arkaia_weapon_baton_culte.mdl"] = {
        ["vecPos"] = Vector(-3.1, -4.9, 0),
        ["angAngle"] = Angle(61.7, 0, 8.5),
        ["vecMatrix"] = Vector(1.4, 1.4, 1.4),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_weapon_bouclier_culte/arkaia_weapon_bouclier_culte.mdl"] = {
        ["vecPos"] = Vector(-7.0, -0.8, 12.9),
        ["angAngle"] = Angle(0, 73.5, 0),
        ["vecMatrix"] = Vector(2, 2, 2),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/1067/epee_shingen.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/1067/epee_tensho.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_claw_1/arkaia_claw_1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_12/arkaia_sword_12.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_08/arkaia_sword_08.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_gunbai_1/arkaia_gunbai_1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.6, 1.6, 1.6),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_18/arkaia_sword_18.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.23, 1.23, 1.23),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_dieu_de_la_foudre_1/arkaia_dieu_de_la_foudre_1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_weapon_kusarigama/arkaia_weapon_kusarigama.mdl"] = {
        ["vecPos"] = Vector(0, -3, 0),
        ["angAngle"] = Angle(-50, 0, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_hiruzen_1/arkaia_sword_hiruzen_1.mdl"] = {
        ["vecPos"] = Vector(10, -3, -10),
        ["angAngle"] = Angle(-60, 0, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_kotetsu_1/arkaia_sword_kotetsu_1.mdl"] = {
        ["vecPos"] = Vector(0, -3, 0),
        ["angAngle"] = Angle(0, -90, 135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_parapluie_1/arkaia_parapluie_1.mdl"] = {
        ["vecPos"] = Vector(5, -3, -8),
        ["angAngle"] = Angle(-60, 0, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_ninjapoing_1_2/arkaia_ninjapoing_1_2.mdl"] = {
        ["vecPos"] = Vector(4, -5, 0),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["sModel"] = "models/slayn/arkaia/arkaia_ninjapoing_1_2/arkaia_ninjapoing_1_2.mdl",
            ["vecPos"] = Vector(0, -6, -5),
            ["angAngle"] = Angle(0, 90, -45),
        },
    },

    ["models/slayn/arkaia/arkaia_poing_americain_1/arkaia_poing_americain_1.mdl"] = {
        ["vecPos"] = Vector(-5, -5, 0),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["sModel"] = "models/slayn/arkaia/arkaia_poing_americain_2/arkaia_poing_americain_2.mdl",
            ["vecPos"] = Vector(-5, -5, 0),
            ["angAngle"] = Angle(0, 90, 135),
        },
    },

    ["models/slayn/arkaia/arkaia_griffe_3/arkaia_griffe_3.mdl"] = {
        ["vecPos"] = Vector(-5, -5, 0),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(0.7, 0.7, 0.7),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["sModel"] = "models/slayn/arkaia/arkaia_griffe_4/arkaia_griffe_4.mdl",
            ["vecPos"] = Vector(-5, -5, 0),
            ["angAngle"] = Angle(0, 90, 135),
        },
    },

    ["models/slayn/arkaia/arkaia_weapon_salamandre/arkaia_weapon_salamandre.mdl"] = {
        ["vecPos"] = Vector(-5, -5, 0),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(0.7, 0.7, 0.7),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
        ["tTwice"] = {
            ["sModel"] = "models/slayn/arkaia/arkaia_weapon_salamandre/arkaia_weapon_salamandre.mdl",
            ["vecPos"] = Vector(-5, -5, 0),
            ["angAngle"] = Angle(0, 90, 135),
        },
    },

    ["models/slayn/arkaia/arkaia_weapon_kama/arkaia_weapon_kama.mdl"] = {
        ["vecPos"] = Vector(4, -5, 0),
        ["angAngle"] = Angle(-40, 0, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_weapon_sword_1/arkaia_weapon_sword_1.mdl"] = {
        ["vecPos"] = Vector(18, -4, 0),
        ["angAngle"] = Angle(180, 90, -195),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/83/tambourrz.mdl"] = {
        ["vecPos"] = Vector(2, -9, 5),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1.4, 1.4, 1.4),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/83/byuactive/byuactive.mdl"] = {
        ["vecPos"] = Vector(0, 0, 10),
        ["angAngle"] = Angle(0, 0, 0),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] = {
        ["vecPos"] = Vector(3.4, -1.7, 0),
        ["angAngle"] = Angle(90, 12.7, 0),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/arkaia/slayn/668/trucsrequintete.mdl"] = {
        ["vecPos"] = Vector(2.5, -1.4, 0),
        ["angAngle"] = Angle(92.5, 13.2, 0),
        ["vecMatrix"] = Vector(0.9, 0.9, 0.9),
        ["sBoneId"] = "ValveBiped.Bip01_Head1",
    },

    ["models/slayn/arkaia/arkaia_fauxmadara/arkaia_fauxmadara.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/1067/lyre_raimei.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sarbacanne/arkaia_sarbacanne.mdl"] = {
        ["vecPos"] = Vector(-11.3, -3.4, 0),
        ["angAngle"] = Angle(0, 351.5, 91.3),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/553/accessory_hat_shogun_back/accessory_hat_shogun_back.mdl"] = {
        ["vecPos"] = Vector(-11.3, -3.4, 0),
        ["angAngle"] = Angle(0, 351.5, 91.3),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/553/accessory_hat_mizukage_back/accessory_hat_mizukage_back.mdl"] = {
        ["vecPos"] = Vector(-11.3, -3.4, 0),
        ["angAngle"] = Angle(0, 351.5, 91.3),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/553/accessory_hat_kazekage_back/accessory_hat_kazekage_back.mdl"] = {
        ["vecPos"] = Vector(-11.3, -3.4, 0),
        ["angAngle"] = Angle(0, 351.5, 91.3),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/83/violongriz/violongriz.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_sword_04/arkaia_sword_04.mdl"] = {
        ["vecPos"] = Vector(0, 0, 0),
        ["angAngle"] = Angle(0, 0, 0),
        ["vecMatrix"] = Vector(2, 2, 2),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_eventaillefeuille/arkaia_eventaillefeuille.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/15/naruto_accessories/shuriken.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_lance_jishaku_1/arkaia_lance_jishaku_1.mdl"] = {
        ["vecPos"] = Vector(-15, -6, 0),
        ["angAngle"] = Angle(0, 90, 60),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_shurikenfuma1/arkaia_shurikenfuma1.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_shurikenfuma2/arkaia_shurikenfuma2.mdl"] = {
        ["vecPos"] = Vector(13, -6, 10),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(1, 1, 1),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/slayn/arkaia/arkaia_dagger_kaguya_1/arkaia_dagger_kaguya_1.mdl"] = {
        ["vecPos"] = Vector(0, -6, 0),
        ["angAngle"] = Angle(0, 90, -135),
        ["vecMatrix"] = Vector(0.8, 0.8, 0.8),
        ["sBoneId"] = "ValveBiped.Bip01_Spine4",
        ["bNotScale"] = true,
    },

    ["models/arkaia/slayn/83/violongriz/violongriz.mdl"] = {
        ["vecPos"] = Vector(0.3393235206604, -6.4580755233765, 0),
        ["angAngle"] = Angle(178.69361877441, 90.304351806641, 89.777046203613),
        ["vecMatrix"] = Vector(2, 2, 2),
        ["sBoneId"] = "ValveBiped.Bip01_Spine",
    },

    ["models/slayn/arkaia/arkaia_wild/arkaia_wild.mdl"] = { ["vecPos"] = Vector(2.5, -1, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_cap_starfish/arkaia_cap_starfish.mdl"] = { ["vecPos"] = Vector(2.5, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_catphones_bl/arkaia_catphones_bl.mdl"] = { ["vecPos"] = Vector(2.5, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_ears_kurama/arkaia_ears_kurama.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_glasses_bolt/arkaia_glasses_bolt.mdl"] = { ["vecPos"] = Vector(2.5, -3, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_hat_a/arkaia_hat_a.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_hat_b/arkaia_hat_b.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_headband_bolt/arkaia_headband_bolt.mdl"] = { ["vecPos"] = Vector(2.5, -2, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_horn_guardian/arkaia_horn_guardian.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_mask_20thanniv_01/arkaia_mask_20thanniv_01.mdl"] = { ["vecPos"] = Vector(2.5, -2, 0), ["angAngle"] = Angle(0, 280, 270), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_mask_sumire_horns/arkaia_mask_sumire_horns.mdl"] = { ["vecPos"] = Vector(2.5, -1, 0), ["angAngle"] = Angle(0, 280, 270), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_mask_wild/arkaia_mask_wild.mdl"] = { ["vecPos"] = Vector(2.5, -1, 0), ["angAngle"] = Angle(0, 280, 270), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_sm_darkhornmo/arkaia_sm_darkhornmo.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_sm_earrings_d45mo/arkaia_sm_earrings_d45mo.mdl"] = { ["vecPos"] = Vector(2, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_sm_earrings_d55mo/arkaia_sm_earrings_d55mo.mdl"] = { ["vecPos"] = Vector(2, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_sm_earrings_deltamo/arkaia_sm_earrings_deltamo.mdl"] = { ["vecPos"] = Vector(2, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_sm_christmas_treemo/arkaia_sm_christmas_treemo.mdl"] = { ["vecPos"] = Vector(4, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_sm_glasses_partymo/arkaia_sm_glasses_partymo.mdl"] = { ["vecPos"] = Vector(2.5, -3, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_sm_goggles_naruto_boymo/arkaia_sm_goggles_naruto_boymo.mdl"] = { ["vecPos"] = Vector(2.5, -2, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_witchhat/arkaia_witchhat.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_newyear_kite/arkaia_newyear_kite.mdl"] = { ["vecPos"] = Vector(4, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_halloween_candle/arkaia_halloween_candle.mdl"] = { ["vecPos"] = Vector(4, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_halloween_ghost/arkaia_halloween_ghost.mdl"] = { ["vecPos"] = Vector(4, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Head1" },

    ["models/slayn/arkaia/arkaia_bashosen/arkaia_bashosen.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_sasukecape/arkaia_sasukecape.mdl"] = { ["vecPos"] = Vector(0, -3, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_sm_3rdwingsmo/arkaia_sm_3rdwingsmo.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_waterornaments_01/arkaia_waterornaments_01.mdl"] = { ["vecPos"] = Vector(0, -3, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_waterwings_02/arkaia_waterwings_02.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_wing/arkaia_wing.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_wing_healer_a/arkaia_wing_healer_a.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_wing_healer_b/arkaia_wing_healer_b.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },

    ["models/slayn/arkaia/arkaia_belt_raikage/arkaia_belt_raikage.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_ceinture_sasuko/arkaia_ceinture_sasuko.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },

    ["models/slayn/arkaia/arkaia_tail_choumei/arkaia_tail_choumei.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_gyuki/arkaia_tail_gyuki.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_isobu/arkaia_tail_isobu.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_kokuou/arkaia_tail_kokuou.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_kurama/arkaia_tail_kurama.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_kurama02/arkaia_tail_kurama02.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_matatabi/arkaia_tail_matatabi.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_saiken/arkaia_tail_saiken.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_shukaku/arkaia_tail_shukaku.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },
    ["models/slayn/arkaia/arkaia_tail_songokuu/arkaia_tail_songokuu.mdl"] = { ["vecPos"] = Vector(-3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.8, 0.8, 0.8), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },

    -- Lanterne chōchin (calendrier de l'Avent, 12/2026) : pend à la ceinture, côté gauche, kanji vers l'extérieur.
    -- Objet explicite `ark_lanterne_chochin` (hors numérotation ark_accessoire_N). La lumière est dans
    -- autorun/client/cl_ark_lanterne_lumiere.lua. Calage mesuré au banc sur l'os du bassin.
    ["models/slayn/arkaia/arkaia_avent_lanterne/arkaia_avent_lanterne.mdl"] = { ["vecPos"] = Vector(8.85, -13.98, -1.83), ["angAngle"] = Angle(0.5, -0.6, -82.8), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Pelvis" },

    -- Boucles d'oreilles Boules de Noël (calendrier de l'Avent, 12/2026) : objets explicites ark_boucles_noel_rouge,
    -- _givre et _or (skins 0, 1, 2). Le modèle est fait dans le repère de l'os de la tête de head_01/head_02
    -- (mêmes lobes) : aucun décalage. Échelle 0,85 = celle de la tête à la taille de référence 0,85 du joueur.
    ["models/slayn/arkaia/arkaia_avent_boucles/arkaia_avent_boucles.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 0, 0), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },

    -- Nouveautés de Noël, 2e vague (12/2026) : kanzashi, boucles, diadème (repère de l'os de la tête de head_01) et
    -- écharpe (repère de l'os Spine4) ; modèles faits dans le repère de leur os, aucun décalage, échelle 0,85.
    ["models/slayn/arkaia/arkaia_avent_kanzashi_houx/arkaia_avent_kanzashi_houx.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 0, 0), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_avent_kanzashi_flocon/arkaia_avent_kanzashi_flocon.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 0, 0), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_avent_boucles_flocons/arkaia_avent_boucles_flocons.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 0, 0), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_avent_boucles_clochettes/arkaia_avent_boucles_clochettes.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 0, 0), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_avent_diademe_givre/arkaia_avent_diademe_givre.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 0, 0), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_avent_echarpe_noel/arkaia_avent_echarpe_noel.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 0, 0), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Spine4" },

    ["models/slayn/arkaia/arkaia_brush/arkaia_brush.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_coin/arkaia_coin.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_frypan/arkaia_frypan.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_handbag_i/arkaia_handbag_i.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_handbag_ii/arkaia_handbag_ii.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_handbag_iii/arkaia_handbag_iii.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_school_blackboarderaser/arkaia_school_blackboarderaser.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_school_gymuniformpouch/arkaia_school_gymuniformpouch.mdl"] = { ["vecPos"] = Vector(0, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine" },

    ["models/slayn/arkaia/arkaia_stuffed_burger_a/arkaia_stuffed_burger_a.mdl"] = { ["vecPos"] = Vector(0, 0, 3), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.7, 0.7, 0.7), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_stuffed_kurama/arkaia_stuffed_kurama.mdl"] = { ["vecPos"] = Vector(0, 0, 3), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.7, 0.7, 0.7), ["sBoneId"] = "ValveBiped.Bip01_Spine" },
    ["models/slayn/arkaia/arkaia_stuffed_panda/arkaia_stuffed_panda.mdl"] = { ["vecPos"] = Vector(0, 0, 3), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.7, 0.7, 0.7), ["sBoneId"] = "ValveBiped.Bip01_Spine" },

    ["models/slayn/arkaia/arkaia_accessory_hat_taki/arkaia_accessory_hat_taki.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_accessory_hood_1/arkaia_accessory_hood_1.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_accessory_otogakure_hat/arkaia_accessory_otogakure_hat.mdl"] = { ["vecPos"] = Vector(3, 0, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(0.9, 0.9, 0.9), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_parchemin_inkuton/arkaia_parchemin_inkuton.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },
    ["models/slayn/arkaia/arkaia_ichibi_step1_accessory/arkaia_ichibi_step1_accessory.mdl"] = { ["vecPos"] = Vector(0, -5, 0), ["angAngle"] = Angle(0, 90, 90), ["vecMatrix"] = Vector(1, 1, 1), ["sBoneId"] = "ValveBiped.Bip01_Spine2" },

    ["models/slayn/arkaia/arkaia_mask01/arkaia_mask01.mdl"] = { ["vecPos"] = Vector(2.5, -1, 0), ["angAngle"] = Angle(0, 280, 270), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_mask02/arkaia_mask02.mdl"] = { ["vecPos"] = Vector(2.5, -1, 0), ["angAngle"] = Angle(0, 280, 270), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
    ["models/slayn/arkaia/arkaia_mask03/arkaia_mask03.mdl"] = { ["vecPos"] = Vector(2.5, -1, 0), ["angAngle"] = Angle(0, 280, 270), ["vecMatrix"] = Vector(0.85, 0.85, 0.85), ["sBoneId"] = "ValveBiped.Bip01_Head1" },
}

ArkAccessories.Config["tMaskedNamesModels"] = {

    ["models/arkaia/slayn/15/naruto_accessories/mask_a.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_b.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_d.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_e.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_f.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_minato.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_kuriararekushimaru.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_menma.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/sm_chr_mask_koji.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/sm_chr_mask_koji2.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/lightningornaments_01.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/lightningornaments_02.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_itachi.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_kakashi.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/darkrosemask.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/glasses_kagemasa.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_hanzou.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_death_god.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_guardian.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_haku.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_reaper.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_sumire.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/goggles_shino.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_20thanniv_02.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_tobi_break.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_madara.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_bolt.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask01/arkaia_mask01.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask03/arkaia_mask03.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask02/arkaia_mask02.mdl"] = true,
    ["models/arkaia/slayn/15/naruto_accessories/mask_g.mdl"] = true,
    ["models/slayn/arkaia/arkaia_masknrt_8/arkaia_masknrt_8.mdl"] = true,
    ["models/arkaia/slayn/863/masque_war_tobi.mdl"] = true,
    ["models/arkaia/slayn/553/mask_2_xxxxxx_suna/mask_2_xxxxxx_suna.mdl"] = true,
    ["models/arkaia/slayn/553/mask_1_xxxxxx_suna/mask_1_xxxxxx_suna.mdl"] = true,
    ["models/arkaia/slayn/553/mask_1/mask_1.mdl"] = true,
    ["models/arkaia/slayn/553/mask_2/mask_2.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask_11/arkaia_mask_11.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask_12/arkaia_mask_12.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask_13/arkaia_mask_13.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask_7/arkaia_mask_7.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask_9/arkaia_mask_9.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask_10/arkaia_mask_10.mdl"] = true,
    ["models/arkaia/slayn/553/mask_8/mask_8.mdl"] = true,
    ["models/arkaia/slayn/553/mask_5/mask_5.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask_9/arkaia_mask_9.mdl"] = true,
    ["models/arkaia/slayn/553/mask_3a/mask_3a.mdl"] = true,
    ["models/arkaia/slayn/553/mask_3/mask_3.mdl"] = true,
    ["models/arkaia/slayn/972/mask05.mdl"] = true,
    ["models/arkaia/slayn/972/mask04.mdl"] = true,
    ["models/arkaia/slayn/972/mask06.mdl"] = true,
    ["models/arkaia/slayn/972/mask07.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask01/arkaia_mask01.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask03/arkaia_mask03.mdl"] = true,
    ["models/slayn/arkaia/arkaia_mask02/arkaia_mask02.mdl"] = true,
    ["models/arkaia/slayn/972/mask09.mdl"] = true,
    ["models/arkaia/slayn/972/mask07.mdl"] = true,
    ["models/arkaia/slayn/972/mask08.mdl"] = true,
    ["models/arkaia/slayn/972/mask10.mdl"] = true,
    ["models/arkaia/slayn/972/mask12.mdl"] = true,
    ["models/arkaia/slayn/972/mask13.mdl"] = true,
    ["models/arkaia/slayn/668/kakuzumonstre1mask2.mdl"] = true,
    ["models/arkaia/slayn/668/kakuzumonstre1mask.mdl"] = true,
    ["models/arkaia/slayn/668/kakuzumonstre4mask.mdl"] = true,
    ["models/arkaia/slayn/668/mariomasque2.mdl"] = true,
    ["models/arkaia/slayn/668/mariomasque3.mdl"] = true,
    ["models/arkaia/slayn/668/mariomasque4.mdl"] = true,
    ["models/arkaia/slayn/668/mariomasque5.mdl"] = true,
    ["models/arkaia/slayn/668/mariomasque1.mdl"] = true,
    ["models/arkaia/slayn/668/maskcorne.mdl"] = true,
    ["models/arkaia/slayn/668/maskdemis.mdl"] = true,
    ["models/arkaia/slayn/668/maskmagic.mdl"] = true,
    ["models/arkaia/slayn/668/masquehitetsu.mdl"] = true,
    ["models/arkaia/slayn/668/masquesac.mdl"] = true,
    ["models/arkaia/slayn/668/masuecorne2.mdl"] = true,
    ["models/arkaia/slayn/972/mask14.mdl"] = true,
    ["models/arkaia/slayn/972/mask14_black.mdl"] = true,
    ["models/slayn/arkaia/arkaia_masque_cosmetique_15/arkaia_masque_cosmetique_15.mdl"] = true,
    ["models/slayn/arkaia/arkaia_masque_cosmetique_23/arkaia_masque_cosmetique_23.mdl"] = true,
}

ArkAccessories.Config["tAxisLimits"] = {
    ["x"] = 60,
    ["y"] = 40,
    ["z"] = 40
}

ArkAccessories.Config["tEditConfig"] = {
    {
        ["sName"] = "Position X",
        ["sAxis"] = "x",
        ["iMin"] = -60,
        ["iDefault"] = 0,
        ["iMax"] = 60,
        ["fnExec"] = function(tData, iVal)

            tData.iOffsetPos = tData.iOffsetPos or vector_zero
            tData.iOffsetPos.x = iVal

        end
    },
    {
        ["sName"] = "Position Y",
        ["sAxis"] = "y",
        ["iMin"] = -40,
        ["iDefault"] = 0,
        ["iMax"] = 40,
        ["fnExec"] = function(tData, iVal)

            tData.iOffsetPos = tData.iOffsetPos or vector_zero
            tData.iOffsetPos.y = iVal

        end
    },
    {
        ["sName"] = "Position Z",
        ["sAxis"] = "z",
        ["iMin"] = -40,
        ["iDefault"] = 0,
        ["iMax"] = 40,
        ["fnExec"] = function(tData, iVal)

            tData.iOffsetPos = tData.iOffsetPos or vector_zero
            tData.iOffsetPos.z = iVal

        end
    },
    {
        ["sName"] = "Angle X",
        ["sAxis"] = "x",
        ["iMin"] = 0,
        ["iDefault"] = 0,
        ["iMax"] = 360,
        ["fnExec"] = function(tData, iVal)

            tData.iOffsetAngle = tData.iOffsetAngle or ang_zero
            tData.iOffsetAngle.p = iVal

        end
    },
    {
        ["sName"] = "Angle Y",
        ["sAxis"] = "y",
        ["iMin"] = 0,
        ["iDefault"] = 0,
        ["iMax"] = 360,
        ["fnExec"] = function(tData, iVal)

            tData.iOffsetAngle = tData.iOffsetAngle or ang_zero
            tData.iOffsetAngle.y = iVal

        end
    },
    {
        ["sName"] = "Angle Z",
        ["sAxis"] = "z",
        ["iMin"] = 0,
        ["iDefault"] = 0,
        ["iMax"] = 360,
        ["fnExec"] = function(tData, iVal)

            tData.iOffsetAngle = tData.iOffsetAngle or ang_zero
            tData.iOffsetAngle.r = iVal

        end
    },
    {
        ["sName"] = "Scale",
        ["sAxis"] = "scale",
        ["iMin"] = 0.8,
        ["iDefault"] = 1,
        ["iMax"] = 1.2,
        ["fnExec"] = function(tData, iVal)

            tData.fOffsetScale = tData.fOffsetScale or 1
            tData.fOffsetScale = iVal

        end
    },
}

ArkAccessories.ModelToItemID = ArkAccessories.ModelToItemID or {}
ArkAccessories.ItemIDToModel = ArkAccessories.ItemIDToModel or {}

local function ExtractAccessoryName(sModelPath)
    local sFileName = string.match(sModelPath, "([^/]+)%.mdl$") or "unknown"

    sFileName = string.gsub(sFileName, "_", " ")
    sFileName = string.gsub(sFileName, "(%a)([%w]*)", function(first, rest)
        return string.upper(first) .. rest
    end)
    return "Accessoire " .. sFileName
end

function ArkAccessories.GenerateItems()
    if not ArkItemConfig then return end

    local tOffsets = ArkAccessories.Config and ArkAccessories.Config["tMaskOffsets"]
    if not tOffsets then return end

    local tExistingModels = {}
    for _, itemData in pairs(ArkItemConfig) do
        if itemData.model and itemData.model ~= "" then
            tExistingModels[itemData.model] = true
        end
    end

    local tSortedModels = {}
    for sModel, _ in pairs(tOffsets) do

        if not tExistingModels[sModel] then
            table.insert(tSortedModels, sModel)
        end
    end
    table.sort(tSortedModels)

    -- ═══════════════════════════════════════════════════════════════
    -- NUMEROTATION GELEE
    -- ═══════════════════════════════════════════════════════════════
    --
    -- L'identifiant d'un accessoire etait son RANG dans la liste triee
    -- ci-dessus : "ark_accessoire_" .. i. Or c'est cet identifiant qui part en
    -- base dans l'inventaire du joueur.
    --
    -- Deux gestes anodins renumerotaient donc tout ce qui suit dans l'ordre
    -- alphabetique, et changeaient SILENCIEUSEMENT l'objet que possede chaque
    -- joueur, au redemarrage suivant :
    --   • ajouter ou retirer une entree de tMaskOffsets ;
    --   • declarer un item explicite sur un modele deja present ici — il sort
    --     alors de la liste (filtre tExistingModels juste au-dessus) et decale
    --     tous les suivants.
    -- C'est ce qui transformait un katana en chapeau, sans erreur console et
    -- des jours apres le commit responsable.
    --
    -- ArkAccessories.FrozenIDs fige model -> numero. Un modele qui y figure
    -- garde son numero POUR TOUJOURS, quoi qu'on ajoute ou retire ensuite ; les
    -- modeles inconnus prennent un numero neuf, apres le plus grand deja pris,
    -- sans jamais deranger les autres.
    --
    -- Cette table doit etre PARTAGEE (meme valeur serveur et client), donc elle
    -- vit dans un fichier versionne, pas dans data/ : le client ne peut pas lire
    -- le data/ du serveur, et deux numerotations differentes seraient pires que
    -- le bug d'origine.
    --
    -- Tant qu'elle est absente, le comportement est EXACTEMENT celui d'avant.
    -- Pour la produire : commande console `ark_accessoires_dump_ids`.
    local tGel = ArkAccessories.FrozenIDs
    local tIdParModele = {}

    if tGel and next(tGel) ~= nil then
        local iMax = 0
        for _, iId in pairs(tGel) do
            if iId > iMax then iMax = iId end
        end

        local tNouveaux = {}
        for _, sModel in ipairs(tSortedModels) do
            local iId = tGel[sModel]
            if iId then
                tIdParModele[sModel] = iId
            else
                tNouveaux[#tNouveaux + 1] = sModel
            end
        end

        -- Les nouveaux venus sont numerotes dans l'ordre alphabetique, APRES le
        -- dernier numero gele : deterministe, et sans effet sur l'existant.
        table.sort(tNouveaux)
        for _, sModel in ipairs(tNouveaux) do
            iMax = iMax + 1
            tIdParModele[sModel] = iMax
        end

        if #tNouveaux > 0 then
            print(string.format(
                "[ARK_ACCESSORIES] %d nouveau(x) modele(s) hors table gelee, numerotes a partir de %d."
                .. " Pense a regenerer la table (ark_accessoires_dump_ids).",
                #tNouveaux, iMax - #tNouveaux + 1))
        end
    else
        -- Repli : numerotation historique, identique a l'existant.
        for i, sModel in ipairs(tSortedModels) do
            tIdParModele[sModel] = i
        end
        print("[ARK_ACCESSORIES] ATTENTION : aucune table d'identifiants gelee."
            .. " Toute modification de tMaskOffsets renumerotera les accessoires"
            .. " deja possedes par les joueurs. Lance `ark_accessoires_dump_ids`.")
    end

    local iCount = 0
    for _, sModel in ipairs(tSortedModels) do
        local sItemID = "ark_accessoire_" .. tIdParModele[sModel]

        if not ArkItemConfig[sItemID] then
            ArkItemConfig[sItemID] = {
                name = ExtractAccessoryName(sModel),
                description = "Un accessoire cosmetique.",
                weight = 0.3,
                rarity = "commun",
                equipable = "accessoire",
                stackable = false,
                consommable = false,
                model = sModel,
                stats = {},
                boutique = false,
                price = 0,
            }
            iCount = iCount + 1
        end

        ArkAccessories.ModelToItemID[sModel] = sItemID
        ArkAccessories.ItemIDToModel[sItemID] = sModel
    end

    if iCount > 0 then
        print(string.format("[ARK_ACCESSORIES] %d items accessoires generes dans ArkItemConfig", iCount))
    end
end

hook.Add("Initialize", "ArkAccessories:GenerateItems", function()
    timer.Simple(0, function()
        ArkAccessories.GenerateItems()
    end)
end)

-- Ecrit la numerotation ACTUELLE sous forme de fichier Lua pret a etre versionne.
--
-- Elle ne peut pas etre calculee hors du jeu : elle depend de ArkItemConfig tel
-- qu'il est reellement peuple au demarrage, tous addons confondus. Une entree
-- d'ecart suffirait a decaler toute la suite — donc on la lit de la seule source
-- fiable, le serveur qui tourne.
--
-- Mode d'emploi :
--   1. lancer `ark_accessoires_dump_ids` dans la console SERVEUR ;
--   2. recuperer data/ark_accessoire_ids_gel.lua ;
--   3. le deposer dans l'addon (sh_accessory_ids.lua) et le committer.
-- A partir de la, plus aucun accessoire ne change de proprietaire.
-- La commande DOIT s'executer cote serveur : la numerotation qu'on gele est
-- celle du serveur, et c'est chez lui que le fichier doit atterrir. Or une
-- commande serveur tapee dans la console DE JEU ne part jamais — le client
-- l'execute chez lui et il ne se passe rien.
--
-- On expose donc un relais : le joueur tape la meme commande dans sa console,
-- le client envoie une demande, le serveur revalide le rang et fait le travail.
if SERVER then
    util.AddNetworkString("ARK_AccessoiresDumpIDs")

    net.Receive("ARK_AccessoiresDumpIDs", function(_, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        RunConsoleCommand("ark_accessoires_dump_ids")
        ply:ChatPrint("[Accessoires] Extraction lancee, regarde la console serveur.")
    end)
else
    concommand.Add("ark_accessoires_dump_ids", function()
        net.Start("ARK_AccessoiresDumpIDs")
        net.SendToServer()
        print("[Accessoires] Demande envoyee au serveur.")
    end)
end

if SERVER then
    concommand.Add("ark_accessoires_dump_ids", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end

        local tMap = ArkAccessories.ItemIDToModel or {}
        local tLignes = {}
        for sItemID, sModel in pairs(tMap) do
            local iId = tonumber(string.match(sItemID, "^ark_accessoire_(%d+)$"))
            if iId then
                tLignes[#tLignes + 1] = { id = iId, model = sModel }
            end
        end

        if #tLignes == 0 then
            print("[ARK_ACCESSORIES] Rien a geler : aucun accessoire genere.")
            return
        end

        table.sort(tLignes, function(a, b) return a.id < b.id end)

        local tOut = {
            "-- Numerotation GELEE des accessoires. Genere par ark_accessoires_dump_ids.",
            "-- NE PAS reordonner, NE PAS renumeroter, NE PAS supprimer de ligne :",
            "-- chaque numero est l'identifiant d'un objet possede par des joueurs, ecrit",
            "-- tel quel dans leur inventaire en base.",
            "",
            "ArkAccessories = ArkAccessories or {}",
            "ArkAccessories.FrozenIDs = {",
        }
        for _, t in ipairs(tLignes) do
            tOut[#tOut + 1] = string.format("    [%q] = %d,", t.model, t.id)
        end
        tOut[#tOut + 1] = "}"
        tOut[#tOut + 1] = ""

        file.Write("ark_accessoire_ids_gel.lua", table.concat(tOut, "\n"))
        print(string.format(
            "[ARK_ACCESSORIES] %d accessoires geles -> data/ark_accessoire_ids_gel.lua",
            #tLignes))
    end)
end

if ArkItemConfig then
    ArkAccessories.GenerateItems()
end

-- Repli de lecture uniquement : pairs(tMaskOffsets) et la generation des
-- identifiants restent strictement identiques. Les articles web ont deja leur
-- identifiant ; leur calage ne doit surtout pas creer un second article.
do
    local offsets = ArkAccessories.Config.tMaskOffsets
    local cache = {}
    setmetatable(offsets, { __index = function(_, model)
        local d = ArkAccessoryDefaults and ArkAccessoryDefaults.attached[model]
        if not d then return nil end
        local c = cache[model]
        if not c or c.source ~= d then
            c = {
                source = d,
                vecPos = Vector(d.pos.x, d.pos.y, d.pos.z),
                angAngle = Angle(d.ang.p, d.ang.w, d.ang.r),
                vecMatrix = Vector(d.scale.x, d.scale.y, d.scale.z),
                sBoneId = d.bone,
                _ArkPlacementDefault = true,
            }
            cache[model] = c
        end
        return c
    end })
end

