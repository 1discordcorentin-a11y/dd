-- oink.industries
-- lua source: lua/entities/contagion_blackhawk.lua
AddCSLuaFile()

if not Glide then return end
ENT.PrintName = "Blackhawk"
ENT.GlideCategory = "Contagion"
ENT.Type = "anim"
ENT.Base = "base_glide_heli"
ENT.Author = "Monochrome, Exidnost"
ENT.IconOverride = "gui/glide/contagion/blackhawk.png"

ENT.MainRotorOffset = Vector( 29, 0, 70 )
ENT.TailRotorOffset = Vector( -360, -12, 99 )
ENT.TailRotorAngle = Angle( 0, 0, -20 )

if CLIENT then

    ENT.CameraOffset = Vector( -740, 0, 150 )

    ENT.ExhaustPositions = {
        Vector( -59, 42, 49 ),
        Vector( -59, -42, 49 )
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 29, 0, 60 ), angle = Angle( 0, 0, 0 ) }
    }

    ENT.StrobeLights = {
        { offset = Vector( -370, 0, 107 ), blinkTime = 0, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -339, 79, 21 ), blinkTime = 0.1, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -339, -79, 21 ), blinkTime = 0.6, spriteMaterial = Material( "models/glide/gtav/corona" ) }
    }

    ENT.RotorBeatInterval = 0.09
end

if SERVER then

    ENT.ChassisMass = 1000
    ENT.ChassisModel = "models/glide/contagion/blackhawk.mdl"

    ENT.MainRotorRadius = 320
    ENT.TailRotorRadius = 70

    ENT.MainRotorModel = "models/glide/contagion/blackhawk_rotor_main.mdl"
    ENT.MainRotorFastModel = "models/glide/contagion/blackhawk_rotor_main.mdl"

    ENT.TailRotorModel = "models/glide/contagion/blackhawk_rotor_rear.mdl"
    ENT.TailRotorFastModel = "models/glide/contagion/blackhawk_rotor_rear.mdl"

    ENT.SpawnPositionOffset = Vector( 0, 0, 80 )
    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )

        self:CreateSeat( Vector( 143, 27, -4 ), nil, Vector( 76, 80, -50 ), true )
        self:CreateSeat( Vector( 143, -26, -4 ), nil, Vector( 76, -80, -50 ), true )
        self:CreateSeat( Vector( 43, 21, -5 ), nil, Vector( 20, 90, -50 ), true )
        self:CreateSeat( Vector( 43, -21, -5 ), nil, Vector( -20, -90, -50 ), true )
        self:CreateSeat( Vector( 43, 0, -5 ), nil, Vector( -20, -90, -50 ), true )
        self:CreateSeat( Vector( -9, 32, -5 ), nil, Vector( 20, 90, -50 ), true )
        self:CreateSeat( Vector( -9, -32, -5 ), nil, Vector( -20, -90, -50 ), true )
        self:CreateSeat( Vector( -9, 10, -5 ), nil, Vector( -20, -90, -50 ), true )
        self:CreateSeat( Vector( -9, -10, -5 ), nil, Vector( -20, -90, -50 ), true )
end
end

