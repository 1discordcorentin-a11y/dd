-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/ju52/shared.lua
--DO NOT EDIT OR REUPLOAD THIS FILE

ENT.Type            = "anim"
DEFINE_BASECLASS( "lunasflightschool_basescript" )

ENT.PrintName = "Ju-52"
ENT.Author = "Rim"
ENT.Information = ""
ENT.Category = "[Rim LFS]"
ENT.Spawnable		= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/gredwitch/ju52/ju52.mdl"

ENT.AITEAM = 1

ENT.Mass = 2800
ENT.Inertia = Vector(220000,220000,220000)
ENT.Drag = -5

ENT.WheelMass = 500
ENT.WheelRadius = 1
ENT.WheelPos_L = Vector(142.5,58,-50)
ENT.WheelPos_R = Vector(142.5,-58,-50)
ENT.WheelPos_C = Vector(-247,0,35)

ENT.SeatPos = Vector(187.6,14.2,30)
ENT.SeatAng = Angle(0,-90,9)

ENT.IdleRPM = 200
ENT.MaxRPM = 2300
ENT.LimitRPM = 4100

ENT.RotorPos = Vector(278, 0, 35)
ENT.WingPos = Vector(90,0,20)
ENT.ElevatorPos = Vector(-226.05,0,0)
ENT.RudderPos = Vector(-229.69,0,50)
 
ENT.MaxVelocity = 2600

ENT.MaxThrust = 850

ENT.MaxStability = 1.4

ENT.MaxTurnPitch = 200
ENT.MaxTurnYaw = 500
ENT.MaxTurnRoll = 200

ENT.MaxPerfVelocity = 3100

ENT.MaxHealth = 800

ENT.MaxPrimaryAmmo = -1
ENT.MaxSecondaryAmmo = -1

sound.Add( {
	name = "ju_engine_sound",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 135,
	pitch = 90,
	sound = "lfs_custom/ju52/internal.wav"
} )

sound.Add( {
	name = "ju_engine_sound2",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 135,
	pitch = 90,
	sound = "lfs_custom/ju52/start.wav"
} )
