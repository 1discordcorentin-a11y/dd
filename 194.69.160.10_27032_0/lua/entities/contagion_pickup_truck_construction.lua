-- oink.industries
-- lua source: lua/entities/contagion_pickup_truck_construction.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Pickup Truck Construction"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/pickup_truck_construction.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/pickup_truck_construction.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/pickup_truck_construction.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.SirenLoopSound = ""
    ENT.SirenLoopAltSound = ""
    ENT.SirenInterruptSound = ""
    ENT.HornSound = "left4dead/vehicles/hatch_horn.wav"
    ENT.StartSound = "left4dead/vehicles/pickup78_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/pickup78_stop.wav"
    ENT.CameraOffset = Vector( -280, 0, 65 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -101,37,-1 ), angle = Angle( -10, -60, 0 ), scale = 2 },
        { pos = Vector( -101,-37,-1 ), angle = Angle( -10, 60, 0 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 112, 0, 20 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 112, 0, 20 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 99,35,19 ) },
        { offset = Vector( 99,-35,19 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -108,34.5,20 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "reverse", offset = Vector( -108,-34.5,20 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- brake lights
        { type = "brake", offset = Vector( -108,35,25 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -108,-35,25 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -108,35,25 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -108,-35,25 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 99,35,19 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 99,-35,19 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 103,29,19 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 103,-29,19 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 99,35,19 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 99,-35,19 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
        { type = "headlight", offset = Vector( 103,29,19 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 103,-29,19 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 95,37,18 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 95,-37,18 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -108,34.5,20 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -108,-34.5,20 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        --roof
		{ type = "signal_left", offset = Vector( -29,24,68.5 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -29,-24,68.5 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		{ type = "signal_left", offset = Vector( -35,24,68.5 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -35,-24,68.5 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },

		{ type = "signal_left", offset = Vector( -29,12,68.5 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -29,-11,68.5 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		{ type = "signal_left", offset = Vector( -35,12,68.5 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -35,-11,68.5 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },

		{ type = "signal_left", offset = Vector( -29,4,68.5 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -29,-3.5,68.5 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		{ type = "signal_left", offset = Vector( -35,4,68.5 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -35,-3.5,68.5 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },

		{ type = "signal_left", offset = Vector( -29,18.5,72 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -29,-18,72 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		{ type = "signal_left", offset = Vector( -35,18.5,72 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -35,-18,72 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },

		{ type = "signal_left", offset = Vector( -29,18.5,65 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -29,-18,65 ), lightRadius = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		{ type = "signal_left", offset = Vector( -35,18.5,65 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -35,-18,65 ), lightRadius = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },


    }
    ENT.SirenLights = {
        -- (orange) lights
        { offset = Vector( -31,32,69 ), time = 0.0, size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -31,32,69 ), time = 0.25, size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -31,-32,69 ), time = 0.5, size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -31,-32,69 ), time = 0.75, size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_pickup" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, -5 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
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
        self:SetBrakePower( 3500 )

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
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3000 )
        self:SetSideTractionMin( 1500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 7,19,6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 25, -18, 8 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -10, -19, 8 ), Angle( 0, -90, 8 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -10, 19, 8 ), Angle( 0, -90, 8 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -10, 0, 8 ), Angle( 0, -90, 8 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 75,33,6 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 75,-33,6 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -65,33,6 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -65,-33,6 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        
        self:ChangeWheelRadius( 18 )
    end
	
end

