-- oink.industries
-- lua source: lua/entities/contagion_tractor.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Tractor"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/tractor.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/tractor.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/tractor.png"
ENT.MaxChassisHealth = 2000
if CLIENT then
    ENT.HornSound = "left4dead/vehicles/tractor01_horn.wav"
    ENT.StartSound = "left4dead/vehicles/tractor01_ignition_start.wav"
    ENT.StoppedSound = "vehicles/SHUT_DOWN_1.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -350, 0, 80 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 60
    ENT.ExhaustOffsets = {
        { pos = Vector( 6,-36,84 ), angle = Angle( 0, 135, 0 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 82, 0, 0 ), angle = Angle( -20, 0, 0 ), width = 30 },
        { offset = Vector( 82, 0, 6 ), angle = Angle( -20, 0, 0 ), width = 30 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 82, 0, 0 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 80,5,21 ) },
        { offset = Vector( 80,-5,21 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -88,29,34 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -88,-29,34 ), dir = Vector( -1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -88,29,34 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -88,-29,34 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 80,5,21 ), dir = Vector( 1, 0, 0 ), size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 80,-5,21 ), dir = Vector( 1, 0, 0 ), size = 100, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 80,5,21 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 80,-5,21 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 80,13,21 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 80,-13,21 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -88,29,34 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -88,-29,34 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_tractor01" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 3000
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 5
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.0,
            [0] = 0,
            [1] = 2.2,
            [2] = 1.8,
            [3] = 1.5,
        }
    end

    function ENT:CreateFeatures()
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1200 )


        self:SetDifferentialRatio( 1.5 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 2000 )
        self:SetMaxRPMTorque( 2800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 3000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 600 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -64,0,36 ), Angle( 0, -90, -24 ), Vector( 0,80,50 ), true )

        self:CreateWheel( Vector( 55,38,-8 ), {
            model = "models/glide/contagion/tractor_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 55,-38,-8 ), {
            model = "models/glide/contagion/tractor_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -64,38,0 ), {
            model = "models/glide/contagion/tractor_wheel_back.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -64,-38,0 ), {
            model = "models/glide/contagion/tractor_wheel_back.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end

