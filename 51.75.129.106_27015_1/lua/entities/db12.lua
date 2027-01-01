-- oink.industries
-- lua source: lua/entities/db12.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin DB12 Volante"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/db12.mdl"
ENT.ExplosionGibs = { "models/astonmartin/db12.mdl" }
ENT.Author = "CSR2"
ENT.IconOverride = "materials/entities/db12.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 55 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -87.9034,26.9474,11.3044 ), scale = 2 },
        { pos = Vector( -87.9034,-26.9474,11.3044 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 115.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 115.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--reverse
        { type = "reverse", offset = Vector( -98.7053,0,10.099 ), dir = Vector( -1, 0, 0 ), size = 15 },
--brake
	{ type = "brake", offset = Vector( -82.3054,33.7803,29.4905 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
        { type = "brake", offset = Vector( -80.3994,34.8153,29.1869 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "brake", offset = Vector( -82.3054,-33.7803,29.4905 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
        { type = "brake", offset = Vector( -80.3994,-34.8153,29.1869 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
--rear lights 
	{ type = "taillight", offset = Vector( -82.3054,33.7803,29.4905 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
        { type = "taillight", offset = Vector( -80.3994,34.8153,29.1869 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
	{ type = "taillight", offset = Vector( -82.3054,-33.7803,29.4905 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
        { type = "taillight", offset = Vector( -80.3994,-34.8153,29.1869 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 6 },
--headlights		
        { type = "headlight", offset = Vector(78.8102,32.3254,23.7152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(80.8053,28.2877,22.8386),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(78.8102,32.3254,23.7152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(80.8053,28.2877,22.8386),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},	
        { type = "headlight", offset = Vector(78.8102,-32.3254,23.7152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(80.8053,-28.2877,22.8386),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(78.8102,-32.3254,23.7152),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(80.8053,-28.2877,22.8386),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},					
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "v12" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 800
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 5500 )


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

		self:CreateSeat( Vector( -22,16,1), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -12,-16,1), Angle( 0, -90, 16 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 58.1438,34.3445,14 ), {
            model = "models/astonmartin/wheel_db12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.4, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 58.1438,-34.3445,14 ), {
            model = "models/astonmartin/wheel_db12.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.4, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -59.0686,34.7825,13 ), {
            model = "models/astonmartin/wheel_db12.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.4, 1.15 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -59.0686,-34.7825,13 ), {
            model = "models/astonmartin/wheel_db12.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.4, 1.15 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


