-- oink.industries
-- lua source: lua/entities/quatro.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi Sport Quattro"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/quatro.mdl"
ENT.ExplosionGibs = { "models/audi/quatro.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/quatro.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -83.041,14.2608,-3.01463 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ) },
        { offset = Vector( 96,-25,8 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -89.5831,32.5391,13.4605 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -89.5831,-32.5391,13.4605 ), dir = Vector( -1, 0, 0 ), size = 15 },
--brake
	{ type = "brake", offset = Vector( -91.5831,29,11.8589 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -91.5831,-29,11.8589 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
-- rear lights 
	{ type = "taillight", offset = Vector( -91.5831,33,11.8589 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -91.5831,-33,11.8589 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(89.7495,27.4365,10.5186), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(89.7495,-27.4365,10.5186), dir = Vector( 1, 0, 0 ), size = 20  },	
	--high
        { type = "headlight", offset = Vector(89.7495,27.4365,10.5186), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(89.7495,-27.4365,10.5186), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
--signals				
	{ type = "signal_left", offset = Vector( -91.729,30.4215,17.9431 ), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector( -91.729,-30.4215,17.9431 ), dir = Vector( -1, -1, 0 ),color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "quatro" )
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
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 1500 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 8500 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 25 )
        self:SetSteerConeMaxSpeed( 2200 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.18 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3700 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -15,14,-4.5), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -5,-14,-4.5), Angle( 0, -90, 16 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 49.9948,34.3851,7 ), {
            model = "models/audi/wheel_quatro.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 15
        } )

        self:CreateWheel( Vector( 49.9948,-34.3851,7 ), {
            model = "models/audi/wheel_quatro.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 15
        } )

        self:CreateWheel( Vector( -50.8767,35.3851,7 ), {
            model = "models/audi/wheel_quatro.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
			radius = 15
        } )

        self:CreateWheel( Vector( -50.8767,-35.3851,7 ), {
            model = "models/audi/wheel_quatro.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
			radius = 15
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


