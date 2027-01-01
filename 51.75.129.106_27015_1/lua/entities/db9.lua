-- oink.industries
-- lua source: lua/entities/db9.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin DB9 Coupe"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/db9.mdl"
ENT.ExplosionGibs = { "models/astonmartin/db9.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/db9.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -108.948,21.4055,1.9315 ), scale = 2 },
        { pos = Vector( -108.948,-21.4055,1.9315 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 116,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 116,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--reverse
        { type = "reverse", offset = Vector( -107.13,23.1366,16.4031 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -106.619,24.5108,16.4031 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -107.13,-23.1366,16.4031 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -106.619,-24.5108,16.4031 ), dir = Vector( -1, 0, 0 ), size = 11 },
--brake
	{ type = "brake", offset = Vector( -105.978,25.868,16.1538 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -105.265,27.2767,16.2719 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -104.67,28.7673,16.1081 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -104.082,30.1268,16.128 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -105.978,-25.868,16.1538 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -105.265,-27.2767,16.2719 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -104.67,-28.7673,16.1081 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -104.082,-30.1268,16.128 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
-- rear lights 
	{ type = "taillight", offset = Vector( -107.34,21.2529,16.3127 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -107.725,19.9458,16.3832 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -107.954,18.6173,16.4782 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -107.34,-21.2529,16.3127 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -107.725,-19.9458,16.3832 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -107.954,-18.6173,16.4782 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(91.0838,30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(91.0838,30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
        { type = "headlight", offset = Vector(91.0838,-30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(91.0838,-30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
        { type = "headlight", offset = Vector(90.5434,35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(90.5434,35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
        { type = "headlight", offset = Vector(90.5434,-35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(90.5434,-35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },
	--high
        { type = "headlight", offset = Vector(91.0838,30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(91.0838,30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(91.0838,-30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(91.0838,-30.2837,13.5533),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(90.5434,35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(90.5434,35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(90.5434,-35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(90.5434,-35.1674,13.9884),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },					
-- turn signals			
	{ type = "signal_left", offset = Vector( 100.316,24.9553,11.9833 ), dir = Vector( 1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( 100.316,24.9553,11.9833 ), dir = Vector( 1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -107.699,18.6604,21.3886 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -107.428,20.1805,21.3886 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -107.016,21.6798,21.3725 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -106.675,23.1792,21.3472 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( -106.299,24.6543,21.3182 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },

	{ type = "signal_right", offset = Vector( 100.316,-24.9553,11.9833 ), dir = Vector( 1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_left", offset = Vector( 100.316,-24.9553,11.9833 ), dir = Vector( 1, 0, 0 ),size = 15, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -107.699,-18.6604,21.3886 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -107.428,-20.1805,21.3886 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -107.016,-21.6798,21.3725 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -106.675,-23.1792,21.3472 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( -106.299,-24.6543,21.3182 ), dir = Vector( -1, 0, 0 ),size = 11, color = Color(255,93,0) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "db9" )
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
		
        self:SetSuspensionLength( 7 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 15000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3600 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -27,-18,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -12,18,-9), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 66.022,36.2536,-1 ), {
            model = "models/astonmartin/wheel_db9.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 66.022,-36.2536,-1 ), {
            model = "models/astonmartin/wheel_db9.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -64.6115,38.2536,-1 ), {
            model = "models/astonmartin/wheel_db9.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -64.6115,-38.2536,-1 ), {
            model = "models/astonmartin/wheel_db9.mdl",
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


