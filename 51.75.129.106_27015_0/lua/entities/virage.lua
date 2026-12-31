-- oink.industries
-- lua source: lua/entities/virage.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin Virage"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/virage.mdl"
ENT.ExplosionGibs = { "models/astonmartin/virage.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/virage.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -205, 0, 47 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -108.724,21.7405,1.24876 ), scale = 2 },
        { pos = Vector( -108.724,-21.7405,1.24876 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 115.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 115.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--brake
	{ type = "brake", offset = Vector( -106.852,19.5898,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -104.934,24.3869,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -103.166,29.7498,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -101.507,34.1041,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -97.8353,30.7063,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -101.507,36.2197,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -103.166,32.5297,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -104.934,28.4952,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -106.852,24.3623,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -106.852,-19.5898,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -104.934,-24.3869,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -103.166,-29.7498,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -101.507,-34.1041,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -97.8353,-30.7063,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -101.507,-36.2197,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "brake", offset = Vector( -103.166,-32.5297,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -104.934,-28.4952,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "brake", offset = Vector( -106.852,-24.3623,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
-- rear lights 
	{ type = "taillight", offset = Vector( -106.852,19.5898,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -104.934,24.3869,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "taillight", offset = Vector( -103.166,29.7498,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -101.507,34.1041,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "taillight", offset = Vector( -97.8353,30.7063,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -101.507,36.2197,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "taillight", offset = Vector( -103.166,32.5297,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -104.934,28.4952,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -106.852,24.3623,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "taillight", offset = Vector( -106.852,-19.5898,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -104.934,-24.3869,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "taillight", offset = Vector( -103.166,-29.7498,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -101.507,-34.1041,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "taillight", offset = Vector( -97.8353,-30.7063,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -101.507,-36.2197,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
	{ type = "taillight", offset = Vector( -103.166,-32.5297,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -104.934,-28.4952,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
        { type = "taillight", offset = Vector( -106.852,-24.3623,19.7083 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 25 },
-- headlights		
        { type = "headlight", offset = Vector(87.5734,30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(87.5734,30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(87.5734,-30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(87.5734,-30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(87.5734,30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(87.5734,30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(87.5734,-30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(87.5734,-30.9922,14.3474),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},				
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "v12zagato" )
    end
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
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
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

		self:CreateSeat( Vector( -22,18,-6), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
		self:CreateSeat( Vector( -22,-18,-6), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )     

        self:CreateWheel( Vector( 63.8184,38.5042,3 ), {
            model = "models/astonmartin/wheel_virage.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 63.8184,-38.5042,3 ), {
            model = "models/astonmartin/wheel_virage.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -65.1896,38.5338,4 ), {
            model = "models/astonmartin/wheel_virage.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -65.1896,-38.5338,4 ), {
            model = "models/astonmartin/wheel_virage.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


