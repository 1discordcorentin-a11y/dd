-- oink.industries
-- lua source: addons/glide_pack_audi/lua/entities/ttrs.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi TT RS"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/ttrs.mdl"
ENT.ExplosionGibs = { "models/audi/ttrs.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/ttrs.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -88.4958,24.0552,-3.83553 ), scale = 2 },
        { pos = Vector( -88.4958,-24.0552,-3.83553 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 80,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 80,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -81.8502,22.6271,16.1644 ), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector( -81.8502,-22.6271,16.1644 ), dir = Vector( -1, 0, 0 ), size = 10 },
--brake
	{ type = "brake", offset = Vector( -73.1283,30.8125,17.8344 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -73.1283,-30.8125,17.8344 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -75.7336,26.1998,18.7949 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -75.7336,-26.1998,18.7949 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
-- rear lights 
	{ type = "taillight", offset = Vector( -73.1283,30.8125,17.8344 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -73.1283,-30.8125,17.8344 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -75.7336,26.1998,18.7949 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -75.7336,-26.1998,18.7949 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(74.3029,30.3447,12.3585),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(74.3029,-30.3447,12.3585),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(74.3029,30.3447,12.3585),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(74.3029,-30.3447,12.3585),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },				
-- turn signals			
	{ type = "signal_left", offset = Vector( 76.6841,25.1922,12.1823 ), dir = Vector( 1, 0, 0 ),size = 15,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( -81.3537,26.6828,15.7913 ), dir = Vector( -1, 0, 0 ),size = 15,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 76.6841,-25.1922,12.1823 ), dir = Vector( 1, 0, 0 ),size = 15,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( -81.3537,-26.6828,15.7913 ), dir = Vector( -1, 0, 0 ),size = 15,color = Color(255,93,0)},
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "ttrs" )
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
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 8000 )

        self:SetMinRPMTorque( 12000 )
        self:SetMaxRPMTorque( 15000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1200 )
        self:SetSteerConeMaxAngle( 0.30 )
	    self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )  

		self:CreateSeat( Vector( -15,16,-9), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -15,-16,-9), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )     

        self:CreateWheel( Vector( 50.7259,34.383,7 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.22, 0.5, 1.22 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 50.7259,-34.383,7 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.22, 0.5, 1.22 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -55.6312,34.5645,7 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.22, 0.5, 1.22 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector( -55.6312,-34.5645,7 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.22, 0.5, 1.22 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 12 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


