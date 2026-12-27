-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_rp_leopard2a7v/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
-- Periscope overlays: loaded once instead of Material() per zoomed HudPaint frame.
local PERISCOPE_HALO = Material( "marnal_mrp/vehicles/lvs/halo.png" )
local PERISCOPE = Material( "marnal_mrp/vehicles/lvs/driver_periscope.png" )
ENT.VehicleCategory = "Véhicules allemands"
ENT.VehicleSubCategory = "Chars"
ENT.SubCategory = "Chars"
ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "Leopard 2A7V"

ENT.Category = "Véhicules allemands"


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/9bf7b83639baa3463972971a.mdl"
ENT.MDL_DESTROYED = "models/marnal/vehicules/mrp/b139f2ab17f988ce652901a1.mdl"

ENT.GibModels = {
	"models/gibs/helicopter_brokenpiece_01.mdl",
	"models/gibs/helicopter_brokenpiece_02.mdl",
	"models/gibs/helicopter_brokenpiece_03.mdl",
	"models/combine_apc_destroyed_gib02.mdl",
	"models/combine_apc_destroyed_gib04.mdl",
	"models/combine_apc_destroyed_gib05.mdl",
	"models/props_c17/trappropeller_engine.mdl",
	"models/gibs/airboat_broken_engine.mdl",
}

ENT.AITEAM = 2

ENT.MaxHealth = 2500

--damage system
ENT.DSArmorIgnoreForce = 3000
ENT.CannonArmorPenetration = 57600
ENT.CannonArmorPenetration1km = 53800

ENT.TurretCheeks = 60000
ENT.TurretSide = 15000
ENT.FrontBottom = 4000
ENT.Front = 46000
ENT.SideFront = 12000
ENT.Tracks = 15000
ENT.SideRear = 5000
ENT.Side = 8000
ENT.Rear = 500
ENT.Top = 100

ENT.ProjectileVelocityCoaxial = 25000
ENT.ProjectileVelocityHighExplosive = 26000
ENT.ProjectileVelocityArmorPiercing = 30000

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 2

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1000
ENT.PhysicsInertia = Vector(6000,6000,1500)

ENT.MaxVelocity = 1350
ENT.MaxVelocityReverse = 550

ENT.EngineCurve = 0.1
ENT.EngineTorque = 140
ENT.TransMinGearHoldTime = 0.1
ENT.TransShiftSpeed = 0

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.MouseSteerAngle = 45

ENT.lvsShowInSpawner = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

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

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/type10/type10_idle.wav",
		Volume = 0.5,
		Pitch = 50,
		PitchMul = 30,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/type10/type10_loop.wav",
		Volume = 1,
		Pitch = 20,
		PitchMul = 100,
		SoundLevel = 85,
		SoundType = LVS.SOUNDTYPE_NONE,
		UseDoppler = true,
	},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Entity", "CommSeat" )
	self:AddDT( "Entity", "LoaderSeat" )
	self:AddDT( "Entity", "TopGunnerSeat" )
	self:AddDT( "Int", "DoorMode" )
	self:AddDT( "Bool", "UseHighExplosive" )
end

ENT.SmokeRight = "s1"
ENT.SmokeLeft = "s2"
local launchSmoke = include("marnal_mrp/tank_balance/sh_smoke.lua")

function ENT:InitWeapons()
	local COLOR_WHITE = Color(255,255,255,255)

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/smoke_launcher.png")
	weapon.Ammo = 2
	weapon.Delay = 1
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.05
	weapon.UseableByAI = false
	weapon.Attack = launchSmoke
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
	self:AddWeapon( weapon )

	-- driver hatch close
	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/hatch_closed.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.DriverHatch ) then return end
		if not IsValid( base ) then return end
		base.DriverHatch:Close()
	end
	self:AddWeapon( weapon )

	-- driver hatch open
	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/hatch_opend.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.DriverHatch ) then return end
		if not IsValid( base ) then return end
		base.DriverHatch:Open()
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.DriverHatch ) then return end
		if not IsValid( base ) then return end
		base.DriverHatch:Close()
	end
	self:AddWeapon( weapon )

	self:AddGunnerWeapons()
	self:AddCommWeapons()
end

