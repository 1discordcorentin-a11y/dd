-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/lfs_p51_h15_na_bombs/shared.lua
-- YOU CAN EDIT AND REUPLOAD THIS FILE. 
-- HOWEVER MAKE SURE TO RENAME THE FOLDER TO AVOID CONFLICTS

ENT.Type            = "anim"
DEFINE_BASECLASS( "lunasflightschool_basescript" )

ENT.PrintName = "P-51 H15-NA (Bombs)"
ENT.Author = "Reich_Doctor"
ENT.Category = "[LFS] Reiktek Industries"

ENT.Spawnable		= true -- set to "true" to make it spawnable
ENT.AdminSpawnable	= true

ENT.MDL = "models/wt/planes/p51_h5_na/p51_h5_na.mdl" -- model forward direction must be facing to X+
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

ENT.AITEAM = 2 -- 0 = FFA  1 = bad guys  2 = good guys

ENT.Mass = 3000 -- lower this value if you encounter spazz
ENT.Inertia = Vector(200000,200000,200000) -- you must increase this when you increase mass or it will spazz
ENT.Drag = -35 -- drag is a good air brake but it will make diving speed worse

--ENT.HideDriver = true -- hide the driver?
ENT.SeatPos = Vector(0.778,0,-32.227)
ENT.SeatAng = Angle(0,-90,0)

ENT.WheelMass = 400
ENT.WheelRadius = 12
ENT.WheelPos_L = Vector(38.148,62.77,-101.647)
ENT.WheelPos_R =  Vector(38.148,-62.77,-101.647)
ENT.WheelPos_C = Vector(-161.814,0,-56.191)

ENT.IdleRPM = 600 -- idle rpm. this can be used to tweak the minimum flight speed
ENT.MaxRPM = 2500 -- rpm at 100% throttle
ENT.LimitRPM = 3100 -- max rpm when holding throttle key

ENT.RotorPos = Vector(150.887,0,-30.774) -- make sure you set these correctly or your plane will act wierd.
ENT.WingPos = Vector(58.1,0,-53.753) -- make sure you set these correctly or your plane will act wierd. Excessive values can cause spazz.
ENT.ElevatorPos = Vector(-150,0,-19.856) -- make sure you set these correctly or your plane will act wierd. Excessive values can cause spazz.
ENT.RudderPos = Vector(-164.443,0,-5) -- make sure you set these correctly or your plane will act wierd. Excessive values can cause spazz.

ENT.MaxVelocity = 2850 -- max theoretical velocity at 0 degree climb
ENT.MaxPerfVelocity = 2250 -- speed in which the plane will have its maximum turning potential

ENT.MaxThrust = 1050 -- max power of rotor

-- LBDH 28/10 : charge de deux bombes, il virait presque comme le BF-109 K-4
-- (255 / 260 / 295 d'origine) et roulait mieux que tous les BF-109. Baisse de
-- 10 % sur les trois axes, son choix (taux reel = valeur x MaxStability 0.8).
-- Retouche fine en jeu : Reglages LBDH > Avions > Maniabilite.
ENT.MaxTurnPitch = 230 -- max turning force in pitch, lower this value if you encounter spazz
ENT.MaxTurnYaw = 234 -- max turning force in yaw, lower this value if you encounter spazz
ENT.MaxTurnRoll = 266 -- max turning force in roll, lower this value if you encounter spazz

ENT.MaxHealth = 900
--ENT.MaxShield = 200  -- uncomment this if you want to use deflector shields. Dont use excessive amounts because it regenerates.

--ENT.Stability = 0.7   -- if you uncomment this the plane will always be able to turn at maximum performance. This causes MaxPerfVelocity to get ignored
ENT.MaxStability = 0.8 -- lower this value if you encounter spazz. You can increase this up to 1 to aid turning performance at MaxPerfVelocity-speeds but be careful

--ENT.VerticalTakeoff = true -- move vertically with landing gear out? REQUIRES ENT.Stability
--ENT.MaxThrustVtol = 100 -- amount of vertical thrust

ENT.MaxPrimaryAmmo = 1820   -- set to a positive number if you want to use weapons. set to -1 if you dont
ENT.MaxSecondaryAmmo = 2 -- set to a positive number if you want to use weapons. set to -1 if you dont

-- LBDH 10/10 : models/damik/ n'est livre par AUCUN pack de la collection. Il
-- n'existait que dans l'ancien « TFA LBDH », jamais republie, et l'allegement du
-- 11/09 l'a perdu : la bombe sortait en panneau ERROR sous le P-51.
--
-- On ne remplace pas un chemin absent par un autre chemin suppose present (le
-- pack Gredwitch fait 753 Mo sur le serveur, impossible a verifier d'ici) : on
-- prend le PREMIER modele reellement livre chez le joueur. file.Exists et pas
-- util.IsValidModel, qui ment chez le client (cf gmod-pieges-client-sons-modeles).
local function PremierLivre(...)
	local replis = {...}

	for _, chemin in ipairs(replis) do
		if file.Exists(chemin, "GAME") then return chemin end
	end

	return replis[#replis]
end

ENT.HVARMDL = PremierLivre(
	"models/damik/500lb.mdl",
	"models/gredwitch/bombs/1000lbgp.mdl",
	"models/gbombs/250lbgp.mdl",
	"models/gredwitch/bombs/sc250.mdl"
)
ENT.HVAR = "gb_bomb_500gp"
ENT.ROCKETS = {}
ENT.ROCKETS[1] = Vector(21.437,96.182,-62.302)
ENT.ROCKETS[2] = Vector(21.437,-96.182,-62.302)

ENT.AmmoCannon			= -1
ENT.NextCannon			= 0
ENT.CannonPos			= {}
ENT.CannonPos[1]		= Vector(126.651,-81.475,-55.236)
ENT.CannonPos[2]		= Vector(126.651,81.475,-55.236)


function ENT:AddDataTables()
	self:NetworkVar( "Int",11, "AmmoCannon", { KeyName = "cannonammo", Edit = { type = "Int", order = 3,min = 0, max = self.AmmoCannon, category = "Weapons"} } )
	
	if SERVER then
		self:SetAmmoCannon(self:GetMaxAmmoCannon())
	end
end

