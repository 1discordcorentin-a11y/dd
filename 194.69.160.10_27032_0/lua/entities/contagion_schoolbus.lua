-- oink.industries
-- lua source: lua/entities/contagion_schoolbus.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "School Bus"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/schoolbus.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/schoolbus.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/schoolbus.png"
ENT.MaxChassisHealth = 2000
ENT.CanSwitchSiren = true
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -5, 0, -20 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 5, 0, 20 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -10, 10, 20 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 10, 10, -20 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.SirenLoopSound = ""
    ENT.SirenLoopAltSound = ""
    ENT.SirenInterruptSound = ""
    ENT.HornSound = "left4dead/vehicles/bus_horn.wav"
    ENT.StartSound = "left4dead/vehicles/bus_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/bus_stop.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.CameraOffset = Vector( -520, 0, 120 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( -212,-36,-8 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 209, 0, 18 ), angle = Angle( -20, 0, 0 ), width = 45 },
        { offset = Vector( 209, 0, 22 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 209, 0, 18 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 191,40,17 ) },
        { offset = Vector( 191,-40,17 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -206,43,40 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -206,-43,40 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -206,43,40 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -206,-43,40 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 191,40,17 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 191,-40,17 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

        { type = "headlight", offset = Vector( 145,13,99.5 ), dir = Vector( 1, 0, 0 ), size = 80, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 145,-12,99.5 ), dir = Vector( 1, 0, 0 ), size = 80, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 145,0,99.5 ), dir = Vector( 1, 0, 0 ), size = 80, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

        { type = "headlight", offset = Vector( 91,55,88.5 ), dir = Vector( 0, 1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 91,-55,88.5 ), dir = Vector( 0, -1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 40,55,88.5 ), dir = Vector( 0, 1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 40,-55,88.5 ), dir = Vector( 0, -1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -22.5,55,88.5 ), dir = Vector( 0, 1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -22.5,-55,88.5 ), dir = Vector( 0, -1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -89,55,88.5 ), dir = Vector( 0, 1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -89,-55,88.5 ), dir = Vector( 0, -1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -146,55,88.5 ), dir = Vector( 0, 1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -146,-55,88.5 ), dir = Vector( 0, -1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -188.5,55,88.5 ), dir = Vector( 0, 1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -188.5,-55,88.5 ), dir = Vector( 0, -1, 0 ), size = 100, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

	--high
        { type = "headlight", offset = Vector( 191,40,17 ), dir = Vector( 1, 0, 0 ), size = 130, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 191,-40,17 ), dir = Vector( 1, 0, 0 ), size = 130, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 143,50,44 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 143,-50,44 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -206,34,40 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -206,-34,40 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }
    ENT.SirenLights = {
        -- (orange) lights
        { offset = Vector( 145,40,89 ), time = 0.0, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 145,40,89 ), time = 0.25, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 145,-40,89 ), time = 0.0, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 145,-40,89 ), time = 0.25, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 145,29,89 ), time = 0.5, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 145,29,89 ), time = 0.75, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 145,-29,89 ), time = 0.5, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 145,-29,89 ), time = 0.75, size = 70, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,40,89 ), time = 0.0, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,40,89 ), time = 0.25, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,-40,89 ), time = 0.0, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,-40,89 ), time = 0.25, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,30,89 ), time = 0.5, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,30,89 ), time = 0.75, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,-30,89 ), time = 0.5, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -203,-30,89 ), time = 0.75, size = 70, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },

		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_bus" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 40, 0, -10 ) )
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


        self:SetDifferentialRatio( 1.6 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 700 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier( 50 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 89,22,34 ), Angle( 0, -90, -12 ), Vector( 110.0,-100,50 ), true )
        self:CreateSeat( Vector( 40, -25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( 40, 25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( 5, -25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( -30, 25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( -67, -25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( -100, 25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( -135, -25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( -170, 25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( -170, -25, 22 ), Angle( 0, -90, 0 ), Vector( 260.0,-100,50 ), true )       

        self:CreateWheel( Vector( 168,45,1 ), {
            model = "models/glide/contagion/schoolbus_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 168,-45,1 ), {
            model = "models/glide/contagion/schoolbus_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -79,40,1 ), {
            model = "models/glide/contagion/schoolbus_wheel_back.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -79,-40,1 ), {
            model = "models/glide/contagion/schoolbus_wheel_back.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end

