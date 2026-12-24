-- oink.industries
-- lua source: lua/entities/contagion_family_van01.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Family Van"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/family_van01.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/family_van01.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/family_van01.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -5, -50, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 5, -50, 0 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 5, 30, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( -5, 30, 0 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "left4dead/vehicles/hatch_horn.wav"
    ENT.StartSound = "left4dead/vehicles/hatch_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/hatch_stop.wav"
    ENT.CameraOffset = Vector( -260, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -104,22,-5.5 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, 14 ), angle = Angle( -20, 0, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, 14 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 95,28,16 ) },
        { offset = Vector( 95,-28,16 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -95,34,25 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "reverse", offset = Vector( -95,-34,25 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- brake lights
        { type = "brake", offset = Vector( -95,34,26 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -95,-34,26 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -95,34,26 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -95,-34,26 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 95,28,16 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 95,-28,16 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 95,28,16 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 95,-28,16 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 90,35,17.5 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 90,-35,17.5 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -95,34,25 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -95,-34,25 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_hatch" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -5 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1350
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

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 3000 )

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

        self:CreateSeat( Vector( 7,19,1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 24, -16, 5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -22, -18, 5 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -22, 18, 5 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 70,34,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 70,-34,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -59,34,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
        } )

        self:CreateWheel( Vector(-59,-34,9 ), {
            model = "models/glide/contagion/impala_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
        } )        
        self:ChangeWheelRadius( 15 )
    end
	
end

