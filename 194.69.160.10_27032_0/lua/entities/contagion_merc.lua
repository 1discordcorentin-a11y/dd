-- oink.industries
-- lua source: lua/entities/contagion_merc.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Merc"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/merc.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/merc.mdl" }
ENT.Author = "Renafox, Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/merc.png"
if CLIENT then
    ENT.HornSound = "left4dead/vehicles/sedan_horn.wav"
    ENT.StartSound = "left4dead/vehicles/sedan_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/sedan_stop.wav"
    ENT.CameraOffset = Vector( -260, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, 10 ), angle = Angle( -20, 0, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, 10 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 99,27,10 ) },
        { offset = Vector( 99,-27,10 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -111,26,17 ), dir = Vector( -1, 0, 0 ), size = 60, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "reverse", offset = Vector( -111,-26,17 ), dir = Vector( -1, 0, 0 ), size = 60, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- brake lights
        { type = "brake", offset = Vector( -111,28,13 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -111,-28,13 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -111,28,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -111,-28,13 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 99,27,10 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 99,-27,10 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 99,27,10 ), dir = Vector( 1, 0, 0 ), size = 120, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 99,-27,10 ), dir = Vector( 1, 0, 0 ), size = 120, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 96,34,10 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 96,-34,10 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -109,32.5,16 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -109,-32.5,16 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "experiment-monstrociti" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -5 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1200
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
	ENT.StartupTime	= 1.8	
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.9,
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
        self:SetSpringDamper( 1600 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 2500 )
        self:SetSideTractionMin( 1500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -10,16.5,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 4, -17, -3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -26, -18, -3 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -26, 18, -3 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 70,38,4 ), {
            model = "models/glide/contagion/merc_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 70,-38,4 ), {
            model = "models/glide/contagion/merc_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -62,38,4 ), {
            model = "models/glide/contagion/merc_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )

        self:CreateWheel( Vector( -62,-38,4 ), {
            model = "models/glide/contagion/merc_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )        
        self:ChangeWheelRadius( 15 )
    end
	
end

