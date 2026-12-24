-- oink.industries
-- lua source: lua/entities/contagion_loading_truck03.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Loading Truck Flatbed Long"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/loading_truck03.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/loading_truck03.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/loading_truck03.png"
ENT.MaxChassisHealth = 2000
if CLIENT then
    ENT.HornSound = "left4dead/vehicles/apcat_horn.wav"
    ENT.StartSound = "left4dead/vehicles/fire_truck_ignition_start.wav"
    ENT.StoppedSound = "vehicles/SHUT_DOWN_1.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -600, 0, 120 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( -267,52,16 ), angle = Angle( 0, -70, 0 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 171, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 40 },
        { offset = Vector( 170, 0, 21 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 171, 0, 17 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 155,39,18 ) },
        { offset = Vector( 155,-39,18 ) },
    }

    ENT.LightSprites = {
-- headlights		
	--low
        { type = "headlight", offset = Vector( 155,39,18 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 155,-39,18 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 160,32,17 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 160,-32,17 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 155,39,18 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 155,-39,18 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
        { type = "headlight", offset = Vector( 160,32,17 ), dir = Vector( 1, 0, 0 ), size = 80, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 160,-32,17 ), dir = Vector( 1, 0, 0 ), size = 80, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_truck_nuke" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( -45, 0, -5 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 2000
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 5
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.5,
            [2] = 1.0,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.45,
            [6] = 0.2
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        local randomSkin = math.random(0, 7)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1800 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2000 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 700 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 1500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 64,15.5,22 ), Angle( 0, -90, 0 ), Vector( 50.0,80,50 ), true )
		
        self:CreateSeat( Vector( 78, -18, 25 ), Angle( 0, -90, 8 ), Vector( 50.0,-80,50 ), true )       

        self:CreateWheel( Vector( 130,43,0 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 130,-43,0 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -95,42,0 ), {
            model = "models/glide/contagion/fire_truck_wheel_back.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -95,-42,0 ), {
            model = "models/glide/contagion/fire_truck_wheel_back.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )     
        self:CreateWheel( Vector( -198,42,0 ), {
            model = "models/glide/contagion/fire_truck_wheel_back.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -198,-42,0 ), {
            model = "models/glide/contagion/fire_truck_wheel_back.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )  		
        self:ChangeWheelRadius( 21 )
    end
	
end

