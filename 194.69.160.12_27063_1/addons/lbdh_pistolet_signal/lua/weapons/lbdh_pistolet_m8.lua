-- oink.industries
-- lua source: addons/lbdh_pistolet_signal/lua/weapons/lbdh_pistolet_m8.lua
-- LBDH - Pistolet de signalisation AN-M8 (américains), voir lbdh_signal_base.lua.
AddCSLuaFile()

SWEP.Base = "lbdh_signal_base"
SWEP.PrintName = "Pistolet de signalisation M8"
SWEP.SubCategory = "Américain"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Trivia = { Calibre = "37 mm", Mechanism = "Canon basculant, un coup", Origin = "États-Unis" }
SWEP.WorldModel = "models/lbdh/signal/an_m8.mdl"
SWEP.Modele = "models/lbdh/signal/an_m8.mdl"
SWEP.VuePos, SWEP.VueAng = Vector(7.065, -2.4, -1.706), Angle(3.083, -10.979, 176.342)
SWEP.MainPos, SWEP.MainAng = Vector(4, -0.84, -1.8), Angle(1.6, 0.6, -176.4)

