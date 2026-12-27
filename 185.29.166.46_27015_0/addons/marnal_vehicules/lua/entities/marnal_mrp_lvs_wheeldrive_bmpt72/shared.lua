-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_bmpt72/shared.lua
ENT.VehicleCategory = "VÃ©hicules russes"
ENT.VehicleSubCategory = "VÃ©hicules"
ENT.SubCategory = "VÃ©hicules"
ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "BMPT-72"

ENT.Category = "VÃ©hicules russes"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/363055a8477d2de3e3d9af59.mdl"
ENT.MDL_DESTROYED = "models/marnal/vehicules/mrp/7e4f889b3589f41e5567bfed.mdl"

ENT.GibModels = {
	"models/marnal/vehicules/mrp/66263c89c520282d9a9638be.mdl",
	"models/marnal/vehicules/mrp/f628d7b6f05ddef25622e37b.mdl",
	"models/marnal/vehicules/mrp/33dc8f86baa90cfddff082f4.mdl",
	"models/marnal/vehicules/mrp/2f1eba57b72da86cb1642a50.mdl",
	"models/marnal/vehicules/mrp/d8e7729d3e3d3750ea23baa0.mdl",
	"models/marnal/vehicules/mrp/2f1eba57b72da86cb1642a50.mdl",
	"models/marnal/vehicules/mrp/d8e7729d3e3d3750ea23baa0.mdl",
	"models/props_c17/trappropeller_engine.mdl",
	"models/gibs/airboat_broken_engine.mdl",
}

ENT.AITEAM = 1

ENT.MaxHealth = 2500

--damage system
ENT.DSArmorIgnoreForce = 5000
ENT.CannonArmorPenetration = 6500
ENT.CannonArmorPenetration1km = 2900

ENT.TurretFront = 60000
ENT.TurretCheeks = 45000
ENT.TurretRear = 5000
ENT.Front = 75000
ENT.Side = 10000
ENT.Tracks = 12000
ENT.RearSide = 5000
ENT.Rear = 1000

ENT.ProjectileVelocityCoaxial = 25000
ENT.ProjectileVelocityHighExplosive = 26000
ENT.ProjectileVelocityArmorPiercing = 30000

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 2

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1000
ENT.PhysicsInertia = Vector(6000,6000,1500)

ENT.MaxVelocity = 1000
ENT.MaxVelocityReverse = 100

ENT.EngineCurve = 0.1
ENT.EngineTorque = 180

ENT.TransMinGearHoldTime = 0.1
ENT.TransShiftSpeed = 0

ENT.TransGears = 3
ENT.TransGearsReverse = 1

ENT.MouseSteerAngle = 45

ENT.lvsShowInSpawner = true

ENT.ExhaustPositions = {
	{
		pos = Vector(-72,72.9,50.02),
		effect = "lvs_truck_exhaust",
		ang = Angle(-220,-90,0)
	},
	{
		pos = Vector(-68,72.9,50.02),
		effect = "lvs_truck_exhaust",
		ang = Angle(-220,-90,0)
	},
	{
		pos = Vector(-64,72.9,50.02),
		effect = "lvs_truck_exhaust",
		ang = Angle(-220,-90,0)
	},
}

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/bmpt/idle.wav",
		Volume = 1.5,
		Pitch = 70,
		PitchMul = 30,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/bmpt/loop.wav",
		Volume = 1,
		Pitch = 20,
		PitchMul = 100,
		SoundLevel = 85,
		SoundType = LVS.SOUNDTYPE_NONE,
		UseDoppler = true,
	},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "UseHighExplosive" )
end

