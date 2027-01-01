-- oink.industries
-- lua source: lua/entities/mantide.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bertone Mantide"
ENT.GlideCategory = "Bertone"
ENT.ChassisModel = "models/bertone/mantide.mdl"
ENT.ExplosionGibs = { "models/bertone/mantide.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/mantide.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -99.2103,7.60563,0.526031 ), scale = 2 },
        { pos = Vector( -99.2103,-7.60563,0.526031 ), scale = 2 },
        { pos = Vector( -99.2087,-3.02398,0.526031 ), scale = 2 },
        { pos = Vector( -99.2087,3.02398,0.526031 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110,26.9267,20),color = Color(208,249,255) },
        { offset = Vector( 110,-26.9267,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--brake
	{ type = "brake", offset = Vector( -92.5741,30.201,22.9715 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector( -92.5741,-30.201,22.9715 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
-- rear lights 
	{ type = "taillight", offset = Vector( -92.5741,30.201,22.9715 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "taillight", offset = Vector( -92.5741,-30.201,22.9715 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(86.0824,32.966,7.29941),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(86.0824,-32.966,7.29941),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
        { type = "headlight", offset = Vector(83.1833,34.709,13.0623),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(83.1833,-34.709,13.0623),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	--high
        { type = "headlight", offset = Vector(86.0824,32.966,7.29941),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(86.0824,-32.966,7.29941),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(83.1833,34.709,13.0623),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(83.1833,-34.709,13.0623),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },						
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "mantide" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "brake_or_taillight", bodyGroupId = 5, subModelId = 1 },
        { type = "headlight", bodyGroupId = 4, subModelId = 1 }, -- Headlights
        { type = "signal_left", bodyGroupId = 6, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 7, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1400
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
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -25,19,-5), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -25,-19,-5), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 60.7966,35.3096,11 ), {
            model = "models/bertone/wheel_mantide.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 60.7966,-35.3096,11 ), {
            model = "models/bertone/wheel_mantide.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -65.9831,36.3645,11 ), {
            model = "models/bertone/wheel_mantide.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -65.9831,-36.3645,11 ), {
            model = "models/bertone/wheel_mantide.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.2, 0.5, 1.2 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


