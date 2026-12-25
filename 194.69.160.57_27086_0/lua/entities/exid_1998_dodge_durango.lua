-- oink.industries
-- lua source: lua/entities/exid_1998_dodge_durango.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Durango 1998"
ENT.GlideCategory = "Exidnost - SUVs/Pickups/Crossovers"
ENT.ChassisModel = "models/glide/exid/1998_dodge_durango.mdl"
ENT.ExplosionGibs = { "models/glide/exid/1998_dodge_durango.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/1998_dodge_durango.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -5, 0, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 5, 0, 0 ),				

    }
	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/car_horn_med_7.wav"
    ENT.CameraOffset = Vector( -260, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )

    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, -1 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, -1 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 102,31,1 ) },
        { offset = Vector( 102,-31,1 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -103,34,-2 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -103,-34,-2 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -101,34,2 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -101,-34,2 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -101,34,6 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -101,-34,6 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 102,31,1 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 102,-31,1 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 97,38,0.5 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 97,-38,0.5 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 102,31,1 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 102,-31,1 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
        { type = "headlight", offset = Vector( 97,38,0.5 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 97,-38,0.5 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 98,38,-3.5 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 98,-38,-3.5 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 101,32,-3.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 101,-32,-3.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -103,34,-2 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -103,-34,-2 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "granger" )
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
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
        { type = "brake", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 1800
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
            [2] = 0.95,
            [3] = 0.65,
            [4] = 0.4,
            [5] = 0.2,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )

        self:SetDifferentialRatio( 2.5 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 4000 )
        self:SetMaxRPMTorque( 4500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 7000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 3000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -9,17,-16 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 8, -18, -15 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -32,-16,-15 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -32,16,-15 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 68,35,-13 ), {
            model = "models/glide/exid/1998_dodge_durango_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 68,-35,-13 ), {
            model = "models/glide/exid/1998_dodge_durango_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -64,35,-13 ), {
            model = "models/glide/exid/1998_dodge_durango_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -64,-35,-13 ), {
            model = "models/glide/exid/1998_dodge_durango_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


