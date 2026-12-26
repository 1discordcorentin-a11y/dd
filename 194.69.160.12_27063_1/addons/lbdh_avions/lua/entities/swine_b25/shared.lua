-- oink.industries
-- lua source: addons/lbdh_avions/lua/entities/swine_b25/shared.lua
--DO NOT EDIT OR REUPLOAD THIS FILE

ENT.Type            = "anim"
DEFINE_BASECLASS( "lunasflightschool_basescript" )

ENT.PrintName = "B-25 Mitchell"
ENT.Author = "SWINE"
ENT.Information = ""
ENT.Category = "[LFS] SWINE"

ENT.Spawnable		= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/tfre/b25.mdl"

ENT.AITEAM = 2

ENT.Mass = 2200
ENT.Inertia = Vector(220000,220000,220000)
ENT.Drag = 2

ENT.WheelMass = 300
ENT.WheelRadius = 5
ENT.WheelPos_L = Vector(-60,100,13)
ENT.WheelPos_R = Vector(-60,-100,13)
ENT.WheelPos_C = Vector(160,0,10)

ENT.HideDriver = false
ENT.SeatPos = Vector(110,9.3,89.8)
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

ENT.MaxTurnPitch = 130
ENT.MaxTurnYaw = 270
ENT.MaxTurnRoll = 100

ENT.MaxPerfVelocity = 1600

ENT.MaxHealth = 1200

ENT.MaxPrimaryAmmo = 1500
ENT.MaxSecondaryAmmo = 9

ENT.BOMBS = {
	[1] = Vector(-35,0,65),
	[2] = Vector(-35,0,65),
	[3] = Vector(-35,0,65),
	[4] = Vector(-35,0,65),
	[5] = Vector(-35,0,65),
	[6] = Vector(-35,0,65),
	[7] = Vector(-35,0,65),
	[8] = Vector(-35,0,65),
	[9] = Vector(-35,0,65),
}
ENT.Loadouts			= 0
function ENT:AddDataTables()
	self:NetworkVar( "Int",13, "Loadout", { KeyName = "loadout", Edit = { type = "Int", order = 4,min = 0, max = self.Loadouts, category = "Weapons"} } )
	
	if SERVER then
		self:SetLoadout(0)
	end
end

sound.Add( {
	name = "B25_ENGINERPM1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_b25_sounds/b25_engine_1rpm.wav"
} )

sound.Add( {
	name = "B25_ENGINERPM2",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_b25_sounds/b25_engine_2rpm.wav"
} )

sound.Add( {
	name = "B25_ENGINERPM3",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_b25_sounds/b25_engine_3rpm.wav"
} )

sound.Add( {
	name = "B25_ENGINERPM4",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_b25_sounds/b25_engine_4rpm.wav"
} )

sound.Add( {
	name = "B25_ENGINEDIST",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_b25_sounds/b25_engine_far.wav"
} )

sound.Add( {
	name = "B25_GUN_LOOP",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 100,
	sound = "lfs_b25_sounds/b25_loop.wav"
} )

sound.Add( {
	name = "B25_GUN_LAST",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 100,
	sound = "lfs_b25_sounds/b25_last.wav"
} )

sound.Add( {
	name = "B25_ENGINESTART",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_b25_sounds/b25_engine_start.wav"
} )

sound.Add( {
	name = "B25_ENGINESTOP",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs_b25_sounds/b25_engine_stop.wav"
} )

sound.Add( {
	name = "B25_FIRE",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 100,
	sound = "lfs_b25_sounds/b25_fire.wav"
} )




