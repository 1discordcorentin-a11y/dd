-- oink.industries
-- lua source: lua/entities/contagion_cvpi.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Crown Victoria Police Interceptor"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/cvpi.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/cvpi.mdl" }
ENT.Author = "Renafox, Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/cvpi.png"
if CLIENT then
    ENT.HornSound = "left4dead/vehicles/vic_horn.wav"
    ENT.StartSound = "left4dead/vehicles/vic_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/vic_stop.wav"
    ENT.CameraOffset = Vector( -260, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 104, 0, 10 ), angle = Angle( -20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 104, 0, 10 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 101,17,10 ) },
        { offset = Vector( 101,-17,10 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -107,28,10 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -107,-28,10 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -107,28,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -107,-28,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 101,17,10 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 101,-17,10 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 101,17,10 ), dir = Vector( 1, 0, 0 ), size = 120, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 101,-17,10 ), dir = Vector( 1, 0, 0 ), size = 120, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--rear
		{ type = "signal_left", offset = Vector( -106,32.5,10 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -106,-32.5,10 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_vic" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1350
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 20
    ENT.UnflipForce = 50
	ENT.StartupTime	= 2.3	
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.7,
            [2] = 1.0,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.45,
            [6] = 0.2
        }
    end

    function ENT:CreateFeatures()
        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 2500 )

        self:SetMinRPMTorque( 2000 )
        self:SetMaxRPMTorque( 2500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 2500 )
        self:SetSteerConeMaxAngle( 0.50 )
		self:SetCounterSteer ( 0.1 )

        self:SetForwardTractionMax( 2500 )
        self:SetSideTractionMultiplier( 70 )
        self:SetSideTractionMaxAng( 15 )
        self:SetSideTractionMax( 1000 )
        self:SetSideTractionMin( 4000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -14,17,-8 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 4, -17, -4 ), Angle( 0, -90, 24 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -33, -18, -5 ), Angle( 0, -90, 28 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -33, 18, -5 ), Angle( 0, -90, 28 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 64,38,4 ), {
            model = "models/glide/contagion/cvpi_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 64,-38,4 ), {
            model = "models/glide/contagion/cvpi_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -57,38,4 ), {
            model = "models/glide/contagion/cvpi_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
        } )

        self:CreateWheel( Vector( -57,-38,4 ), {
            model = "models/glide/contagion/cvpi_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
        } )        
        self:ChangeWheelRadius( 14 )
    end
	
end

