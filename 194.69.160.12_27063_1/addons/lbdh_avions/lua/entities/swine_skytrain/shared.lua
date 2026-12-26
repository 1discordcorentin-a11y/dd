-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/swine_skytrain/shared.lua
--DO NOT EDIT OR REUPLOAD THIS FILE

ENT.Type            = "anim"
DEFINE_BASECLASS( "lunasflightschool_basescript" )

ENT.PrintName = "C-47 Skytrain"
ENT.Author = "SWINE"
ENT.Information = ""
ENT.Category = "[LFS] SWINE"

ENT.Spawnable		= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/tfre/douglas_c47.mdl"

ENT.AITEAM = 2

ENT.Mass = 2200
ENT.Inertia = Vector(220000,220000,220000)
ENT.Drag = 2

ENT.WheelMass = 300
ENT.WheelRadius = 5
ENT.WheelPos_L = Vector(70,100,-120)
ENT.WheelPos_R = Vector(70,-100,-120)
ENT.WheelPos_C = Vector(-525,0,-15)

ENT.HideDriver = false
ENT.SeatPos = Vector(173,15,0)
ENT.SeatAng = Angle(0,-90,7)

ENT.IdleRPM = 200
ENT.MaxRPM = 2900
ENT.LimitRPM = 4100

ENT.RotorPos = Vector(0,0,200)
ENT.WingPos = Vector(40,0,50)
ENT.ElevatorPos = Vector(-226.05,0,50)
ENT.RudderPos = Vector(-229.69,0,100)

 
ENT.MaxVelocity = 2800

ENT.MaxThrust = 1600

ENT.MaxStability = 0.8

ENT.MaxTurnPitch = 150
ENT.MaxTurnYaw = 270
ENT.MaxTurnRoll = 100

ENT.MaxPerfVelocity = 1600

ENT.MaxHealth = 2000

ENT.MaxPrimaryAmmo = 0
ENT.MaxSecondaryAmmo = 0


sound.Add( {
	name = "SKYTRAIN_ENGINERPM1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_skytrain_sounds/skytrain_engine_1rpm.wav"
} )

sound.Add( {
	name = "SKYTRAIN_ENGINERPM2",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_skytrain_sounds/skytrain_engine_2rpm.wav"
} )

sound.Add( {
	name = "SKYTRAIN_ENGINERPM3",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_skytrain_sounds/skytrain_engine_3rpm.wav"
} )

sound.Add( {
	name = "SKYTRAIN_ENGINERPM4",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_skytrain_sounds/skytrain_engine_4rpm.wav"
} )

sound.Add( {
	name = "SKYTRAIN_ENGINEDIST",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_skytrain_sounds/skytrain_engine_far.wav"
} )

sound.Add( {
	name = "SKYTRAIN_ENGINESTART",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_skytrain_sounds/skytrain_engine_start.wav"
} )

sound.Add( {
	name = "SKYTRAIN_ENGINESTOP",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_skytrain_sounds/skytrain_engine_stop.wav"
} )




