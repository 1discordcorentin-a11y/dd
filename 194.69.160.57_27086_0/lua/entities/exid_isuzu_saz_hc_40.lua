-- oink.industries
-- lua source: lua/entities/exid_isuzu_saz_hc_40.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Isuzu Saz HC 40"
ENT.GlideCategory = "Exidnost - Service"
ENT.ChassisModel = "models/glide/exid/isuzu_saz_hc_40.mdl"
ENT.ExplosionGibs = { "models/glide/exid/isuzu_saz_hc_40.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/isuzu_saz_hc_40.png"

if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -2, 0, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 2, 0, 0 ),				

    }
	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/car_horn_med_6.wav"
    ENT.StartSound = "left4dead/vehicles/apcat_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/apcat_stop.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -400, 0, 90 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )

    ENT.EngineSmokeStrips = {
        { offset = Vector( 144, 0, -4 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 144, 0, -4 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 141,38,-9 ) },
        { offset = Vector( 141,-38,-9 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -151,45,5 ), dir = Vector( -1, 0, 0 ), size = 60, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -151,-45,5 ), dir = Vector( -1, 0, 0 ), size = 60, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -152,43,-11 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -152,-43,-11 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -151,45,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -151,-45,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 141,37,-9 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 141,-37,-9 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 141,45,-10 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 141,-45,-10 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 141,45,-4 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 141,-45,-4 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	

        { type = "headlight", offset = Vector( 128,50,-5.5 ), dir = Vector( 0, 1, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 125,-48,-10 ), dir = Vector( 0, -1, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 70,50,-10 ), dir = Vector( 0, 1, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 19,-48,-10 ), dir = Vector( 0, -1, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( -37,50,-10 ), dir = Vector( 0, 1, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -37,-48,-10 ), dir = Vector( 0, -1, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( -126,50,-11 ), dir = Vector( 0, 1, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -150,40,75.5 ), dir = Vector( -1, 0, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -150,-38,75.5 ), dir = Vector( -1, 0, 0 ), size = 20, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 141,37,-9 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 141,-37,-9 ), dir = Vector( 1, 0, 0 ), size = 80, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
        { type = "headlight", offset = Vector( 141,45,-10 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 141,-45,-10 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
        { type = "headlight", offset = Vector( 141,45,-4 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 141,-45,-4 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--rear
		{ type = "signal_left", offset = Vector( -151,45,15 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -151,-45,15 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_apcat" )
    end
end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.transBoneF = self:LookupBone( "transmission_f" )   
        self.transBoneR = self:LookupBone( "transmission_r" )  
    end

    local pos = Vector()
    local ang = Angle()

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

        local ROLL_SCALE = 1.0

        local function UpdateTransmissionBone( boneId, offsetLeft, offsetRight )
            if not boneId then return end

            local avgZ  = ( offsetLeft + offsetRight ) * 0.5
            local diff  = offsetRight - offsetLeft   

            pos[1] = 0
            pos[2] = avgZ + 11
            pos[3] = 0

            ang[1] = 0
            ang[2] = diff * ROLL_SCALE            
            ang[3] = 0

            self:ManipulateBonePosition( boneId, pos )
            self:ManipulateBoneAngles( boneId, ang )
        end

        UpdateTransmissionBone(
            self.transBoneF,
            self:GetWheelOffset( 1 ),
            self:GetWheelOffset( 2 )
        )

        UpdateTransmissionBone(
            self.transBoneR,
            self:GetWheelOffset( 3 ),
            self:GetWheelOffset( 4 )
        )
    end
	
if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 20, 0, -10 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
        { type = "brake", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 50 )
    ENT.ChassisMass = 3000
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 10
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
    ENT.SuspensionHeavySound = "Glide.Suspension.CompressTruck"
    ENT.SuspensionDownSound = "Glide.Suspension.Stress"
	
    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.6,
            [2] = 1.0,
            [3] = 0.7,
            [4] = 0.5,
            [5] = 0.3,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 16 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 3500 )
        self:SetMaxRPMTorque( 4500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 400 )
        self:SetSteerConeMaxAngle( 0.4 )
		self:SetCounterSteer ( 0.4 )

        self:SetForwardTractionMax( 7000 )
        self:SetSideTractionMultiplier( 80 )
        self:SetSideTractionMaxAng( 50 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 3000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 86,32.2,15 ), Angle( 0, -90, -20 ), Vector( 60,-80,50 ), true )
		
        self:CreateSeat( Vector( 106, -33, 5 ), Angle( 0, -90, 8 ), Vector( 60,-80,50 ), true )       
        self:CreateSeat( Vector( 58, 35, 8 ), Angle( 0, -90, 0 ), Vector( 60,-80,50 ), true )       
        self:CreateSeat( Vector( 20, 35, 8 ), Angle( 0, -90, 0 ), Vector( 60,-80,50 ), true )       
        self:CreateSeat( Vector( 10, -34, 8 ), Angle( 0, -90, 0 ), Vector( 60,-80,50 ), true )       
        self:CreateSeat( Vector( -27, -12, 8 ), Angle( 0, -90, 0 ), Vector( 60,-80,50 ), true )       
        self:CreateSeat( Vector( -68, 34, 8 ), Angle( 0, -90, 0 ), Vector( -100,-80,50 ), true )       
        self:CreateSeat( Vector( -68, -34, 8 ), Angle( 0, -90, 0 ), Vector( -100,-80,50 ), true )       
        self:CreateSeat( Vector( -104, 35, 8 ), Angle( 0, -90, 0 ), Vector( -100,-80,50 ), true )       
        self:CreateSeat( Vector( -137, 13, 14 ), Angle( 0, -90, 0 ), Vector( -100,-80,50 ), true )       

        self:CreateWheel( Vector( 100,39,-17 ), {
            model = "models/glide/exid/isuzu_saz_hc_40_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 100,-39,-17 ), {
            model = "models/glide/exid/isuzu_saz_hc_40_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -68,39,-17 ), {
            model = "models/glide/exid/isuzu_saz_hc_40_wheel_2.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -68,-39,-17 ), {
            model = "models/glide/exid/isuzu_saz_hc_40_wheel_2.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


