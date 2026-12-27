-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_upd_vab127/shared.lua
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "VAB M2HB"

ENT.Category = "Véhicules français"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/9079f33a37ab2350e432ad69.mdl"

ENT.MaxHealth = 850

ENT.PhysicsMass = 2500
ENT.WheelPhysicsMass = 200

ENT.DSArmorIgnoreForce = 1000
ENT.CannonArmorPenetration = 3000
ENT.FrontArmor = 1000
ENT.Armor = 100

ENT.AITEAM = 2

ENT.MaxVelocity = 1010

ENT.EngineCurve = 0.25
ENT.EngineTorque = 220

ENT.SteerSpeed = 2.35
ENT.SteerReturnSpeed = 7.1

ENT.TransGears = 4
ENT.TransGearsReverse = 1
ENT.TransShiftSpeed = 0
ENT.TransWobbleTime = 0
ENT.TransWobbleFrequencyMultiplier = 0
ENT.TransShiftSound = "common/null.wav"

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/222/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 85,
		PitchMul = 25,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/222/eng_loop.wav",
		Volume = 1,
		Pitch = 70,
		PitchMul = 100,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			[1] = {
				pos = Vector(92.43,-39.92,13.27),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(92.43,39.92,13.27),
				colorB = 200,
				colorA = 150,
			},
			[3] = {
				pos = Vector(-109.77,-38.45,43.62),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[4] = {
				pos = Vector(-109.94,44.93,41.67),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(92.43,-39.92,13.27),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(92.43,39.92,13.27),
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
				pos = Vector(92.43,-39.92,13.27),
				colorB = 200,
				colorA = 150,
			},
			[2] = {
				pos = Vector(92.43,39.92,13.27),
				colorB = 200,
				colorA = 150,
			},
		},
		ProjectedTextures = {
			[1] = {
				pos = Vector(92.43,-39.92,13.27),
				ang = Angle(0,0,0),
				colorB = 200,
				colorA = 150,
				shadows = true,
			},
			[2] = {
				pos = Vector(92.43,39.92,13.27),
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
				pos = Vector(-113.15,-39.14,39.53),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
			[2] = {
				pos = Vector(-113.15,39.14,39.53),
				colorG = 0,
				colorB = 0,
				colorA = 150,
			},
		}
	},
	{
		Trigger = "reverse",
		Sprites = {
			{ pos = Vector(-113.15,36,39.55), height = 25, width = 25, colorA = 150 },
			{ pos = Vector(-113.15,-36,39.55), height = 25, width = 25, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(92,-39.52,9.11), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-113.15,-41.84,39.55), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ width = 35, height = 35, pos = Vector(92,39.52,9.11), colorG = 100, colorB = 0, colorA = 150 },
			{ width = 40, height = 40, pos = Vector(-113.15,41.84,39.55), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
}

ENT.ExhaustPositions = {
	{
		pos = Vector(-32.5,-22.01,18),
		ang = Angle(-90,0,0),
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
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/driver_visor.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnThink = function( ent )
		local DoorMode = self:GetDoorMode()
		local TargetValue = DoorMode >= 1 and 1 or 0
		self.SDsm = isnumber( self.SDsm ) and (self.SDsm + math.Clamp((TargetValue - self.SDsm) * 5,-1,2) * FrameTime() ) or 0
		self:SetPoseParameter("windshield", self.SDsm )
	end

	weapon.StartAttack = function( ent )
		local T = CurTime()

		if (ent.NextDoor or 0) > T then return end

		local DoorMode = ent:GetDoorMode() + 1

		ent:SetDoorMode( DoorMode )
			
		if DoorMode == 1 then
		end
			
		if DoorMode == 2 then
			ent:SetDoorMode( 0 )
		end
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

		local pod = ply:GetVehicle()

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

		if not ply:lvsKeyDown( "ZOOM" ) or pod:GetThirdPersonMode() then
			base:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )
		end

		base:LVSPaintHitMarker( Pos2D )
		end
	end

	self:AddWeapon( weapon, 2 )

end
ENT.MaxVelocityReverse = 265
ENT.FastSteerActiveVelocity = 480
ENT.FastSteerAngleClamp = 9
ENT.ThrottleRate = 2.45
ENT.MarnalDrivingCategory = "Véhicule blindé de transport de troupe"

