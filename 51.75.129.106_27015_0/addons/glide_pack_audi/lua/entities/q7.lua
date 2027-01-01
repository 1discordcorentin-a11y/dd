-- oink.industries
-- lua source: addons/glide_pack_audi/lua/entities/q7.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Audi Q7 v12 TDI"
ENT.GlideCategory = "Audi"
ENT.ChassisModel = "models/audi/q7.mdl"
ENT.ExplosionGibs = { "models/audi/q7.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/q7.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -103.172,26.7079,-3.6998 ), scale = 2 },
        { pos = Vector( -103.172,-26.7079,-3.6998 ), scale = 2 },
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
        { type = "reverse", offset = Vector( -97.2565,32.2612,19.104 ), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector( -97.2565,-32.2612,19.104 ), dir = Vector( -1, 0, 0 ), size = 10 },
--brake
	{ type = "brake", offset = Vector( -96.439,29.6697,22.4787 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -96.439,-29.6697,22.4787 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "brake", offset = Vector( -98.196,23.1298,21.9281 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "brake", offset = Vector( -98.196,-23.1298,21.9281 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
-- rear lights 
	{ type = "taillight", offset = Vector( -96.439,29.6697,22.4787 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -96.439,-29.6697,22.4787 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
	{ type = "taillight", offset = Vector( -98.196,23.1298,21.9281 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "taillight", offset = Vector( -98.196,-23.1298,21.9281 ),color = Color(255,0,0,155), dir = Vector( -1, 0, 0 ), size = 15 },
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.6865,29.8191,15.1167),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector(87.6865,-29.8191,15.1167),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20  },	
	--high
        { type = "headlight", offset = Vector(87.6865,29.8191,15.1167),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(87.6865,-29.8191,15.1167),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },				
-- turn signals			
	{ type = "signal_left", offset = Vector( 92.143,25.3525,15.0932 ), dir = Vector( 1, 0, 0 ),color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector( 92.143,-25.3525,15.0932 ), dir = Vector( 1, 0, 0 ),color = Color(255,93,0), size = 15 },
	{ type = "signal_left", offset = Vector( -96.439,29.6697,22.4787 ), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector( -96.439,-29.6697,22.4787 ), dir = Vector( -1, 0, 0 ),color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "q7" )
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
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 8000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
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
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -10,17,-4), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -4,-17,-4), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )
		self:CreateSeat( Vector( -30,17,-4), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -34,-17,-4), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 64.9218,32.1506,4 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 64.9218,-32.1506,4 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -59.0574,33.1506,4 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
			radius = 17
        } )

        self:CreateWheel( Vector( -59.0574,-33.1506,4 ), {
            model = "models/audi/wheel_q7.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.15, 0.5, 1.15 ),
           useModelSize = false,
			radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


