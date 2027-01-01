-- oink.industries
-- lua source: lua/entities/135.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW 135i Coupé"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/135.mdl"
ENT.ExplosionGibs = { "models/bmw/135.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/135.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 47 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20

    ENT.EngineSmokeStrips = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 27 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-85.3461,20.9645,13.8576), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-85.3461,-20.9645,13.8576), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-84.3209,20.9646,16.462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20 },   
	{ type = "brake", offset = Vector(-84.3209,-20.9646,16.462), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-78.9658,29.331,17.76), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },   
	{ type = "taillight", offset = Vector(-78.9658,-29.331,17.76), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-82.878,26.036,17.7887), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },   
	{ type = "taillight", offset = Vector(-82.878,-26.036,17.7887), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(82.1252,25.0682,10.8228),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(82.1252,-25.0682,10.8228),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
        { type = "headlight", offset = Vector(84.424,19.4591,10.9073),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(84.424,-19.4591,10.9073),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(82.1252,25.0682,10.8228),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(82.1252,-25.0682,10.8228),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },
        { type = "headlight", offset = Vector(84.424,19.4591,10.9073),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(84.424,-19.4591,10.9073),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },				
-- turn signals			
	{ type = "signal_left", offset = Vector(-82.4257,27.2789,13.8577), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-82.4257,-27.2789,13.8577), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "135" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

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

        self:CreateSeat( Vector( -17,16,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -10,-16,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )       

        self:CreateWheel( Vector(60.8808,29.5039,6), {
            model = "models/bmw/wheel_135.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(60.8808,-29.5039,6), {
            model = "models/bmw/wheel_135.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-53.5368,31.5085,6), {
            model = "models/bmw/wheel_135.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-53.5368,-31.5085,6), {
            model = "models/bmw/wheel_135.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 14.8 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


