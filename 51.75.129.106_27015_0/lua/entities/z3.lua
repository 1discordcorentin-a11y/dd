-- oink.industries
-- lua source: lua/entities/z3.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW Z3 M coupe"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/z3.mdl"
ENT.ExplosionGibs = { "models/bmw/z3.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/z3.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 49 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-91.0185,12.5035,-4.94995), scale = 2 },
        { pos = Vector(-91.0185,-12.5035,-4.94995), scale = 2 },
        { pos = Vector(-91.0185,15.9826,-4.963171), scale = 2 },
        { pos = Vector(-91.0185,-15.9826,-4.96317), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 89, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 89, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 84,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 84,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-87.9436,21.2795,13.9987), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-87.9436,-21.2795,13.9987), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-86.4849,27.8403,12.6056), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 33 },   
	{ type = "brake", offset = Vector(-86.4849,-27.8403,12.6056), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 33},	
-- rear lights 
	{ type = "taillight", offset = Vector(-86.4849,27.8403,12.6056), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 35 },   
	{ type = "taillight", offset = Vector(-86.4849,-27.8403,12.6056), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 35},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(78.5812,25.0384,9.00708),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(78.5812,-25.0384,9.00708),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
        { type = "headlight", offset = Vector(81.8347,18.0933,9.0498),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(81.8347,-18.0933,9.0498),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
	--high
        { type = "headlight", offset = Vector(78.5812,25.0384,9.00708),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(78.5812,-25.0384,9.00708),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(81.8347,18.0933,9.0498),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(81.8347,-18.0933,9.0498),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "z3" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

	    ENT.LightBodygroups = {
        { type = "brake_or_taillight", bodyGroupId = 8, subModelId = 1 },
        { type = "headlight", bodyGroupId = 7, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 9, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 10, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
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
        self:SetPowerDistribution( -0.5 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 15000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3600 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -32,14,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -6,-17,-7 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(55.8357,30.312,7 ), {
            model = "models/bmw/wheel_z3.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(55.8357,-30.312,7 ), {
            model = "models/bmw/wheel_z3.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-57.6696,33.3591,7 ), {
            model = "models/bmw/wheel_z3.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-57.6696,-33.3591,7 ), {
            model = "models/bmw/wheel_z3.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


