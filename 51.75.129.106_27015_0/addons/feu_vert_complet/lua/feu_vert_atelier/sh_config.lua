-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/sh_config.lua
FVA = FVA or {}

FVA.Config = {
    Metiers = nil,
    DistanceAction = 160,

    Ciseaux = { Vitesse = 9, Hauteur = 66 },
    Pont2 = { Vitesse = 8, Hauteur = 72, DureeBras = 2.5, DureeCentrage = 1.5 },
    Cric = { Vitesse = 0.9, AngleMax = 6 },
    Banc = { Trainee = 0.00001, Plateau = 2.5 },
    Lampe = { Portee = 700, Luminosite = 3, Angle = 75, Couleur = Color( 255, 250, 240 ) },
    Peinture = { Portee = 110, Tuyau = 380, Vitesse = 0.12 },
    Servante = {
        Places = 12,
        Interdites = {
            weapon_physgun = true, weapon_physcannon = true, gmod_tool = true, gmod_camera = true,
            keys = true, pocket = true, weapon_keypadchecker = true, weaponchecker = true,
            fva_pistolet = true,
        },
    },

    CompresseurGTA = "models/mark2580/gtav/mp_apa_hi_garage/garage_stuff/compressor_02.mdl",

    Palette = {
        Color( 245, 245, 245 ), Color( 20, 20, 22 ), Color( 128, 130, 134 ), Color( 190, 192, 196 ),
        Color( 176, 18, 20 ), Color( 230, 90, 20 ), Color( 240, 200, 30 ), Color( 0, 150, 70 ),
        Color( 20, 90, 60 ), Color( 20, 60, 160 ), Color( 70, 150, 220 ), Color( 100, 40, 140 ),
        Color( 120, 70, 40 ), Color( 200, 170, 120 ), Color( 230, 120, 170 ), Color( 60, 200, 200 ),
    },
}

