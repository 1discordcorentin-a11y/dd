-- oink.industries
-- lua source: lua/entities/cygnet.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin Cygnet"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/cygnet.mdl"
ENT.ExplosionGibs = { "models/astonmartin/cygnet.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/cygnet.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -155, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -63.5576,-16.0647,-4.6241 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 89.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 89.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--brake
	{ type = "brake", offset = Vector( -54.3368,26.249,19.0465 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -55.1707,23.512,19.1703 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -55.5568,20.6842,19.6725 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -55.7273,17.5192,20.7735 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -55.7273,16.4021,22.5829 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -54.7273,19.0477,24.1977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -53.7273,21.4996,25.2266 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -52.7761,24.4543,26.2856 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -54.3368,-26.249,19.0465 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -55.1707,-23.512,19.1703 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -55.5568,-20.6842,19.6725 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -55.7273,-17.5192,20.7735 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -55.7273,-16.4021,22.5829 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -54.7273,-19.0477,24.1977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -53.7273,-21.4996,25.2266 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -52.7761,-24.4543,26.2856 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
-- reverse lights
        { type = "reverse", offset = Vector( -56.5822,20.8137,21.8932 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -56.5822,-20.8137,21.8932 ), dir = Vector( -1, 0, 0 ), size = 15 },
-- rear lights 
	{ type = "taillight", offset = Vector( -54.3368,26.249,19.0465 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -55.1707,23.512,19.1703 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -55.5568,20.6842,19.6725 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -55.7273,17.5192,20.7735 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -55.7273,16.4021,22.5829 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -54.7273,19.0477,24.1977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -53.7273,21.4996,25.2266 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -52.7761,24.4543,26.2856 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -54.3368,-26.249,19.0465 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -55.1707,-23.512,19.1703 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -55.5568,-20.6842,19.6725 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -55.7273,-17.5192,20.7735 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -55.7273,-16.4021,22.5829 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -54.7273,-19.0477,24.1977 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -53.7273,-21.4996,25.2266 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -52.7761,-24.4543,26.2856 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 15 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(50.9892,25.9317,17.4532),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(50.9892,-25.9317,17.4532),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
        { type = "headlight", offset = Vector(50.9892,25.9317,17.4532),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(50.9892,-25.9317,17.4532),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	--high
        { type = "headlight", offset = Vector(50.9892,25.6317,17.4532),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(50.9892,-25.6317,17.4532),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "cygnet" )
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
		
        self:SetSuspensionLength( 5 )
        self:SetSpringStrength(1500)
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 1 )
        self:SetBrakePower( 6000 )

        self:SetMinRPMTorque(3900)
        self:SetMaxRPMTorque(6000)
        self:SetMinRPM(750) 
        self:SetMaxRPM(6000) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer (0.18)

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier(25)
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax(2700)
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -20,-15,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -4,15,-7), Angle( 0, -90, 10 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 39.7267,28.3462,-1 ), {
            model = "models/astonmartin/wheel_cygnet.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.41, 0.5, 1.41 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 13
        } )

        self:CreateWheel( Vector( 39.7267,-28.3462,-1 ), {
            model = "models/astonmartin/wheel_cygnet.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.41, 0.5, 1.41 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 13
        } )

        self:CreateWheel( Vector( -40.4834,28.3462,-1 ), {
            model = "models/astonmartin/wheel_cygnet.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.41, 0.5, 1.41 ),
           useModelSize = false,
			radius = 13
        } )

        self:CreateWheel( Vector( -40.4834,-28.3462,-1 ), {
            model = "models/astonmartin/wheel_cygnet.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.41, 0.5, 1.41 ),
           useModelSize = false,
			radius = 13
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


