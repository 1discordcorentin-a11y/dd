-- oink.industries
-- lua source: lua/entities/contagion_army_truck_covered.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Army Truck Covered"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/army_truck_covered.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/army_truck_covered.mdl" }
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/army_truck_covered.png"
ENT.MaxChassisHealth = 2000
if CLIENT then
    ENT.HornSound = "left4dead/vehicles/armytruck_horn.wav"
    ENT.StartSound = "vehicles/starter_truck.wav"
    ENT.StoppedSound = "vehicles/SHUT_DOWN_1.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.CameraOffset = Vector( -380, 0, 110 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( 77,-42,95 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 150, 0, 24 ), angle = Angle( -20, 0, 0 ), width = 35 },
        { offset = Vector( 150, 0, 30 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 150, 0, 24 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 144,23,31 ) },
        { offset = Vector( 144,-23,31 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -130,42,8 ), dir = Vector( -1, 0, 0 ), size = 70, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "reverse", offset = Vector( -130,-42,8 ), dir = Vector( -1, 0, 0 ), size = 70, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- brake lights
        { type = "brake", offset = Vector( -130,42,5 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "brake", offset = Vector( -130,-42,5 ), dir = Vector( -1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -130,42,5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },   
		{ type = "taillight", offset = Vector( -130,-42,5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 144,23,31 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 144,-23,31 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" )   },	
	--high
        { type = "headlight", offset = Vector( 144,23,31 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },
        { type = "headlight", offset = Vector( 144,-23,31 ), dir = Vector( 1, 0, 0 ), size = 100, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )    },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 143,38.5,21 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( 143,-38.5,21 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
		--rear
		{ type = "signal_left", offset = Vector( -130,42,5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "signal_right", offset = Vector( -130,-42,5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_armytruck" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -5 ) )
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
        local randomSkin = math.random(0, 2)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1800 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2000 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 700 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 1500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 38,23,22 ), Angle( 0, -90, 0 ), Vector( 50.0,80,50 ), true )
		
        self:CreateSeat( Vector( 48, -22, 25 ), Angle( 0, -90, 8 ), Vector( 50.0,-80,50 ), true )       
        self:CreateSeat( Vector( 5, 43, 38 ), Angle( 0, 180, 0 ), Vector( -200.0,30,50 ), true )       
        self:CreateSeat( Vector( 5, -43, 38 ), Angle( 0, 0, 0 ), Vector( -200.0,-30,50 ), true )       
        self:CreateSeat( Vector( -35, 43, 38 ), Angle( 0, 180, 0 ), Vector( -200.0,30,50 ), true )       
        self:CreateSeat( Vector( -35, -43, 38 ), Angle( 0, 0, 0 ), Vector( -200.0,-30,50 ), true )       
        self:CreateSeat( Vector( -78, 43, 38 ), Angle( 0, 180, 0 ), Vector( -200.0,30,50 ), true )       
        self:CreateSeat( Vector( -78, -43, 38 ), Angle( 0, 0, 0 ), Vector( -200.0,-30,50 ), true )       
        self:CreateSeat( Vector( -118, 43, 38 ), Angle( 0, 180, 0 ), Vector( -200.0,30,50 ), true )       
        self:CreateSeat( Vector( -118, -43, 38 ), Angle( 0, 0, 0 ), Vector( -200.0,-30,50 ), true )       


        self:CreateWheel( Vector( 112,41,-2 ), {
            model = "models/glide/contagion/army_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 112,-41,-2 ), {
            model = "models/glide/contagion/army_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -42,41,-2 ), {
            model = "models/glide/contagion/army_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -42,-41,-2 ), {
            model = "models/glide/contagion/army_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        
        self:CreateWheel( Vector( -96,41,-2 ), {
            model = "models/glide/contagion/army_truck_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -96,-41,-2 ), {
            model = "models/glide/contagion/army_truck_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )  
    end
	
end


