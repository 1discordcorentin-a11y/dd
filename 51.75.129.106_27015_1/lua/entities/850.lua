-- oink.industries
-- lua source: lua/entities/850.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW 850CSi"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/850.mdl"
ENT.ExplosionGibs = { "models/bmw/850.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/850.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -198, 0, 50 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-105.1318,26.8318,-2.29857), scale = 2 },
        { pos = Vector(-105.1318,-26.8318,-2.29857), scale = 2 },
        { pos = Vector(-105.3827,22.662,-2.30528), scale = 2 },
        { pos = Vector(-105.3827,-22.662,-2.30528), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 106, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 15 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 106, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-102.497,19.0062,19.3255), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-102.497,-19.0062,19.3255), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-102.899,18.737,15.5381), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 30 },   
	{ type = "brake", offset = Vector(-102.899,-18.737,15.5381), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 30},	
-- rear lights 
	{ type = "taillight", offset = Vector(-100.113,29.6493,14.8388), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 35 },   
	{ type = "taillight", offset = Vector(-100.113,-29.6493,14.8388), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 35},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(93.0212,23.9275,18.8155), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(93.0212,-23.9275,18.8155), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(93.0212,23.9275,18.8155), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(93.0212,-23.9275,18.8155), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
	--rear
	{ type = "signal_left", offset = Vector(-99.6702,29.8915,19.2415), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-99.6702,-29.8915,19.2415), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "850" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 5, subModelId = 1 },
        { type = "headlight", bodyGroupId = 6, subModelId = 1 },
        { type = "brake", bodyGroupId = 7, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 10, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 9, subModelId = 1 },
        { type = "reverse", bodyGroupId = 8, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1800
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
        self:SetPowerDistribution( -0.6 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3400 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3500 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -16,17,-5 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -3,-17,-5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(60.0647,33.8239,8 ), {
            model = "models/bmw/wheel_850.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(60.0647,-33.8239,8 ), {
            model = "models/bmw/wheel_850.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-59.7222,34.8239,7 ), {
            model = "models/bmw/wheel_850.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-59.7222,-34.8239,7 ), {
            model = "models/bmw/wheel_850.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 16 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


