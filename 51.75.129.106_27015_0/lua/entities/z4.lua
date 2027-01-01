-- oink.industries
-- lua source: lua/entities/z4.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW Z4 M coupe"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/z4.mdl"
ENT.ExplosionGibs = { "models/bmw/z4.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/z4.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 49 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-87.3455,22.7327,-4.87237), scale = 2 },
        { pos = Vector(-87.3455,-22.7327,-4.87237), scale = 2 },
        { pos = Vector(-87.3455,19.4301,-4.87259), scale = 2 },
        { pos = Vector(-87.3455,-19.4301,-4.87259), scale = 2 },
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
        { type = "reverse", offset = Vector(-84.2495,23.2644,15.5899), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-84.2495,-23.2644,15.5899), dir = Vector( -1, 0, 0 ), size = 10,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-85.3609,19.6326,14.839), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 20 },   
	{ type = "brake", offset = Vector(-85.3609,-19.6326,14.839), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-83.3696,26.5831,14.0663), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 30 },   
	{ type = "taillight", offset = Vector(-83.3696,-26.5831,14.0663), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 30},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(77.7854,29.3943,10.7659),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(77.7854,-29.3943,10.7659),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
        { type = "headlight", offset = Vector(80.6773,24.9429,10.7572),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(80.6773,-24.9429,10.7572),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
        { type = "headlight", offset = Vector(77.7854,29.3943,10.7659),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(77.7854,-29.3943,10.7659),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
        { type = "headlight", offset = Vector(80.6773,24.9429,10.7572),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(80.6773,-24.9429,10.7572),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
	--high
        { type = "headlight", offset = Vector(77.7854,29.3943,10.7659),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(77.7854,-29.3943,10.7659),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(80.6773,24.9429,10.7572),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(80.6773,-24.9429,10.7572),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
-- turn signals			
	{ type = "signal_left", offset = Vector(-82.3881,29.1892,14.0825), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-82.3881,-29.1892,14.0825), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "z4" )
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

        self:CreateSeat( Vector( -32,16,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -16,-17,-9 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(53.9955,32.9745,7 ), {
            model = "models/bmw/wheel_z4.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(53.9955,-32.9745,7 ), {
            model = "models/bmw/wheel_z4.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-57.1763,33.6597,8 ), {
            model = "models/bmw/wheel_z4.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-57.1763,-33.6597,8 ), {
            model = "models/bmw/wheel_z4.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.25, 0.5, 1.25 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


