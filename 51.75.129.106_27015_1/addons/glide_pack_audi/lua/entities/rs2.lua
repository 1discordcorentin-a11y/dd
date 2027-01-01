-- oink.industries
-- lua source: addons/glide_pack_audi/lua/entities/rs2.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi RS2 Avant"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/rs2.mdl"
ENT.ExplosionGibs = { "models/audi/rs2.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/rs2.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 46 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -90.9509,19.0937,-6.66124 ), scale = 2 },
        { pos = Vector( -90.9509,15.5785,-6.66124 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 101, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 )},
        { offset = Vector( 96,-25,8 )},
    }

    ENT.LightSprites = {
--reverse lights
        { type = "reverse", offset = Vector( -95.7418,14.2326,13.2065 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -95.7418,-14.2326,13.2065 ), dir = Vector( -1, 0, 0 ), size = 15 },
--brake lights 
	{ type = "brake", offset = Vector( -87.3057,28.8739,13.8776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -87.3057,-28.8739,13.8776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -90.9122,19.7002,13.8406 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
	{ type = "brake", offset = Vector( -90.9122,-19.7002,13.8406 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
--rear lights 
	{ type = "taillight", offset = Vector( -87.3057,28.8739,13.8776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
        { type = "taillight", offset = Vector( -87.3057,-28.8739,13.8776 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 35 },
--headlights		
	--low
        { type = "headlight", offset = Vector(88.8213,22.5746,10.9553), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(88.8213,-22.5746,10.9553), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(88.8213,22.5746,10.9553), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(88.8213,-22.5746,10.9553), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
--signals			
	{ type = "signal_left", offset = Vector( 92.4729,23.3936,3.568 ), dir = Vector( 1, 0, 0 ),color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector( 92.4729,-23.3936,3.568 ), dir = Vector( 1, 0, 0 ),color = Color(255,93,0), size = 20 },
	{ type = "signal_left", offset = Vector( -90.9122,19.7002,13.8406 ), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector( -90.9122,-19.7002,13.8406 ), dir = Vector( -1, 0, 0 ),color = Color(255,0,0), size = 25 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "rs2" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 2000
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

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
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

		self:CreateSeat( Vector( -8,14,-11), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( 2,-14,-11), Angle( 0, -90, 16 ), Vector( 40, 80, 0 ), true )
		self:CreateSeat( Vector( -30,14,-11), Angle( 0, -90, 16 ), Vector( 40, 80, 0 ), true )
		self:CreateSeat( Vector( -30,-14,-11), Angle( 0, -90, 16 ), Vector( 40, 80, 0 ), true )      

        self:CreateWheel( Vector( 55.7217,29.6312,4 ), {
            model = "models/audi/wheel_rs2.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 55.7217,-29.6312,4 ), {
            model = "models/audi/wheel_rs2.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -53.025,29.2664,3 ), {
            model = "models/audi/wheel_rs2.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector( -53.025,-29.2664,3 ), {
            model = "models/audi/wheel_rs2.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 14 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


