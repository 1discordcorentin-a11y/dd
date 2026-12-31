-- oink.industries
-- lua source: lua/entities/009.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "#007 Aston Martin DBR9"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/009.mdl"
ENT.ExplosionGibs = { "models/astonmartin/009.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/009.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -225, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( 3.62901,44.5038,-7.61845 ), scale = 2 },
        { pos = Vector( 3.62901,-44.5038,-7.61845 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 119,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 119,-25,8 ),color = Color(208,249,255) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "db9" )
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
		
        self:SetSuspensionLength( 8 )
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
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -28,18,-9), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )     

        self:CreateWheel( Vector( 68.0259,39.5601,5 ), {
            model = "models/astonmartin/wheel_007.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( 68.0259,-39.5601,5 ), {
            model = "models/astonmartin/wheel_007.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 18
        } )

        self:CreateWheel( Vector( -67.1974,37.9896,6 ), {
            model = "models/astonmartin/wheel_007.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
			radius = 19
        } )

        self:CreateWheel( Vector( -67.1974,-37.9896,6 ), {
            model = "models/astonmartin/wheel_007.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
			radius = 19
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


