-- oink.industries
-- lua source: lua/entities/exid_1970_buick_gsx.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Buick GSX 1970"
ENT.GlideCategory = "Exidnost - Muscle"
ENT.ChassisModel = "models/glide/exid/1970_buick_gsx.mdl"
ENT.ExplosionGibs = { "models/glide/exid/1970_buick_gsx.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/1970_buick_gsx.png"
function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 6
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
    ENT.StartedSound = "glide/streams/stallion/started.wav"
    ENT.StoppedSound = "glide/streams/stallion/stop.wav"
    ENT.CameraOffset = Vector( -290, 0, 40 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -116, 28, -26 ), angle = Angle( -80, 0, 0 ), scale = 2 },
        { pos = Vector( -116, -28, -26 ), angle = Angle( -80, 0, 0 ), scale = 2 },
	}
    ENT.EngineSmokeStrips = {
        { offset = Vector( 118, 0, -6 ), angle = Angle( -20, 0, 0 ), width = 50 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 118, 0, -6 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 109, 41, -5 ) },
        { offset = Vector( 109, -41, -5 ) },
    }

    ENT.LightSprites = {
-- brake lights 
		{ type = "brake", offset = Vector( -126,40,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -126,-40,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -126,30,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -126,-30,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -126,20,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -126,-20,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -126,40,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -126,-40,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
		{ type = "taillight", offset = Vector( -126,30,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -126,-30,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
		{ type = "taillight", offset = Vector( -126,20,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -126,-20,-9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- headlights		
        { type = "headlight", offset = Vector( 109, 41, -5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 109, -41, -5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 109, 32, -5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 109, -32, -5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 109, 41, -5 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 109, -41, -5 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
        { type = "headlight", offset = Vector( 109, 32, -5 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 109, -32, -5 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 100,47,-12 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 100,-47,-12 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -116,46,-12 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -116,-46,-12 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "stallion" )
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
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -20 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 1600
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.95,
            [2] = 0.8,
            [3] = 0.55,
            [4] = 0.35,
            [5] = 0.25,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()

        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)
		self:SetBodygroup(5, math.random(0, 1))
		
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )

        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 4500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 16000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.3 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 6000 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 4000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -17,21.8,-22 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 0, -20, -21 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -39, -22, -21 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -39, 22, -21 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -39, 0, -21 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 71,41,-13 ), {
            model = "models/glide/exid/1970_buick_gsx_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 71,-41,-13 ), {
            model = "models/glide/exid/1970_buick_gsx_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -69,41,-13 ), {
            model = "models/glide/exid/1970_buick_gsx_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -69,-41,-13 ), {
            model = "models/glide/exid/1970_buick_gsx_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


