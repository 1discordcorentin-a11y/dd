-- oink.industries
-- lua source: lua/entities/rapide.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin Rapide"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/rapide.mdl"
ENT.ExplosionGibs = { "models/astonmartin/rapide.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/rapide.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -99.6169,29.1243,0.157075 ), scale = 2 },
        { pos = Vector( -99.6169,-29.1243,0.157075 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 99,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 99,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--reverse
        { type = "reverse", offset = Vector( -101.418,27.5881,17.7357 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -101.418,-27.5881,17.7357 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -102.016,25.4893,17.8339 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -102.016,-25.4893,17.8339 ), dir = Vector( -1, 0, 0 ), size = 11 },
--brake
	{ type = "brake", offset = Vector( -102.7,26.0984,17.8285 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -101.967,27.5772,17.742 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -101.032,29.0277,17.6362 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -100.124,30.4906,17.4385 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -99.363,31.9296,17.2945  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -102.7,-26.0984,17.8285 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -101.967,-27.5772,17.742 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -101.032,-29.0277,17.6362 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -100.124,-30.4906,17.4385 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -99.363,-31.9296,17.2945  ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
-- rear lights 
	{ type = "taillight", offset = Vector( -105.815,19.179,18.2538 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -105.16,20.5899,18.1809 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -104.415,22.0522,18.0658 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -103.797,23.5294,17.9574 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -105.815,-19.179,18.2538 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -105.16,-20.5899,18.1809 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -104.415,-22.0522,18.0658 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -103.797,-23.5294,17.9574 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
-- headlights		
        { type = "headlight", offset = Vector(96.459,28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(96.459,28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(96.459,-28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(96.459,-28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "low"},
        { type = "headlight", offset = Vector(96.459,28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(96.459,-28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(96.459,28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(96.459,-28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 15,beamType = "high"},
        { type = "headlight", offset = Vector(96.459,28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(96.459,-28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(96.459,28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},
        { type = "headlight", offset = Vector(96.459,-28.2196,13.1857),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "high"},					
-- turn signals			
	{ type = "signal_left", offset = Vector( 102.966,20.4887,10.5042 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( 100.426,21.6294,11.5224 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( 97.8164,22.7975,12.522  ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( 95.7686,23.6835,13.3867 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( 93.5233,24.5974,14.2064 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( 91.3662,25.634,14.9386 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( 89.5226,26.5914,15.7035 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( 87.8137,27.5436,16.2871 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( -103.985,19.6949,22.7152 ), dir = Vector( -1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_left", offset = Vector( -103.41,21.2591,22.6649 ), dir = Vector( -1, 0, 0 ),size = 11,color = Color(255,93,0)},

	{ type = "signal_right", offset = Vector( 102.966,-20.4887,10.5042 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 100.426,-21.6294,11.5224 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 97.8164,-22.7975,12.522  ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 95.7686,-23.6835,13.3867 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 93.5233,-24.5974,14.2064 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 91.3662,-25.634,14.9386 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 89.5226,-26.5914,15.7035 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( 87.8137,-27.5436,16.2871 ), dir = Vector( 1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( -103.985,-19.6949,22.7152 ), dir = Vector( -1, 0, 0 ),size = 11,color = Color(255,93,0)},
	{ type = "signal_right", offset = Vector( -103.41,-21.2591,22.6649 ), dir = Vector( -1, 0, 0 ),size = 11,color = Color(255,93,0)},
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "rapide" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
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
		
        self:SetSuspensionLength( 13 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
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

		self:CreateSeat( Vector( -16,18,-7), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -3,-18,-7), Angle( 0, -90, 10 ), Vector( 40, -80, 0 ), true )
                self:CreateSeat( Vector( -45,-18,-7), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )
                self:CreateSeat( Vector( -45,18,-7), Angle( 0, -90, 0 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 68.7629,34.5028,7 ), {
            model = "models/astonmartin/wheel_rapide.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.4, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( 68.7629,-34.5028,7 ), {
            model = "models/astonmartin/wheel_rapide.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.4, 1.17 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 16
        } )

        self:CreateWheel( Vector( -62.0475,35.6053,8 ), {
            model = "models/astonmartin/wheel_rapide.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.17, 0.4, 1.17 ),
           useModelSize = false,
			radius = 16
        } )

        self:CreateWheel( Vector( -62.0475,-35.6053,8 ), {
            model = "models/astonmartin/wheel_rapide.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.17, 0.4, 1.17 ),
           useModelSize = false,
			radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


