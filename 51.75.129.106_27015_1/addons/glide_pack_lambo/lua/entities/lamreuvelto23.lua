-- oink.industries
-- lua source: addons/glide_pack_lambo/lua/entities/lamreuvelto23.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Revuelto'24"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamreuvelto23.mdl"
ENT.ExplosionGibs = { "models/lambo/lamreuvelto23.mdl" }
ENT.Author = "NaturalMotion,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamreuvelto23.png"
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
    ENT.CameraOffset = Vector( -175, 0, 50 )
    ENT.CameraAngleOffset = Angle( 7, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-106.7,9.80109,32.5713), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-106.815,5.54164,32.5713), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-106.7,-9.80109,32.5713), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-106.815,-5.54164,32.5713), angle = Angle( 0, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( -90, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -45.7176, 0, 32.4575 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-37,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,31,5 ),color = Color(255,255,255), },
        { offset = Vector( 114,-31,5 ),color = Color(255,255,255), },
    }

    ENT.LightSprites = {	
-- reverse lights
        { type = "reverse", offset = Vector( -112.033,9.72844,22.0172 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector( -112.033,-9.72844,22.0172 ),color = Color(255,255,255), dir = Vector( -1, 0, 0 ), size = 10 },
-- brake lights 
	{ type = "brake", offset = Vector(-101.721,33.1978,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-93.3609,38.7218,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-97.6375,38.8614,29.8419), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-104.354,27.1791,32.5766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-106.205,22.1811,32.6534), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-107.298,19.1043,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-101.721,-33.1978,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-93.3609,-38.7218,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-97.6375,-38.8614,29.8419), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-104.354,-27.1791,32.5766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-106.205,-22.1811,32.6534), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-107.298,-19.1043,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
-- rear lights 
	{ type = "taillight", offset = Vector(-101.721,33.1978,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-93.3609,38.7218,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-97.6375,38.8614,29.8419), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-104.354,27.1791,32.5766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-106.205,22.1811,32.6534), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-107.298,19.1043,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-101.721,-33.1978,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-93.3609,-38.7218,32.4451), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-97.6375,-38.8614,29.8419), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-104.354,-27.1791,32.5766), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-106.205,-22.1811,32.6534), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-107.298,-19.1043,32.6976), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.6534,35.3296,21.3336),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(87.6534,-35.3296,21.3336),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(87.6534,35.3296,21.3336),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(87.6534,-35.3296,21.3336),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },			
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
            [1] = 2.0,
            [2] = 1.6,
            [3] = 1.2,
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

        self:SetMinRPMTorque( 14000 )
        self:SetMaxRPMTorque( 22000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 35 )
        self:SetSteerConeChangeRate( 10 )
        self:SetSteerConeMaxSpeed( 1200 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5000 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
	self:SetTurboCharged( true )
	self:SetFastTransmission( true )

        self:CreateSeat( Vector( -8,17,-1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-17,-1 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(61.4579,39.106,15), {
            model = "models/lambo/wheel_lamreuvelto23.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(61.4579,-39.106,15), {
            model = "models/lambo/wheel_lamreuvelto23.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-68.0768,39.2234,16), {
            model = "models/lambo/wheel_lamreuvelto23.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-68.0768,-39.2234,16), {
            model = "models/lambo/wheel_lamreuvelto23.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


