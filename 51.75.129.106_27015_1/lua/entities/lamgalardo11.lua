-- oink.industries
-- lua source: lua/entities/lamgalardo11.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Lamborghini Gallardo LP 570-4 Superleggera'11"
ENT.GlideCategory = "Lamborghini"
ENT.ChassisModel = "models/lambo/lamgalardo11.mdl"
ENT.ExplosionGibs = { "models/lambo/lamgalardo11.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/lambo/lamgalardo11.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -4, -16, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( -4, -16, 0 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 0, 0, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 0, 0, 0 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -145, 0, 45 )
    ENT.CameraAngleOffset = Angle( 8, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-90.7927,27.3526,11.4561), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-92.0345,22.771,11.8985), angle = Angle( 0, 0, 0 ), scale = 2 },
		{ pos = Vector(-90.7927,-27.3526,11.4561), angle = Angle( 0, 0, 0 ), scale = 2 },
        { pos = Vector(-92.0345,-22.771,11.8985), angle = Angle( 0, 0, 0 ), scale = 2 },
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
        { type = "reverse", offset = Vector( -86.2384,25.3177,29.5616 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 10 },
        { type = "reverse", offset = Vector( -86.2384,-25.3177,29.5616 ),color = Color(255,255,255,100), dir = Vector( -1, 0, 0 ), size = 10 },
-- brake lights 
	{ type = "brake", offset = Vector(-85.1702,29.0677,27.7065), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-86.312,25.1618,27.939), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-87.3141,21.1663,28.1385), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-85.1702,-29.0677,27.7065), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-86.312,-25.1618,27.939), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "brake", offset = Vector(-87.3141,-21.1663,28.1385), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- rear lights 
	{ type = "taillight", offset = Vector(-85.1702,29.0677,27.7065), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-86.312,25.1618,27.939), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-87.3141,21.1663,28.1385), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-85.1702,-29.0677,27.7065), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-86.312,-25.1618,27.939), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
	{ type = "taillight", offset = Vector(-87.3141,-21.1663,28.1385), dir = Vector( -1, 0, 0 ), color = Color(255,0,0,100), size = 10},
-- headlights		
	--low
        { type = "headlight", offset = Vector(68.9202,30.6138,19.9091),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15 },
        { type = "headlight", offset = Vector(68.9202,-30.6138,19.9091),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15  },	
	--high
        { type = "headlight", offset = Vector(68.9202,30.6138,19.9091),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"    },
        { type = "headlight", offset = Vector(68.9202,-30.6138,19.9091),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 15, beamType = "high"     },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "lamgalardo05" )
    end
end
	
    ENT.LightBodygroups = {
	{ type = "reverse", bodyGroupId = 9, subModelId = 1 },
	{ type = "brake_or_taillight", bodyGroupId = 8, subModelId = 1 },	
	{ type = "headlight", bodyGroupId = 7, subModelId = 1 },	
    { type = "signal_right", bodyGroupId = 11, subModelId = 1 },
    { type = "signal_left", bodyGroupId = 10, subModelId = 1 },
    }

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_gauge", self._SmoothSpeed)


        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

    end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1400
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

        self:SetMinRPMTorque( 9000 )
        self:SetMaxRPMTorque( 12350 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 11500 ) 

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

        self:CreateSeat( Vector( -15,16,-3 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  
        self:CreateSeat( Vector( 5,-16,-3 ), Angle( 0, -90, 20 ), Vector( 20.0,80,50 ), true )    

        self:CreateWheel( Vector(46.8247,34.4068,13), {
            model = "models/lambo/wheel_lamgalardo11.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.28, 0.5, 1.28 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14.5
        } )

        self:CreateWheel( Vector(46.8247,-34.4068,13), {
            model = "models/lambo/wheel_lamgalardo11.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.28, 0.5, 1.28 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 14.5
        } )

        self:CreateWheel( Vector(-61.1293,34.4068,13), {
            model = "models/lambo/wheel_lamgalardo11.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.28, 0.5, 1.28 ),
           useModelSize = false,
            radius = 15
        } )

        self:CreateWheel( Vector(-61.1293,-34.4068,13), {
            model = "models/lambo/wheel_lamgalardo11.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.28, 0.5, 1.28 ),
           useModelSize = false,
            radius = 15
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


