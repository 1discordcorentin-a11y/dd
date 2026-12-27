-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_upd_vbmr/shared.lua
if SERVER then AddCSLuaFile("sh_smoke.lua") end
include("sh_smoke.lua")
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "VBMR M2HB"

ENT.Category = "Véhicules français"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/griffon_hornet_t1_base.mdl"

ENT.CannonArmorPenetration = 3000
ENT.CannonArmorPenetration1km = 1000
ENT.ProjectileVelocityArmorPiercing = 30000

ENT.PhysicsMass = 2500
ENT.WheelPhysicsMass = 200

ENT.AITEAM = 2

ENT.MaxVelocity = 1050

ENT.EngineCurve = 0.25
ENT.EngineTorque = 220

ENT.SteerSpeed = 2.35
ENT.SteerReturnSpeed = 7.1

ENT.TransGears = 4
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(40,0,35)

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/tom/gifu_idle.wav",
		Volume = 0.68,
		Pitch = 92,
		PitchMul = 13,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/tom/gifu_high.wav",
		Volume = 0.76,
		Pitch = 72,
		PitchMul = 48,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 2,
		Sprites = {
			[1] = {
				pos = Vector(70.99,-25.67,19.57),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(70.99,25.67,19.57),
				colorB = 200,
				colorA = 150,
			},
			[3] = {
				pos = Vector(-81.65,28.34,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[4] = {
				pos = Vector(-81.65,-28.34,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(70.99,-25.67,19.57),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(70.99,25.67,19.57),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
		},
	},
	{
		Trigger = "high",
		Sprites = {
			[1] = {
				pos = Vector(70.99,-25.67,19.57),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(70.99,25.67,19.57),
				colorB = 200,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(70.99,25.67,19.57),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(70.99,-25.67,19.57),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
		},
	},
	{

		Trigger = "brake",
		Sprites = {
			[1] = {
				pos = Vector(-81.65,28.34,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[2] = {
				pos = Vector(-81.65,-28.34,10.08),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		}
	},
	{
		Trigger = "fog",
		Sprites = {
			[1] = {
				pos = Vector(71.15,-21.92,12.71),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(71.15,21.92,12.71),
				colorB = 200,
				colorA = 150,
			},
		},
	},
	{
		Trigger = "reverse",
		Sprites = {
			{ pos = Vector(-80.53, -24.95, 9.91), height = 25, width = 25, colorA = 150 },
			{ pos = Vector(-80.53, 25.2, 9.91), height = 25, width = 25, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(70.3, -24.38, 12.69), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-80.53, -30.9, 9.87), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(70.3, 24.74, 12.69), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-80.53, 30.59, 9.83), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
}

ENT.ExhaustPositions = {
	{
		pos = Vector(-73.52,-14.46,-1.22),
		ang = Angle(0,180,0),
	},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Int", "DoorMode" )

end

function ENT:InitWeapons()
	local COLOR_WHITE = Color(255,255,255,255)

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/horn.png")
	weapon.Ammo = -1
	weapon.Delay = 0.5
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent ) end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Stop()
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 500
	weapon.Delay = 0.13
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.25
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_m2" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.TracerName = "lvs_tracer_autocannon"
		bullet.EnableBallistics = true
		bullet.Force	= 2700
		bullet.HullSize 	= 1
		bullet.Damage	= 35
		bullet.Velocity = 20000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( Muzzle.Ang:Forward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )

		if not IsValid( base.MgShot ) or not IsValid( base.SNDTurretMGt ) then return end

		if SERVER then
			net.Start("MarnalGriffonShotVisual")
			net.WriteEntity(base)
			net.SendPVS(base:GetPos())
		end

		base.MgShot:PlayOnce() -- shoot anim
		base.SNDTurretMGt:Play() -- sound
	end
	weapon.StartAttack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not IsValid( base.SNDTurretMGt ) then return end

		base.SNDTurretMGt:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not IsValid( base.SNDTurretMGt ) then return end

		base.SNDTurretMGt:Stop()
		base.SNDTurretMGt:EmitSound( "lvs/vehicles/tom/m2hb_last.wav" )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_m2" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not base.GetUseHighExplosive then return end

		base:TurretUpdateBallistics( base.ProjectileVelocityArmorPiercing, "sight" )
	end
	self:AddWeapon( weapon, 2 )
	self:AddWeapon( self:GriffonSmokeWeapon(), 2 )

end

ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			[1] = {
				pos = Vector(126.1,36.66,40.64),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(126.1,-36.66,40.64),
				colorB = 200,
				colorA = 150,
			},
			[3] = {
				pos = Vector(-131.6,-35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[4] = {
				pos = Vector(-131.6,35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(126.1,36.66,40.64),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(126.1,-36.66,40.64),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
		},
	},
	{
		Trigger = "high",
		Sprites = {
			[1] = {
				pos = Vector(123.4,42.24,45.34),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(123.4,-42.24,45.34),
				colorB = 200,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(123.4,42.24,45.34),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(123.4,-42.24,45.34),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
		},
	},
	{

		Trigger = "brake",
		Sprites = {
			[1] = {
				pos = Vector(-131.6,35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[2] = {
				pos = Vector(-131.6,-35.29,36.77),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		}
	},
	{
		Trigger = "reverse",
		Sprites = {
			{ pos = Vector(-131.31,40.15,36.45), height = 25, width = 25, colorA = 150 },
			{ pos = Vector(-131.31,-40.15,36.45), height = 25, width = 25, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(119.04,-44.82,39.58), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-126.73,-47.16,35.22), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(119.04,44.82,39.58), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-126.73,47.16,35.22), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
}
ENT.MaxVelocityReverse = 265
ENT.FastSteerActiveVelocity = 480
ENT.FastSteerAngleClamp = 9
ENT.ThrottleRate = 2.45
ENT.MarnalDrivingCategory = "Véhicule blindé de transport de troupe"

