-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/lvs_amx10rc/shared.lua

ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "AMX-10RC"
ENT.Author = "Терпилкинс"
ENT.Information = "Здесь это просто танк, как не странно."
ENT.Category = "Véhicules français"

ENT.VehicleCategory = "Véhicules français"
ENT.SubCategory = "Chars"
ENT.VehicleSubCategory = "Chars"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/amx_10rc/main/amx_10rc.mdl"
ENT.MDL_DESTROYED = "models/marnal/vehicules/amx_10rc/dmg/amx_10rc_dmg.mdl"

ENT.GibModels = {
	"models/gibs/manhack_gib01.mdl",
	"models/gibs/manhack_gib02.mdl",
	"models/marnal/vehicules/amx_10rc/main/amx_10rc_wheel.mdl",
	"models/props_c17/canisterchunk01a.mdl",
	"models/props_c17/canisterchunk01d.mdl",
	"models/marnal/vehicules/amx_10rc/main/amx_10rc_wheel.mdl",
	"models/marnal/vehicules/amx_10rc/dmg/amx_10rc_turret_dmg.mdl",
	"models/props_c17/oildrumchunk01a.mdl",
	"models/props_c17/oildrumchunk01b.mdl",
	"models/props_c17/oildrumchunk01c.mdl",
	"models/marnal/vehicules/amx_10rc/main/amx_10rc_wheel.mdl",
}

ENT.AITEAM = 2

ENT.MaxHealth = 1250
ENT.MaxHealthFuelTank = 450

ENT.DSArmorIgnoreForce = 1000

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 2

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1000
ENT.PhysicsInertia = Vector(6000,6000,1500)

ENT.MaxVelocity = 944
ENT.MaxVelocityReverse = 944

ENT.TransShiftSpeed = 1

ENT.EngineCurve = 0.75
ENT.EngineCurveBoostLow = 0.01
ENT.EngineTorque = 150

ENT.ThrottleRate = 10

ENT.TransMinGearHoldTime = 1
ENT.TransShiftSpeed = 0

ENT.TransGears = 5
ENT.TransGearsReverse = 5
ENT.MouseSteerAngle = 45

ENT.lvsShowInSpawner = true

ENT.ProjectileVelocity = 30000
ENT.ProjectileVelocityCoaxial = 25000
ENT.ProjectileVelocityHighExplosive = 20000

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "UseHighExplosive" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Entity", "CommanderSeat" )
	self:AddDT( "Entity", "LoaderSeat" )
end

function ENT:GetAimVector()
	if self:GetAI() then
		return self:GetAIAimVector()
	end

	local pod = self:GetDriverSeat()

	if not IsValid( pod ) then return self:GetForward() end

	local Driver = self:GetDriver()

	if not IsValid( Driver ) then return pod:GetForward() end

	if SERVER then
		return pod:WorldToLocalAngles( Driver:EyeAngles() ):Forward()
	else
		return Driver:EyeAngles():Forward()
	end
end

function ENT:GunnerInRange( Dir )
	local pod = self:GetDriverSeat()

	if IsValid( pod ) and not pod:GetThirdPersonMode() then
		local ply = pod:GetDriver()

		if IsValid( ply ) and ply:lvsKeyDown( "ZOOM" ) then
			return true
		end
	end

	return self:AngleBetweenNormal( self:GetForward(), Dir ) < 60
end

