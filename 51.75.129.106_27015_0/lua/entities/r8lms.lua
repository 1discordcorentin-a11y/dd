-- oink.industries
-- lua source: lua/entities/r8lms.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi R8 LMS"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/r8lms.mdl"
ENT.ExplosionGibs = { "models/audi/r8lms.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/r8lms.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -104.71,26.656,2.06003 ), scale = 2 },
        { pos = Vector( -104.71,-26.656,2.06003 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 116,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 116,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -94.7549,40.2039,21.6772 ), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector( -94.7549,-40.2039,21.6772 ), dir = Vector( -1, 0, 0 ), size = 10 },
--brake
	{ type = "brake", offset = Vector( -96.1342,35.6309,21.7089 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -96.1342,-35.6309,21.7089 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "brake", offset = Vector( -100.01,25.9393,22.5086 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -100.01,-25.9393,22.5086 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
--rear lights 
	{ type = "taillight", offset = Vector( -96.1342,35.6309,21.7089 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -96.1342,-35.6309,21.7089 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "taillight", offset = Vector( -101.762,25.9393,22.5086 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -101.762,-25.9393,22.5086 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
--headlights		
	--low
        { type = "headlight", offset = Vector(87.0932,34.5888,11.9256),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(87.0932,-34.5888,11.9256),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	--high
        { type = "headlight", offset = Vector(87.0932,34.5888,11.9256),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(87.0932,-34.5888,11.9256),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				 
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "r8" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1200
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( true ) 

		self:CreateSeat( Vector( -10,17,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )    

        self:CreateWheel( Vector( 59.1499,37.1506,9 ), {
            model = "models/audi/wheel_r8lms.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 59.1499,-37.1506,9 ), {
            model = "models/audi/wheel_r8lms.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -70.0574,39.1506,11 ), {
            model = "models/audi/wheel_r8lms.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
			radius = 18
        } )

        self:CreateWheel( Vector( -70.0574,-39.1506,11 ), {
            model = "models/audi/wheel_r8lms.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
			radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


