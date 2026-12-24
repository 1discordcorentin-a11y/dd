-- oink.industries
-- lua source: lua/entities/contagion_military_humvee.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Military Humvee"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/military_humvee.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/military_humvee.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/military_humvee.png"
ENT.MaxChassisHealth = 3000
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -10, -50, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 10, -50, 0 ),	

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
    ENT.HornSound = "left4dead/vehicles/hmmwv_horn.wav"
    ENT.StartSound = "left4dead/vehicles/hmmwv_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/hmmwv_stop.wav"
    ENT.CameraOffset = Vector( -280, 0, 65 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 104, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 104, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 102,21,11 ) },
        { offset = Vector( 102,-21,11 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -101,37,18 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -101,-37,18 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -101,37,18 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -101,-37,18 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 102,21,11 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 102,-21,11 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

        { type = "headlight", offset = Vector( 97.5,48,15.5 ), dir = Vector( 0, 1, 0 ), size = 40, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 97.5,-48,15.5 ), dir = Vector( 0, -1, 0 ), size = 40, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
        { type = "headlight", offset = Vector( -93,48.5,10.5 ), dir = Vector( 0, 1, 0 ), size = 40, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( -93,-48.5,10.5 ), dir = Vector( 0, -1, 0 ), size = 40, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )   },	

	--high
        { type = "headlight", offset = Vector( 101,35.5,14 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 101,-35.5,14 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals				
		--front
		{ type = "signal_left", offset = Vector( 101,42.5,14 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 101,-42.5,14 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -101,44,14 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -101,-44,14 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_hmmwv" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -5 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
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
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
		self:SetColor( Color( 255, 255, 255, 255 ) )
        local randomSkin = math.random(0, 2)
        self:SetSkin(randomSkin)
		
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1700 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 3500 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.4 )

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 1500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 3,23,0 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 20, -22, 5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -18, -22, 5 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -18, 22, 5 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -18, 0, 5 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 78,42,0 ), {
            model = "models/glide/contagion/military_humvee_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 78,-42,0 ), {
            model = "models/glide/contagion/military_humvee_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -66,42,0 ), {
            model = "models/glide/contagion/military_humvee_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -66,-42,0 ), {
            model = "models/glide/contagion/military_humvee_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end

