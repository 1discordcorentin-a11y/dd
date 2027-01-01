-- oink.industries
-- lua source: lua/entities/dbs.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin DBS"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/dbs.mdl"
ENT.ExplosionGibs = { "models/astonmartin/dbs.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/dbs.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -101.524,21.2201,0.3799 ), scale = 2 },
        { pos = Vector( -101.524,-21.2201,0.3799 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 105.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 105.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--reverse
        { type = "reverse", offset = Vector( -96.575,24.2119,14.8667 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -96.986,22.3419,14.8927 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -96.575,-24.2119,14.8667 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -96.986,-22.3419,14.8927 ), dir = Vector( -1, 0, 0 ), size = 11 },
--brake
	{ type = "brake", offset = Vector( -96.146,26.5926,19.8099 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -95.796,28.1867,19.6899 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -94.852,29.7696,19.5636 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -94.006,31.1602,19.3416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -92.7694,32.7244,19.117 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -91.4225,34.2763,18.7743 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -88.6501,35.7376,18.4543 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -96.146,-26.5926,19.8099 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -95.796,-28.1867,19.6899 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -94.852,-29.7696,19.5636 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -94.006,-31.1602,19.3416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -92.7694,-32.7244,19.117 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -91.4225,-34.2763,18.7743 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -88.6501,-35.7376,18.4543 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
-- rear lights 
	{ type = "taillight", offset = Vector( -98.461,20.0373,20.2816 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -98.059,21.4613,20.1948 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.646,22.8768,20.0878 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.073,24.326,19.9951 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -98.461,-20.0373,20.2816 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -98.059,-21.4613,20.1948 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.646,-22.8768,20.0878 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.073,-24.326,19.9951 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
-- headlights		
        { type = "headlight", offset = Vector(86.4589,32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(86.4589,32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(86.4589,-32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(86.4589,-32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(86.4589,32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(86.4589,-32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(86.4589,32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(86.4589,-32.0051,13.8096),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(85.4124,27.9427,13.5358),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(85.4124,-27.9427,13.5358),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(85.4124,27.9427,13.5358),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(85.4124,-27.9427,13.5358),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},					
-- turn signals			
	{ type = "signal_left", offset = Vector( 102.724,24.1352,34.2758 ), dir = Vector( 1, 0, 0 ),size = 20, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -100.352,20.3447,15.2382 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -100.75,18.9102,15.2513 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },

	{ type = "signal_right", offset = Vector( 102.724,-24.1352,34.2758 ), dir = Vector( 1, 0, 0 ),size = 20, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -100.352,-20.3447,15.2382 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -100.75,-18.9102,15.2513 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "dbs" )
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
		
        self:SetSuspensionLength( 13 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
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

		self:CreateSeat( Vector( -27,17,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -12,-18,-9), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 61.2803,35.3683,9 ), {
            model = "models/astonmartin/wheel_dbs.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.4, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 61.2803,-35.3683,9 ), {
            model = "models/astonmartin/wheel_dbs.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.4, 1.16 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -60.409,36.4128,10 ), {
            model = "models/astonmartin/wheel_dbs.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.16, 0.4, 1.16 ),
           useModelSize = false,
			radius = 16
        } )

        self:CreateWheel( Vector( -60.409,-36.4128,10 ), {
            model = "models/astonmartin/wheel_dbs.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.16, 0.4, 1.16 ),
           useModelSize = false,
			radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