function ENT:AddGunnerWeapons()
	local COLOR_RED = Color(255,0,0,255)
	local COLOR_WHITE = Color(255,255,255,255)

	local weapon = {}
	weapon.Icon = true
	weapon.Ammo = 40
	weapon.Delay = 1
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.2

	weapon.OnThink = function( ent )
		local base = ent:GetVehicle()
		local ply = ent:GetDriver()
		if ent:GetSelectedWeapon() ~= 1 then return end
		if not IsValid( ply ) then return end

		local SwitchType = ply:lvsKeyDown( "CAR_SWAP_AMMO" )

		if ent._oldSwitchType ~= SwitchType then
			ent._oldSwitchType = SwitchType

			if SwitchType then
				base:SetUseHighExplosive( not base:GetUseHighExplosive() )
				base:PlayAnimation( "reload" )
				ent:SetHeat( 1 )
				ent:SetOverheated( true )

				if base:GetUseHighExplosive() then
					base:SetBodygroup(1, 1)
					base:TurretUpdateBallistics( base.ProjectileVelocityHighExplosive )
				else
					base:SetBodygroup(1, 0)
					base:TurretUpdateBallistics( base.ProjectileVelocityArmorPiercing )
				end

			end
		end
	end

	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment( "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread = Vector(0,0,0)
		bullet.EnableBallistics = true

		if base:GetUseHighExplosive() then
			bullet.Force	= 500
			bullet.HullSize 	= 15
			bullet.Damage	= 250
			bullet.SplashDamage = 1000
			bullet.SplashDamageRadius = 250
			bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
			bullet.SplashDamageType = DMG_BLAST
			bullet.Velocity = base.ProjectileVelocityHighExplosive
		else
			bullet.Force	= base.CannonArmorPenetration
			bullet.Force1km	= base.CannonArmorPenetration1km
			bullet.HullSize 	= 0
			bullet.Damage	= 1250
			bullet.Velocity = base.ProjectileVelocityArmorPiercing
		end

		bullet.TracerName = "lvs_tracer_cannon"
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		local PhysObj = base:GetPhysicsObject()
		if IsValid( PhysObj ) then
			PhysObj:ApplyForceOffset( -bullet.Dir * 150000, bullet.Src )
		end

		ent:TakeAmmo( 1 )

		base:PlayAnimation( "sreload" )

		if not IsValid( base.SNDTurret ) then return end

		base.SNDTurret:PlayOnce( 100 + math.cos( CurTime() + base:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end			
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			if base:GetUseHighExplosive() then
				base:PaintCrosshairSquare( MuzzlePos2D, COLOR_WHITE )
			else
				base:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )
			end

			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not base.GetUseHighExplosive then return end

		if base:GetUseHighExplosive() then
			base:TurretUpdateBallistics( base.ProjectileVelocityHighExplosive, "muzzle" )
		else
			base:TurretUpdateBallistics( base.ProjectileVelocityArmorPiercing, "muzzle" )
		end
	end
	self:AddWeapon( weapon, 2 )

	-- coaxial machinegun
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 800
	weapon.Delay = 0.1
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.25
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_coax" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread = Vector(0.01,0.01,0.01)
		bullet.TracerName = "lvs_tracer_yellow_small"
		bullet.Force	= 3900
		bullet.EnableBallistics = true
		bullet.HullSize 	= 0
		bullet.Damage	= 50
		bullet.Velocity = base.ProjectileVelocityCoaxial
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( Muzzle.Ang:Forward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )

		if not IsValid( base.SNDTurretMG ) then return end
	end
	weapon.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		if not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		if not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Stop()
	end
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_coax" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		base:TurretUpdateBallistics( base.ProjectileVelocityCoaxial, "muzzle_coax" )
	end
	self:AddWeapon( weapon, 2 )

	-- turret rotation disabler
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( false )
		end
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( true )
		end
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_coax" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end

	self:AddWeapon( weapon, 2 )

end

function ENT:AddCommWeapons()
	local COLOR_RED = Color(255,0,0,255)
	local COLOR_WHITE = Color(255,255,255,255)

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/plss.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.OnThink = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local DoorMode = base:GetDoorMode()
		local TargetValue = DoorMode >= 1 and 1 or 0
		base.SDsm = isnumber( base.SDsm ) and (base.SDsm + math.Clamp((TargetValue - base.SDsm) * 5,-1,2) * FrameTime() ) or 0
		base:SetPoseParameter("windshield", base.SDsm )

		local pod = base:GetCommSeat()

		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,base:GetTurretYaw(),0)
		Ang:Normalize()
		
		base:SetPoseParameter("comm_yaw", Ang.y )
		base:SetPoseParameter("comm_pitch", -Ang.p )
	end

	weapon.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local T = CurTime()

		if (base.NextDoor or 0) > T then return end

		local DoorMode = base:GetDoorMode() + 1

		base:SetDoorMode( DoorMode )
			
		if DoorMode == 1 then
		end
			
		if DoorMode == 2 then
			base:SetDoorMode( 0 )
		end
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "comm_sight" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

		if not self:GetCommSeat():GetThirdPersonMode() and ply:lvsKeyDown("ZOOM") then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			if (MuzzlePos2D.x > -X and MuzzlePos2D.x < X * 2) and (MuzzlePos2D.y > -Y and MuzzlePos2D.y < Y * 2) then

					local black = PERISCOPE_HALO
					local scope = PERISCOPE

					surface.SetMaterial( MarnalPackChemins.Material(black) )
					surface.SetDrawColor( 0, 0, 0, 255 )
					surface.DrawTexturedRectRotated( MuzzlePos2D.x, MuzzlePos2D.y, 112640, 31680, 0 )
			
					surface.SetMaterial( MarnalPackChemins.Material(scope) )
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.DrawTexturedRectRotated( MuzzlePos2D.x, MuzzlePos2D.y, 2400, 1200, 0 )

			else
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawRect( 0, 0, X, Y )
			end
		end
	end
	end
	self:AddWeapon( weapon, 3 )
end


ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			{ pos = Vector(152.66,-31.49,49.55), colorB = 200, colorA = 150, },
			{ pos = Vector(152.66,31.49,49.55), colorB = 200, colorA = 150, },
			{ pos = Vector(-155.75,57.73,51.39), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-155.75,-57.73,51.39), colorG = 0, colorB = 0, colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(152.66,-31.49,49.55), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(152.66,31.49,49.55), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		ProjectedTextures = {
			{ pos = Vector(152.66,-31.49,49.55), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(152.66,31.49,49.55), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
		SubMaterialID = 9,
		SubMaterialBrightness = 2,
		Sprites = {
			{ pos = Vector(152.66,-31.49,49.55), colorB = 200, colorA = 150 },
			{ pos = Vector(152.66,31.49,49.55), colorB = 200, colorA = 150 },
		},
	},

	{
		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-155.75,-57.73,51.39), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-155.75,57.73,51.39), colorG = 0, colorB = 0, colorA = 150 },
		}
	},

	{
		Trigger = "main",
		SubMaterialID = 13,
	},
}

