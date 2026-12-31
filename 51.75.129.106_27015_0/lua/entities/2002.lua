-- oink.industries
-- lua source: lua/entities/2002.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW 2002 Turbo"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/2002.mdl"
ENT.ExplosionGibs = { "models/bmw/2002.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/2002.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-98.8833,-19.133,-2.06383), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 75, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 10 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 75, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 10 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 90,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 90,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-94.6258,21.9098,11.0221), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-94.6258,-21.9098,11.0221), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-94.9424,22.0224,9.15838), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 15 },   
	{ type = "brake", offset = Vector(-94.9424,-22.0224,9.15838), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 15},	
-- rear lights 
	{ type = "taillight", offset = Vector(-94.5657,22.2058,12.8369), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 15 },   
	{ type = "taillight", offset = Vector(-94.5657,-22.2058,12.8369), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 15},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(71.2393,24.2351,8.78562), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(71.2393,-24.2351,8.78562), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(71.2393,24.2351,8.78562), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(71.2393,-24.2351,8.78562), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
	--rear
	{ type = "signal_left", offset = Vector(-94.2299,26.89,10.9559), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-94.2299,-26.89,10.9559), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "2002" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
        { type = "brake", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 6, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 4, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1800
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

   function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.6 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3400 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3500 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -18,14,-8 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -1,-14,-8 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(47.0198,29.2956,4), {
            model = "models/bmw/wheel_2002.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.38, 0.5, 1.38 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(47.0198,-29.2956,4), {
            model = "models/bmw/wheel_2002.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.38, 0.5, 1.38 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-55.8593,29.2956,5), {
            model = "models/bmw/wheel_2002.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.38, 0.5, 1.38 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-55.8593,-29.2956,5), {
            model = "models/bmw/wheel_2002.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.38, 0.5, 1.38 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 13 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


