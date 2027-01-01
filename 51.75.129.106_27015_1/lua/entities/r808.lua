-- oink.industries
-- lua source: lua/entities/r808.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi R8"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/r808.mdl"
ENT.ExplosionGibs = { "models/audi/r808.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/r808.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -103.303,35.8162,2.76456 ), scale = 2 },
        { pos = Vector( -103.303,31.1002,2.76456 ), scale = 2 },
        { pos = Vector( -103.303,-35.8162,2.76456 ), scale = 2 },
        { pos = Vector( -103.303,-31.1002,2.76456 ), scale = 2 },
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
	{ type = "brake", offset = Vector( -97.9884,35.3556,21.6643 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -97.9884,-35.3556,21.6643 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "brake", offset = Vector( -101.762,26.3856,22.4154 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -101.762,-26.3856,22.4154 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
--rear lights 
	{ type = "taillight", offset = Vector( -97.9884,35.3556,21.6643 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -97.9884,-35.3556,21.6643 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "taillight", offset = Vector( -101.762,26.3856,22.4154 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -101.762,-26.3856,22.4154 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
--headlights		
	--low
        { type = "headlight", offset = Vector(90.0647,35.7089,13.9811),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(90.0647,-35.7089,13.9811),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	--high
        { type = "headlight", offset = Vector(90.0647,35.7089,13.9811),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(90.0647,-35.7089,13.9811),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				
--signals			
	{ type = "signal_left", offset = Vector( 96.143,29.9525,8.0932 ), dir = Vector( 1, 0, 0 ),color = Color(255,93,0), size = 11 },
        { type = "signal_right", offset = Vector( 96.143,-29.9525,8.0932 ), dir = Vector( 1, 0, 0 ),color = Color(255,93,0), size = 11 },
	{ type = "signal_left", offset = Vector( -97.01,33.0547,17.1503 ), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 11 },
        { type = "signal_right", offset = Vector( -97.01,-33.0547,17.1503 ), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 11 },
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
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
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
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -10,19,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -1,-19,-7), Angle( 0, -90, 12 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 60.8218,40.1506,11 ), {
            model = "models/audi/wheel_r8.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 60.8218,-40.1506,11 ), {
            model = "models/audi/wheel_r8.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -72.0574,39.1506,11 ), {
            model = "models/audi/wheel_r8.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
			radius = 18
        } )

        self:CreateWheel( Vector( -72.0574,-39.1506,11 ), {
            model = "models/audi/wheel_r8.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
			radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


