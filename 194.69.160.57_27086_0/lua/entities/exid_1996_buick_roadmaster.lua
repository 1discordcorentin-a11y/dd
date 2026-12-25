-- oink.industries
-- lua source: lua/entities/exid_1996_buick_roadmaster.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Buick Roadmaster 1996"
ENT.GlideCategory = "Exidnost - Sedans/Wagons"
ENT.ChassisModel = "models/glide/exid/1996_buick_roadmaster.mdl"
ENT.ExplosionGibs = { "models/glide/exid/1996_buick_roadmaster.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/1996_buick_roadmaster.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

if CLIENT then
    Glide.AddSoundSet( "Glide.GautletClassic.ExhaustPop", 75, 95, 105, {
        "glide/streams/gauntlet_classic/exhaust_pop_1.wav",
        "glide/streams/gauntlet_classic/exhaust_pop_2.wav",
        "glide/streams/gauntlet_classic/exhaust_pop_3.wav"
    } )
    ENT.ExhaustPopSound = "Glide.GautletClassic.ExhaustPop"
    ENT.HornSound = "glide/horns/car_horn_med_4.wav"
    ENT.StartedSound = "glide/streams/tornado/started.wav"
    ENT.StoppedSound = "glide/streams/tornado/stop.wav"
    ENT.CameraOffset = Vector( -290, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -130,27,-23 ), angle = Angle( -50, 0, 0 ), scale = 2 },
        { pos = Vector( -130,-27,-23 ), angle = Angle( -50, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 118, 0, -7 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 118, 0, -7 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 110,28,-6 ) },
        { offset = Vector( 110,-28,-6 ) },
    }

    ENT.LightSprites = {
-- brake lights 
		{ type = "brake", offset = Vector( -129,29,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -129,-29,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -130,20,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -130,-20,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -131,12,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -131,-12,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -129,29,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -129,-29,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -130,20,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -130,-20,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -131,12,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -131,-12,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 110,28,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 110,-28,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 109,36,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 109,-36,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 110,28,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 110,-28,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
        { type = "headlight", offset = Vector( 109,36,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 109,-36,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 108,39,-10 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 108,-39,-10 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -127,37,-2.5 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -127,-37,-2.5 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( -129,30,-2.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -129,-30,-2.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( -130,21,-2.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -130,-21,-2.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( -131,12,-2.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -131,-12,-2.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "tornado" )
    end
end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.suspLF = self:LookupBone( "suspension_lf" )
        self.suspRF = self:LookupBone( "suspension_rf" )
        self.suspLR = self:LookupBone( "suspension_lr" )
        self.suspRR = self:LookupBone( "suspension_rr" )
    end

    local pos = Vector()
    local ang = Angle()

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
		
        -- Move the suspension
		
        pos[2] = 10 + self:GetWheelOffset( 1 )
        self:ManipulateBonePosition( self.suspLF, pos )

        pos[2] = 10 + self:GetWheelOffset( 2 )
        self:ManipulateBonePosition( self.suspRF, pos )

        pos[2] = 10 + self:GetWheelOffset( 3 )
        self:ManipulateBonePosition( self.suspLR, pos )

        pos[2] = 10 + self:GetWheelOffset( 4 )
        self:ManipulateBonePosition( self.suspRR, pos ) 
    end
	
if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( -15, 0, -15 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "brake", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 1500
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.6,
            [2] = 1.0,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.35
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )

        self:SetDifferentialRatio( 1.5 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 5000 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -9,18.7,-18 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 9, -19, -18 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -36,-20,-18 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -36,20,-18 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -36,0,-18 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 73,36,-8 ), {
            model = "models/glide/exid/1996_buick_roadmaster_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 73,-36,-8 ), {
            model = "models/glide/exid/1996_buick_roadmaster_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -70,36,-8 ), {
            model = "models/glide/exid/1996_buick_roadmaster_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )

        self:CreateWheel( Vector( -70,-36,-8 ), {
            model = "models/glide/exid/1996_buick_roadmaster_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )        
        self:ChangeWheelRadius( 16 )
    end
	
end


