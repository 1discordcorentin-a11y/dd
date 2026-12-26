-- oink.industries
-- lua source: addons/limule_kits/lua/entities/limkits_armory/cl_armes.lua
-- Armes posees sur le ratelier (dun_gun_rack_vertical_01, origine au sol et au centre ; face A = +Y, face B = -Y).
-- Viewmodels ARC9 LBDH (pack 3729834669), sequence « menu » figee au cycle 0, ramenes a leur longueur reelle (s).
-- pos / ang : relatifs a l'origine du ratelier. bg : un chiffre par bodypart. cache : os reduits a zero.
-- Valeurs calculees au reperage du 07/11 (aucune penetration > 0,035 u), BAR et M1 Carbine refaites le 08/11 (crosse de la BAR
-- 0,25 u dans le bois du bac, invisible ; carabine sans contact parasite) : ne pas les retoucher a la main.
-- skin 0 partout (version neuve) : c'est celle des rendus montres au proprietaire (le skin 1 = version usee).
return {
    DE = {
        { nom = "Kar98k", mdl = "models/weapons/arc9_doi/c_kar98k.mdl", pos = Vector(-10.956, 4.513, 21.521), ang = Angle(-76.250, -90.047, 0.048), s = 0.8108, skin = 0, bg = "000000", cache = {"K98_Reload_Round", "K98_Round_Blank", "K98_Stripper_Clip_1", "K98_Stripper_Rounds"} }, -- face A, x -10.5, crosse dans le bac
        { nom = "MP 40", mdl = "models/weapons/arc9_doi/c_mp40.mdl", pos = Vector(-7.425, 3.131, 27.182), ang = Angle(-85.500, -89.970, -0.030), s = 0.8191, skin = 0, bg = "000", cache = {} }, -- face A, x -7.5, crosse sur la tablette
        { nom = "G43", mdl = "models/weapons/arc9_doi/c_g43.mdl", pos = Vector(4.508, 6.833, 17.263), ang = Angle(-75.250, -89.991, -0.010), s = 0.9416, skin = 0, bg = "00", cache = {} }, -- face A, x +4.5, crosse dans le bac
        { nom = "Kar98k", mdl = "models/weapons/arc9_doi/c_kar98k.mdl", pos = Vector(10.044, 4.513, 21.521), ang = Angle(-76.250, -90.047, 0.048), s = 0.8108, skin = 0, bg = "000000", cache = {"K98_Reload_Round", "K98_Round_Blank", "K98_Stripper_Clip_1", "K98_Stripper_Rounds"} }, -- face A, x +10.5, crosse dans le bac
        { nom = "Kar98k", mdl = "models/weapons/arc9_doi/c_kar98k.mdl", pos = Vector(-10.044, -4.513, 21.521), ang = Angle(-76.250, 89.953, 0.048), s = 0.8108, skin = 0, bg = "000000", cache = {"K98_Reload_Round", "K98_Round_Blank", "K98_Stripper_Clip_1", "K98_Stripper_Rounds"} }, -- face B, x -10.5, crosse dans le bac
        { nom = "StG 44", mdl = "models/weapons/arc9_doi/c_stg44.mdl", pos = Vector(-4.489, -1.507, 27.263), ang = Angle(-86.750, -89.959, -0.041), s = 0.8559, skin = 0, bg = "00", cache = {} }, -- face B, x -4.5, crosse sur la tablette
        { nom = "Kar98k", mdl = "models/weapons/arc9_doi/c_kar98k.mdl", pos = Vector(4.956, -4.513, 21.521), ang = Angle(-76.250, 89.953, 0.048), s = 0.8108, skin = 0, bg = "000000", cache = {"K98_Reload_Round", "K98_Round_Blank", "K98_Stripper_Clip_1", "K98_Stripper_Rounds"} }, -- face B, x +4.5, crosse dans le bac
        { nom = "G43", mdl = "models/weapons/arc9_doi/c_g43.mdl", pos = Vector(10.492, -6.833, 17.263), ang = Angle(-75.250, 90.009, -0.010), s = 0.9416, skin = 0, bg = "00", cache = {} }, -- face B, x +10.5, crosse dans le bac
    },
    US = {
        { nom = "M1 Garand", mdl = "models/weapons/arc9_doi/c_garand.mdl", pos = Vector(-10.238, 7.190, 18.358), ang = Angle(-74.750, -89.991, -0.009), s = 0.8842, skin = 0, bg = "00000", cache = {"Clip_GL", "Clip_GL_Round", "Clip", "Menu_Bullets"} }, -- face A, x -10.5, crosse dans le bac
        { nom = "Thompson M1A1", mdl = "models/weapons/arc9_doi/c_thompson_m1a1.mdl", pos = Vector(-7.498, 4.154, 27.659), ang = Angle(-82.500, -89.961, -0.040), s = 0.9281, skin = 0, bg = "000", cache = {} }, -- face A, x -7.5, crosse sur la tablette
        { nom = "BAR M1918", mdl = "models/weapons/arc9_doi/c_bar.mdl", pos = Vector(4.708, 6.700, 18.132), ang = Angle(-76.250, -89.990, -0.010), s = 0.9745, skin = 0, bg = "000", cache = {"Bipod_Main", "Bipod_L_N", "Bipod_R_N"} }, -- face A, x +4.5, crosse dans le bac, chargeur vers l'interieur (08/11 : avant, posee au sol devant)
        { nom = "M1 Garand", mdl = "models/weapons/arc9_doi/c_garand.mdl", pos = Vector(10.762, 7.190, 18.358), ang = Angle(-74.750, -89.991, -0.009), s = 0.8842, skin = 0, bg = "00000", cache = {"Clip_GL", "Clip_GL_Round", "Clip", "Menu_Bullets"} }, -- face A, x +10.5, crosse dans le bac
        { nom = "M1 Garand", mdl = "models/weapons/arc9_doi/c_garand.mdl", pos = Vector(-10.762, -7.190, 18.358), ang = Angle(-74.750, 90.009, -0.009), s = 0.8842, skin = 0, bg = "00000", cache = {"Clip_GL", "Clip_GL_Round", "Clip", "Menu_Bullets"} }, -- face B, x -10.5, crosse dans le bac
        { nom = "M1 Carbine", mdl = "models/weapons/arc9_doi/c_m1a1.mdl", pos = Vector(-1.471, -6.869, 28.932), ang = Angle(-73.250, 89.821, 0.187), s = 0.8581, skin = 0, bg = "0000", cache = {} }, -- face B, x -1.5, crosse sur la tablette, penchee vers l'interieur, canon dans l'encoche (08/11 : avant, appuyee sur la levre du rail)
        { nom = "Springfield M1903", mdl = "models/weapons/arc9_doi/c_springfield.mdl", pos = Vector(4.500, -8.365, 21.777), ang = Angle(-80.500, 89.998, 0.002), s = 0.8918, skin = 0, bg = "000000000", cache = {"Reload_Round", "Stripper_Clip", "Stripper_Rounds"} }, -- face B, x +4.5, crosse dans le bac
        { nom = "Springfield M1903", mdl = "models/weapons/arc9_doi/c_springfield.mdl", pos = Vector(10.500, -8.365, 21.777), ang = Angle(-80.500, 89.998, 0.002), s = 0.8918, skin = 0, bg = "000000000", cache = {"Reload_Round", "Stripper_Clip", "Stripper_Rounds"} }, -- face B, x +10.5, crosse dans le bac
    },
}

