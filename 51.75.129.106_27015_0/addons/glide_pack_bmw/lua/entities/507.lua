-- oink.industries
-- lua source: addons/glide_pack_bmw/lua/entities/507.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW 507"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/507.mdl"
ENT.ExplosionGibs = { "models/bmw/507.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/507.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-101.346,25.1493,-9.35253), scale = 2 },
        { pos = Vector(-101.346,-25.1493,-9.35253), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 91, 0, 4 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 91, 0, 4 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 96,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 96,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {	
-- brake lights 
	{ type = "brake", offset = Vector(-97.5903,20.1764,5.23349), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20 },   
	{ type = "brake", offset = Vector(-97.5903,-20.1764,5.23349), dir = Vector( -1, 0, 0 ),color = Color(255,0,0,155), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-96.8896,24.8464,5.29156), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20 },   
	{ type = "taillight", offset = Vector(-96.8896,-24.8464,5.29156), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 20},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(90.8777,28.7245,8.97935), dir = Vector( 1, 0, 0 ), size = 35 },
        { type = "headlight", offset = Vector(90.8777,-28.7245,8.97935), dir = Vector( 1, 0, 0 ), size = 35  },	
	--high
        { type = "headlight", offset = Vector(90.8777,28.7245,8.97935), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector(90.8777,-28.7245,8.97935), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "507" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 3, subModelId = 1 },
        { type = "headlight", bodyGroupId = 5, subModelId = 1 },
        { type = "brake", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 7, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 6, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1400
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


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.6 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3400 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3500 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -31,15,-11 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -26,-15,-11 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )       

        self:CreateWheel( Vector(60.2459,30.0703,7 ), {
            model = "models/bmw/wheel_507.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(60.2459,-30.0703,7 ), {
            model = "models/bmw/wheel_507.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-54.9376,30.0703,7 ), {
            model = "models/bmw/wheel_507.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-54.9376,-30.0703,7 ), {
            model = "models/bmw/wheel_507.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.13, 0.5, 1.13 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


