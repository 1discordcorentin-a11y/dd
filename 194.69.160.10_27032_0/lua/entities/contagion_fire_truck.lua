-- oink.industries
-- lua source: lua/entities/contagion_fire_truck.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Fire Truck"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/fire_truck.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/fire_truck.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/fire_truck.png"
ENT.CanSwitchSiren = true
ENT.MaxChassisHealth = 2000
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -15, -20, -30 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 15, -20, 30 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -10, 20, 20 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 10, 20, -20 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.SirenLoopSound = "left4dead/vehicles/fire_truck_siren_wail.wav"
    ENT.SirenLoopAltSound = "left4dead/vehicles/fire_truck_siren_yelp.wav"
    ENT.SirenInterruptSound = ""
    ENT.HornSound = "left4dead/vehicles/fire_truck_horn.wav"
    ENT.StartSound = "left4dead/vehicles/fire_truck_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/fire_truck_stop.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -500, 0, 120 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( -72,-47,-12 ), angle = Angle( 0, 90, 0 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 200, 0, 24 ), angle = Angle( -20, 0, 0 ), width = 30 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 200, 0, 24 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 199,32,24 ) },
        { offset = Vector( 199,-32,24 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -180,27,45 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -180,-27,45 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -180,27,45 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -180,-27,45 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 199,32,24 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 199,-32,24 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 199,25,24 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 199,-25,24 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 199,32,32 ), dir = Vector( 1, 0, 0 ), size = 80, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 199,-32,32 ), dir = Vector( 1, 0, 0 ), size = 80, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
        { type = "headlight", offset = Vector( 199,25,32 ), dir = Vector( 1, 0, 0 ), size = 80, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 199,-25,32 ), dir = Vector( 1, 0, 0 ), size = 80, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 80,50,1 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 80,-50,1 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -180,27,37 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -180,-27,37 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 172,-31,82 ), time = 0.0, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,-31,82 ), time = 0.25, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,-7,82 ), time = 0.0, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,-7,82 ), time = 0.25, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 172,31,82 ), time = 0.5, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,31,82 ), time = 0.75, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,7,82 ), time = 0.5, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,7,82 ), time = 0.75, size = 100, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 193,51,1 ), time = 0.0, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 193,51,1 ), time = 0.5, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 193,-51,1 ), time = 0.0, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 193,-51,1 ), time = 0.5, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 137,50,69 ), time = 0.25, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 137,50,69 ), time = 0.75, size = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 137,-50,69 ), time = 0.25, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 137,-50,69 ), time = 0.75, size = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -181,27,54 ), time = 0.0, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -181,27,54 ), time = 0.5, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -181,-27,54 ), time = 0.25, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -181,-27,54 ), time = 0.75, size = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        -- (white) lights
        { offset = Vector( 172,-19,82 ), time = 0.0, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,-19,82 ), time = 0.25, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,19,82 ), time = 0.5, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 172,19,82 ), time = 0.75, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },

		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_fire_truck" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( -5, 0, -5 ) )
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

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1800 )


        self:SetDifferentialRatio( 1.8 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 700 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 4500 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 143,24,22 ), Angle( 0, -90, -12 ), Vector( 150.0,80,50 ), true )
		
        self:CreateSeat( Vector( 152, -22, 23 ), Angle( 0, -90, 8 ), Vector( 150.0,-80,50 ), true )       
        self:CreateSeat( Vector( 67, 22, 20 ), Angle( 0, -90, 8 ), Vector( 70.0,80,50 ), true )       
        self:CreateSeat( Vector( 67, -22, 20 ), Angle( 0, -90, 8 ), Vector( 70.0,-80,50 ), true )       
        self:CreateSeat( Vector( 67, 0, 20 ), Angle( 0, -90, 8 ), Vector( 70.0,-80,50 ), true )       

        self:CreateWheel( Vector( 124,41,3 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 124,-41,3 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -104,36,3 ), {
            model = "models/glide/contagion/fire_truck_wheel_back.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -104,-36,3 ), {
            model = "models/glide/contagion/fire_truck_wheel_back.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        
    end
	
end

