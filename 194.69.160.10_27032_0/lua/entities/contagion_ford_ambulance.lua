-- oink.industries
-- lua source: lua/entities/contagion_ford_ambulance.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Ford Ambulance"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/ford_ambulance.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/ford_ambulance.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/ford_ambulance.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.SirenLoopSound = "left4dead/vehicles/van_ambulance_wail.wav"
    ENT.SirenLoopAltSound = "left4dead/vehicles/van_ambulance_hilo.wav"
    ENT.SirenInterruptSound = ""
    ENT.HornSound = "left4dead/vehicles/van_horn.wav"
    ENT.StartSound = "left4dead/vehicles/van_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/van_stop.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.CameraOffset = Vector( -300, 0, 85 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -108,24,1 ), scale = 2 },
        { pos = Vector( -108,-24,1 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 115, 0, 24 ), angle = Angle( -20, 0, 0 ), width = 30 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 115, 0, 24 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 112,32,26 ) },
        { offset = Vector( 112,-32,26 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -112,35,31 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -112,-35,31 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
        { type = "brake", offset = Vector( -112,35,35 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -112,-35,35 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -112,35,31 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -112,-35,31 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
		{ type = "taillight", offset = Vector( -112,35,35 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -112,-35,35 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 112,32,26 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 112,-32,26 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 112,32,26 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 112,-32,26 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals				
		--front
		{ type = "signal_left", offset = Vector( 106,39,26 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 106,-39,26 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -112,35,27 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -112,-35,27 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 45,-22,83 ), time = 0.0, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 45,-22,83 ), time = 0.25, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 45,-13,83 ), time = 0.0, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 45,-13,83 ), time = 0.25, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 57,0,73 ), time = 0.0, size = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 57,0,73 ), time = 0.5, size = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 22,34,74 ), time = 0.0, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 22,34,74 ), time = 0.5, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 22,-34,74 ), time = 0.0, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 22,-34,74 ), time = 0.5, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -84,34,74 ), time = 0.0, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -84,34,74 ), time = 0.5, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -84,-34,74 ), time = 0.0, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -84,-34,74 ), time = 0.5, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -111,8,74 ), time = 0.0, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -111,8,74 ), time = 0.5, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -111,-8,74 ), time = 0.0, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -111,-8,74 ), time = 0.5, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        -- (orange) lights
        { offset = Vector( 45,22,83 ), time = 0.5, size = 80, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 45,22,83 ), time = 0.75, size = 80, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 45,13,83 ), time = 0.5, size = 80, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 45,13,83 ), time = 0.75, size = 80, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 57,13,73 ), time = 0.25, size = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 57,13,73 ), time = 0.75, size = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 57,-13,73 ), time = 0.25, size = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 57,-13,73 ), time = 0.75, size = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 9,34,74 ), time = 0.25, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 9,34,74 ), time = 0.75, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 9,-34,74 ), time = 0.25, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 9,-34,74 ), time = 0.75, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -96,34,74 ), time = 0.25, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -96,34,74 ), time = 0.75, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -96,-34,74 ), time = 0.25, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -96,-34,74 ), time = 0.75, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -111,21,74 ), time = 0.25, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -111,21,74 ), time = 0.75, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -111,-21,74 ), time = 0.25, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -111,-21,74 ), time = 0.75, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_van" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 25, 0, 5 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1750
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
		
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier( 60 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 38,23,13 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 50, -22, 15 ), Angle( 0, -90, 12 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -20, -24, 15 ), Angle( 0, 0, 8 ), Vector( -138.0,-80,50 ), true )
		self:CreateSeat( Vector( -20, 24, 15 ), Angle( 0, 180, 8 ), Vector( -138.0,80,50  ), true )
		self:CreateSeat( Vector( -80, -24, 15 ), Angle( 0, 0, 8 ), Vector( -138.0,-80,50 ), true )
		self:CreateSeat( Vector( -80, 24, 15 ), Angle( 0, 180, 8 ), Vector( -138.0,80,50  ), true )

        self:CreateWheel( Vector( 87,38,12 ), {
            model = "models/glide/contagion/ford_ambulance_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 87,-38,12 ), {
            model = "models/glide/contagion/ford_ambulance_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -53,38,12 ), {
            model = "models/glide/contagion/ford_ambulance_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -53,-38,12 ), {
            model = "models/glide/contagion/ford_ambulance_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end

