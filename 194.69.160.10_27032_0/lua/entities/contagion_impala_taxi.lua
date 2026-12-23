-- oink.industries
-- lua source: lua/entities/contagion_impala_taxi.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Impala Taxi"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/impala_taxi.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/impala_taxi.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/impala_taxi.png"
if CLIENT then
    ENT.HornSound = "left4dead/vehicles/sedan_horn.wav"
    ENT.StartSound = "left4dead/vehicles/sedan_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/sedan_stop.wav"
    ENT.CameraOffset = Vector( -240, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -95,30.5,-6 ), scale = 2 },
        { pos = Vector( -95,-30.5,-6 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 97, 0, 12 ), angle = Angle( -20, 0, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 97, 0, 12 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 86,28,11.5 ) },
        { offset = Vector( 86,-28,11.5 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -96,19,19 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "reverse", offset = Vector( -96,-19,19 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- brake lights
        { type = "brake", offset = Vector( -94,26.5,19 ), dir = Vector( -1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -94,-26.5,19 ), dir = Vector( -1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
        { type = "brake", offset = Vector( -96,19,19 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -96,-19,19 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -94,26.5,19 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -94,-26.5,19 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 86,28,11.5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 86,-28,11.5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 89,21,11.5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 89,-21,11.5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 86,28,11.5 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 86,-28,11.5 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
        { type = "headlight", offset = Vector( 89,21,11.5 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 89,-21,11.5 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 82,32,10.5 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 82,-32,10.5 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -94,26.5,19 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -94,-26.5,19 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_69sedan" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -5 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1000
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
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
        local randomSkin = math.random(0, 3)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 2500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3000 )
        self:SetSideTractionMin( 1500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -10,16.5,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 4, -17, -3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -26, -18, -3 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -26, 18, -3 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 56,31,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 56,-31,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -54,31,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
        } )

        self:CreateWheel( Vector(-54,-31,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
        } )        
        self:ChangeWheelRadius( 15 )
    end
	
end

