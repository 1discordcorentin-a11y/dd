-- oink.industries
-- lua source: addons/glide_pack_audi/lua/entities/r8spyder20.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi R8 Spyder V10'20"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/r8spyder20.mdl"
ENT.ExplosionGibs = { "models/audi/r8spyder20.mdl" }
ENT.Author = "CSR2"
ENT.IconOverride = "materials/entities/r8spyder20.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -94.1295,33.4009,8.82731 ), scale = 2 },
        { pos = Vector( -93.689,30.2618,8.31546 ), scale = 2 },
		{ pos = Vector( -94.1295,-33.4009,8.82731 ), scale = 2 },
        { pos = Vector( -93.689,-30.2618,8.31546 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
    { type = "reverse", offset = Vector( -92.4993,27.4712,27.6136 ), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "reverse", offset = Vector( -92.4993,-27.4712,27.6136 ), dir = Vector( -1, 0, 0 ), size = 10 },
--brake
	{ type = "brake", offset = Vector( -88.4351,34.2116,29.4825 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "brake", offset = Vector( -88.4351,-34.2116,29.4825 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
	{ type = "brake", offset = Vector( -85.9759,38.5726,29.0877 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "brake", offset = Vector( -85.9759,-38.5726,29.0877 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
--rear lights 
	{ type = "taillight", offset = Vector( -88.4351,34.2116,29.4825 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "taillight", offset = Vector( -88.4351,-34.2116,29.4825 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
	{ type = "taillight", offset = Vector( -85.9759,38.5726,29.0877 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
    { type = "taillight", offset = Vector( -85.9759,-38.5726,29.0877 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 10 },
--headlights		
	--low
    { type = "headlight", offset = Vector(89.6699,34.9768,20.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
    { type = "headlight", offset = Vector(89.6699,-34.9768,20.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	--high
    { type = "headlight", offset = Vector(89.6699,34.9768,20.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
    { type = "headlight", offset = Vector(89.6699,-34.9768,20.4168),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				
--signals			
	{ type = "signal_left", offset = Vector( -92.6797,27.4916,27.1188 ), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 11 },
    { type = "signal_right", offset = Vector( -92.6797,-27.4916,27.1188 ), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 11 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "r8" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 4500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 8000 )

        self:SetMinRPMTorque( 14000 )
        self:SetMaxRPMTorque( 18500 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1200 )
        self:SetSteerConeMaxAngle( 0.30 )
	    self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( true ) 

		self:CreateSeat( Vector( -10,17,3), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
        self:CreateSeat( Vector( -1,-17,3), Angle( 0, -90, 12 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 63.3672,36.8564,14 ), {
            model = "models/audi/wheel_r8spyder20.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 63.3672,-36.8564,14 ), {
            model = "models/audi/wheel_r8spyder20.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -62.9324,37.4122,15 ), {
            model = "models/audi/wheel_r8spyder20.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
			radius = 18
        } )

        self:CreateWheel( Vector( -62.9324,-37.4122,15 ), {
            model = "models/audi/wheel_r8spyder20.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
			radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


