-- oink.industries
-- lua source: addons/glide_pack_bmw/lua/entities/m4.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M4 Competition Coupé"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m4.mdl"
ENT.ExplosionGibs = { "models/bmw/m4.mdl" }
ENT.Author = "CSR 3"
ENT.IconOverride = "materials/entities/m4.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -190, 0, 55 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-99.9657,16.5177,7.94694), scale = 2 },
        { pos = Vector(-99.9657,-16.5177,7.94694), scale = 2 },
        { pos = Vector(-100.516,11.7427,7.94694), scale = 2 },
        { pos = Vector(-100.516,-11.7427,7.94694), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 23 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 94,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 94,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-96.4711,21.1573,31.1686), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-96.4711,-21.1573,31.1686), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-91.7768,32.2155,31.4846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 33 },   
	{ type = "brake", offset = Vector(-91.7768,-32.2155,31.4846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 33},	
-- rear lights 
	{ type = "taillight", offset = Vector(-91.7768,32.2155,31.4846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 35 },   
	{ type = "taillight", offset = Vector(-91.7768,-32.2155,31.4846), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 35},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.6681,31.5761,22.7289),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.6681,-31.5761,22.7289),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
        { type = "headlight", offset = Vector(92.3407,24.6744,22.0949),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(92.3407,-24.6744,22.0949),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
	--high
        { type = "headlight", offset = Vector(87.6681,31.5761,22.7289),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(87.6681,-31.5761,22.7289),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },	
        { type = "headlight", offset = Vector(92.3407,24.6744,22.0949),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(92.3407,-24.6744,22.0949),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "q7" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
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
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 1 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 8000 )

        self:SetMinRPMTorque( 8000 )
        self:SetMaxRPMTorque( 12000 )
        self:SetMinRPM( 1500 ) 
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
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -18,16,3 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -6,-16,3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(66.073,32.3868,14 ), {
            model = "models/bmw/wheel_m4.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(66.073,-32.3868,14 ), {
            model = "models/bmw/wheel_m4.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-57.0928,33.1938,14 ), {
            model = "models/bmw/wheel_m4.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-57.0928,-33.1938,14 ), {
            model = "models/bmw/wheel_m4.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.5, 1.16 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 16 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


