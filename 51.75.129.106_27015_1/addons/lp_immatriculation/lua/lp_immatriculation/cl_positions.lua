-- oink.industries
-- lua source: addons/lp_immatriculation/lua/lp_immatriculation/cl_positions.lua
-- Repère local Glide. Les angles orientent la normale du support.
-- face(x, y, z, inclinaison, échelle). X positif = avant, négatif = arrière.
local function face(x, y, z, pitch, scale)
    return {
        id = x > 0 and "front_main" or "rear_main",
        position = Vector(x, y, z), angles = Angle(pitch, x > 0 and 0 or 180, 0), scale = scale
    }
end

local function moto(...)
    local f = face(...)
    f.moto = true
    return f
end

-- Les variantes de livrée partagent le même châssis.
LPImmat.Modeles = {
    ["models/audi/q7.mdl"] = { face(103.33, 0, 6.16, -9, 1), face(-99.21, 0, 15.5, -16, 1) },
    ["models/audi/r8spyder20.mdl"] = { face(108.43, 0, 19.14, -20, 1), face(-97, 0, 22.8, -6, 0.8) },
    ["models/audi/rs2.mdl"] = { face(94.88, 0, 1.91, -1, 1), face(-91.73, 0, 0.4, 6, 1) },
    ["models/audi/ttrs.mdl"] = { face(89.87, 0, -2.45, -5, 1), face(-84.83, 0, 12.2, -19, 1) },
    ["models/azok30/mercedes_classe_a_2019.mdl"] = { face(87.14, 0, 10.65, -2, 1), face(-111.38, 0, 27.1, -5, 1) },
    ["models/azok30/peugeot_308_2.mdl"] = { face(94.72, 0, 10.83, 5, 1), face(-86.86, 0, 28.1, -16, 1) },
    ["models/azok30/peugeot_508_gt_2019.mdl"] = { face(109.49, 0, 14.5, 5, 1.28), face(-120.7, 0, 16.79, -14, 1.2) },
    ["models/azok30/peugeot_expert_2017.mdl"] = { face(117.05, -1.19, 15.35, -1, 1.15), face(-98.85, 14.13, 26.4, 0, 1.08) },
    ["models/azok30/renault_clio_4.mdl"] = { face(100.06, 0, 8.1, 2, 1.14), face(-92.22, 0, 14, -15, 1) },
    ["models/azok30/renault_master_2017.mdl"] = { face(106.78, -0, 15.43, 0, 1.07), face(-134.32, 21.01, 30.25, 0, 1.07) },
    ["models/azok30/renault_megane_4_estate_gt.mdl"] = { face(116.19, 0, 18.4, -15, 1), face(-107.7, 0, 27.3, -14, 1) },
    ["models/azok30/renault_midlum_300_fsr.mdl"] = { face(167.2, 0, 29, -25, 1), face(-169.45, 0, 15.5, 0, 1) },
    ["models/azok30/renault_zoe.mdl"] = { face(92.23, 0, 7.5, 0, 1.04), face(-77.05, 0, 25.3, -15, 1) },
    ["models/bmw/507.mdl"] = { face(99.4, 0, -2.6, 0, 1), face(-98.82, 0, 1.4, 2, 1) },
    ["models/bmw/m330.mdl"] = { face(95.84, 0, 5.14, 0, 1), face(-89.92, 0, 12.14, -12, 1) },
    ["models/bmw/m4.mdl"] = { face(103.52, 0, 13.02, 0, 1), face(-97.4, 0, 28.8, -15, 1) },
    ["models/bmw/m510.mdl"] = { face(98.17, 0, 3.58, 0, 1), face(-104.56, 0, 16, -15, 1) },
    ["models/bmw/x5.mdl"] = { face(107.45, 0, 2.95, 0, 1), face(-104.05, 0, 24.7, -10, 0.94) },
    ["models/cardacane/bmw_1200rt.mdl"] = { moto(-45.65, 0, 25.5, -23, 0.62) },
    ["models/crsk_autos/mercedes-benz/g63_amg_2019.mdl"] = { face(118.87, 0, 26.52, 6, 1), face(-93.05, 0, 29, 0, 1) },
    ["models/crsk_autos/peugeot/205_t16_1984.mdl"] = { face(89.87, 0, 22.7, 4, 1), face(-94.71, 0, 17.7, 6, 1) },
    ["models/crsk_autos/peugeot/308gti_2011.mdl"] = { face(104.58, 0, 11, 1, 1.24), face(-107.63, 0, 16.4, -4, 1) },
    ["models/crsk_autos/peugeot/508_2011.mdl"] = { face(110.57, 0, 23.3, -3, 1), face(-112.93, 0, 17.4, 6, 1) },
    ["models/crsk_autos/toyota/landcruiser_200_2013_black.mdl"] = { face(130.35, 0, 33, 0, 0.83), face(-110.32, 0, 40, 3, 1) },
    ["models/dannio/ds7.mdl"] = { face(112.79, 0, 32.02, 10, 1), face(-114.21, 0, 43.5, -16, 1) },
    ["models/dannio/duster18.mdl"] = { face(108.34, 0, 25.45, 0, 1), face(-105.75, 0, 39, -10, 1) },
    ["models/dannio/lucifer/brinks.mdl"] = { face(109.57, 0, 22.5, -6, 1), face(-117.63, 0, 22, 0, 1) },
    ["models/dk_cars/rangerover/rover_evoq.mdl"] = { face(114.57, 0, 25.6, -2, 1), face(-101.08, 0, 49, -10, 1) },
    ["models/glide/2023xmax.mdl"] = { moto(-51.26, 0, 11.75, -24, 0.62) },
    -- Challenger SRT8 392 : bande peinte sous la calandre et logement arrière étroit.
    ["models/glide/exid/dodge_challenger_srt8_392.mdl"] = {
        face(108.59, 0, 1.55, 19, 1), face(-105.94, 0, 4, -7.4, 0.8)
    },
    ["models/glide/hondapcx.mdl"] = { moto(-40.34, 0, 10.75, -25, 0.62) },
    ["models/gta5/vehicles/bati801/chassis.mdl"] = { moto(-41.85, 0, 15.7, -36, 0.54) },
    ["models/gta5/vehicles/blazer/chassis.mdl"] = { face(-32.15, 0, 6.2, -8, 0.65) },
    ["models/gta5/vehicles/sanchez/chassis.mdl"] = { moto(-43.59, 0, 17, 0, 0.62) },
    ["models/gta5/vehicles/speedo/chassis.mdl"] = { face(111.79, 0, -13.75, 7, 1), face(-121.6, -15.7, 8.53, 0, 1) },
    ["models/gta5/vehicles/wolfsbane/chassis.mdl"] = { moto(-44.78, 0, 4, -3, 0.62) },
    ["models/jm_cars/audi/rs6/rs6.mdl"] = { face(118.08, 0, 25.52, 0, 1), face(-116.64, 0, 43, -13, 1) },
    ["models/lambo/lamaventador12.mdl"] = { face(112.11, 0, 12.14, 25, 1), face(-107.69, 0, 24.3, -13, 1) },
    ["models/lambo/lamreuvelto23.mdl"] = { face(116.91, 0, 12.66, 0, 1), face(-109.31, 0, 17.16, -18, 1) },
    ["models/lambo/lamurus18.mdl"] = { face(109.88, 0, 11.88, -1, 1), face(-101.46, 0, 29, -14, 1) },
    ["models/lonewolfie/merc_sprinter_swb.mdl"] = { face(134.94, -0.85, 18.15, 7, 1.08), face(-112.78, 18.03, 24.99, -4, 1.08) },
    ["models/lp_vehicules/peugeot_5008_2024.mdl"] = { face(108.31, 0.04, 28.5, -9, 1.31), face(-108.76, 0.04, 35.82, -7, 1.31) },
    ["models/lp_vehicules/skoda_octavia_2017_pn.mdl"] = { face(111.2, 0.01, 24.72, 1, 1.19), face(-120.33, -0.01, 41.9, -16, 1.19) },
    ["models/metrohd/vw_multivan.mdl"] = { face(114.37, 0, 23.31, 0, 1), face(-118.45, 0, 46, -24, 1) },
    ["models/metrohd/vw_passat_variant.mdl"] = { face(117.9, 0, 25.31, -2, 1), face(-113.02, 0, 35, -10, 1) },
    ["models/metrohd/vw_touran.mdl"] = { face(112.45, 0, 23.58, 0, 1), face(-106.15, 0, 38, -19, 1) },
    ["models/rytrak/ib_citelis.mdl"] = { face(256.72, 0, 30.5, 0, 1.25), face(-257.32, 3.8, 29.5, 15, 1.34) },
    ["models/rytrak/landgrimp.mdl"] = { face(104.25, 0, 14.28, 0, 1), face(-104.2, 0, 14.28, 0, 1) },
    ["models/rytrak/pariscity_epsa.mdl"] = { face(155.99, 0.37, 16.21, 0, 1.01), face(-157.44, -0.5, 16.85, 0, 1.01) },
    ["models/rytrak/renault_master_pompier_rytrak.mdl"] = { face(102.06, 0, 24.78, 0, 1), face(-130.7, 0, 24.78, 0, 1) },
    ["models/rytrak/renault_trafic.mdl"] = { face(123.03, 0, 19.62, 0, 1), face(-103.63, 19, 23.6, -1, 1.05) },
    ["models/rytrak/renaultmaster.mdl"] = { face(127.46, 0, 19, 5, 1), face(-129.93, 0, 18.5, 0, 1) },
    ["models/rytrak/rmaster2017_vsav.mdl"] = { face(105.81, -0.01, 10.97, 0, 1.14), face(-110.39, 19.19, 23.68, 0, 1.14) },
    ["models/rytrak/rytrak_ccf.mdl"] = { face(110.48, 0, 20.5, -12, 1), face(-112.35, 0, 54.5, 0, 1.15) },
    ["models/rytrak/rytrak_fptl.mdl"] = { face(138, 7.9, 8.6, 0, 1.12), face(-129.87, 19, 26, 0, 1) },
    ["models/ritzucars/2018_bmw_m2.mdl"] = { face(103.3, -4.75, 24, 0, 1), face(-109.17, -3.7, 40, -14, 0.85) },
    ["models/sentry/nismor35.mdl"] = { face(107.62, 0, 22.05, 1, 1), face(-103.85, 0, 27.8, -12, 1) },
    ["models/tdmcars/cad_escalade.mdl"] = { face(123.7, 0, 25.42, 0, 1), face(-124.3, 0, 44.5, -6, 1) },
    ["models/tdmcars/citroen_c1.mdl"] = { face(84.39, 0, 22.55, -7, 1), face(-80.61, 0, 18.3, 0, 1) },
    ["models/tdmcars/mer_e63.mdl"] = { face(116.77, 0, 16.16, 3, 1), face(-112.26, 0, 38.5, -18, 1) },
    ["models/tdmcars/skyline_r34.mdl"] = { face(109.05, 0, 24.5, -5, 1), face(-106.73, 0, 25.5, -8, 0.92) },
    ["models/tdmcars/vw_beetleconv.mdl"] = { face(104.45, 0, 19.75, 0, 1), face(-96.28, 0, 23.2, -20, 0.8) },
    ["models/tom/vehicules/titus.mdl"] = { face(150.37, 0, 41.5, 25, 1), face(-116.01, 0, 33.5, 0, 1) },
    ["models/w4nou/citroen_berlingo_2011.mdl"] = { face(102.39, 0.02, 20.17, -3, 1.14), face(-90.57, -0.03, 24.66, -4, 1.14) },
    ["models/w4nou/pvp_raid.mdl"] = { face(91.49, 0, 19.75, 12, 1), face(-107.57, 0, 22.5, 0, 1) },
    ["models/w4nou/renault_d14_flatbed.mdl"] = { face(171.66, 0.31, 19.79, 0, 1.4), face(-227.65, 22.39, 24.39, 0, 0.75) },
    ["models/w4nou/renault_master_2017.mdl"] = { face(115.07, 0.02, 19.33, -1, 1.26), face(-122.75, 20.04, 32.11, -7, 1.13) },
    ["models/w4nou/renault_master_2020.mdl"] = { face(113.91, 0.06, 19.34, 0, 1.39), face(-126.59, 20.48, 31.12, -10, 1.25) },
    ["models/w4nou/renault_trafic_2015.mdl"] = { face(120.35, -0.08, 20.56, 1, 1.25), face(-102.12, 18.34, 23.41, -4, 1.26) },
}
-- Sur le Speedo, le groupe 3 remplace le support avant.
LPImmat.Modeles["models/gta5/vehicles/speedo/chassis.mdl"][1].masquer = { 3, 1 }
-- Surcharges possibles par classe Glide, prioritaires sur le modèle.
LPImmat.Classes = {
    -- Le pare-buffle et le pare-chocs arrière du RAID dépassent du modèle civil.
    ["lp_gl_raid_toyota_land_cruiser"] = { face(130.35, 0, 32.6, 0, 0.8), face(-110.32, 0, 40, 3, 1) },
}

