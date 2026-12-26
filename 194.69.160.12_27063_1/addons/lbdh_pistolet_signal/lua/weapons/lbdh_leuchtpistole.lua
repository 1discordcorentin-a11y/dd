-- oink.industries
-- lua source: addons/lbdh_pistolet_signal/lua/weapons/lbdh_leuchtpistole.lua
-- LBDH - Leuchtpistole 34 (allemands) : modèle d'Enlisted, voir lbdh_signal_base.lua.
AddCSLuaFile()

SWEP.Base = "lbdh_signal_base"
SWEP.PrintName = "Leuchtpistole 34"
SWEP.SubCategory = "Allemand"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Trivia = { Calibre = "26,7 mm", Mechanism = "Canon basculant, un coup", Origin = "Allemagne", Year = "1934" }
SWEP.WorldModel = "models/lbdh/signal/leuchtpistole34.mdl"
SWEP.Modele = "models/lbdh/signal/leuchtpistole34.mdl"
SWEP.VuePos, SWEP.VueAng = Vector(7.065, -2.4, -1.706), Angle(3.083, -10.979, 176.342)
SWEP.MainPos, SWEP.MainAng = Vector(4, -0.84, -1.8), Angle(1.6, 0.6, -176.4)

-- Rechargement visible (18/12) : modèle articulé (os « canon » et « cartouche »), même repère que
-- Modele, fabriqué par pistolet-signal\build_lp34_vue.py et servi par cet addon (resource.AddFile).
-- Roulis positif = bouche vers le bas : sens à confirmer en jeu.
SWEP.ModeleVue = "models/lbdh/signal/leuchtpistole34_vue.mdl"
SWEP.Charniere = { ouvert = Angle(0, 0, 40), sortie = Vector(0, 2.8, 0) }

-- Visée (18/12) : calculée hors jeu sur la pose idle01 du c_357 et VuePos/VueAng ci-dessus.
-- Ligne de visée = arête du dessus, du haut de la culasse à la bouche, mise dans l'axe de l'œil,
-- 0,1 u dessous ; haut de la culasse à 18,2 u de l'œil (hausse du .357 : 18,1 u).
-- Celle de la base (.357) laissait l'arête 0,14 u à droite et 0,25-0,30 u sous l'œil.
SWEP.IronSights = {
    Pos = Vector(-4.85, -2.86, 0.61),
    Ang = Angle(-0.2, 0.49, 0),
    Magnification = 1,
    ViewModelFOV = 56,
}

