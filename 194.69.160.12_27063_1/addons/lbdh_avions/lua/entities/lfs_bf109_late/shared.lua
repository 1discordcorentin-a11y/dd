-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/lfs_bf109_late/shared.lua
-- YOU CAN EDIT AND REUPLOAD THIS FILE. 
-- HOWEVER MAKE SURE TO RENAME THE FOLDER TO AVOID CONFLICTS

ENT.Type            = "anim"
DEFINE_BASECLASS( "lunasflightschool_basescript" )

ENT.PrintName = "BF-109 K-4"
ENT.Author = "Reich_Doctor"
ENT.Category = "[LFS] Reiktek Industries"

ENT.Spawnable		= true -- set to "true" to make it spawnable
ENT.AdminSpawnable	= true

ENT.MDL = "models/wt/planes/BF109/bf109_late.mdl" -- model forward direction must be facing to X+
--[[
ENT.GibModels = {
	"models/XQM/wingpiece2.mdl",
	"models/XQM/wingpiece2.mdl",
	"models/XQM/jetwing2medium.mdl",
	"models/XQM/jetwing2medium.mdl",
	"models/props_phx/misc/propeller3x_small.mdl",
	"models/props_c17/TrapPropeller_Engine.mdl",
	"models/props_junk/Shoe001a.mdl",
	"models/XQM/jetbody2fuselage.mdl",
	"models/XQM/jettailpiece1medium.mdl",
	"models/XQM/pistontype1huge.mdl",
}
]]

ENT.AITEAM = 1 -- 0 = FFA  1 = bad guys  2 = good guys

ENT.Mass = 3500 -- lower this value if you encounter spazz
ENT.Inertia = Vector(200000,200000,200000) -- you must increase this when you increase mass or it will spazz
ENT.Drag = -30 -- drag is a good air brake but it will make diving speed worse

--ENT.HideDriver = true -- hide the driver?
ENT.SeatPos = Vector(-12.766,0,52)
ENT.SeatAng = Angle(0,-90,0)

ENT.WheelMass = 400
ENT.WheelRadius = 12
ENT.WheelPos_L = Vector(42.5,-26.429,-2.97)
ENT.WheelPos_R =  Vector(42.5,26.429,-2.97)
ENT.WheelPos_C = Vector(-173.614,0,53.824)

ENT.IdleRPM = 600 -- idle rpm. this can be used to tweak the minimum flight speed
ENT.MaxRPM = 2650 -- rpm at 100% throttle
ENT.LimitRPM = 3325 -- max rpm when holding throttle key

ENT.RotorPos = Vector(170,0,75)
ENT.WingPos = Vector(80,0,0)
ENT.ElevatorPos = Vector(-152.7,0,108.15)
ENT.RudderPos = Vector(-184.56,0,104.15)

-- LBDH equilibrage (vs P-51H) : 3500 -> 3250, meme vitesse de pointe que le
-- Mustang. Le K-4 gardait sinon l'initiative permanente (engager et rompre a
-- volonte) en plus de son canon. Le Mustang garde une meilleure poussee
-- (1050 vs 950), donc une meilleure acceleration.
ENT.MaxVelocity = 3250 -- max theoretical velocity at 0 degree climb
ENT.MaxPerfVelocity = 2250 -- speed in which the plane will have its maximum turning potential

ENT.MaxThrust = 950 -- max power of rotor

ENT.MaxTurnPitch = 265 -- max turning force in pitch, lower this value if you encounter spazz
ENT.MaxTurnYaw = 270 -- max turning force in yaw, lower this value if you encounter spazz
ENT.MaxTurnRoll = 245 -- max turning force in roll, lower this value if you encounter spazz

ENT.MaxHealth = 850
--ENT.MaxShield = 200  -- uncomment this if you want to use deflector shields. Dont use excessive amounts because it regenerates.

--ENT.Stability = 0.7   -- if you uncomment this the plane will always be able to turn at maximum performance. This causes MaxPerfVelocity to get ignored
-- LBDH equilibrage (vs P-51H) : 0.95 -> 0.85, aligne sur le G-10. La stabilite
-- multiplie directement l'autorite aux commandes (tangage/lacet/roulis) dans
-- CalcFlight : 0.95 contre 0.80 donnait au K-4 +19 % de maniabilite. A 0.85 il
-- reste le plus maniable des deux (+6 %), le Mustang gardant son bien meilleur
-- taux de roulis (305 vs 245).
ENT.MaxStability = 0.85 -- lower this value if you encounter spazz. You can increase this up to 1 to aid turning performance at MaxPerfVelocity-speeds but be careful

--ENT.VerticalTakeoff = true -- move vertically with landing gear out? REQUIRES ENT.Stability
--ENT.MaxThrustVtol = 100 -- amount of vertical thrust

ENT.MaxPrimaryAmmo = 600   -- set to a positive number if you want to use weapons. set to -1 if you dont
-- LBDH equilibrage (vs P-51H) : canon MK 108 de 30 mm SUPPRIME (60 -> -1).
-- Ses obus etaient explosifs (calibre gred "wac_base_30mm" : 350 de degats,
-- Explodeable, rayon x10), soit 3500 DPS et un Mustang abattu en 3 obus, les
-- eclats punissant meme les quasi-touches. A -1 la base ne donne plus de
-- munition secondaire : HandleWeapons n'arme jamais Fire2, SecondaryAttack
-- n'est plus appelee et le HUD masque le compteur. Le K-4 combat desormais
-- uniquement a ses MG 131, dont les degats sont releves en compensation
-- (voir init.lua).
ENT.MaxSecondaryAmmo = -1 -- set to a positive number if you want to use weapons. set to -1 if you dont

ENT.HVARMDL = ""
ENT.HVAR = ""
ENT.ROCKETS = {}
ENT.ROCKETS[1] = Vector(-38.201,0.00,-30.982)

ENT.NextCannon			= 0
ENT.CannonPos			= {}
ENT.CannonPos[1]		= Vector(130.778,0.615,54.929)

