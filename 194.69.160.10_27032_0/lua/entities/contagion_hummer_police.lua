-- oink.industries
-- lua source: lua/entities/contagion_hummer_police.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Hummer Police"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/hummer_police.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/hummer_police.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/hummer_police.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.SirenLoopSound = "left4dead/vehicles/pickup2004_police_wail.wav"
    ENT.SirenLoopAltSound = "left4dead/vehicles/pickup2004_police_yelp.wav"
    ENT.SirenInterruptSound = ""
    ENT.HornSound = "left4dead/vehicles/hatch_horn.wav"
    ENT.StartSound = "left4dead/vehicles/pickup78_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/pickup78_stop.wav"
    ENT.CameraOffset = Vector( -280, 0, 65 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -107,23,-10 ), scale = 2 },
        { pos = Vector( -107,-23,-10 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, 14 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, 14 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 103,24,15 ) },
        { offset = Vector( 103,-24,15 ) },
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -99,33,20 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -99,-33,20 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -99,33,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -99,-33,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 103,24,15 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 103,-24,15 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 103,24,15 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 103,-24,15 ), dir = Vector( 1, 0, 0 ), size = 90, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals				
		--front
		{ type = "signal_left", offset = Vector( 96,36,14 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 96,-36,14 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -99,33,30 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -99,-33,30 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( -11,-26,59 ), time = 0.0, size = 70, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11,-26,59 ), time = 0.25, size = 70, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11,-16,59 ), time = 0.0, size = 70, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11,-16,59 ), time = 0.25, size = 70, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        -- (blue) lights
        { offset = Vector( -11,26,59 ), time = 0.5, size = 70, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11,26,59 ), time = 0.75, size = 70, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11,16,59 ), time = 0.5, size = 70, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -11,16,59 ), time = 0.75, size = 70, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },

		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_pickup2004" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( -10, 0, -5 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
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
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
		self:SetColor( Color( 255, 255, 255, 255 ) )
        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)
		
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

        self:CreateSeat( Vector( -2,19,0 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 16, -18, 5 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -26, -18, 5 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -26, 18, 5 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 70,38,0 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 70,-38,0 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -63,38,0 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -63,-38,0 ), {
            model = "models/glide/contagion/pickup_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end

