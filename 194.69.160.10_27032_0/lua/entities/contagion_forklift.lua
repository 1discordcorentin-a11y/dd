-- oink.industries
-- lua source: lua/entities/contagion_forklift.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Forklift"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/forklift.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/forklift.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/forklift.png"
if CLIENT then
    local POSE_DATA = {
	
        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 2, 0, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( -2, 0, 0 ),				

        ["ValveBiped.Bip01_L_Thigh"] = Angle( 0, -18, 0 ),			
		
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 0, -18, 0 ),				

        ["ValveBiped.Bip01_L_Calf"] = Angle( 0, 40, 0 ),			
		
        ["ValveBiped.Bip01_R_Calf"] = Angle( 0, 40, 0 ),				

    }

    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.StartedSound = "glide_experiments/blazer_aqua/startup.wav"
    ENT.StoppedSound = "glide_experiments/blazer_aqua/shutdown.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.CameraOffset = Vector( -210, 0, 65 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -23,11.5,65 ), angle = Angle( 45, 0, 0 ), scale = 1 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( -37, 0, 9 ), angle = Angle( -20, 180, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -37, 0, 7 ), angle = Angle( 0, 90, 0 ), scale = 0.5 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 29,20.5,50 ) },
        { offset = Vector( 29,-20.5,50 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -37,18,7 ), dir = Vector( -1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -37,-18,7 ), dir = Vector( -1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -37,18,7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -37,-18,7 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 29,20.5,50 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 29,-20.5,50 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 29,20.5,50 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 29,-20.5,50 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "experiment-blazer_aqua" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( -10, 0, -20 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 800
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 5
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.4,
            [0] = 0,
            [1] = 1.5,
            [2] = 0.8,
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 1.3 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 1500 )
        self:SetMaxRPMTorque( 2000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 3000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 400 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.6 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 2500 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -20,0,12 ), Angle( 0, -90, -20 ), Vector( 0,80,50 ), true )

        self:CreateWheel( Vector( 30,20,2 ), {
            model = "models/glide/contagion/forklift_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.4, 0.6, 1.4 ),
        } )

        self:CreateWheel( Vector( 30,-20,2 ), {
            model = "models/glide/contagion/forklift_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.4, 0.6, 1.4 ),
        } )

        self:CreateWheel( Vector( -28,20,0 ), {
            model = "models/glide/contagion/forklift_wheel_back.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.65, 0.6, 1.65 ),
            steerMultiplier = -1,
        } )

        self:CreateWheel( Vector( -28,-20,0 ), {
            model = "models/glide/contagion/forklift_wheel_back.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.65, 0.6, 1.65 ),
            steerMultiplier = -1,
			
        } )        
        self:ChangeWheelRadius( 11 )
    end
	
end

