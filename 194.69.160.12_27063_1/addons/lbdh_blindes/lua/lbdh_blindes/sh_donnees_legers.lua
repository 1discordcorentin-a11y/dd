-- oink.industries
-- lua source: addons/lbdh_blindes/lua/lbdh_blindes/sh_donnees_legers.lua
--[[
    LBDH - Blindes : vehicules LEGERS (Vehicule LBDH), donnees GENEREES par
    Desktop/Claude code/vehicules-enlisted/livrer_legers.py (ne pas editer a la main).
    Complete les tables de sh_donnees.lua : vehicules, camouflages, sous-materiaux, habillages, peintures d'usine.
]]

local B = LBDH_Blindes

B.Vehicules.kubel82 = { nom = "Kübelwagen (MG 34)", camp = "ger", modele = "models/lbdh/vehicules/kubel82_mg34.mdl" }
B.Camos.kubel82 = {
    { id = "dunkelgelb", nom = "Dunkelgelb d'usine", rarete = "reglementaire" },
    { id = "deux_tons", nom = "Deux tons au pistolet", rarete = "soigne" },
    { id = "boue", nom = "Boue du bocage", rarete = "soigne" },
    { id = "trois_tons", nom = "Trois tons de Normandie", rarete = "rare" },
    { id = "hinterhalt", nom = "Hinterhalt", rarete = "distinction" },
    { id = "drap_ger_croix", nom = "Drap blanc à croix noire", rarete = "rare", kit = "drap_ger_croix", habillage = true },
    { id = "drap_ger_bache", nom = "Bâche sable à croix peinte", rarete = "soigne", kit = "drap_ger_bache", habillage = true },
    { id = "drap_ger_croix_fer", nom = "Drapeau à croix de fer", rarete = "distinction", kit = "drap_ger_croix_fer", habillage = true },
}
B.Materiaux["kubel82:dunkelgelb"] = { [0] = "models/lbdh_blindes/camos/ger/dunkelgelb_kubel82_kubel82_cabine", [1] = "models/lbdh_blindes/camos/ger/dunkelgelb_kubel82_kubel82_caisse", [2] = "models/lbdh_blindes/camos/ger/dunkelgelb_kubel82_kubel82_affut" }
B.Materiaux["kubel82:deux_tons"] = { [0] = "models/lbdh_blindes/camos/ger/deux_tons_kubel82_kubel82_cabine", [1] = "models/lbdh_blindes/camos/ger/deux_tons_kubel82_kubel82_caisse", [2] = "models/lbdh_blindes/camos/ger/deux_tons_kubel82_kubel82_affut" }
B.Materiaux["kubel82:boue"] = { [0] = "models/lbdh_blindes/camos/ger/boue_kubel82_kubel82_cabine", [1] = "models/lbdh_blindes/camos/ger/boue_kubel82_kubel82_caisse", [2] = "models/lbdh_blindes/camos/ger/boue_kubel82_kubel82_affut" }
B.Materiaux["kubel82:trois_tons"] = { [0] = "models/lbdh_blindes/camos/ger/trois_tons_kubel82_kubel82_cabine", [1] = "models/lbdh_blindes/camos/ger/trois_tons_kubel82_kubel82_caisse", [2] = "models/lbdh_blindes/camos/ger/trois_tons_kubel82_kubel82_affut" }
B.Materiaux["kubel82:hinterhalt"] = { [0] = "models/lbdh_blindes/camos/ger/hinterhalt_kubel82_kubel82_cabine", [1] = "models/lbdh_blindes/camos/ger/hinterhalt_kubel82_kubel82_caisse", [2] = "models/lbdh_blindes/camos/ger/hinterhalt_kubel82_kubel82_affut" }
B.Materiaux["kubel82:drap_ger_croix"] = {  }
B.Materiaux["kubel82:drap_ger_bache"] = {  }
B.Materiaux["kubel82:drap_ger_croix_fer"] = {  }
B.Kits.kubel82 = {
        drap_ger_croix = {
            { m = "models/lbdh/vehicules/drap_ger_croix_kubel82_l.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_bache = {
            { m = "models/lbdh/vehicules/drap_ger_bache_kubel82_l.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_croix_fer = {
            { m = "models/lbdh/vehicules/drap_ger_croix_fer_kubel82_l.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}

B.Vehicules.willys = { nom = "Jeep Willys (M1919)", camp = "us", modele = "models/lbdh/vehicules/willys_m1919.mdl" }
B.Camos.willys = {
    { id = "etoile", nom = "Étoile blanche réglementaire", rarete = "reglementaire" },
    { id = "delave", nom = "Olive délavée", rarete = "soigne" },
    { id = "boue", nom = "Boue de Normandie", rarete = "soigne" },
    { id = "bandes_noires", nom = "Bandes noires", rarete = "rare" },
    { id = "terre_noir", nom = "Terre et noir", rarete = "distinction" },
    { id = "drap_us48", nom = "Old Glory", rarete = "distinction", kit = "drap_us48", habillage = true },
}
B.Materiaux["willys:etoile"] = { [0] = "models/lbdh_blindes/camos/us/etoile_willys_willys_cabine", [1] = "models/lbdh_blindes/camos/us/etoile_willys_willys_affut", [2] = "models/lbdh_blindes/camos/us/etoile_willys_willys_caisse" }
B.Materiaux["willys:delave"] = { [0] = "models/lbdh_blindes/camos/us/delave_willys_willys_cabine", [1] = "models/lbdh_blindes/camos/us/delave_willys_willys_affut", [2] = "models/lbdh_blindes/camos/us/delave_willys_willys_caisse" }
B.Materiaux["willys:bandes_noires"] = { [0] = "models/lbdh_blindes/camos/us/bandes_noires_willys_willys_cabine", [1] = "models/lbdh_blindes/camos/us/bandes_noires_willys_willys_affut", [2] = "models/lbdh_blindes/camos/us/bandes_noires_willys_willys_caisse" }
B.Materiaux["willys:terre_noir"] = { [0] = "models/lbdh_blindes/camos/us/terre_noir_willys_willys_cabine", [1] = "models/lbdh_blindes/camos/us/terre_noir_willys_willys_affut", [2] = "models/lbdh_blindes/camos/us/terre_noir_willys_willys_caisse" }
B.Materiaux["willys:boue"] = { [0] = "models/lbdh_blindes/camos/us/boue_willys_willys_cabine", [1] = "models/lbdh_blindes/camos/us/boue_willys_willys_affut", [2] = "models/lbdh_blindes/camos/us/boue_willys_willys_caisse" }
B.Materiaux["willys:drap_us48"] = {  }
B.Kits.willys = {
        drap_us48 = {
            { m = "models/lbdh/vehicules/drap_us48_willys_i.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}

B.Vehicules.kubel_cod = { nom = "Kübelwagen", camp = "ger", modele = "models/codww2kubelwagen.mdl" }
B.Camos.kubel_cod = {
    { id = "dunkelgelb", nom = "Dunkelgelb d'usine", rarete = "reglementaire" },
    { id = "deux_tons", nom = "Deux tons au pistolet", rarete = "soigne" },
    { id = "boue", nom = "Boue du bocage", rarete = "soigne" },
    { id = "trois_tons", nom = "Trois tons de Normandie", rarete = "rare" },
    { id = "hinterhalt", nom = "Hinterhalt", rarete = "distinction" },
    { id = "drap_ger_croix", nom = "Drap blanc à croix noire", rarete = "rare", kit = "drap_ger_croix", habillage = true },
    { id = "drap_ger_bache", nom = "Bâche sable à croix peinte", rarete = "soigne", kit = "drap_ger_bache", habillage = true },
    { id = "drap_ger_croix_fer", nom = "Drapeau à croix de fer", rarete = "distinction", kit = "drap_ger_croix_fer", habillage = true },
}
B.Materiaux["kubel_cod:dunkelgelb"] = { [1] = "models/lbdh_blindes/camos/ger/dunkelgelb_kubel_cod_kubelwagen_base_col", [6] = "models/lbdh_blindes/camos/ger/dunkelgelb_kubel_cod_kubelwagen_misctop_col" }
B.Materiaux["kubel_cod:deux_tons"] = { [1] = "models/lbdh_blindes/camos/ger/deux_tons_kubel_cod_kubelwagen_base_col", [6] = "models/lbdh_blindes/camos/ger/deux_tons_kubel_cod_kubelwagen_misctop_col" }
B.Materiaux["kubel_cod:boue"] = { [1] = "models/lbdh_blindes/camos/ger/boue_kubel_cod_kubelwagen_base_col", [6] = "models/lbdh_blindes/camos/ger/boue_kubel_cod_kubelwagen_misctop_col" }
B.Materiaux["kubel_cod:trois_tons"] = { [1] = "models/lbdh_blindes/camos/ger/trois_tons_kubel_cod_kubelwagen_base_col", [6] = "models/lbdh_blindes/camos/ger/trois_tons_kubel_cod_kubelwagen_misctop_col" }
B.Materiaux["kubel_cod:hinterhalt"] = { [1] = "models/lbdh_blindes/camos/ger/hinterhalt_kubel_cod_kubelwagen_base_col", [6] = "models/lbdh_blindes/camos/ger/hinterhalt_kubel_cod_kubelwagen_misctop_col" }
B.Materiaux["kubel_cod:drap_ger_croix"] = {  }
B.Materiaux["kubel_cod:drap_ger_bache"] = {  }
B.Materiaux["kubel_cod:drap_ger_croix_fer"] = {  }
B.Kits.kubel_cod = {
        drap_ger_croix = {
            { m = "models/lbdh/vehicules/drap_ger_croix_kubel_cod_g.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_bache = {
            { m = "models/lbdh/vehicules/drap_ger_bache_kubel_cod_g.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_croix_fer = {
            { m = "models/lbdh/vehicules/drap_ger_croix_fer_kubel_cod_g.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}
B.Usine.kubel_cod = { { 1, "Dunkelgelb et vert" }, { 2, "Trois tons, taches" }, { 3, "Trois tons, bulles" }, { 4, "Sable d'Afrique" }, { 5, "Deux tons gris" }, { 6, "Gris hiver" } }

B.Vehicules.jeep_cod = { nom = "Jeep", camp = "us", modele = "models/jeep_willy_simf/jeep_willy_cod.mdl" }
B.Camos.jeep_cod = {
    { id = "etoile", nom = "Étoile blanche réglementaire", rarete = "reglementaire" },
    { id = "delave", nom = "Olive délavée", rarete = "soigne" },
    { id = "boue", nom = "Boue de Normandie", rarete = "soigne" },
    { id = "bandes_noires", nom = "Bandes noires", rarete = "rare" },
    { id = "terre_noir", nom = "Terre et noir", rarete = "distinction" },
    { id = "drap_us48", nom = "Old Glory", rarete = "distinction", kit = "drap_us48", habillage = true },
}
B.Materiaux["jeep_cod:etoile"] = { [3] = "models/lbdh_blindes/camos/us/etoile_jeep_cod_jeep2nd_main" }
B.Materiaux["jeep_cod:delave"] = { [3] = "models/lbdh_blindes/camos/us/delave_jeep_cod_jeep2nd_main" }
B.Materiaux["jeep_cod:boue"] = { [3] = "models/lbdh_blindes/camos/us/boue_jeep_cod_jeep2nd_main" }
B.Materiaux["jeep_cod:bandes_noires"] = { [3] = "models/lbdh_blindes/camos/us/bandes_noires_jeep_cod_jeep2nd_main" }
B.Materiaux["jeep_cod:terre_noir"] = { [3] = "models/lbdh_blindes/camos/us/terre_noir_jeep_cod_jeep2nd_main" }
B.Materiaux["jeep_cod:drap_us48"] = {  }
B.Kits.jeep_cod = {
        drap_us48 = {
            { m = "models/lbdh/vehicules/drap_us48_jeep_cod_g.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}

B.Vehicules.blitz = { nom = "Opel Blitz", camp = "ger", modele = "models/codww2blitz.mdl" }
B.Camos.blitz = {
    { id = "dunkelgelb", nom = "Dunkelgelb d'usine", rarete = "reglementaire" },
    { id = "deux_tons", nom = "Deux tons au pistolet", rarete = "soigne" },
    { id = "boue", nom = "Boue du bocage", rarete = "soigne" },
    { id = "trois_tons", nom = "Trois tons de Normandie", rarete = "rare" },
    { id = "hinterhalt", nom = "Hinterhalt", rarete = "distinction" },
    { id = "drap_ger_croix", nom = "Drap blanc à croix noire", rarete = "rare", kit = "drap_ger_croix", habillage = true },
    { id = "drap_ger_bache", nom = "Bâche sable à croix peinte", rarete = "soigne", kit = "drap_ger_bache", habillage = true },
    { id = "drap_ger_croix_fer", nom = "Drapeau à croix de fer", rarete = "distinction", kit = "drap_ger_croix_fer", habillage = true },
}
B.Materiaux["blitz:dunkelgelb"] = { [0] = "models/lbdh_blindes/camos/ger/dunkelgelb_blitz_ger_trans_opelblitz_body_col", [4] = "models/lbdh_blindes/camos/ger/dunkelgelb_blitz_ger_trans_opelblitz_bed_col" }
B.Materiaux["blitz:deux_tons"] = { [0] = "models/lbdh_blindes/camos/ger/deux_tons_blitz_ger_trans_opelblitz_body_col", [4] = "models/lbdh_blindes/camos/ger/deux_tons_blitz_ger_trans_opelblitz_bed_col" }
B.Materiaux["blitz:boue"] = { [0] = "models/lbdh_blindes/camos/ger/boue_blitz_ger_trans_opelblitz_body_col", [4] = "models/lbdh_blindes/camos/ger/boue_blitz_ger_trans_opelblitz_bed_col" }
B.Materiaux["blitz:trois_tons"] = { [0] = "models/lbdh_blindes/camos/ger/trois_tons_blitz_ger_trans_opelblitz_body_col", [4] = "models/lbdh_blindes/camos/ger/trois_tons_blitz_ger_trans_opelblitz_bed_col" }
B.Materiaux["blitz:hinterhalt"] = { [0] = "models/lbdh_blindes/camos/ger/hinterhalt_blitz_ger_trans_opelblitz_body_col", [4] = "models/lbdh_blindes/camos/ger/hinterhalt_blitz_ger_trans_opelblitz_bed_col" }
B.Materiaux["blitz:drap_ger_croix"] = {  }
B.Materiaux["blitz:drap_ger_bache"] = {  }
B.Materiaux["blitz:drap_ger_croix_fer"] = {  }
B.Kits.blitz = {
        drap_ger_croix = {
            { m = "models/lbdh/vehicules/drap_ger_croix_blitz_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_bache = {
            { m = "models/lbdh/vehicules/drap_ger_bache_blitz_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_croix_fer = {
            { m = "models/lbdh/vehicules/drap_ger_croix_fer_blitz_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}
B.Usine.blitz = { { 1, "Normandie, dunkelgelb et vert" }, { 2, "Embuscade" }, { 3, "Sable d'Afrique" } }

B.Vehicules.kettenkrad = { nom = "Kettenkrad", camp = "ger", modele = "models/kettenkrad_2.mdl" }
B.Camos.kettenkrad = {

}
B.Usine.kettenkrad = { { 1, "Vert et brun" }, { 2, "Gris foncé" }, { 3, "Dunkelgelb" }, { 4, "Dunkelgelb et vert" }, { 5, "Beige tacheté" } }

B.Vehicules.r75 = { nom = "BMW R 75", camp = "ger", modele = "models/codww2r75.mdl" }
B.Camos.r75 = {

}
B.Usine.r75 = { { 1, "Sable d'Afrique" }, { 2, "Trois tons" } }

B.Vehicules.sdkfz10 = { nom = "Sd.Kfz. 10", camp = "ger", modele = "models/sdkfz_10.mdl" }
B.Camos.sdkfz10 = {
    { id = "dunkelgelb", nom = "Dunkelgelb d'usine", rarete = "reglementaire" },
    { id = "deux_tons", nom = "Deux tons au pistolet", rarete = "soigne" },
    { id = "boue", nom = "Boue du bocage", rarete = "soigne" },
    { id = "trois_tons", nom = "Trois tons de Normandie", rarete = "rare" },
    { id = "hinterhalt", nom = "Hinterhalt", rarete = "distinction" },
    { id = "drap_ger_croix", nom = "Drap blanc à croix noire", rarete = "rare", kit = "drap_ger_croix", habillage = true },
    { id = "drap_ger_bache", nom = "Bâche sable à croix peinte", rarete = "soigne", kit = "drap_ger_bache", habillage = true },
    { id = "drap_ger_croix_fer", nom = "Drapeau à croix de fer", rarete = "distinction", kit = "drap_ger_croix_fer", habillage = true },
}
B.Materiaux["sdkfz10:dunkelgelb"] = { [0] = "models/lbdh_blindes/camos/ger/dunkelgelb_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_chassis", [1] = "models/lbdh_blindes/camos/ger/dunkelgelb_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_body", [4] = "models/lbdh_blindes/camos/ger/dunkelgelb_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_passengerbed" }
B.Materiaux["sdkfz10:deux_tons"] = { [0] = "models/lbdh_blindes/camos/ger/deux_tons_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_chassis", [1] = "models/lbdh_blindes/camos/ger/deux_tons_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_body", [4] = "models/lbdh_blindes/camos/ger/deux_tons_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_passengerbed" }
B.Materiaux["sdkfz10:boue"] = { [0] = "models/lbdh_blindes/camos/ger/boue_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_chassis", [1] = "models/lbdh_blindes/camos/ger/boue_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_body", [4] = "models/lbdh_blindes/camos/ger/boue_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_passengerbed" }
B.Materiaux["sdkfz10:trois_tons"] = { [0] = "models/lbdh_blindes/camos/ger/trois_tons_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_chassis", [1] = "models/lbdh_blindes/camos/ger/trois_tons_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_body", [4] = "models/lbdh_blindes/camos/ger/trois_tons_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_passengerbed" }
B.Materiaux["sdkfz10:hinterhalt"] = { [0] = "models/lbdh_blindes/camos/ger/hinterhalt_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_chassis", [1] = "models/lbdh_blindes/camos/ger/hinterhalt_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_body", [4] = "models/lbdh_blindes/camos/ger/hinterhalt_sdkfz10_mtl_ger_apc_sdkfz10_halftrack_passengerbed" }
B.Materiaux["sdkfz10:drap_ger_croix"] = {  }
B.Materiaux["sdkfz10:drap_ger_bache"] = {  }
B.Materiaux["sdkfz10:drap_ger_croix_fer"] = {  }
B.Kits.sdkfz10 = {
        drap_ger_croix = {
            { m = "models/lbdh/vehicules/drap_ger_croix_sdkfz10_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_bache = {
            { m = "models/lbdh/vehicules/drap_ger_bache_sdkfz10_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
        drap_ger_croix_fer = {
            { m = "models/lbdh/vehicules/drap_ger_croix_fer_sdkfz10_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}

B.Vehicules.wc54 = { nom = "Dodge WC54", camp = "us", modele = "models/william/wc54.mdl" }
B.Camos.wc54 = {
    { id = "etoile", nom = "Étoile blanche réglementaire", rarete = "reglementaire" },
    { id = "delave", nom = "Olive délavée", rarete = "soigne" },
    { id = "boue", nom = "Boue de Normandie", rarete = "soigne" },
    { id = "bandes_noires", nom = "Bandes noires", rarete = "rare" },
    { id = "terre_noir", nom = "Terre et noir", rarete = "distinction" },
    { id = "drap_us48", nom = "Old Glory", rarete = "distinction", kit = "drap_us48", habillage = true },
}
B.Materiaux["wc54:etoile"] = { [0] = "models/lbdh_blindes/camos/us/etoile_wc54_body", [2] = "models/lbdh_blindes/camos/us/etoile_wc54_rear" }
B.Materiaux["wc54:delave"] = { [0] = "models/lbdh_blindes/camos/us/delave_wc54_body", [2] = "models/lbdh_blindes/camos/us/delave_wc54_rear" }
B.Materiaux["wc54:boue"] = { [0] = "models/lbdh_blindes/camos/us/boue_wc54_body", [2] = "models/lbdh_blindes/camos/us/boue_wc54_rear" }
B.Materiaux["wc54:bandes_noires"] = { [0] = "models/lbdh_blindes/camos/us/bandes_noires_wc54_body", [2] = "models/lbdh_blindes/camos/us/bandes_noires_wc54_rear" }
B.Materiaux["wc54:terre_noir"] = { [0] = "models/lbdh_blindes/camos/us/terre_noir_wc54_body", [2] = "models/lbdh_blindes/camos/us/terre_noir_wc54_rear" }
B.Materiaux["wc54:drap_us48"] = {  }
B.Kits.wc54 = {
        drap_us48 = {
            { m = "models/lbdh/vehicules/drap_us48_wc54_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}
B.Usine.wc54 = { { 1, "Sable" } }

B.Vehicules.cckw = { nom = "GMC CCKW", camp = "us", modele = "models/comradebear/veh/ww2/usa/cckw6x6.mdl" }
B.Camos.cckw = {
    { id = "etoile", nom = "Étoile blanche réglementaire", rarete = "reglementaire" },
    { id = "delave", nom = "Olive délavée", rarete = "soigne" },
    { id = "boue", nom = "Boue de Normandie", rarete = "soigne" },
    { id = "bandes_noires", nom = "Bandes noires", rarete = "rare" },
    { id = "terre_noir", nom = "Terre et noir", rarete = "distinction" },
    { id = "drap_us48", nom = "Old Glory", rarete = "distinction", kit = "drap_us48", habillage = true },
}
B.Materiaux["cckw:etoile"] = { [1] = "models/lbdh_blindes/camos/us/etoile_cckw_usa_trans_cckw_base_uv1_col", [2] = "models/lbdh_blindes/camos/us/etoile_cckw_usa_trans_cckw_base_uv2_col" }
B.Materiaux["cckw:delave"] = { [1] = "models/lbdh_blindes/camos/us/delave_cckw_usa_trans_cckw_base_uv1_col", [2] = "models/lbdh_blindes/camos/us/delave_cckw_usa_trans_cckw_base_uv2_col" }
B.Materiaux["cckw:boue"] = { [1] = "models/lbdh_blindes/camos/us/boue_cckw_usa_trans_cckw_base_uv1_col", [2] = "models/lbdh_blindes/camos/us/boue_cckw_usa_trans_cckw_base_uv2_col" }
B.Materiaux["cckw:bandes_noires"] = { [1] = "models/lbdh_blindes/camos/us/bandes_noires_cckw_usa_trans_cckw_base_uv1_col", [2] = "models/lbdh_blindes/camos/us/bandes_noires_cckw_usa_trans_cckw_base_uv2_col" }
B.Materiaux["cckw:terre_noir"] = { [1] = "models/lbdh_blindes/camos/us/terre_noir_cckw_usa_trans_cckw_base_uv1_col", [2] = "models/lbdh_blindes/camos/us/terre_noir_cckw_usa_trans_cckw_base_uv2_col" }
B.Materiaux["cckw:drap_us48"] = {  }
B.Kits.cckw = {
        drap_us48 = {
            { m = "models/lbdh/vehicules/drap_us48_cckw_f.mdl", os = "@entite", p = Vector(0.00, 0.00, 0.00), a = Angle(0.0, 0.0, 0.0), e = 1.000 },
        },
}

B.Vehicules.horch = { nom = "Horch Kfz. 12", camp = "ger", modele = "models/beeman/rpdm/vehicles/kfz_12.mdl" }
B.Camos.horch = {

}
B.Usine.horch = { { 1, "Horch 108" } }

B.Vehicules.wc51 = { nom = "Dodge WC51", camp = "us", modele = "models/beeman/rpdm/vehicles/dodge_wc_51.mdl" }
B.Camos.wc51 = {

}
B.Usine.wc51 = { { 1, "Sortie d'usine" }, { 2, "Boue de Normandie" }, { 3, "Blanchi pour l'hiver" }, { 4, "Ambulance" }, { 5, "Police militaire" } }

B.Vehicules.r75sc = { nom = "BMW R 75 side-car", camp = "ger", modele = "models/codww2r75sc.mdl" }
B.Camos.r75sc = {

}
B.Usine.r75sc = { { 1, "Sable d'Afrique" }, { 2, "Trois tons" } }

B.Vehicules.fiat_orpo = { nom = "Kübelsitzwagen ORPO", camp = "ger", modele = "models/codww2fiat_orpo.mdl" }
B.Camos.fiat_orpo = {

}
B.Usine.fiat_orpo = { { 1, "Sable" }, { 2, "Gris" } }

B.Vehicules.sdkfz251_arme = { nom = "Sd.Kfz. 251 armé", camp = "ger", modele = "models/ps_sdkfz_251_armed.mdl" }
B.Camos.sdkfz251_arme = {

}
B.Usine.sdkfz251_arme = { { 1, "Camouflage forestier" } }

B.Vehicules.sdkfz251_lvdl = { nom = "Sd.Kfz. 251 (armé)", camp = "ger", modele = "models/track_test.mdl" }
B.Camos.sdkfz251_lvdl = {

}

B.Vehicules.sdkfz251_transport = { nom = "Sd.Kfz. 251", camp = "ger", modele = "models/track_test2.mdl" }
B.Camos.sdkfz251_transport = {

}

B.Vehicules.opel_med = { nom = "Opel Blitz sanitaire", camp = "ger", modele = "models/william/opel_med/opel_med_body.mdl" }
B.Camos.opel_med = {

}

B.Vehicules.flakpz38 = { nom = "Flakpanzer 38(t)", camp = "ger", modele = "models/lbdh/vehicules/flakpz38_b.mdl" }
B.Camos.flakpz38 = {
    { id = "gris", nom = "Gris panzer", rarete = "reglementaire" },
    { id = "filet", nom = "Netzmuster", rarete = "soigne" },
    { id = "pinceau", nom = "Traits de pinceau", rarete = "rare" },
    { id = "chaux", nom = "Chaulé pour l'hiver", rarete = "distinction" },
}
B.Materiaux["flakpz38:gris"] = { [5] = "models/lbdh_blindes/camos/ger/gris_flakpz38_flakpz38_1", [7] = "models/lbdh_blindes/camos/ger/gris_flakpz38_flakpz38_5", [8] = "models/lbdh_blindes/camos/ger/gris_flakpz38_flakpz38_3" }
B.Materiaux["flakpz38:filet"] = { [5] = "models/lbdh_blindes/camos/ger/filet_flakpz38_flakpz38_1", [7] = "models/lbdh_blindes/camos/ger/filet_flakpz38_flakpz38_5", [8] = "models/lbdh_blindes/camos/ger/filet_flakpz38_flakpz38_3" }
B.Materiaux["flakpz38:pinceau"] = { [5] = "models/lbdh_blindes/camos/ger/pinceau_flakpz38_flakpz38_1", [7] = "models/lbdh_blindes/camos/ger/pinceau_flakpz38_flakpz38_5", [8] = "models/lbdh_blindes/camos/ger/pinceau_flakpz38_flakpz38_3" }
B.Materiaux["flakpz38:chaux"] = { [5] = "models/lbdh_blindes/camos/ger/chaux_flakpz38_flakpz38_1", [7] = "models/lbdh_blindes/camos/ger/chaux_flakpz38_flakpz38_5", [8] = "models/lbdh_blindes/camos/ger/chaux_flakpz38_flakpz38_3" }

B.Vehicules.m16 = { nom = "M16 MGMC", camp = "us", modele = "models/gredwitch/m16/m16.mdl" }
B.Camos.m16 = {

}
B.Usine.m16 = { { 1, "Vert foncé et terre" }, { 2, "Vert foncé et olive clair" }, { 3, "Rose désert et kaki" }, { 4, "Rose désert rayé" }, { 5, "Rose désert et olive" }, { 6, "Rose désert et olive drab" }, { 7, "Désert, trois tons" }, { 8, "Désert, quatre tons" }, { 9, "Olive clair" }, { 10, "Olive drab" }, { 11, "Olive drab et rose désert" }, { 12, "Olive drab et olive" }, { 13, "Olive fin de guerre" }, { 14, "Hiver, taches" }, { 15, "Hiver, quadrillage" }, { 16, "Hiver sur olive" } }

B.Vehicules.m3_gmc = { nom = "M3 GMC", camp = "us", modele = "models/gordon/usa/groundforces/m3_gmc.mdl" }
B.Camos.m3_gmc = {
    { id = "neuve", nom = "Olive neuve", rarete = "reglementaire" },
    { id = "terre_seche", nom = "Olive et terre sèche au pistolet", rarete = "soigne" },
    { id = "pointille", nom = "Pointillé noir", rarete = "rare" },
}
B.Materiaux["m3_gmc:neuve"] = { [0] = "models/lbdh_blindes/camos/us/neuve_m3_gmc_gun", [1] = "models/lbdh_blindes/camos/us/neuve_m3_gmc_body" }
B.Materiaux["m3_gmc:terre_seche"] = { [0] = "models/lbdh_blindes/camos/us/terre_seche_m3_gmc_gun", [1] = "models/lbdh_blindes/camos/us/terre_seche_m3_gmc_body" }
B.Materiaux["m3_gmc:pointille"] = { [0] = "models/lbdh_blindes/camos/us/pointille_m3_gmc_gun", [1] = "models/lbdh_blindes/camos/us/pointille_m3_gmc_body" }

B.Vehicules.m3_pc = { nom = "M3 transport de troupes", camp = "us", modele = "models/gordon/usa/groundforces/m3_htpc.mdl" }
B.Camos.m3_pc = {
    { id = "noir", nom = "Olive mouchetée de noir", rarete = "reglementaire" },
    { id = "brun_terre", nom = "Brun terre de la 2nd Armored", rarete = "soigne" },
    { id = "chaux", nom = "Lait de chaux", rarete = "rare" },
}
B.Materiaux["m3_pc:noir"] = { [1] = "models/lbdh_blindes/camos/us/noir_m3_pc_body", [4] = "models/lbdh_blindes/camos/us/noir_m3_pc_body_m13" }
B.Materiaux["m3_pc:brun_terre"] = { [1] = "models/lbdh_blindes/camos/us/brun_terre_m3_pc_body", [4] = "models/lbdh_blindes/camos/us/brun_terre_m3_pc_body_m13" }
B.Materiaux["m3_pc:chaux"] = { [1] = "models/lbdh_blindes/camos/us/chaux_m3_pc_body", [4] = "models/lbdh_blindes/camos/us/chaux_m3_pc_body_m13" }

B.Vehicules.m15 = { nom = "M15 CGMC", camp = "us", modele = "models/lbdh/vehicules/m15_cgmc_d.mdl" }
B.Camos.m15 = {
    { id = "terre", nom = "Olive mouchetée de terre", rarete = "reglementaire" },
    { id = "bandes", nom = "Bandes de terre", rarete = "soigne" },
    { id = "trois_tons", nom = "Trois tons américains", rarete = "rare" },
    { id = "neige_boue", nom = "Neige et boue", rarete = "distinction" },
}
B.Materiaux["m15:terre"] = { [3] = "models/lbdh_blindes/camos/us/terre_m15_m15_cgmc_1", [4] = "models/lbdh_blindes/camos/us/terre_m15_m15_cgmc_8", [7] = "models/lbdh_blindes/camos/us/terre_m15_m15_cgmc_10" }
B.Materiaux["m15:bandes"] = { [3] = "models/lbdh_blindes/camos/us/bandes_m15_m15_cgmc_1", [4] = "models/lbdh_blindes/camos/us/bandes_m15_m15_cgmc_8", [7] = "models/lbdh_blindes/camos/us/bandes_m15_m15_cgmc_10" }
B.Materiaux["m15:trois_tons"] = { [3] = "models/lbdh_blindes/camos/us/trois_tons_m15_m15_cgmc_1", [4] = "models/lbdh_blindes/camos/us/trois_tons_m15_m15_cgmc_8", [7] = "models/lbdh_blindes/camos/us/trois_tons_m15_m15_cgmc_10" }
B.Materiaux["m15:neige_boue"] = { [3] = "models/lbdh_blindes/camos/us/neige_boue_m15_m15_cgmc_1", [4] = "models/lbdh_blindes/camos/us/neige_boue_m15_m15_cgmc_8", [7] = "models/lbdh_blindes/camos/us/neige_boue_m15_m15_cgmc_10" }

B.Vehicules.cckw_bofors = { nom = "GMC CCKW Bofors", camp = "us", modele = "models/lbdh/vehicules/cckw_bofors_d.mdl" }
B.Camos.cckw_bofors = {

}

B.Vehicules.indian = { nom = "Indian 841", camp = "us", modele = "models/indian/codww2_indian.mdl" }
B.Camos.indian = {

}

-- index par modele, comme sh_blindes.lua le construit (inclus avant lui, mais au cas ou)
B.ParModele = B.ParModele or {}
for vid, v in pairs(B.Vehicules) do B.ParModele[string.lower(v.modele)] = vid end

