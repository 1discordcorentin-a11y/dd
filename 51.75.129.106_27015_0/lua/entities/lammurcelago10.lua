-- oink.industries
-- lua source: lua/entities/lammurcelago10.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Murciélago LP670-4 SV'10"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lammurcelago10.mdl"
ENT.ExplosionGibs = { "models/lambo/lammurcelago10.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lammurcelago10.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-115.677,1.92897,15.9052), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-115.677,-1.92897,15.9052), angle = Angle( 20, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,31,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-31,5 ),color = Color(255,255,255), },
    }

    ENT.LightSprites = {	
-- reverse lights
        { type = "reverse", offset = Vector( -107.155,22.8139,28.8862 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -106.85,24.7908,28.9655 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -106.417,26.8137,29.0439 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -105.974,28.8277,29.0772  ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -107.155,-22.8139,28.8862 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -106.85,-24.7908,28.9655 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -106.417,-26.8137,29.0439 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "reverse", offset = Vector( -105.974,-28.8277,29.0772  ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 5 },
-- brake lights 
	{ type = "brake", offset = Vector(-102.239,27.9539,33.2926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-101.346,33.4826,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-102.239,-27.9539,33.2926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-101.346,-33.4826,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- rear lights 
	{ type = "taillight", offset = Vector(-102.239,27.9539,33.2926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-101.346,33.4826,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-102.239,-27.9539,33.2926), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-101.346,-33.4826,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.127,34.3351,22.8095),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(92.9345,29.8397,21.2979),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15  },	
        { type = "headlight", offset = Vector(87.127,-34.3351,22.8095),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(92.9345,-29.8397,21.2979),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15  },
	--high
        { type = "headlight", offset = Vector(87.127,34.3351,22.8095),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(92.9345,29.8397,21.2979),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },	
        { type = "headlight", offset = Vector(87.127,-34.3351,22.8095),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(92.9345,-29.8397,21.2979),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },
--signals
        { type = "signal_left", offset = Vector( -105.434,30.6997,29.142 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_left", offset = Vector( -104.874,32.6502,29.1834 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_left", offset = Vector( -104.312,34.6598,29.23 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_left", offset = Vector( -103.675,36.5892,29.2751  ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_left", offset = Vector( -102.983,38.4256,29.3344 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_left", offset = Vector( -102.163,40.345,29.3859  ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },	
        { type = "signal_right", offset = Vector( -105.434,-30.6997,29.142 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_right", offset = Vector( -104.874,-32.6502,29.1834 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_right", offset = Vector( -104.312,-34.6598,29.23 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_right", offset = Vector( -103.675,-36.5892,29.2751  ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_right", offset = Vector( -102.983,-38.4256,29.3344 ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },
        { type = "signal_right", offset = Vector( -102.163,-40.345,29.3859  ),color = Color(255,93,0,100), dir = Vector( -1, 0, 0 ), size = 5 },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lammurcelago10" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_gauge", self._SmoothSpeed)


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
	
    ENT.LightBodygroups = {
        { type = "reverse", bodyGroupId = 10, subModelId = 1 },
	{ type = "brake_or_taillight", bodyGroupId = 8, subModelId = 1 },	
	{ type = "brake", bodyGroupId = 9, subModelId = 1 },
	{ type = "headlight", bodyGroupId = 7, subModelId = 1 },	
        { type = "signal_right", bodyGroupId = 12, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 11, subModelId = 1 },
    }

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 5 ) )
    end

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
            [1] = 2.0,
            [2] = 1.6,
            [3] = 1.2,
            [4] = 0.8,
            [5] = 0.6,
            [6] = 0.3,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 13500 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 25 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( false )

        self:CreateSeat( Vector( -8,17,1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-20,1 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(61.57,38.8699,15), {
            model = "models/lambo/wheel_lammurcelago10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(61.57,-38.8699,15), {
            model = "models/lambo/wheel_lammurcelago10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-69.6524,42.9518,15), {
            model = "models/lambo/wheel_lammurcelago10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-69.6524,-42.9518,15), {
            model = "models/lambo/wheel_lammurcelago10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


