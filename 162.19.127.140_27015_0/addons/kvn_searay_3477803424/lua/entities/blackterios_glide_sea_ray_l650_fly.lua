-- oink.industries
-- lua source: addons/kvn_searay_3477803424/lua/entities/blackterios_glide_sea_ray_l650_fly.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_boat" -- type of glide vehicle

ENT.PrintName = "Sea Ray L650 Fly" -- model name in spawnlist
ENT.GlideCategory = "BlackteriosGLIDEBoats" -- category (defined in the lua file)
ENT.ChassisModel = "models/blackterios_glide_vehicles/searayl650fly/searayl650fly.mdl" -- model 
 
ENT.Author = "Blackterio" -- Author

ENT.IconOverride = "entities/searayl650fly_blackterio.png" -- spawnlist icon, always in the materials/entities folder

DEFINE_BASECLASS( "base_glide_boat" ) -- strictly necessary if you wanna make support for custom anims (for example speedometers or tachometers)

local DRIVER_POSE_DATA = {
    ["ValveBiped.Bip01_L_Thigh"] = Angle( -15, 15, 0 ),
    ["ValveBiped.Bip01_L_Calf"] = Angle( 10, -15, 0 ),
    ["ValveBiped.Bip01_R_Thigh"] = Angle( 15, 15, -0  ),
    ["ValveBiped.Bip01_R_Calf"] = Angle( -15, -15, -0 ),    
	
	["ValveBiped.Bip01_R_Hand"] = Angle( 10, -12, 5  ),
    ["ValveBiped.Bip01_L_Hand"] = Angle( -10, 12, -5 ),	
	
	["ValveBiped.Bip01_R_UpperArm"] = Angle( 0, 38, 8  ),
    ["ValveBiped.Bip01_L_UpperArm"] = Angle( 0, 38, 5 ),
	
	["ValveBiped.Bip01_R_Forearm"] = Angle( -15, -25, 0  ),
    ["ValveBiped.Bip01_L_Forearm"] = Angle( 10, -25, -0 ),
	
}

	
local POSE_DATA = {

    ["ValveBiped.Bip01_L_Thigh"] = Angle( -5, -3, 0 ),
    ["ValveBiped.Bip01_L_Calf"] = Angle( 5, 18, 0 ),
    ["ValveBiped.Bip01_R_Thigh"] = Angle( 5, -3, 0  ),
    ["ValveBiped.Bip01_R_Calf"] = Angle( -5, 18, -0 ),    
	
	["ValveBiped.Bip01_L_Foot"] = Angle( 10, -25, 0  ),
    ["ValveBiped.Bip01_R_Foot"] = Angle( -10, -25, -0 ),


}	


if CLIENT then

function ENT:GetSeatBoneManipulations( seatIndex )
    if seatIndex >= 2 then
        return POSE_DATA
    end              
	return DRIVER_POSE_DATA
end

    ENT.CameraOffset = Vector( -480, 0, 100 ) -- camera position (x,y,z)
    ENT.CameraAngleOffset = Angle( 7, 0, 0 ) -- camera angle
	ENT.CameraCenterOffset = Vector( 0, 0, 35 )
	ENT.WaterParticlesScale = 3
    
	
    ENT.PropellerPositions = {
        Vector( -230.972, 29.165, -61.527 ),
        Vector( -230.9729, -29.165, -61.527 )
    }

	
    ENT.EngineFireOffsets = {
        { offset = Vector( 0, 0, 0 ), angle = Angle( 0, 90, 0 ), scale = 3 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 0, 0, 0 ), angle = Angle( 0, 0, 0 ), width = 15 },
    }



    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 0, 0, 0 ) -- vehicle position where sounds are emited
        stream:LoadPreset( "asea" ) -- sounds .json file NAME (located on the data_static/glide/stream_presets/ folder)
    end
    end
	
if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, 0 ) ) -- Center of mass (X Y Z)
    end
    ENT.SpawnPositionOffset = Vector( 0, 0, 50 )
    ENT.ChassisMass = 5000
    ENT.CollisionDamageMultiplier = 0.1
    ENT.SoftCollisionSound = "Glide.Collision.BoatHard"

    -- If you have not overritten `ENT:GetBuoyancyOffsets`,
    -- this variable moves the auto-generated points on the Z axis.
    ENT.BuoyancyPointsZOffset = 0.2

    -- If you have not overritten `ENT:GetBuoyancyOffsets`,
    -- this variable spaces out the auto-generated points on the X axis.
    ENT.BuoyancyPointsXSpacing = 0.4

    -- If you have not overritten `ENT:GetBuoyancyOffsets`,
    -- this variable spaces out the auto-generated points on the Y axis.
    ENT.BuoyancyPointsYSpacing = 0.9


    -- Drag & force constants for floating on water.
    ENT.BoatParams = {



        buoyancy = 55,           -- How strong is the buoyancy force on each buoyancy point?
        buoyancyDepth = 500,     -- How far from the water surface each buoyancy point have to be for the `buoyancy` to fully apply?

        turbulanceForce = 50,  -- Force to wobble the vehicle
        alignForce = 100,       -- Force to align the vehicle towards the direction of movement
        maxSpeed = 1300,        -- Stop applying `engineForce` once the vehicle hits this speed

        engineForce = 300,
        engineLiftForce = 30, -- Pitch the vehicle up when accelerating
        turnForce = 500,
        rollForce = 200         -- Roll the vehicle when turning
    }
	
    function ENT:CreateFeatures()
        self:CreateSeat( Vector( -115, 38, 134 ), Angle( 0, -90, 0 ), Vector( -220, 38, 134 ), true )
		
        self:CreateSeat( Vector( -37, -25, 66 ), Angle( 0, -90, 0 ), Vector( -238, -25, 46 ), true )
        self:CreateSeat( Vector( 27, -25, 66 ), Angle( 0, 90, 0 ), Vector( -238, 25, 46 ), true )
		
        self:CreateSeat( Vector( -238, -15, 134 ), Angle( 0, -90, 0 ), Vector( -238, -15, 150 ), true )

        self:CreateSeat( Vector( -210, -50, 134 ), Angle( 0, 0, 0 ), Vector( -210, -50, 150 ), true )
        self:CreateSeat( Vector( -210, 20, 134 ), Angle( 0, 180, 0 ), Vector( -210, 20, 150 ), true )
		
        self:CreateSeat( Vector( -258, -28, 55 ), Angle( 0, -90, 0 ), Vector( -278, -28, 55 ), true )
        self:CreateSeat( Vector( -258, -0, 55 ), Angle( 0, -90, 0 ), Vector( -278, 0, 55 ), true )
        self:CreateSeat( Vector( -258, 28, 55 ), Angle( 0, -90, 0 ), Vector( -278, 28, 55 ), true )
		
        self:CreateSeat( Vector( 160, 0, 85 ), Angle( 0, -90, 0 ), Vector( 180, 0, 90 ), true )
    end
end
