-- oink.industries
-- lua source: lua/entities/koeccgt08.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Koenigsegg CCGT"
ENT.GlideCategory = "Koenigsegg"
ENT.ChassisModel = "models/koe/koeccgt08.mdl"
ENT.ExplosionGibs = { "models/koe/koeccgt08.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/koe/koeccgt08.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -215, 0, 55 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-117.6965,21.49242,11.76063), scale = 2 },
        { pos = Vector(-117.6965,-21.49242,11.76063), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -115, 0, 28 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -65.0089, 0, 41.4035 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ),color = Color(208,249,255) },
        { offset = Vector( 114,-37,5 ),color = Color(208,249,255) },
        { offset = Vector( 114,31,5 ),color = Color(208,249,255) },
        { offset = Vector( 114,-31,5 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {	
-- brake lights 
	{ type = "brake", offset = Vector(-107.69,40.7468,36.6354), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-109.882,33.2693,36.6353), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-107.69,-40.7468,36.6354), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-109.882,-33.2693,36.6353), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
-- rear lights 
	{ type = "taillight", offset = Vector(-107.69,40.7468,36.6354), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-109.882,33.2693,36.6353), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-107.69,-40.7468,36.6354), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-109.882,-33.2693,36.6353), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
-- headlights		
	--low
        { type = "headlight", offset = Vector(98.1426,37.9561,25.7885),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(101.339,31.3565,24.3289),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },	
        { type = "headlight", offset = Vector(98.1426,-37.9561,25.7885),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(101.339,-31.3565,24.3289),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },
	--high
        { type = "headlight", offset = Vector(98.1426,37.9561,25.7885),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(101.339,31.3565,24.3289),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },	
        { type = "headlight", offset = Vector(98.1426,-37.9561,25.7885),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(101.339,-31.3565,24.3289),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },
--signals
	{ type = "signal_left", offset = Vector( 96.6031,43.5447,27.811 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
        { type = "signal_right", offset = Vector( 96.6031,-43.5447,27.811 ), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	{ type = "signal_left", offset = Vector( -104.806,48.1637,36.4874 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector( -104.806,-48.1637,36.4874 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "koeccgt08" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1000
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 3500 )

        self:SetDifferentialRatio( 1 )
        self:SetTransmissionEfficiency( 1 )
        self:SetPowerDistribution( -0.25 )
        self:SetBrakePower( 3500 )

        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 17800 ) 
        self:SetMinRPMTorque( 5200 )
        self:SetMaxRPMTorque( 9300 )

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1800 )
        self:SetSteerConeMaxAngle( 0.20 )
	self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 5500 )
        self:SetForwardTractionBias( 0.10 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 0 )
        self:SetSideTractionMax( 4500 ) 
        self:SetSideTractionMin( 1500 )

	self:SetTurboCharged( false )
	self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -8,17,6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(71.4498,42.957,22), {
            model = "models/koe/wheel_koeccgt08.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(71.4498,-42.957,22), {
            model = "models/koe/wheel_koeccgt08.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 19
        } )

        self:CreateWheel( Vector(-79.6374,45.8773,23), {
            model = "models/koe/wheel_koeccgt08.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 20
        } )

        self:CreateWheel( Vector(-79.6374,-45.8773,23), {
            model = "models/koe/wheel_koeccgt08.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.5, 1.0 ),
           useModelSize = false,
            radius = 20
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


