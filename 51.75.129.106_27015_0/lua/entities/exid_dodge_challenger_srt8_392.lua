-- oink.industries
-- lua source: lua/entities/exid_dodge_challenger_srt8_392.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Challenger SRT8 392"
ENT.GlideCategory = "Exidnost - Muscle"
ENT.ChassisModel = "models/glide/exid/dodge_challenger_srt8_392.mdl"
ENT.ExplosionGibs = { "models/glide/exid/dodge_challenger_srt8_392.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/dodge_challenger_srt8_392.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

if CLIENT then
    Glide.AddSoundSet( "Glide.SportsExhaust.ExhaustPop", 75, 95, 105, {
        "glide_experiments/rotary/exhaust_pop1.wav",
        "glide_experiments/rotary/exhaust_pop2.wav",
        "glide_experiments/rotary/exhaust_pop3.wav",
        "glide_experiments/rotary/exhaust_pop4.wav",
    } )
    ENT.ExhaustPopSound = "Glide.SportsExhaust.ExhaustPop"
    ENT.HornSound = "glide/horns/car_horn_med_5.wav"
    ENT.CameraOffset = Vector( -260, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 40
    ENT.ExhaustOffsets = {
        { pos = Vector( -102, 23, -5.5 ), scale = 1 },
        { pos = Vector( -102, -23, -5.5 ), scale = 1 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 102, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 50 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 102, 0, 9 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 99,34.5,15 ) },
        { offset = Vector( 99,-34.5,15 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -102,6,20 ), dir = Vector( -1, 0, 0 ), size = 20, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -102,-6,20 ), dir = Vector( -1, 0, 0 ), size = 20, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
        { type = "reverse", offset = Vector( -102,2,20 ), dir = Vector( -1, 0, 0 ), size = 20, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -102,-2,20 ), dir = Vector( -1, 0, 0 ), size = 20, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -100,31,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -100,-31,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -100.5,25,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -100.5,-25,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -100.5,18,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -100.5,-18,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -101,12,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -101,-12,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -100,31,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -100,-31,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
		{ type = "taillight", offset = Vector( -100.5,25,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -100.5,-25,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
		{ type = "taillight", offset = Vector( -100.5,18,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -100.5,-18,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
		{ type = "taillight", offset = Vector( -101,12,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -101,-12,20 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- headlights		
        { type = "headlight", offset = Vector( 96,32.5,11.5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 96,-32.5,11.5 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 96,32.5,11.5 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 96,-32.5,11.5 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 94,24.5,11.5 ), dir = Vector( 1, 0, 0 ), size = 30, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 94,-24.5,11.5 ), dir = Vector( 1, 0, 0 ), size = 30, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 91.5,38.5,-1 ), dir = Vector( 0, 1, 0 ), size = 30, lightRadius = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 91.5,-38.5,-1 ), dir = Vector( 0, -1, 0 ), size = 30, lightRadius = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -90,38.5,5 ), dir = Vector( 0, 1, 0 ), size = 30, lightRadius = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -90,-38.5,5 ), dir = Vector( 0, -1, 0 ), size = 30, lightRadius = 50, color = Glide.DEFAULT_TURN_SIGNAL_COLOR, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "exid_camaro" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 6000, 0, 1)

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
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -10 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
	    { type = "brake", bodyGroupId = 3, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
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
            [1] = 1.8,
            [2] = 0.9,
            [3] = 0.5,
            [4] = 0.35,
            [5] = 0.2,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()
        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)
        self:SetHeadlightColor( Vector( 1.0, 1.0, 1.0 ) )
		self:SetBodygroup(7, math.random(0, 1))

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 5000 )

        self:SetMinRPMTorque( 4000 )
        self:SetMaxRPMTorque( 5000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1500 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 6000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 4500 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -15,16.5,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 0, -16.5, -6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -34, -16.5, -6 ), Angle( 0, -90, 18 ), Vector( -40,-80,50 ), true )
		self:CreateSeat( Vector( -34, 16.5, -6 ), Angle( 0, -90, 18 ), Vector( -40,80,50  ), true )

        self:CreateWheel( Vector( 67.5,36,8 ), {
            model = "models/glide/exid/dodge_challenger_srt8_392_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 67.5,-36,8 ), {
            model = "models/glide/exid/dodge_challenger_srt8_392_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -61,36,8 ), {
            model = "models/glide/exid/dodge_challenger_srt8_392_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )

        self:CreateWheel( Vector( -61,-36,8 ), {
            model = "models/glide/exid/dodge_challenger_srt8_392_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )        
        self:ChangeWheelRadius( 15 )
    end
	
end


