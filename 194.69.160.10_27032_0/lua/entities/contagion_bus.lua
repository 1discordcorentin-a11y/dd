-- oink.industries
-- lua source: lua/entities/contagion_bus.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bus"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/bus.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/bus.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/bus.png"
ENT.MaxChassisHealth = 2000
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -10, -10, 30 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 10, -10, -30 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -10, 10, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 10, 10, 0 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "left4dead/vehicles/bus_horn.wav"
    ENT.StartSound = "left4dead/vehicles/bus_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/bus_stop.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.CameraOffset = Vector( -650, 0, 130 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( -312,-55,-9 ), angle = Angle( 0, 30, 0 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( -308, 0, 60 ), angle = Angle( -20, 180, 0 ), width = 90 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -308, 0, 60 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 300,51,15 ) },
        { offset = Vector( 300,-51,15 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -304,54,15 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -304,-54,15 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
        { type = "brake", offset = Vector( -304,54,31.5 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -304,-54,31.5 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
        { type = "brake", offset = Vector( -304,54,43.5 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -304,-54,43.5 ), dir = Vector( -1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -304,54,15 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -304,-54,15 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
		{ type = "taillight", offset = Vector( -304,54,31.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -304,-54,31.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
		{ type = "taillight", offset = Vector( -304,54,43.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -304,-54,43.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 300,51,15 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 300,-51,15 ), dir = Vector( 1, 0, 0 ), size = 120, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

        { type = "headlight", offset = Vector( 287,59,106 ), dir = Vector( 1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 287,-59,106 ), dir = Vector( 1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 288,14,122 ), dir = Vector( 1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 288,-14,122 ), dir = Vector( 1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 288,0,122 ), dir = Vector( 1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

        { type = "headlight", offset = Vector( 273,63,115 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 273,-63,115 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -9,63,115 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -9,-63,115 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -298,63,115 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -298,-63,115 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

        { type = "headlight", offset = Vector( 286,65,23 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 286,-65,23 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( 178,65,33 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 178,-65,33 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -9,65,33 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -9,-65,33 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -122,65,33 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -122,-65,33 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -223,65,33 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -223,-65,33 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -296,65,33 ), dir = Vector( 0, 1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -296,-65,33 ), dir = Vector( 0, -1, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

        { type = "headlight", offset = Vector( -304,51,120 ), dir = Vector( -1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -304,-51,120 ), dir = Vector( -1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -304,17,122 ), dir = Vector( -1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -304,-17,122 ), dir = Vector( -1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -304,0,122 ), dir = Vector( -1, 0, 0 ), size = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

	--high
        { type = "headlight", offset = Vector( 300,51,15 ), dir = Vector( 1, 0, 0 ), size = 130, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 300,-51,15 ), dir = Vector( 1, 0, 0 ), size = 130, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--rear
		{ type = "signal_left", offset = Vector( -304,56,64 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -304,-56,64 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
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
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -10 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
    }
	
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

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1800 )


        self:SetDifferentialRatio( 1.6 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3200 )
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

        self:CreateSeat( Vector( 234,33,28 ), Angle( 0, -90, -12 ), Vector( 260.0,-100,50 ), true )
        self:CreateSeat( Vector( 137, -47, 5 ), Angle( 0, 0, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( 109, 47, 5 ), Angle( 0, 180, 0 ), Vector( 260.0,-100,50 ), true )       
        self:CreateSeat( Vector( 39, 45, 5 ), Angle( 0, -90, 0 ), Vector( -60.0,-100,50 ), true )       
        self:CreateSeat( Vector( 14, -48, 5 ), Angle( 0, -90, 0 ), Vector( -60.0,-100,50 ), true )       
        self:CreateSeat( Vector( -70, 45, 5 ), Angle( 0, -90, 0 ), Vector( -60.0,-100,50 ), true )       
        self:CreateSeat( Vector( -140, -47, 28 ), Angle( 0, 0, 0 ), Vector( -60.0,-100,50 ), true )       
        self:CreateSeat( Vector( -165, 47, 28 ), Angle( 0, 180, 0 ), Vector( -60.0,-100,50 ), true )       
        self:CreateSeat( Vector( -255, 0, 28 ), Angle( 0, -90, 0 ), Vector( -60.0,-100,50 ), true )       
        self:CreateSeat( Vector( -255, -45, 28 ), Angle( 0, -90, 0 ), Vector( -60.0,-100,50 ), true )       

        self:CreateWheel( Vector( 200,56,4 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 200,-56,4 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -169,56,4 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -169,-56,4 ), {
            model = "models/glide/contagion/fire_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        
        self:ChangeWheelRadius( 28 )
    end
	
end

