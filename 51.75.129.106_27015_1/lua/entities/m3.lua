-- oink.industries
-- lua source: lua/entities/m3.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "BMW M3 e46"
ENT.GlideCategory = "BMW"
ENT.ChassisModel = "models/bmw/m3.mdl"
ENT.ExplosionGibs = { "models/bmw/m3.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/m3.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -190, 0, 48 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-98.0077,14.5278,-2.09119), scale = 2 },
        { pos = Vector(-98.0077,-14.5278,-2.09119), scale = 2 },
        { pos = Vector(-97.9506,10.7732,-2.081), scale = 2 },
        { pos = Vector(-97.9506,-10.7732,-2.081), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 23 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 88, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 84,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 84,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-96.4374,18.9806,20.1997), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-96.4374,-18.9806,20.1997), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-96.0978,26.0749,19.4305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 33 },   
	{ type = "brake", offset = Vector(-96.0978,-26.0749,19.4305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 33},	
-- rear lights 
	{ type = "taillight", offset = Vector(-96.0978,26.0749,19.4305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 35 },   
	{ type = "taillight", offset = Vector(-96.0978,-26.0749,19.4305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,255), size = 35},	
-- headlights		
	--low
        { type = "headlight", offset = Vector(81.621,18.5465,11.7575),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(81.621,-18.5465,11.7575),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },	
        { type = "headlight", offset = Vector(79.1897,24.7263,11.6871),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(79.1897,-24.7263,11.6871),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 15  },
	--high
        { type = "headlight", offset = Vector(81.621,18.5465,11.7575),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(81.621,-18.5465,11.7575),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },	
        { type = "headlight", offset = Vector(79.1897,24.7263,11.6871),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"  },
        { type = "headlight", offset = Vector(79.1897,-24.7263,11.6871),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high"   },			
-- turn signals			
	--front
	{ type = "signal_left", offset = Vector(75.224,30.4031,10.8409), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
        { type = "signal_right", offset = Vector(75.224,-30.4031,10.8409), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 10 },
	--rear
	{ type = "signal_left", offset = Vector(-93.5986,27.1467,22.8829), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(-93.5986,-27.1467,22.8829), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "m3" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

	    ENT.LightBodygroups = {
        { type = "brake_or_taillight", bodyGroupId = 11, subModelId = 1 },
        { type = "headlight", bodyGroupId = 10, subModelId = 1 },
        { type = "reverse", bodyGroupId = 12, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 13, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 14, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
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
        self:SetPowerDistribution( -0.5 )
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

        self:CreateSeat( Vector( -18,14,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -6,-17,-6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector(58.7626,31.5673,8 ), {
            model = "models/bmw/wheel_m3.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(58.7626,-31.5673,8 ), {
            model = "models/bmw/wheel_m3.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector(-59.0208,32.3908,8 ), {
            model = "models/bmw/wheel_m3.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
        } )

        self:CreateWheel( Vector(-59.0208,-32.3908,8 ), {
            model = "models/bmw/wheel_m3.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.3, 0.5, 1.3 ),
           useModelSize = false,
        } )   
        self:ChangeWheelRadius( 15 )     

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


