-- oink.industries
-- lua source: lua/entities/lamsestoelemento10.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Sesto Elemento'10"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamsestoelemento10.mdl"
ENT.ExplosionGibs = { "models/lambo/lamsestoelemento10.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamsestoelemento10.png"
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
        { pos = Vector(-96.5939,15.9946,36.4189), angle = Angle( 20, 0, 0 ), scale = 2 },
        { pos = Vector(-96.5939,-15.9946,36.4189), angle = Angle( 20, 0, 0 ), scale = 2 },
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

        -- === ANALOG SPEEDOMETER ===

    if not surface.HasFont or not surface.HasFont("lamsestoelemento10font") then
        surface.CreateFont("lamsestoelemento10font", {
            font = "Crystal",
            size = 35,
            weight = 700,
            antialias = true,
        })
    end


    local speedometerPos = Vector(20.0336,18.2302,30.0373)
    local speedometerAng = Angle(0, -90,77)


    function ENT:DrawSpeedometer()
        if not self:GetEngineState() or self:GetEngineState() == 0 then return end

        local speed = math.floor(self:GetVelocity():Length() * 0.06858) -- юниты -> км/ч

        local pos = self:LocalToWorld(speedometerPos)
        local ang = self:LocalToWorldAngles(speedometerAng)

        cam.Start3D2D(pos, ang, 0.03)
            draw.SimpleText(speed .. "", "lamsestoelemento10font", 0, 0, Color(0, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end

    function ENT:DrawTranslucent()
        self:DrawModel()
        self:DrawSpeedometer()
    end

    ENT.LightSprites = {	
-- brake lights 
	{ type = "brake", offset = Vector(-93.4984,23.6079,29.352), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,23.95,28.9367), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,23.9511,28.1073), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,24.2964,28.5216), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,23.6077,27.6936), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,24.9034,28.5066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,25.5054,28.489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,26.1128,28.4722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,26.7162,28.4551), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,27.4684,29.1847), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,27.8105,28.7695), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,28.157,28.3544), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,27.8117,27.9401), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,27.4683,27.5263), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,28.7639,28.3394), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,29.3659,28.3218), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,29.9733,28.305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,30.5768,28.2879), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,31.2767,29.0077), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,31.6187,28.5924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,31.9653,28.1773), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,31.6199,27.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,32.5721,28.1623), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,33.1741,28.1448), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,33.7815,28.1279), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,34.3851,28.1108), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,31.2764,27.3493), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-23.6079,29.352), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-23.95,28.9367), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-23.9511,28.1073), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-24.2964,28.5216), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-23.6077,27.6936), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-24.9034,28.5066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-25.5054,28.489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-26.1128,28.4722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-93.4984,-26.7162,28.4551), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-27.4684,29.1847), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-27.8105,28.7695), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-28.157,28.3544), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-27.8117,27.9401), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-27.4683,27.5263), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-28.7639,28.3394), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-29.3659,28.3218), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-29.9733,28.305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-92.3517,-30.5768,28.2879), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-31.2767,29.0077), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-31.6187,28.5924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-31.9653,28.1773), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-31.6199,27.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-32.5721,28.1623), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-33.1741,28.1448), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-33.7815,28.1279), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-34.3851,28.1108), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "brake", offset = Vector(-91.1575,-31.2764,27.3493), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
-- rear lights 
	{ type = "taillight", offset = Vector(-93.4984,23.6079,29.352), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,23.95,28.9367), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,23.9511,28.1073), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,24.2964,28.5216), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,23.6077,27.6936), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,24.9034,28.5066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,25.5054,28.489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,26.1128,28.4722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,26.7162,28.4551), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,27.4684,29.1847), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,27.8105,28.7695), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,28.157,28.3544), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,27.8117,27.9401), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,27.4683,27.5263), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,28.7639,28.3394), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,29.3659,28.3218), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,29.9733,28.305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,30.5768,28.2879), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,31.2767,29.0077), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,31.6187,28.5924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,31.9653,28.1773), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,31.6199,27.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,32.5721,28.1623), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,33.1741,28.1448), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,33.7815,28.1279), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,34.3851,28.1108), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,31.2764,27.3493), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-23.6079,29.352), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-23.95,28.9367), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-23.9511,28.1073), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-24.2964,28.5216), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-23.6077,27.6936), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-24.9034,28.5066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-25.5054,28.489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-26.1128,28.4722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-93.4984,-26.7162,28.4551), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-27.4684,29.1847), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-27.8105,28.7695), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-28.157,28.3544), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-27.8117,27.9401), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-27.4683,27.5263), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-28.7639,28.3394), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-29.3659,28.3218), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-29.9733,28.305), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-92.3517,-30.5768,28.2879), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-31.2767,29.0077), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-31.6187,28.5924), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-31.9653,28.1773), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-31.6199,27.763), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-32.5721,28.1623), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-33.1741,28.1448), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-33.7815,28.1279), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-34.3851,28.1108), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
	{ type = "taillight", offset = Vector(-91.1575,-31.2764,27.3493), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 2},
-- headlights		
	--low
        { type = "headlight", offset = Vector(76.8625,35.2502,20.4777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(76.8625,-35.2502,20.4777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(76.8625,35.2502,20.4777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(76.8625,-35.2502,20.4777),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamsestoelemento10" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1000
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
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 12000 )
        self:SetMaxRPMTorque( 15000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 16500 ) 

        self:SetMaxSteerAngle( 25 )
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

        self:CreateSeat( Vector( -16,17,1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( -7,-17,1 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(50.976,37.9169,15), {
            model = "models/lambo/wheel_lamsestoelemento10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(50.976,-37.9169,15), {
            model = "models/lambo/wheel_lamsestoelemento10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16.5
        } )

        self:CreateWheel( Vector(-68.6292,37.9169,15), {
            model = "models/lambo/wheel_lamsestoelemento10.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 17
        } )

        self:CreateWheel( Vector(-68.6292,-37.9169,15), {
            model = "models/lambo/wheel_lamsestoelemento10.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.5, 1.12 ),
           useModelSize = false,
            radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 36, 36, 36 )
end


