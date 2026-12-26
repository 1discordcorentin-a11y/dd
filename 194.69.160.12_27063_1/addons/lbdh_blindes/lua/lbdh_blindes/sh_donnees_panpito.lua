-- oink.industries
-- lua source: addons/lbdh_blindes/lua/lbdh_blindes/sh_donnees_panpito.lua
--[[
    LBDH - Blindes : vehicules PANPITO, donnees GENEREES par Desktop/Claude code/vehicules-goh/camo_panpito.py
    (ne pas editer a la main). Pas de camouflage de caisse : peintures de saison du modele (gratuites), nom peint
    sur deux bandeaux trouves par lancer de rayons sur les flancs, logo du Pinceau.
]]

local B = LBDH_Blindes
B.Usine = B.Usine or {}
B.Plaques = B.Plaques or {}

B.Vehicules.panpito_blitz3_6 = { nom = "Opel Blitz 3,6", camp = "ger", modele = "models/panpito/vehicules/blitz3_6.mdl" }
B.Usine.panpito_blitz3_6 = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_blitz3_6 = {
    { os = "root", p = Vector(47.36, 31.12, 71.78), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-47.36, 31.12, 72.53), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_blitz3_6_art_ammo = { nom = "Opel Blitz 3,6 art ammo", camp = "ger", modele = "models/panpito/vehicules/blitz3_6_art_ammo.mdl" }
B.Usine.panpito_blitz3_6_art_ammo = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_blitz3_6_art_ammo = {
    { os = "root", p = Vector(46.64, 33.74, 62.31), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-48.22, 33.74, 60.81), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_blitz3_6_flak30 = { nom = "Opel Blitz 3,6 flak30", camp = "ger", modele = "models/panpito/vehicules/blitz3_6_flak30.mdl" }
B.Usine.panpito_blitz3_6_flak30 = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_blitz3_6_flak30 = {
    { os = "root", p = Vector(46.70, 33.14, 60.34), a = Angle(0.00, 90.00, 91.31), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-46.70, 33.14, 60.34), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_blitz3_6_fuel = { nom = "Opel Blitz 3,6 fuel", camp = "ger", modele = "models/panpito/vehicules/blitz3_6_fuel.mdl" }
B.Usine.panpito_blitz3_6_fuel = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_blitz3_6_fuel = {
    { os = "root", p = Vector(45.66, 4.65, 64.26), a = Angle(0.00, 90.00, 90.00), l = 44.6, h = 8.0 },
    { os = "root", p = Vector(-46.56, 4.65, 65.01), a = Angle(0.00, -90.00, 90.00), l = 44.6, h = 8.0 },
}
B.Vehicules.panpito_blitz3_6_radio = { nom = "Opel Blitz 3,6 radio", camp = "ger", modele = "models/panpito/vehicules/blitz3_6_radio.mdl" }
B.Usine.panpito_blitz3_6_radio = { { 1, "Hiver" } }
B.Plaques.panpito_blitz3_6_radio = {
    { os = "root", p = Vector(43.79, 63.25, 83.80), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.83, 13.00, 80.80), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_blitz3_6_sanitaire = { nom = "Opel Blitz sanitaire", camp = "ger", modele = "models/panpito/vehicules/blitz3_6_sanitaire.mdl" }
B.Usine.panpito_blitz3_6_sanitaire = { { 1, "Hiver" } }
B.Plaques.panpito_blitz3_6_sanitaire = {
    { os = "root", p = Vector(43.79, 57.01, 66.75), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.83, 20.26, 69.75), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_cckw = { nom = "Cckw", camp = "us", modele = "models/panpito/vehicules/cckw.mdl" }
B.Usine.panpito_cckw = { { 1, "Hiver" } }
B.Plaques.panpito_cckw = {
    { os = "root", p = Vector(51.28, 45.51, 76.35), a = Angle(0.00, 90.32, 88.48), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-51.07, 45.51, 76.35), a = Angle(0.00, -90.31, 88.48), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_cckw_art_ammo = { nom = "Cckw art ammo", camp = "us", modele = "models/panpito/vehicules/cckw_art_ammo.mdl" }
B.Usine.panpito_cckw_art_ammo = { { 1, "Hiver" } }
B.Plaques.panpito_cckw_art_ammo = {
    { os = "root", p = Vector(46.57, 0.22, 76.37), a = Angle(0.00, 90.00, 90.30), l = 35.1, h = 8.0 },
    { os = "root", p = Vector(-46.57, 0.22, 76.37), a = Angle(0.00, -90.00, 90.30), l = 35.1, h = 8.0 },
}
B.Vehicules.panpito_cckw_engineer = { nom = "Cckw engineer", camp = "us", modele = "models/panpito/vehicules/cckw_engineer.mdl" }
B.Usine.panpito_cckw_engineer = { { 1, "Hiver" } }
B.Plaques.panpito_cckw_engineer = {
    { os = "root", p = Vector(49.42, 33.57, 92.13), a = Angle(0.00, 91.40, 91.92), l = 39.1, h = 8.0 },
    { os = "root", p = Vector(-49.57, 33.57, 92.13), a = Angle(0.00, -91.41, 92.08), l = 39.1, h = 8.0 },
}
B.Vehicules.panpito_cckw_engineer_late = { nom = "Cckw engineer late", camp = "us", modele = "models/panpito/vehicules/cckw_engineer_late.mdl" }
B.Usine.panpito_cckw_engineer_late = { { 1, "Hiver" } }
B.Plaques.panpito_cckw_engineer_late = {
    { os = "root", p = Vector(48.71, 32.82, 95.50), a = Angle(0.00, 91.38, 83.68), l = 40.5, h = 4.5 },
    { os = "root", p = Vector(-48.81, 32.82, 95.50), a = Angle(0.00, -91.42, 83.53), l = 40.5, h = 4.5 },
}
B.Vehicules.panpito_cckw_fuel = { nom = "Cckw fuel", camp = "us", modele = "models/panpito/vehicules/cckw_fuel.mdl" }
B.Usine.panpito_cckw_fuel = { { 1, "Hiver" } }
B.Plaques.panpito_cckw_fuel = {
    { os = "root", p = Vector(48.38, 94.78, 62.30), a = Angle(0.00, 90.00, 90.00), l = 22.9, h = 5.7 },
    { os = "root", p = Vector(-48.52, 95.53, 62.30), a = Angle(0.00, -90.00, 89.10), l = 21.6, h = 5.3 },
}
B.Vehicules.panpito_cckw_redball = { nom = "Cckw redball", camp = "us", modele = "models/panpito/vehicules/cckw_redball.mdl" }
B.Usine.panpito_cckw_redball = { { 1, "Hiver" } }
B.Plaques.panpito_cckw_redball = {
    { os = "root", p = Vector(51.40, 41.68, 75.33), a = Angle(0.00, 90.19, 88.50), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-51.24, 41.68, 75.33), a = Angle(0.00, -90.18, 88.51), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_citroen_7_ger = { nom = "Citroen 7 ger", camp = "ger", modele = "models/panpito/vehicules/citroen_7_ger.mdl" }
B.Usine.panpito_citroen_7_ger = { { 1, "Hiver" } }
B.Plaques.panpito_citroen_7_ger = {
    { os = "root", p = Vector(32.00, 34.26, 52.34), a = Angle(0.00, 92.12, 86.77), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-32.00, 34.26, 52.34), a = Angle(0.00, -92.13, 86.76), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_ford_gpa = { nom = "Ford gpa", camp = "us", modele = "models/panpito/vehicules/ford_gpa.mdl" }
B.Usine.panpito_ford_gpa = { { 1, "Hiver" } }
B.Plaques.panpito_ford_gpa = {
    { os = "root", p = Vector(32.83, 30.08, 51.69), a = Angle(0.00, 89.23, 90.00), l = 45.0, h = 7.5 },
    { os = "root", p = Vector(-32.83, 30.08, 51.69), a = Angle(0.00, -89.23, 90.00), l = 45.0, h = 7.5 },
}
B.Vehicules.panpito_kettenkrad = { nom = "Kettenkrad", camp = "ger", modele = "models/panpito/vehicules/kettenkrad.mdl" }
B.Usine.panpito_kettenkrad = { { 1, "Hiver" } }
B.Plaques.panpito_kettenkrad = {
    { os = "root", p = Vector(25.16, -2.12, 33.90), a = Angle(0.00, 89.98, 89.63), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-25.81, 10.63, 33.90), a = Angle(0.00, -89.98, 89.63), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_kfz15 = { nom = "Kfz. 15", camp = "ger", modele = "models/panpito/vehicules/kfz15.mdl" }
B.Plaques.panpito_kfz15 = {
    { os = "root", p = Vector(41.30, 9.32, 43.36), a = Angle(0.00, 90.00, 96.02), l = 28.4, h = 4.5 },
    { os = "root", p = Vector(-41.29, 9.32, 43.36), a = Angle(0.00, -90.15, 95.71), l = 28.4, h = 4.5 },
}
B.Vehicules.panpito_kfz70 = { nom = "Kfz. 70", camp = "ger", modele = "models/panpito/vehicules/kfz70.mdl" }
B.Usine.panpito_kfz70 = { { 1, "Hiver" } }
B.Plaques.panpito_kfz70 = {
    { os = "root", p = Vector(42.16, 49.95, 56.87), a = Angle(0.00, 89.83, 78.87), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-41.97, 55.20, 56.87), a = Angle(0.00, -89.81, 79.95), l = 44.6, h = 8.0 },
}
B.Vehicules.panpito_kubelwagen = { nom = "Kubelwagen", camp = "ger", modele = "models/panpito/vehicules/kubelwagen.mdl" }
B.Usine.panpito_kubelwagen = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_kubelwagen = {
    { os = "root", p = Vector(26.82, 29.90, 40.79), a = Angle(0.00, 89.44, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-26.83, 29.90, 40.79), a = Angle(0.00, -89.44, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_kubelwagen_dak = { nom = "Kubelwagen dak", camp = "ger", modele = "models/panpito/vehicules/kubelwagen_dak.mdl" }
B.Usine.panpito_kubelwagen_dak = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_kubelwagen_dak = {
    { os = "root", p = Vector(26.82, 19.40, 42.00), a = Angle(0.00, 89.20, 90.00), l = 43.2, h = 8.0 },
    { os = "root", p = Vector(-26.83, 19.40, 42.00), a = Angle(0.00, -89.20, 90.00), l = 43.2, h = 8.0 },
}
B.Vehicules.panpito_kubelwagen_mg = { nom = "Kubelwagen mg", camp = "ger", modele = "models/panpito/vehicules/kubelwagen_mg.mdl" }
B.Usine.panpito_kubelwagen_mg = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_kubelwagen_mg = {
    { os = "root", p = Vector(26.82, 29.90, 41.62), a = Angle(0.00, 89.44, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-26.83, 29.90, 41.62), a = Angle(0.00, -89.44, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m13_mgmc = { nom = "M13 mgmc", camp = "us", modele = "models/panpito/vehicules/m13_mgmc.mdl" }
B.Usine.panpito_m13_mgmc = { { 1, "Hiver" } }
B.Plaques.panpito_m13_mgmc = {
    { os = "root", p = Vector(45.66, 52.32, 69.43), a = Angle(0.00, 90.00, 80.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-45.65, 52.32, 69.43), a = Angle(0.00, -90.00, 80.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m15a1_cgmc = { nom = "M15A1 cgmc", camp = "us", modele = "models/panpito/vehicules/m15a1_cgmc.mdl" }
B.Usine.panpito_m15a1_cgmc = { { 1, "Hiver" } }
B.Plaques.panpito_m15a1_cgmc = {
    { os = "root", p = Vector(45.58, 77.65, 59.47), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-45.58, 77.65, 57.97), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m16_mgmc = { nom = "M16 mgmc", camp = "us", modele = "models/panpito/vehicules/m16_mgmc.mdl" }
B.Usine.panpito_m16_mgmc = { { 1, "Hiver" } }
B.Plaques.panpito_m16_mgmc = {
    { os = "root", p = Vector(45.66, 52.32, 69.43), a = Angle(0.00, 90.00, 80.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-45.65, 52.32, 69.43), a = Angle(0.00, -90.00, 80.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m20 = { nom = "M20", camp = "us", modele = "models/panpito/vehicules/m20.mdl" }
B.Usine.panpito_m20 = { { 1, "Hiver" } }
B.Plaques.panpito_m20 = {
    { os = "root", p = Vector(49.55, 14.13, 62.18), a = Angle(0.00, 89.90, 75.38), l = 45.0, h = 7.5 },
    { os = "root", p = Vector(-49.52, 14.13, 62.18), a = Angle(0.00, -89.90, 75.38), l = 45.0, h = 7.5 },
}
B.Vehicules.panpito_m21_mortar_carrier = { nom = "M21 mortar carrier", camp = "us", modele = "models/panpito/vehicules/m21_mortar_carrier.mdl" }
B.Usine.panpito_m21_mortar_carrier = { { 1, "Hiver" } }
B.Plaques.panpito_m21_mortar_carrier = {
    { os = "root", p = Vector(43.93, 54.60, 79.87), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 7.5 },
    { os = "root", p = Vector(-43.93, 54.60, 79.87), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 7.5 },
}
B.Vehicules.panpito_m2_halftrack = { nom = "M2 halftrack", camp = "us", modele = "models/panpito/vehicules/m2_halftrack.mdl" }
B.Usine.panpito_m2_halftrack = { { 1, "Hiver" } }
B.Vehicules.panpito_m3_ambulance = { nom = "M3 half-track ambulance", camp = "us", modele = "models/panpito/vehicules/m3_ambulance.mdl" }
B.Usine.panpito_m3_ambulance = { { 1, "Hiver" } }
B.Plaques.panpito_m3_ambulance = {
    { os = "root", p = Vector(43.93, 47.23, 57.12), a = Angle(0.00, 89.42, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 47.98, 57.12), a = Angle(0.00, -89.61, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m3_gmc = { nom = "M3 gmc", camp = "us", modele = "models/panpito/vehicules/m3_gmc.mdl" }
B.Usine.panpito_m3_gmc = { { 1, "Hiver" } }
B.Plaques.panpito_m3_gmc = {
    { os = "root", p = Vector(43.93, 48.89, 77.48), a = Angle(0.00, 89.80, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 48.89, 77.48), a = Angle(0.00, -89.80, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m3_halftrack = { nom = "M3 halftrack", camp = "us", modele = "models/panpito/vehicules/m3_halftrack.mdl" }
B.Usine.panpito_m3_halftrack = { { 1, "Hiver" } }
B.Plaques.panpito_m3_halftrack = {
    { os = "root", p = Vector(43.93, 46.40, 57.15), a = Angle(0.00, 89.41, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 47.15, 57.15), a = Angle(0.00, -89.60, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m3a1_commander = { nom = "M3A1 commander", camp = "us", modele = "models/panpito/vehicules/m3a1_commander.mdl" }
B.Usine.panpito_m3a1_commander = { { 1, "Hiver" } }
B.Plaques.panpito_m3a1_commander = {
    { os = "root", p = Vector(43.18, 57.58, 66.68), a = Angle(0.00, 89.02, 90.04), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.32, 57.58, 66.68), a = Angle(0.00, -89.02, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m3a1_gmc = { nom = "M3A1 gmc", camp = "us", modele = "models/panpito/vehicules/m3a1_gmc.mdl" }
B.Usine.panpito_m3a1_gmc = { { 1, "Hiver" } }
B.Plaques.panpito_m3a1_gmc = {
    { os = "root", p = Vector(43.93, 48.89, 77.48), a = Angle(0.00, 89.80, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 48.89, 77.48), a = Angle(0.00, -89.80, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m3a1_halftrack = { nom = "M3A1 halftrack", camp = "us", modele = "models/panpito/vehicules/m3a1_halftrack.mdl" }
B.Usine.panpito_m3a1_halftrack = { { 1, "Hiver" } }
B.Plaques.panpito_m3a1_halftrack = {
    { os = "root", p = Vector(43.93, 26.90, 62.80), a = Angle(0.00, 89.04, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 27.65, 62.80), a = Angle(0.00, -89.34, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m3a1_scout = { nom = "M3A1 scout", camp = "us", modele = "models/panpito/vehicules/m3a1_scout.mdl" }
B.Usine.panpito_m3a1_scout = { { 1, "Hiver" } }
B.Plaques.panpito_m3a1_scout = {
    { os = "root", p = Vector(43.18, 59.08, 56.99), a = Angle(0.00, 89.39, 90.08), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.32, 59.08, 57.74), a = Angle(0.00, -89.40, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m3a1_transport = { nom = "M3A1 transport", camp = "us", modele = "models/panpito/vehicules/m3a1_transport.mdl" }
B.Usine.panpito_m3a1_transport = { { 1, "Hiver" } }
B.Plaques.panpito_m3a1_transport = {
    { os = "root", p = Vector(43.18, 56.40, 57.34), a = Angle(0.00, 89.76, 90.09), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.32, 56.40, 57.34), a = Angle(0.00, -89.77, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m4a1_mortar_carrier = { nom = "M4A1 mortar carrier", camp = "us", modele = "models/panpito/vehicules/m4a1_mortar_carrier.mdl" }
B.Usine.panpito_m4a1_mortar_carrier = { { 1, "Hiver" } }
B.Plaques.panpito_m4a1_mortar_carrier = {
    { os = "root", p = Vector(43.93, 69.62, 74.26), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 69.62, 74.26), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m5_hst = { nom = "M5 hst", camp = "us", modele = "models/panpito/vehicules/m5_hst.mdl" }
B.Usine.panpito_m5_hst = { { 1, "Hiver" } }
B.Plaques.panpito_m5_hst = {
    { os = "root", p = Vector(54.33, -29.62, 70.74), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-54.33, -29.62, 70.74), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_m6_gmc = { nom = "M6 gmc", camp = "us", modele = "models/panpito/vehicules/m6_gmc.mdl" }
B.Usine.panpito_m6_gmc = { { 1, "Hiver" } }
B.Plaques.panpito_m6_gmc = {
    { os = "root", p = Vector(43.98, 56.60, 48.94), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 6.0 },
    { os = "root", p = Vector(-43.98, 56.60, 49.69), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 4.5 },
}
B.Vehicules.panpito_m8_greyhound = { nom = "M8 greyhound", camp = "us", modele = "models/panpito/vehicules/m8_greyhound.mdl" }
B.Usine.panpito_m8_greyhound = { { 1, "Hiver" } }
B.Plaques.panpito_m8_greyhound = {
    { os = "root", p = Vector(52.08, 14.37, 60.68), a = Angle(0.00, 89.92, 75.42), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-47.05, 14.37, 60.68), a = Angle(0.00, -89.92, 75.42), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_opel_maultier = { nom = "Opel maultier", camp = "ger", modele = "models/panpito/vehicules/opel_maultier.mdl" }
B.Usine.panpito_opel_maultier = { { 1, "Hiver" } }
B.Plaques.panpito_opel_maultier = {
    { os = "root", p = Vector(47.07, 28.13, 55.46), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-47.07, 28.13, 55.46), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_panzerwerfer42 = { nom = "Panzerwerfer42", camp = "ger", modele = "models/panpito/vehicules/panzerwerfer42.mdl" }
B.Usine.panpito_panzerwerfer42 = { { 1, "Hiver" } }
B.Plaques.panpito_panzerwerfer42 = {
    { os = "root", p = Vector(47.10, 24.17, 60.81), a = Angle(0.00, 89.89, 55.65), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-47.10, 24.17, 60.81), a = Angle(0.00, -89.78, 56.31), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_schwimmwagen = { nom = "Schwimmwagen", camp = "ger", modele = "models/panpito/vehicules/schwimmwagen.mdl" }
B.Usine.panpito_schwimmwagen = { { 1, "Hiver" } }
B.Plaques.panpito_schwimmwagen = {
    { os = "root", p = Vector(28.54, -3.32, 24.40), a = Angle(0.00, 89.58, 92.94), l = 41.9, h = 4.5 },
    { os = "root", p = Vector(-28.58, -2.57, 31.90), a = Angle(0.00, -90.19, 90.46), l = 45.0, h = 4.5 },
}
B.Vehicules.panpito_sdkfz10 = { nom = "Sd.Kfz. 10", camp = "ger", modele = "models/panpito/vehicules/sdkfz10.mdl" }
B.Usine.panpito_sdkfz10 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz10 = {
    { os = "root", p = Vector(30.09, 7.57, 37.61), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-30.08, 7.57, 37.61), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz10_4 = { nom = "Sd.Kfz. 10 4", camp = "ger", modele = "models/panpito/vehicules/sdkfz10_4.mdl" }
B.Usine.panpito_sdkfz10_4 = { { 1, "Désert" }, { 2, "Hiver" } }
B.Vehicules.panpito_sdkfz10_pak38 = { nom = "Sd.Kfz. 10 pak38", camp = "ger", modele = "models/panpito/vehicules/sdkfz10_pak38.mdl" }
B.Usine.panpito_sdkfz10_pak38 = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_sdkfz10_pak38 = {
    { os = "root", p = Vector(30.09, 7.57, 37.33), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-30.08, 7.57, 37.33), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz222a = { nom = "Sd.Kfz. 222a", camp = "ger", modele = "models/panpito/vehicules/sdkfz222a.mdl" }
B.Usine.panpito_sdkfz222a = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz222a = {
    { os = "root", p = Vector(40.46, 11.45, 62.31), a = Angle(0.00, 90.00, 57.62), l = 35.1, h = 8.0 },
    { os = "root", p = Vector(-40.46, 11.45, 62.31), a = Angle(0.00, -90.00, 57.62), l = 35.1, h = 8.0 },
}
B.Vehicules.panpito_sdkfz231 = { nom = "Sd.Kfz. 231", camp = "ger", modele = "models/panpito/vehicules/sdkfz231.mdl" }
B.Usine.panpito_sdkfz231 = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_sdkfz231 = {
    { os = "root", p = Vector(47.59, -58.39, 44.41), a = Angle(0.00, 90.27, 89.83), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-47.58, -58.39, 44.41), a = Angle(0.00, -90.27, 89.83), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz250a_1 = { nom = "Sd.Kfz. 250a 1", camp = "ger", modele = "models/panpito/vehicules/sdkfz250a_1.mdl" }
B.Usine.panpito_sdkfz250a_1 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz250a_1 = {
    { os = "root", p = Vector(38.01, 47.21, 64.88), a = Angle(0.00, 94.38, 57.30), l = 20.2, h = 5.0 },
    { os = "root", p = Vector(-38.00, 47.96, 64.88), a = Angle(0.00, -94.14, 57.32), l = 24.3, h = 6.0 },
}
B.Vehicules.panpito_sdkfz250a_3 = { nom = "Sd.Kfz. 250a 3", camp = "ger", modele = "models/panpito/vehicules/sdkfz250a_3.mdl" }
B.Usine.panpito_sdkfz250a_3 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz250a_3 = {
    { os = "root", p = Vector(41.03, 46.46, 62.43), a = Angle(0.00, 93.96, 57.28), l = 18.9, h = 4.7 },
    { os = "root", p = Vector(-38.13, 47.21, 64.68), a = Angle(0.00, -94.38, 57.30), l = 20.2, h = 5.0 },
}
B.Vehicules.panpito_sdkfz250a_9 = { nom = "Sd.Kfz. 250a 9", camp = "ger", modele = "models/panpito/vehicules/sdkfz250a_9.mdl" }
B.Usine.panpito_sdkfz250a_9 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz250a_9 = {
    { os = "root", p = Vector(32.43, 41.96, 69.16), a = Angle(0.00, 90.00, 56.34), l = 27.0, h = 6.7 },
    { os = "root", p = Vector(-32.44, 41.96, 69.16), a = Angle(0.00, -90.00, 56.34), l = 27.0, h = 6.7 },
}
B.Vehicules.panpito_sdkfz251b = { nom = "Sd.Kfz. 251b", camp = "ger", modele = "models/panpito/vehicules/sdkfz251b.mdl" }
B.Usine.panpito_sdkfz251b = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz251b = {
    { os = "root", p = Vector(36.41, 26.65, 73.05), a = Angle(0.00, 90.02, 56.77), l = 45.0, h = 4.5 },
    { os = "root", p = Vector(-36.41, 43.90, 73.05), a = Angle(0.00, -90.02, 56.80), l = 45.0, h = 4.5 },
}
B.Vehicules.panpito_sdkfz251c = { nom = "Sd.Kfz. 251c", camp = "ger", modele = "models/panpito/vehicules/sdkfz251c.mdl" }
B.Usine.panpito_sdkfz251c = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_sdkfz251c = {
    { os = "root", p = Vector(37.89, 20.28, 62.59), a = Angle(0.00, 90.09, 54.71), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-36.76, 65.28, 64.09), a = Angle(0.00, -90.09, 54.71), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz251c_2 = { nom = "Sd.Kfz. 251c 2", camp = "ger", modele = "models/panpito/vehicules/sdkfz251c_2.mdl" }
B.Usine.panpito_sdkfz251c_2 = { { 1, "Désert" }, { 2, "Hiver" } }
B.Plaques.panpito_sdkfz251c_2 = {
    { os = "root", p = Vector(34.71, 21.29, 70.09), a = Angle(0.00, 90.09, 54.71), l = 45.0, h = 4.5 },
    { os = "root", p = Vector(-33.63, 48.29, 68.59), a = Angle(0.00, -90.09, 54.71), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz251d_1 = { nom = "Sd.Kfz. 251d 1", camp = "ger", modele = "models/panpito/vehicules/sdkfz251d_1.mdl" }
B.Usine.panpito_sdkfz251d_1 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz251d_1 = {
    { os = "root", p = Vector(38.66, 39.55, 61.61), a = Angle(0.00, 90.00, 54.58), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-34.39, 16.30, 67.61), a = Angle(0.00, -90.00, 54.62), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz251d_16 = { nom = "Sd.Kfz. 251d 16", camp = "ger", modele = "models/panpito/vehicules/sdkfz251d_16.mdl" }
B.Usine.panpito_sdkfz251d_16 = { { 1, "Hiver" } }
B.Vehicules.panpito_sdkfz251d_17 = { nom = "Sd.Kfz. 251d 17", camp = "ger", modele = "models/panpito/vehicules/sdkfz251d_17.mdl" }
B.Usine.panpito_sdkfz251d_17 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz251d_17 = {
    { os = "root", p = Vector(33.33, 8.87, 69.11), a = Angle(0.00, 90.00, 54.62), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-34.39, 16.37, 67.61), a = Angle(0.00, -90.00, 54.62), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz251d_1_stuka = { nom = "Sd.Kfz. 251d 1 stuka", camp = "ger", modele = "models/panpito/vehicules/sdkfz251d_1_stuka.mdl" }
B.Usine.panpito_sdkfz251d_1_stuka = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz251d_1_stuka = {
    { os = "root", p = Vector(48.81, 101.44, 48.11), a = Angle(0.00, 90.00, 90.00), l = 22.9, h = 4.5 },
    { os = "root", p = Vector(-48.81, 101.44, 48.11), a = Angle(0.00, -90.00, 90.00), l = 22.9, h = 4.5 },
}
B.Vehicules.panpito_sdkfz251d_21 = { nom = "Sd.Kfz. 251d 21", camp = "ger", modele = "models/panpito/vehicules/sdkfz251d_21.mdl" }
B.Usine.panpito_sdkfz251d_21 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz251d_21 = {
    { os = "root", p = Vector(33.33, 42.62, 69.11), a = Angle(0.00, 90.00, 54.62), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-33.33, 56.87, 69.11), a = Angle(0.00, -90.00, 54.62), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz251d_22 = { nom = "Sd.Kfz. 251d 22", camp = "ger", modele = "models/panpito/vehicules/sdkfz251d_22.mdl" }
B.Usine.panpito_sdkfz251d_22 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz251d_22 = {
    { os = "root", p = Vector(33.33, 41.80, 69.11), a = Angle(0.00, 90.00, 54.62), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-33.33, 56.05, 69.11), a = Angle(0.00, -90.00, 54.62), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz6_2 = { nom = "Sd.Kfz. 6 2", camp = "ger", modele = "models/panpito/vehicules/sdkfz6_2.mdl" }
B.Usine.panpito_sdkfz6_2 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz6_2 = {
    { os = "root", p = Vector(53.07, 91.70, 72.20), a = Angle(0.00, 90.00, 90.04), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-53.10, 54.95, 72.95), a = Angle(0.00, -90.00, 90.16), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz6_cargo = { nom = "Sd.Kfz. 6 cargo", camp = "ger", modele = "models/panpito/vehicules/sdkfz6_cargo.mdl" }
B.Usine.panpito_sdkfz6_cargo = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz6_cargo = {
    { os = "root", p = Vector(53.07, 22.39, 71.21), a = Angle(0.00, 90.00, 89.88), l = 44.6, h = 6.0 },
    { os = "root", p = Vector(-53.10, 53.14, 73.46), a = Angle(0.00, -90.00, 90.12), l = 43.2, h = 8.0 },
}
B.Vehicules.panpito_sdkfz7 = { nom = "Sd.Kfz. 7", camp = "ger", modele = "models/panpito/vehicules/sdkfz7.mdl" }
B.Usine.panpito_sdkfz7 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz7 = {
    { os = "root", p = Vector(47.28, 87.51, 53.63), a = Angle(0.00, 89.92, 91.32), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-47.28, 87.51, 53.63), a = Angle(0.00, -89.92, 91.32), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_sdkfz8_flak18 = { nom = "Sd.Kfz. 8 flak18", camp = "ger", modele = "models/panpito/vehicules/sdkfz8_flak18.mdl" }
B.Usine.panpito_sdkfz8_flak18 = { { 1, "Hiver" } }
B.Plaques.panpito_sdkfz8_flak18 = {
    { os = "root", p = Vector(47.87, -9.16, 75.94), a = Angle(0.00, 87.70, 89.73), l = 31.1, h = 7.7 },
    { os = "root", p = Vector(-47.84, -9.91, 75.94), a = Angle(0.00, -87.41, 90.00), l = 32.4, h = 8.0 },
}
B.Vehicules.panpito_t19_hmc = { nom = "T19 hmc", camp = "us", modele = "models/panpito/vehicules/t19_hmc.mdl" }
B.Usine.panpito_t19_hmc = { { 1, "Hiver" } }
B.Plaques.panpito_t19_hmc = {
    { os = "root", p = Vector(43.93, 56.85, 66.98), a = Angle(0.00, 89.83, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 56.85, 66.98), a = Angle(0.00, -89.83, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_wc51 = { nom = "Wc51", camp = "us", modele = "models/panpito/vehicules/wc51.mdl" }
B.Usine.panpito_wc51 = { { 1, "Hiver" } }
B.Plaques.panpito_wc51 = {
    { os = "root", p = Vector(43.70, 49.48, 47.99), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.70, 49.48, 47.99), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_wc52_50cal = { nom = "Wc52 50cal", camp = "us", modele = "models/panpito/vehicules/wc52_50cal.mdl" }
B.Usine.panpito_wc52_50cal = { { 1, "Hiver" } }
B.Plaques.panpito_wc52_50cal = {
    { os = "root", p = Vector(43.70, 49.01, 48.24), a = Angle(0.00, 90.00, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.70, 49.01, 48.24), a = Angle(0.00, -90.00, 90.00), l = 45.0, h = 8.0 },
}
B.Vehicules.panpito_willys_mb = { nom = "Willys mb", camp = "us", modele = "models/panpito/vehicules/willys_mb.mdl" }
B.Usine.panpito_willys_mb = { { 1, "Hiver" } }
B.Plaques.panpito_willys_mb = {
    { os = "root", p = Vector(31.27, 28.22, 40.17), a = Angle(0.00, 90.00, 90.00), l = 27.0, h = 4.5 },
    { os = "root", p = Vector(-31.27, 28.22, 40.17), a = Angle(0.00, -90.00, 90.00), l = 27.0, h = 4.5 },
}
B.Vehicules.panpito_willys_mb_30cal = { nom = "Willys mb 30cal", camp = "us", modele = "models/panpito/vehicules/willys_mb_30cal.mdl" }
B.Usine.panpito_willys_mb_30cal = { { 1, "Hiver" } }
B.Plaques.panpito_willys_mb_30cal = {
    { os = "root", p = Vector(31.56, 28.97, 40.67), a = Angle(0.00, 90.00, 90.00), l = 25.7, h = 4.5 },
    { os = "root", p = Vector(-31.56, 28.97, 40.67), a = Angle(0.00, -90.00, 90.00), l = 25.7, h = 4.5 },
}
B.Vehicules.panpito_willys_mb_50cal = { nom = "Willys mb 50cal", camp = "us", modele = "models/panpito/vehicules/willys_mb_50cal.mdl" }
B.Usine.panpito_willys_mb_50cal = { { 1, "Hiver" } }
B.Plaques.panpito_willys_mb_50cal = {
    { os = "root", p = Vector(31.56, 28.22, 40.23), a = Angle(0.00, 90.00, 90.00), l = 27.0, h = 4.5 },
    { os = "root", p = Vector(-31.56, 28.22, 40.23), a = Angle(0.00, -90.00, 90.00), l = 27.0, h = 4.5 },
}
B.Vehicules.panpito_willys_mb_sanitaire = { nom = "Jeep Willys sanitaire", camp = "us", modele = "models/panpito/vehicules/willys_mb_sanitaire.mdl" }
B.Usine.panpito_willys_mb_sanitaire = { { 1, "Hiver" } }
B.Plaques.panpito_m2_halftrack = {
    { os = "root", p = Vector(43.93, 44.78, 55.09), a = Angle(0.00, 89.58, 90.00), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-43.93, 44.78, 55.09), a = Angle(0.00, -89.58, 90.00), l = 45.0, h = 8.0 },
}
B.Plaques.panpito_sdkfz10_4 = {
    { os = "root", p = Vector(41.62, 10.94, 18.26), a = Angle(0.00, 90.00, 94.81), l = 18.9, h = 4.5 },
    { os = "root", p = Vector(-41.80, 10.94, 18.26), a = Angle(0.00, -90.00, 94.81), l = 18.9, h = 4.5 },
}
B.Plaques.panpito_sdkfz251d_16 = {
    { os = "root", p = Vector(41.19, 28.37, 58.05), a = Angle(0.00, 90.00, 54.58), l = 45.0, h = 8.0 },
    { os = "root", p = Vector(-41.19, 28.37, 58.05), a = Angle(0.00, -90.00, 54.58), l = 45.0, h = 8.0 },
}
B.Plaques.panpito_willys_mb_sanitaire = {
    { os = "root", p = Vector(31.56, 29.19, 41.40), a = Angle(0.00, 90.00, 90.00), l = 24.3, h = 4.5 },
    { os = "root", p = Vector(-31.56, 29.19, 41.40), a = Angle(0.00, -90.00, 90.00), l = 24.3, h = 4.5 },
}

B.ParModele = B.ParModele or {}
for vid, v in pairs(B.Vehicules) do B.ParModele[string.lower(v.modele)] = vid end

