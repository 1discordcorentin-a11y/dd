-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/gedo_paupieres.lua
-- gedo_paupieres.lua : GÉNÉRÉ par outils\gedo_storm\gedo_paupieres.py (ne pas modifier à la main).
-- V5 : paupières (os paup_h_k / paup_b_k) et GLOBES (os globe_k) des 9 yeux du bandeau ; axes de l'œil dans le repère de l'os
-- du bandeau (face02) ; tailles en unités du modèle (échelle 1).
local G = ARK_FUINJUTSU.GEDO
G.OS_TETE = "face02"
G.PAUPIERES = {
    { k = 1, haut = "paup_h_1", bas = "paup_b_1", globe = "globe_1", up = Vector(0.99977, -0.02122, 0.00001), n = Vector(0.02122, 0.99977, -0.00025), h = 9.490, dh = 2.748, bombe = 3.168 },
    { k = 2, haut = "paup_h_2", bas = "paup_b_2", globe = "globe_2", up = Vector(0.99617, -0.04792, 0.07311), n = Vector(0.08741, 0.54609, -0.83316), h = 6.680, dh = 1.612, bombe = 2.230 },
    { k = 3, haut = "paup_h_3", bas = "paup_b_3", globe = "globe_3", up = Vector(0.97805, 0.09993, -0.18286), n = Vector(-0.20838, 0.46902, -0.85825), h = 5.399, dh = 3.106, bombe = 2.343 },
    { k = 4, haut = "paup_h_4", bas = "paup_b_4", globe = "globe_4", up = Vector(0.99753, -0.06001, 0.03653), n = Vector(0.07025, 0.85210, -0.51864), h = 5.409, dh = 1.530, bombe = 1.808 },
    { k = 5, haut = "paup_h_5", bas = "paup_b_5", globe = "globe_5", up = Vector(0.99910, 0.03659, -0.02154), n = Vector(-0.04246, 0.86095, -0.50692), h = 5.546, dh = 1.543, bombe = 1.913 },
    { k = 6, haut = "paup_h_6", bas = "paup_b_6", globe = "globe_6", up = Vector(0.99753, -0.06001, -0.03653), n = Vector(0.07025, 0.85210, 0.51864), h = 5.409, dh = 1.530, bombe = 1.808 },
    { k = 7, haut = "paup_h_7", bas = "paup_b_7", globe = "globe_7", up = Vector(0.99910, 0.03659, 0.02154), n = Vector(-0.04246, 0.86094, 0.50693), h = 5.546, dh = 1.543, bombe = 1.913 },
    { k = 8, haut = "paup_h_8", bas = "paup_b_8", globe = "globe_8", up = Vector(0.99617, -0.04791, -0.07311), n = Vector(0.08741, 0.54608, 0.83316), h = 6.680, dh = 1.612, bombe = 2.230 },
    { k = 9, haut = "paup_h_9", bas = "paup_b_9", globe = "globe_9", up = Vector(0.97805, 0.09993, 0.18286), n = Vector(-0.20839, 0.46902, 0.85825), h = 5.399, dh = 3.106, bombe = 2.343 },
}