function ENT:InitWeapons()
	local COLOR_RED = Color(255,0,0,255)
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
	
	-- Machinegun
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 2000
	weapon.Delay = 0.06
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.3
	weapon.UseableByAI = true
	weapon.Attack = function( ent )
		local ID = ent:LookupAttachment( "muzzle_coax" )

		local Muzzle = ent:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.EnableBallistics = true
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 10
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
	end
	
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment( "muzzle_coax" )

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

	-- Main turret
	local weapon = {}
	weapon.Icon = true
	weapon.Ammo = 38
	weapon.Delay = 8
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.125
	weapon.UseableByAI = true
	
	weapon.OnThink = function( ent, active )		
		
		if ent:GetSelectedWeapon() ~= 3 then return end

		local ply = ent:GetDriver()

		if not IsValid( ply ) then return end

		local SwitchType = ply:lvsKeyDown( "CAR_SWAP_AMMO" )

		if ent._oldSwitchType ~= SwitchType then
			ent._oldSwitchType = SwitchType

			if SwitchType then
				ent:SetUseHighExplosive( not ent:GetUseHighExplosive() )
				ent:EmitSound("lvs/vehicles/tiger/cannon_unload.wav", 75, 100, 1, CHAN_WEAPON )
				ent:SetHeat( 1 )
				ent:SetOverheated( true )

				if ent:GetUseHighExplosive() then
					ent:TurretUpdateBallistics( ent.ProjectileVelocityHighExplosive )
				else
					ent:TurretUpdateBallistics( ent.ProjectileVelocity )
				end
			end
		end
	end
	
	weapon.Attack = function( ent )
		local ID = ent:LookupAttachment( "muzzle" )

		local Muzzle = ent:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread = Vector(0,0,0)
		bullet.EnableBallistics = true

		if ent:GetUseHighExplosive() then
			bullet.Force = 2500
			bullet.HullSize 	= 3
			bullet.Damage	= 2200
			bullet.SplashDamage = 2000
			bullet.SplashDamageRadius = 230
			bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
			bullet.SplashDamageType = DMG_BLAST
			bullet.Velocity = ent.ProjectileVelocityHighExplosive
		else
			bullet.Force	= 32200
			bullet.Force1km	= 30300
			bullet.HullSize 	= 0
			bullet.Damage	= 1700
			bullet.Velocity = ent.ProjectileVelocity
		end

		bullet.TracerName = "lvs_tracer_cannon"
		bullet.Attacker = ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		local PhysObj = ent:GetPhysicsObject()
		if IsValid( PhysObj ) then
			PhysObj:ApplyForceOffset( -bullet.Dir * 150000, bullet.Src )
		end
		
		ent:PlayAnimation( "fire" )

		ent:TakeAmmo( 1 )

		if not IsValid( ent.SNDTurret ) then return end

		ent.SNDTurret:PlayOnce( 100 + math.cos( CurTime() + ent:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		if not IsValid( ent.SNDReload ) then return end
		ent.SNDReload:PlayOnce( 100 + math.cos( CurTime() + ent:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end

	weapon.HudPaint = function( ent, X, Y, ply )
		
		local ID = ent:LookupAttachment( "muzzle" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			if ent:GetUseHighExplosive() then
				ent:PaintCrosshairSquare( MuzzlePos2D, COLOR_WHITE )
				ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			else
				ent:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )
				ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			end

			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	
	weapon.OnSelect = function( ent )
		if ent:GetUseHighExplosive() then
			ent:TurretUpdateBallistics( ent.ProjectileVelocityHighExplosive, "muzzle" )
		else
			ent:TurretUpdateBallistics( ent.ProjectileVelocity, "muzzle" )
		end
	end
	self:AddWeapon( weapon )
	
	-- Machinegun
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 2000
	weapon.Delay = 0.08
	weapon.HeatRateUp = 0.25
	weapon.HeatRateDown = 0.25
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "mg_muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread = Vector(0.01,0.01,0.01)
		bullet.TracerName = "lvs_tracer_yellow_small"
		bullet.Force	= 100
		bullet.EnableBallistics = true
		bullet.HullSize 	= 0
		bullet.Damage	= 25
		bullet.Velocity = ent.ProjectileVelocityCoaxial
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( Muzzle.Ang:Forward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
	end
	weapon.StartAttack = function( ent )
		if not IsValid( ent ) or not IsValid( ent.SNDTurretMGt ) then return end
		ent.SNDTurretMGt:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent ) or not IsValid( ent.SNDTurretMGt ) then return end
		ent.SNDTurretMGt:Stop()
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		-- Everything below is side-effect free until the pose writes: skip it for an empty seat.
		if not IsValid(ent:GetDriver()) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,base:GetTurretYaw(),0)
		Angles:Normalize()

		local AimRate = 90
		
		local allowedYawRangeMin = -8
		if (base:GetPoseParameter("mg_turret_yaw") < -100) then allowedYawRangeMin = 20 end

		local Pitch = math.Clamp(math.ApproachAngle( base:GetPoseParameter("mg_turret_pitch"), -Angles.p, AimRate*FrameTime()), allowedYawRangeMin, 20)
		local Yaw = math.ApproachAngle( base:GetPoseParameter("mg_turret_yaw"), Angles.y, AimRate*FrameTime() )
		local YawCom = math.ApproachAngle( base:GetPoseParameter("com_sight_yaw"), Angles.y, AimRate*FrameTime() )
		
		base:SetPoseParameter("mg_turret_yaw", Yaw )
		base:SetPoseParameter("mg_turret_pitch", Pitch )
		base:SetPoseParameter("com_sight_yaw", YawCom )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		
		local ID = ent:LookupAttachment( "mg_muzzle" )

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
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/smoke_launcher.png")
	weapon.Ammo = 4
	weapon.Delay = 1
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 1
	weapon.Attack = function( ent )
		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 2 or 1

		if ent._MuzzleID > 2 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		ent:EmitSound("lvs/smokegrenade.wav")

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 
		constraint.NoCollide(self,grenade,0,0)
		constraint.NoCollide(grenade,self,0,0)

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end

		timer.Simple(1,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)
		ent:TakeAmmo( 1 )

		ent._MuzzleID1 = ent._MuzzleID1 and ent._MuzzleID1 + 2 or 2

		if ent._MuzzleID1 > 3 then
			ent._MuzzleID1 = 2
		end

		local ID1 = self:LookupAttachment( "smoke_"..ent._MuzzleID1 )

		local Muzzle1 = self:GetAttachment( ID1 )

		if not Muzzle1 then return end

		local Pos = Muzzle1.Pos
		local Dir =  Muzzle1.Ang:Forward()

		ent:EmitSound("lvs/smokegrenade.wav")

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos + Vector(0,0,3))
		grenade:SetAngles( Muzzle1.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 )
		constraint.NoCollide(self,grenade,0,0)
		constraint.NoCollide(grenade,self,0,0)

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		
		timer.Simple(1,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)
		ent:TakeAmmo( 1 )
	end
	
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment( "muzzle_coax" )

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
	
	local flir = {}
	flir.Icon = Material("lvs/weapons/light.png")
	flir.Ammo = -1
	flir.Delay = 0
	flir.HeatRateUp = 0
	flir.HeatRateDown = 0
	flir.UseableByAI = false
	flir.StartAttack = function( ent )
		local current = ent:GetNWBool("FLIR", false)
		if self:GetEngineActive() and not self:GetTurretDestroyed() then	
			if current then
				ent:SetNWBool("FLIR", false)
				ent:EmitSound("buttons/button14.wav")
			else
				ent:SetNWBool("FLIR", true)
				ent:EmitSound("buttons/button14.wav")
			end
		end
	end
	flir.OnThink = function( ent, active )
	
		if not self:GetEngineActive() then
			self:SetNWBool("FLIR", false)
		end
	
	end
	flir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Attachment = base:GetAttachment( ID )

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )


		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairCenter( Crosshair, COLOR_WHITE )
		base:LVSPaintHitMarker( Crosshair )
	end
	self:AddWeapon(flir)
	
	-- turret rotation disabler
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnSelect = function( ent )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( false )
		end
	end
	weapon.OnDeselect = function( ent )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( true )
		end
	end
	self:AddWeapon( weapon )
end

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/kuebelwagen/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 85,
		PitchMul = 25,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/kuebelwagen/eng_loop.wav",
		Volume = 1,
		Pitch = 100,
		PitchMul = 100,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.ExhaustPositions = {
	{ effect = "lvs_truck_exhaust", pos = Vector(-122,-55,60),ang = Angle(-50,-120,0) },
}

local Pos_X = 72
local Pos_Y = 45.6
local Pos_Z = 63

ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			{ pos = Vector(Pos_X,-Pos_Y,Pos_Z), colorB = 200, colorA = 150, },
			{ pos = Vector(Pos_X,Pos_Y,Pos_Z), colorB = 200, colorA = 150, },
		},
		ProjectedTextures = {
			{ pos = Vector(Pos_X,-Pos_Y,Pos_Z), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(Pos_X,Pos_Y,Pos_Z), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		ProjectedTextures = {
			{ pos = Vector(Pos_X,-Pos_Y,Pos_Z), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(Pos_X,Pos_Y,Pos_Z), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
		SubMaterialID = 7,
		Sprites = {
			{ pos = Vector(Pos_X,-Pos_Y,Pos_Z), colorB = 200, colorA = 150 },
			{ pos = Vector(Pos_X,Pos_Y,Pos_Z), colorB = 200, colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-135.5,-41,63.5), colorG = 0, colorB = 0, colorA = 100 },
			{ pos = Vector(-135.5,41,63.5), colorG = 0, colorB = 0, colorA = 100 },
		}
	},

}

ENT.RandomColor = {
	{
		Skin = 0,
	},
	{
		Skin = 1,
	},
	{
		Skin = 2,
	},
	{
		Skin = 3,
	},
	{
		Skin = 4,
	},
}
