-- oink.industries
-- lua source: lua/entities/contagion_helicopter_bell206.lua
AddCSLuaFile()

if not Glide then return end
ENT.PrintName = "Helicopter Bell 206"
ENT.GlideCategory = "Contagion"
ENT.Type = "anim"
ENT.Base = "base_glide_heli"
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/helicopter_bell206.png"

ENT.MainRotorOffset = Vector( -10, 0, 70 )
ENT.TailRotorOffset = Vector( -278, 5, 50 )

if CLIENT then
    ENT.CameraOffset = Vector( -700, 0, 150 )

    ENT.ExhaustPositions = {
        Vector( -53, 17, 73 ),
        Vector( -53, -17, 73 )
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -10, 0, 60 ), angle = Angle( 0, 0, 0 ) }
    }

    ENT.StrobeLights = {
        { offset = Vector( -307, -10, 93 ), blinkTime = 0, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -196, 43, 37 ), blinkTime = 0.1, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -196, -43, 37 ), blinkTime = 0.6, spriteMaterial = Material( "models/glide/gtav/corona" ) }
    }

    ENT.RotorBeatInterval = 0.09
end

if SERVER then
    ENT.ChassisMass = 500
    ENT.ChassisModel = "models/glide/contagion/helicopter_bell206.mdl"

    ENT.MainRotorRadius = 240
    ENT.TailRotorRadius = 50

    ENT.MainRotorModel = "models/glide/contagion/helicopter_bell206_rotor_main.mdl"
    ENT.MainRotorFastModel = "models/glide/contagion/helicopter_bell206_rotor_main.mdl"

    ENT.TailRotorModel = "models/glide/contagion/helicopter_bell206_rotor_rear.mdl"
    ENT.TailRotorFastModel = "models/glide/contagion/helicopter_bell206_rotor_rear.mdl"

    ENT.SpawnPositionOffset = Vector( 0, 0, 80 )
    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )

        self:CreateSeat( Vector( 46, 14, -4 ), nil, Vector( 76, 80, -50 ), true )
        self:CreateSeat( Vector( 46, -14, -4 ), nil, Vector( 76, -80, -50 ), true )
        self:CreateSeat( Vector( -3, 13, -4 ), nil, Vector( 20, 90, -50 ), true )
        self:CreateSeat( Vector( -3, -13, -4 ), nil, Vector( -20, -90, -50 ), true )
    end
end

