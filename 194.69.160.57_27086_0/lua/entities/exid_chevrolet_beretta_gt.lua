-- oink.industries
-- lua source: lua/entities/exid_chevrolet_beretta_gt.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Beretta GT"
ENT.GlideCategory = "Exidnost - Coupes/Hatchbacks"
ENT.ChassisModel = "models/glide/exid/chevrolet_beretta_gt.mdl"
ENT.ExplosionGibs = { "models/glide/exid/chevrolet_beretta_gt.mdl" }
ENT.Author = "n1ck, Exidnost"
ENT.IconOverride = "gui/glide/exid/chevrolet_beretta_gt.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 6
    return localEyePos
end

if CLIENT then
        -- === ANALOG SPEEDOMETER ===
    if not surface.HasFont or not surface.HasFont("chevrolet_corvette_c4font") then
        surface.CreateFont("chevrolet_corvette_c4font", {
            font = "Roboto",
            size = 50,
            weight = 700,
            antialias = true,
        })
    end
	
    local speedometerPos = Vector(23, 17.4, 19.9)
    local speedometerAng = Angle(0, -90, 70)

    function ENT:DrawSpeedometer()
        if not self:GetEngineState() or self:GetEngineState() == 0 then return end

        local speed = math.floor(self:GetVelocity():Length() * 0.043)

        local pos = self:LocalToWorld(speedometerPos)
        local ang = self:LocalToWorldAngles(speedometerAng)

        cam.Start3D2D(pos, ang, 0.02)
            draw.SimpleText(speed .. "", "chevrolet_corvette_c4font", 0, 0, Color(240, 180, 120, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end

    function ENT:DrawTranslucent()
        self:DrawModel()
        self:DrawSpeedometer()
    end
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -250, 0, 55 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )

    ENT.EngineSmokeStrips = {
        { offset = Vector( 105, 0, 8 ), angle = Angle( -20, 0, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 105, 0, 8 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 95,25,9 ) },
        { offset = Vector( 95,-25,9 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -105,22,12 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -105,-22,12 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
        { type = "reverse", offset = Vector( -104,22,18 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -104,-22,18 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -103,30,12 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -103,-30,12 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -103,30,12 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -103,-30,12 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 95,25,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 95,-25,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 97,18,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 97,-18,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 95,25,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 95,-25,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
        { type = "headlight", offset = Vector( 97,18,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 97,-18,9 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 83,36,4 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 83,-36,4 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -84,38,6.5 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -84,-38,6.5 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( -103,30,18 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -103,-30,18 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "futo" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -10 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 30 )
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
            [1] = 1.6,
            [2] = 1.1,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.35
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 5000 )
        self:SetSideTractionMultiplier( 25 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -17,15.5,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 0, -16, -6 ), Angle( 0, -90, 20 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -35,-16,-6 ), Angle( 0, -90, 20 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -35,16,-6 ), Angle( 0, -90, 20 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 60,34,9 ), {
            model = "models/glide/exid/chevrolet_beretta_gt_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 60,-34,9 ), {
            model = "models/glide/exid/chevrolet_beretta_gt_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -62,34,9 ), {
            model = "models/glide/exid/chevrolet_beretta_gt_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
        } )

        self:CreateWheel( Vector( -62,-34,9 ), {
            model = "models/glide/exid/chevrolet_beretta_gt_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.4, 1.1 ),
        } )        

    end
	
end


