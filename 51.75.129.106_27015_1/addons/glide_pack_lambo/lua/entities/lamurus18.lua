-- oink.industries
-- lua source: addons/glide_pack_lambo/lua/entities/lamurus18.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Urus'18"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamurus18.mdl"
ENT.ExplosionGibs = { "models/lambo/lamurus18.mdl" }
ENT.Author = "NaturalMotion,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamurus18.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -4, -45, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( -4, -45, 0 ),				

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 0, 25, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 0, 25, 0 ),
    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -185, 0, 65 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-90.1286,34.5947,7.14563), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-93.8673,29.8296,7.19365), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-90.1286,-34.5947,7.14563), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-93.8673,-29.8296,7.19365), angle = Angle( 0, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 109.384, 0, 21.3888 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 81.0434, 0, 38.365 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,31,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-31,5 ),color = Color(255,255,255), },
    }

    ENT.LightSprites = {	
-- reverse lights
        { type = "reverse", offset = Vector( -99.1847,16.13,39.3763 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 6 },
        { type = "reverse", offset = Vector( -99.1847,-16.13,39.3763 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 6 },
-- brake lights 
	{ type = "brake", offset = Vector(-90.4082,33.6793,39.5949), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-91.6504,33.4541,38.8737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-89.433,34.7339,36.6442), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-93.0289,31.9282,38.9756), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-94.5368,29.9839,39.0557), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-96.314,26.9499,39.1681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-97.7437,23.5025,39.255), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-99.1506,19.1403,39.3446), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-90.4082,-33.6793,39.5949), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-91.6504,-33.4541,38.8737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-89.433,-34.7339,36.6442), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-93.0289,-31.9282,38.9756), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-94.5368,-29.9839,39.0557), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-96.314,-26.9499,39.1681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-97.7437,-23.5025,39.255), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-99.1506,-19.1403,39.3446), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
-- rear lights 
	{ type = "taillight", offset = Vector(-90.4082,33.6793,39.5949), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-91.6504,33.4541,38.8737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-89.433,34.7339,36.6442), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-93.0289,31.9282,38.9756), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-94.5368,29.9839,39.0557), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-96.314,26.9499,39.1681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-97.7437,23.5025,39.255), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-99.1506,19.1403,39.3446), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-90.4082,-33.6793,39.5949), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-91.6504,-33.4541,38.8737), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-89.433,-34.7339,36.6442), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-93.0289,-31.9282,38.9756), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-94.5368,-29.9839,39.0557), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-96.314,-26.9499,39.1681), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-97.7437,-23.5025,39.255), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-99.1506,-19.1403,39.3446), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.4169,33.3455,29.8232),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10 },
        { type = "headlight", offset = Vector(89.4064,30.5424,29.2717),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },	
        { type = "headlight", offset = Vector(91.4789,28.1109,28.9544),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10 },
        { type = "headlight", offset = Vector(93.8097,25.8307,28.5693),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(95.6351,23.5131,28.1997),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(87.4169,-33.3455,29.8232),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10 },
        { type = "headlight", offset = Vector(89.4064,-30.5424,29.2717),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },	
        { type = "headlight", offset = Vector(91.4789,-28.1109,28.9544),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10 },
        { type = "headlight", offset = Vector(93.8097,-25.8307,28.5693),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
        { type = "headlight", offset = Vector(95.6351,-23.5131,28.1997),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10  },
	--high
        { type = "headlight", offset = Vector(87.4169,33.3455,29.8232),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high" },
        { type = "headlight", offset = Vector(89.4064,30.5424,29.2717),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },	
        { type = "headlight", offset = Vector(91.4789,28.1109,28.9544),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high" },
        { type = "headlight", offset = Vector(93.8097,25.8307,28.5693),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(95.6351,23.5131,28.1997),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },
        { type = "headlight", offset = Vector(87.4169,-33.3455,29.8232),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high" },
        { type = "headlight", offset = Vector(89.4064,-30.5424,29.2717),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },	
        { type = "headlight", offset = Vector(91.4789,-28.1109,28.9544),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high" },
        { type = "headlight", offset = Vector(93.8097,-25.8307,28.5693),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10 , beamType = "high" },
        { type = "headlight", offset = Vector(95.6351,-23.5131,28.1997),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 10, beamType = "high"  },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamaventador12" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 5 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
		
            [-1] = 1.4,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.8,
            [3] = 1.4,
            [4] = 0.8,
            [5] = 0.6,
            [6] = 0.3,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 9 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 1 ) 
        self:SetTransmissionEfficiency( 1 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 10000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 18000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1200 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4700 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
	self:SetTurboCharged( false )
	self:SetFastTransmission( true )

        self:CreateSeat( Vector( -8,17,9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-17,9 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )   
        self:CreateSeat( Vector( -33,17,12 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( -33,-17,12 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )  

        self:CreateWheel( Vector(65.1612,33.3617 ,15), {
            model = "models/lambo/wheel_lamurus18.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(65.1612,-33.3617 ,15), {
            model = "models/lambo/wheel_lamurus18.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-64.2714,33.3802,16), {
            model = "models/lambo/wheel_lamurus18.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-64.2714,-33.3802,16), {
            model = "models/lambo/wheel_lamurus18.mdl",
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


