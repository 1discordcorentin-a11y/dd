-- oink.industries
-- lua source: lua/entities/exid_1999_bmw_e39_528i.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW E39 528i 1999"
ENT.GlideCategory = "Exidnost - Sedans/Wagons"
ENT.ChassisModel = "models/glide/exid/1999_bmw_e39_528i.mdl"
ENT.ExplosionGibs = { "models/glide/exid/1999_bmw_e39_528i.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/1999_bmw_e39_528i.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

if CLIENT then
    Glide.AddSoundSet( "Glide.SportsExhaust.ExhaustPop", 75, 95, 105, {
        "glide_experiments/sports_exhaust/exhaust_pop_1.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_2.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_3.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_4.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_5.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_6.wav",
    } )
    ENT.ExhaustPopSound = "Glide.SportsExhaust.ExhaustPop"
    ENT.HornSound = "glide/horns/car_horn_med_2.wav"
    ENT.CameraOffset = Vector( -260, 0, 40 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -98,19.5,-23 ), angle = Angle( -60, 0, 0 ), scale = 1 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, -6 ), angle = Angle( -20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, -6 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 99,27,-6 ) },
        { offset = Vector( 99,-27,-6 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -103,26,0 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -103,-26,0 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -102,30,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -102,-30,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -103,24,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -103,-24,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -101,31,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -101,-31,0 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 99,27,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 99,-27,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 101,20,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 101,-20,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 99,27,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 99,-27,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
        { type = "headlight", offset = Vector( 101,20,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 101,-20,-6 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 96,35,-6 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 96,-35,-6 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 47,41,-8 ), dir = Vector( 0, 1, 0 ), lightRadius = 30, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 47,-41,-8 ), dir = Vector( 0, -1, 0 ), lightRadius = 30, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -102,27,6 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -102,-27,6 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "tailgater" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 5200, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)


        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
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
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.5,
            [2] = 0.9,
            [3] = 0.6,
            [4] = 0.4,
            [5] = 0.2,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 5000 )
        self:SetSideTractionMultiplier( 25 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -11,17.2,-20 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 6, -18, -20 ), Angle( 0, -90, 20 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -37,-18,-20 ), Angle( 0, -90, 20 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -37,18,-20 ), Angle( 0, -90, 20 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -37,0,-20 ), Angle( 0, -90, 20 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 69,35,-7 ), {
            model = "models/glide/exid/1999_bmw_e39_528i_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 69,-35,-7 ), {
            model = "models/glide/exid/1999_bmw_e39_528i_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -60,35,-7 ), {
            model = "models/glide/exid/1999_bmw_e39_528i_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )

        self:CreateWheel( Vector( -60,-35,-7 ), {
            model = "models/glide/exid/1999_bmw_e39_528i_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )        
        self:ChangeWheelRadius( 15 )
    end
	
end


