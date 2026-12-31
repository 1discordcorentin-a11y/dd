-- oink.industries
-- lua source: lua/entities/rs6.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi RS6'03"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/rs6.mdl"
ENT.ExplosionGibs = { "models/audi/rs6.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/rs6.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -97.019,20.0259,-5.1118 ), scale = 2 },
        { pos = Vector( -97.019,-20.0259,-5.1118 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 85,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 85,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--reverse lights
        { type = "reverse", offset = Vector( -89.566,27.0636,16.2041 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -89.566,-27.0636,16.2041 ), dir = Vector( -1, 0, 0 ), size = 15 },
--brake lights 
	{ type = "brake", offset = Vector( -91.497,26.674,13.6002 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -91.497,-26.674,13.6002 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 20 },
--rear lights 
	{ type = "taillight", offset = Vector( -88.729,27.4215,18.9431 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "taillight", offset = Vector( -88.729,-27.4215,18.9431 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 30 },
--headlights		
	--low
        { type = "headlight", offset = Vector(87.379,24.5761,9.2997),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.379,-24.5761,9.2997),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(87.379,24.5761,9.2997),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(87.379,-24.5761,9.2997),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },				
--signals			
	{ type = "signal_left", offset = Vector( -88.729,27.4215,18.9431 ), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 20 },
        { type = "signal_right", offset = Vector( -88.729,-27.4215,18.9431 ), dir = Vector( -1, -1, 0 ),color = Color(255,0,0), size = 20 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "rs6" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1800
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


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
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

		self:CreateSeat( Vector( -6,15,-10), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( 13,-15,-10), Angle( 0, -90, 16 ), Vector( 40, 80, 0 ), true )   
		self:CreateSeat( Vector( -32,15,-10), Angle( 0, -90, 16 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -32,-15,-10), Angle( 0, -90, 16 ), Vector( 40, 80, 0 ), true )  

        self:CreateWheel( Vector( 57.0345,31.6596,3 ), {
            model = "models/audi/wheel_rs6.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.37, 0.5, 1.37 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 57.0345,-31.6596,3 ), {
            model = "models/audi/wheel_rs6.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.37, 0.5, 1.37 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -54.4312,32.6596,3 ), {
            model = "models/audi/wheel_rs6.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.37, 0.5, 1.37 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector( -54.4312,-32.6596,3 ), {
            model = "models/audi/wheel_rs6.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.37, 0.5, 1.37 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 14 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


