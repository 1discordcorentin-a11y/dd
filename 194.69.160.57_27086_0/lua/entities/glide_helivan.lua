-- oink.industries
-- lua source: lua/entities/glide_helivan.lua
AddCSLuaFile()

if not Glide then return end

ENT.GlideCategory = "helivan"

ENT.Type = "anim"
ENT.Base = "glide_stuff_man"
ENT.PrintName = "Heli-van"

ENT.MainRotorOffset = Vector( -30, 0, 128 )
ENT.TailRotorOffset = Vector( -242.8, 22.2, 64.4 )

if CLIENT then
    ENT.CameraOffset = Vector( -550, 0, 150 )

    ENT.ExhaustPositions = {
        Vector( -34.7, 51, 41.5 )
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -34.7, 51, 41.5 ), angle = Angle( 330, 0, 0 ) },
		{ offset = Vector( -34.7, -51, 41.5 ), angle = Angle( 330, 0, 0 ) }
    }

    ENT.StrobeLights = {
        { offset = Vector( 95.5, 36.4, 33 ), blinkTime = 1 },
        { offset = Vector( 95.5, -36.4, 33 ), blinkTime = 1 }
    }

    ENT.StrobeLightColors = {
        Color( 255, 255, 255 ),
        Color( 255, 255, 255 )
    }

    ENT.StartSoundPath = "glide/helicopters/start_2.wav"
    ENT.DistantSoundPath = "glide/helicopters/distant_loop_1.wav"
    ENT.TailSoundPath = "glide/helicopters/tail_rotor_2.wav"

    ENT.JetSoundPath = "glide/helicopters/jet_1.wav"
    ENT.JetSoundLevel = 65
    ENT.JetSoundVolume = 0.15

    ENT.BassSoundSet = "Glide.MilitaryRotor.Bass"
    ENT.MidSoundSet = "Glide.MilitaryRotor.Mid"
    ENT.HighSoundSet = "Glide.MilitaryRotor.High"

    ENT.BassSoundVol = 1.0
    ENT.MidSoundVol = 0.7
    ENT.HighSoundVol = 0.4

    ENT.WeaponInfo = {
        { name = "#glide.weapons.mgs", icon = "glide/icons/bullets.png" },
        { name = "#glide.weapons.missiles", icon = "glide/icons/rocket.png" }
    }

    ENT.CrosshairInfo = {
        { iconType = "dot" },
        { iconType = "square" },
        { iconType = "square" }
    }

    function ENT:AllowFirstPersonMuffledSound( seatIndex )
        return seatIndex < 3
    end
end

if SERVER then
    ENT.ChassisMass = 500
    ENT.ChassisModel = "models/zekkirels/helivan_body.mdl"

    ENT.MainRotorRadius = 183
    ENT.TailRotorRadius = 37

    ENT.MainRotorModel = "models/zekkirels/helivan_rmain_slow.mdl"
    ENT.MainRotorFastModel = "models/zekkirels/helivan_rmain_fast.mdl"

    ENT.TailRotorModel = "models/zekkirels/helivan_rrear_slow.mdl"
    ENT.TailRotorFastModel = "models/zekkirels/helivan_rrear_fast.mdl"

    ENT.ExplosionGibs = {
        "models/zekkirels/helivan_gib1.mdl",
		"models/zekkirels/helivan_gib2.mdl"
    }

    ENT.AngularDrag = Vector( -12, -15, -15 )

    ENT.HelicopterParams = {
        pushUpForce = 300,
        pitchForce = 800,
        yawForce = 1200,
        rollForce = 800,
        uprightForce = 900
    }

    ENT.WeaponSlots = {
        { maxAmmo = 0, fireRate = 0.07, replenishDelay = 0 },
        { maxAmmo = 2, fireRate = 1.0, replenishDelay = 4, ammoType = "missile" }
    }

    function ENT:CreateFeatures()

        self:CreateSeat( Vector( 42, 23, 28 ), nil, Vector( 50, 100, 0 ), true )
        self:CreateSeat( Vector( 42, -23, 28 ), nil, Vector( 50, -100, 0 ), true )
        self:CreateSeat( Vector( -43, -37, 22 ), Angle( 0, 0, 0 ), Vector( 0, 100, 0 ), true )
        self:CreateSeat( Vector( 42, 0, 28 ), Angle( 0, -90, 0 ), Vector( 50, -100, 0 ), true )
    end

    function ENT:GetSpawnColor()
        return Color( 255, 255, 255, 255 )
    end

    ENT.BulletOffsets = {
        Vector( 132.41, -0.07, 9.17 )
    }

    ENT.BulletAngles = {
        Angle( 0, 0, 0 )
    }

    ENT.MissileOffsets = {
        Vector( 119.3, -15.8, 10 )
    }

end

