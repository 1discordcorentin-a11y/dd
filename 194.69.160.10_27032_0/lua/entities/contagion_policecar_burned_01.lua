-- oink.industries
-- lua source: lua/entities/contagion_policecar_burned_01.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Policecar Burned"
ENT.GlideCategory = "Contagion"
ENT.ChassisModel = "models/glide/contagion/policecar_burned_01.mdl"
ENT.ExplosionGibs = { "models/glide/contagion/policecar_burned_01.mdl" }
ENT.Author = "Renafox, Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/policecar_burned_01.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -5, -50, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 5, -50, 0 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 5, 30, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( -5, 30, 0 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "left4dead/vehicles/vic_horn.wav"
    ENT.StartSound = "left4dead/vehicles/vic_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/vic_stop.wav"
    ENT.CameraOffset = Vector( -260, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 60
    ENT.ExhaustOffsets = {
        { pos = Vector( -107,37,-8 ), angle = Angle( -40, 0, 0 ), scale = 2 },
        { pos = Vector( -107,-37,-8 ), angle = Angle( -40, 0, 0 ), scale = 2 },
    }
	
    ENT.EngineSmokeStrips = {
        { offset = Vector( 115, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 20 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 115, 0, 9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_vic" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 10, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1400
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 10
    ENT.UnflipForce = 50
	ENT.StartupTime	= 3	
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.8,
            [2] = 1.2,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.45,
            [6] = 0.2
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 800
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 800 )


        self:SetDifferentialRatio( 1.6 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 1000 )

        self:SetMinRPMTorque( 1200 )
        self:SetMaxRPMTorque( 2000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 6000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 7 )
        self:SetSteerConeMaxSpeed( 2500 )
        self:SetSteerConeMaxAngle( 0.3 )
		self:SetCounterSteer ( 0.1 )

        self:SetForwardTractionMax( 2500 )
        self:SetSideTractionMultiplier( 70 )
        self:SetSideTractionMaxAng( 15 )
        self:SetSideTractionMax( 500 )
        self:SetSideTractionMin( 4000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 0,18.5,-10 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 17, -19, -6 ), Angle( 0, -90, 24 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -24, -18, -6 ), Angle( 0, -90, 14 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -24, 18, -6 ), Angle( 0, -90, 14 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 72,36,5 ), {
            model = "models/glide/contagion/policecar_burned_01_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 72,-36,5 ), {
            model = "models/glide/contagion/policecar_burned_01_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -50,36,5 ), {
            model = "models/glide/contagion/policecar_burned_01_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
        } )

        self:CreateWheel( Vector( -50,-36,5 ), {
            model = "models/glide/contagion/policecar_burned_01_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.5, 1.1 ),
        } )        
        self:ChangeWheelRadius( 15 )
    end
	
end

