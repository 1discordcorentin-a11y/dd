-- oink.industries
-- lua source: lua/entities/db4.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin DB4 GT Zagato"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/db4.mdl"
ENT.ExplosionGibs = { "models/astonmartin/db4.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/db4.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -103.422,24.4761,-6.1681 ), scale = 2 },
        { pos = Vector( -103.422,19.9555,-6.1681 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 89.5,29.2,20) },
        { offset = Vector( 89.5,-29.2,20) },
    }

    ENT.LightSprites = {
--brake
	{ type = "brake", offset = Vector( -100.649,28.6948,7.0031 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -100.649,-28.6948,7.0031 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
-- rear lights 
	{ type = "taillight", offset = Vector( -100.649,28.6948,7.0031 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -100.649,-28.6948,7.0031 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.833,27.4718,12.5309), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector(87.833,-27.0029,12.5309), dir = Vector( 1, 0, 0 ), size = 40  },	
        { type = "headlight", offset = Vector(87.833,27.4718,12.5309), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector(87.833,-27.0029,12.5309), dir = Vector( 1, 0, 0 ), size = 40  },	
	--high
        { type = "headlight", offset = Vector(87.833,27.4718,12.5309), dir = Vector( 1, 0, 0 ), size = 45, beamType = "high"  },
        { type = "headlight", offset = Vector(87.833,-27.4718,12.5309), dir = Vector( 1, 0, 0 ), size = 45, beamType = "high"   },
        { type = "headlight", offset = Vector(87.833,27.4718,12.5309), dir = Vector( 1, 0, 0 ), size = 45, beamType = "high"  },
        { type = "headlight", offset = Vector(87.833,-27.4718,12.5309), dir = Vector( 1, 0, 0 ), size = 45, beamType = "high"   },					
-- turn signals			
	--front
	{ type = "signal_left", offset = Vector( -100.649,28.6948,13.0031 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 11 },
        { type = "signal_right", offset = Vector( -100.649,-28.6948,13.0031 ), dir = Vector( -1, 0, 0 ), color = Color(255,93,0) , size = 11 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "db5" )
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

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength(1500)
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -1 )
        self:SetBrakePower( 6000 )

        self:SetMinRPMTorque(5000)
        self:SetMaxRPMTorque(8800)
        self:SetMinRPM(1000) 
        self:SetMaxRPM(6500) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 1200 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer (0.18)

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier(25)
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax(3700)
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -19,-16,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -14,18,-7), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 59.7781,33.805,9.57806 ), {
            model = "models/astonmartin/wheel_db4.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.4, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 15
        } )

        self:CreateWheel( Vector( 59.7781,-33.805,9.57806 ), {
            model = "models/astonmartin/wheel_db4.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.06, 0.4, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 15
        } )

        self:CreateWheel( Vector( -53.8502,34.805,9.57806 ), {
            model = "models/astonmartin/wheel_db4.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.4, 1.06 ),
           useModelSize = false,
			radius = 16
        } )

        self:CreateWheel( Vector( -53.8502,-34.805,9.57806 ), {
            model = "models/astonmartin/wheel_db4.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.06, 0.4, 1.06 ),
           useModelSize = false,
			radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