ENT.Lights = {
	{
		Trigger = "main",
		ProjectedTextures = {
			{ pos = Vector(124.82,30.73,45.9), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(124.82,-30.73,45.9), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		ProjectedTextures = {
			{ pos = Vector(124.82,30.73,45.9), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(124.82,-30.73,45.9), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
		SubMaterialID = 11,
		SubMaterialBrightness = 20,
		Sprites = {
			{ pos = Vector(124.82,30.73,45.9), colorB = 200, colorA = 70 },
			{ pos = Vector(124.82,-30.73,45.9), colorB = 200, colorA = 70 },
		},
	},

}

function ENT:InitWeapons()
	local COLOR_WHITE = Color(255,255,255,255)

	local weapon = {}
	weapon.Icon = true
	weapon.Ammo = 850
	weapon.Delay = 0.12
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.4

	weapon.OnThink = function( ent )
		if ent:GetSelectedWeapon() ~= 1 then return end

		local ply = ent:GetDriver()

		if not IsValid( ply ) then return end

		local SwitchType = ply:lvsKeyDown( "CAR_SWAP_AMMO" )

		if ent._oldSwitchType ~= SwitchType then
			ent._oldSwitchType = SwitchType

			if SwitchType then
				ent:SetUseHighExplosive( not ent:GetUseHighExplosive() )
				ent:SetHeat( 1 )
				ent:SetOverheated( true )

				if ent:GetUseHighExplosive() then
					ent:TurretUpdateBallistics( ent.ProjectileVelocityHighExplosive )
				else
					ent:TurretUpdateBallistics( ent.ProjectileVelocityArmorPiercing )
				end
			end
		end
	end

	weapon.Attack = function( ent )
		ent._swapMuzzle = not ent._swapMuzzle

		local MuzzleID = ent._swapMuzzle and 1 or 2

		if ent:GetUseHighExplosive() then
				MuzzleID = 1
			else
				MuzzleID = 2
		end

		local ID = ent:LookupAttachment( "m"..MuzzleID )

		local Muzzle = ent:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()

		bullet.EnableBallistics = true

		if ent:GetUseHighExplosive() then
			bullet.Force	= 500
			bullet.HullSize 	= 60 * math.max( bullet.Dir.z, 0 )
			bullet.Damage	= 80
			bullet.SplashDamage = 75
			bullet.SplashDamageRadius = 120
			bullet.SplashDamageEffect = "lvs_defence_explosion"
			bullet.SplashDamageType = DMG_SONIC
			bullet.Velocity = ent.ProjectileVelocityHighExplosive
			bullet.Spread = Vector(0.02,0.02,0.02)
		else
			bullet.Force	= ent.CannonArmorPenetration
			bullet.Force1km = ent.CannonArmorPenetration1km
			bullet.HullSize	= 15 * math.max( bullet.Dir.z, 0 )
			bullet.Damage	= 50
			bullet.Velocity = ent.ProjectileVelocityArmorPiercing
			bullet.Spread = Vector(0.01,0.01,0.01)
		end

		bullet.TracerName = "lvs_tracer_autocannon"
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )

		ent:PlayAnimation( "s"..MuzzleID )

		if not IsValid( ent.SNDTurret ) then return end

		ent.SNDTurret:Play()
	end

	weapon.StartAttack = function( ent )
		if not IsValid( ent.SNDTurret ) then return end
		ent.SNDTurret:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.SNDTurret ) then return end
		if not ent.SNDTurret:GetActive() then return end

		ent.SNDTurret:Stop()
	end
	weapon.OnOverheat = function( ent )
		ent:EmitSound("lvs/vehicles/222/cannon_overheat.wav")
	end

	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			if ent:GetUseHighExplosive() then
				ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
				ent:PaintCrosshairSquare( MuzzlePos2D, COLOR_WHITE )
			else
				ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
				ent:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )
			end

			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not base.GetUseHighExplosive then return end

		if base:GetUseHighExplosive() then
			base:TurretUpdateBallistics( base.ProjectileVelocityHighExplosive, "m1" )
		else
			base:TurretUpdateBallistics( base.ProjectileVelocityArmorPiercing, "m2" )
		end
	end
	self:AddWeapon( weapon )

	-- coaxial machinegun
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Clip = 250
	weapon.Ammo = 2000
	weapon.Delay = 0.1
	weapon.ReloadSpeed = 4
	weapon.Attack = function( ent )
		local ID = ent:LookupAttachment( "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread = Vector(0.01,0.01,0.01)
		bullet.TracerName = "lvs_tracer_yellow_small"
		bullet.Force	= 10
		bullet.EnableBallistics = true
		bullet.HullSize 	= 0
		bullet.Damage	= 25
		bullet.Velocity = ent.ProjectileVelocityCoaxial
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
	end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.SNDTurretMG ) then return end
		ent.SNDTurretMG:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.SNDTurretMG ) then return end
		ent.SNDTurretMG:Stop()
		ent.SNDTurretMG:EmitSound( "lvs/vehicles/t80/pkt_last.wav" )
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
	
		if not IsValid( base ) then return end

		local pod = base:GetDriverSeat()

		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,base:GetTurretYaw(),0)
		Ang:Normalize()
		
		base:SetPoseParameter("comm_yaw", Ang.y )
		base:SetPoseParameter("comm_pitch", -Ang.p )
	end
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( ent.ProjectileVelocityCoaxial, "muzzle_coax" )
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/missile.png")
	weapon.Ammo = 12
	weapon.Delay = 0.5
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0.07
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or IsValid( base._LastProjectile ) then return end

		local T = CurTime()
		local ReloadTime = 13

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 4 then
			ent._MuzzleID = 1
		end

		local MuzzleID = ent._MuzzleID

		if MuzzleID == 4 then
			ent:SetHeat( 1 )
			ent:SetOverheated( true )
			ent:SetNextAttack( T + ReloadTime )

			timer.Simple(ReloadTime, function()
				if not IsValid( base ) then return end

				base:SetBodygroup(3, 0)
				base:EmitSound("vehicles/tank_readyfire1.wav")
			end)
		end

		base:SetBodygroup(3, MuzzleID)

		local ID = base:LookupAttachment( "at"..MuzzleID )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local Driver = self:GetDriver()

		local projectile = ents.Create( "lvs_missile" )
		if not IsValid( projectile ) then return end
		projectile:SetPos( Muzzle.Pos )

		projectile:SetAngles( Muzzle.Ang )
		projectile:SetParent( base )
		projectile:Spawn()
		projectile:Activate()
		projectile:SetDamage( 3000 )
		projectile:SetRadius( 100 )
		projectile:SetForce( 85000 )
		projectile:SetAttacker( IsValid( Driver ) and Driver or self )
		projectile:SetEntityFilter( base:GetCrosshairFilterEnts() )
		projectile:SetTurnSpeed( 0.6 )
		projectile:Enable()
		projectile:EmitSound( "lvs/vehicles/m3a3/tow.wav", 125 )
		projectile.Master = base

		projectile.GetTarget = function( missile ) return missile end
		projectile.GetTargetPos = function( missile )
			local Master = missile.Master

			if not IsValid( Master ) then
				return missile:LocalToWorld( Vector(100,0,0) )
			end

			return Master._ProjectileTargetPos
		end

		base._LastProjectile = projectile

		ent:TakeAmmo()
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment(  "muzzle_coax" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local trace = util.TraceLine( {
			start = Muzzle.Pos,
			endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
			filter = base:GetCrosshairFilterEnts()
		} )

		base._ProjectileTargetPos = trace.HitPos

	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent, old, new  )
		ent:TurretUpdateBallistics( 999999999999999999999999, "muzzle_coax" )
		local base = ent:GetVehicle()
		if not IsValid( base.Rockets ) or not IsValid( base ) then return end
		base.Rockets:Open()
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()

		if not IsValid( base.Rockets ) or not IsValid( base ) then return end

		base.Rockets:Close()
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/smoke_launcher.png")
	weapon.Ammo = 3
	weapon.Delay = 1
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.05
	weapon.Attack = function( ent )
		ent:TakeAmmo( 1 )

		local ID1 = ent:LookupAttachment( "s1" )
		local ID2 = ent:LookupAttachment( "s2" )

		local Muzzle1 = ent:GetAttachment( ID1 )
		local Muzzle2 = ent:GetAttachment( ID2 )

		if not Muzzle1 or not Muzzle2 then return end

		local Up = self:GetUp()

		ent:EmitSound("lvs/smokegrenade.wav")

		local Ang1 = Muzzle1.Ang
		Ang1:RotateAroundAxis( Up, 10 )
		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Muzzle1.Pos )
		grenade:SetAngles( Ang1 )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Ang1:Forward() * 2000 ) 

		local Ang2 = Muzzle2.Ang
		Ang2:RotateAroundAxis( Up, -10 )
		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Muzzle2.Pos )
		grenade:SetAngles( Ang2 )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Ang2:Forward() * 2000 ) 

		local Ang3 = Muzzle1.Ang
		Ang3:RotateAroundAxis( Up, 25 )
		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Muzzle1.Pos )
		grenade:SetAngles( Ang3 )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Ang3:Forward() * 2000 ) 

		local Ang4 = Muzzle2.Ang
		Ang4:RotateAroundAxis( Up, -25 )
		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Muzzle2.Pos )
		grenade:SetAngles( Ang4 )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Ang4:Forward() * 2000 ) 
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( ent.ProjectileVelocityCoaxial, "muzzle_coax" )
	end
	self:AddWeapon( weapon )

	-- smoke
	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/smoke_generator.png")
	weapon.Ammo = 3
	weapon.Delay = 1
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.05
	weapon.UseableByAI = false
	weapon.Attack = function( ent )
		ent:TakeAmmo( 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( ent:LocalToWorld( Vector(-160,0,55) ) )
		grenade:SetAngles( ent:GetAngles() )
		grenade:SetParent( ent )
		grenade:Spawn()
		grenade:Activate()
		grenade:Enable()
		grenade:SetColor( Color(0,0,0,0) )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( ent.ProjectileVelocityCoaxial, "muzzle_coax" )
	end
	self:AddWeapon( weapon )

	-- turret rotation disabler
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.OnSelect = function( ent, old, new  )
		if ent.SetTurretEnabled then
		ent:TurretUpdateBallistics( ent.ProjectileVelocityCoaxial, "muzzle_coax" )
			ent:SetTurretEnabled( false )
		end
	end
	weapon.OnDeselect = function( ent, old, new  )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( true )
		end
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	self:AddWeapon( weapon )

end

-- Jaguar parity, 29 November 2026.
ENT.MarnalParityKind = "bmpt"
include("marnal_vehicle_parity/sh_jaguar.lua")

