-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/feu_vert_d14.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "feu_vert_base"
ENT.PrintName = "Dépanneuse Renault D14"
ENT.Author = "Feu Vert"
ENT.GlideCategory = "FEU_VERT"
ENT.ChassisModel = "models/w4nou/renault_d14_flatbed.mdl"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.CanSwitchSiren = true
ENT.LPSansSirene = true

ENT.LPWheels = {
    { bone = "fl_wheel", att = "wheel_fl", pos = Vector( 113.1, 58.0, 22.8 ), steer = 1 },
    { bone = "fr_wheel", att = "wheel_fr", pos = Vector( 113.1, -57.4, 22.8 ), steer = 1 },
    { bone = "br_wheel", att = "wheel_rr", pos = Vector( -155.6, -51.7, 22.8 ), steer = 0 },
    { bone = "bl_wheel", att = "wheel_rl", pos = Vector( -155.6, 52.3, 22.8 ), steer = 0 },
}
ENT.LPWheelRadius = 20.5
ENT.LPWheelMode = "pose"
ENT.AngularDrag = Vector( -5, -0.5, -6 )

ENT.LPDirection = {
    angle = 52,
    coneAngle = 0.35,
    coneVitesse = 900,
    reactivite = 5,
}
ENT.LPInertieFacteur = Vector( 1, 1, 1.15 )

ENT.LPProps = {
    { model = "models/w4nou/mercura_vega.mdl", pos = Vector( 0, 130, 125.5 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 1, bodygroups = { { 2, 4 }, { 0, 1 } } },
    { model = "models/w4nou/mercura_vega.mdl", pos = Vector( 0, 40, 126 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 1, bodygroups = { { 2, 4 }, { 0, 1 } } },
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( -20, 169.5, 61 ), ang = Angle( 0, -90, 0 ), scale = 1, skin = 0 },
    { model = "models/supermighty/photon/whelen_linz3.mdl", pos = Vector( 20, 169.5, 61 ), ang = Angle( 0, -90, 0 ), scale = 1, skin = 0 },
}

ENT.FeuVertPlateau = {
    arriere = -255,
    avant = -8,
    hauteur = 46.2,
    largeur = 104,
    treuil = Vector( -4, 0, 60 ),

    glissement = 200,
    epaisseur = 8,
    coupe = 40,
    coupeAvant = 35,
}

local function Lisse( f ) return f * f * ( 3 - 2 * f ) end

function ENT:FeuVertPosePlateau( s, sol )
    local P = self.FeuVertPlateau
    local u = Lisse( math.Clamp( s * 2, 0, 1 ) )
    local v = Lisse( math.Clamp( s * 2 - 1, 0, 1 ) )
    local L = P.avant - P.arriere
    local chute = math.max( 0, P.hauteur - ( ( sol or 0 ) + P.epaisseur ) )
    local tetaMax = math.deg( math.asin( math.min( chute / L, 0.5 ) ) )
    local teta = tetaMax * v

    local o = Vector( P.arriere - P.glissement * u, 0, P.hauteur - L * math.sin( math.rad( teta ) ) )
    local ang = Angle( -teta, 0, 0 )
    local repos = Vector( P.arriere, 0, P.hauteur )
    repos:Rotate( ang )
    return o - repos, ang
end

ENT.FeuVertOutils = {
    { nom = "crochet du treuil", pos = Vector( -262, 0, 40 ), rayon = 70, outils = { "feu_vert_crochet" }, surPlateau = true },
    { nom = "commande du treuil", pos = Vector( -205, 60, 40 ), rayon = 70, outils = { "feu_vert_telecommande" } },
}

if CLIENT then

    ENT.CameraCenterOffset = Vector( -45, 0, 80 )
    ENT.CameraOffset = Vector( -480, 0, 70 )

    function ENT:GetFirstPersonOffset( seatIndex, localEyePos )
        if seatIndex == 1 then return Vector( 122, 23, 98 ) end
        if seatIndex == 2 then return Vector( 122, -23, 98 ) end
        return localEyePos
    end
    ENT.HornSound = "glide/horns/large_truck_horn_2.wav"

    ENT.ExhaustOffsets = {
        { pos = Vector( 40, -55, 14 ) },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 150, 0, 70 ), angle = Angle(), width = 70 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 140, 0, 60 ), angle = Angle() },
    }

    ENT.Headlights = {
        { offset = Vector( 170, 37, 28 ) },
        { offset = Vector( 170, -37, 28 ) },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 168.5, 37, 28 ), dir = Vector( 1, 0, 0 ), size = 24 },
        { type = "headlight", offset = Vector( 168.5, -37, 28 ), dir = Vector( 1, 0, 0 ), size = 24 },
        { type = "taillight", offset = Vector( -229, 44, 22 ), dir = Vector( -1, 0, 0 ), size = 12 },
        { type = "taillight", offset = Vector( -229, -44, 22 ), dir = Vector( -1, 0, 0 ), size = 12 },
        { type = "brake", offset = Vector( -229, 44, 22 ), dir = Vector( -1, 0, 0 ), size = 16 },
        { type = "brake", offset = Vector( -229, -44, 22 ), dir = Vector( -1, 0, 0 ), size = 16 },
        { type = "reverse", offset = Vector( -229, 39, 22 ), dir = Vector( -1, 0, 0 ), size = 12 },
        { type = "reverse", offset = Vector( -229, -39, 22 ), dir = Vector( -1, 0, 0 ), size = 12 },
        { type = "signal_left", offset = Vector( -229, 49, 22 ), dir = Vector( -0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 14 },
        { type = "signal_right", offset = Vector( -229, -49, 22 ), dir = Vector( -0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 14 },
        { type = "signal_left", offset = Vector( 169, 49, 29 ), dir = Vector( 0.7, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 18 },
        { type = "signal_right", offset = Vector( 169, -49, 29 ), dir = Vector( 0.7, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 18 },
    }

    local ORANGE = Color( 255, 150, 20 )
    ENT.SirenCycle = 0.8
    ENT.SirenLights = {}

    local function Ajouter( offset, dir, t, taille, rayon )
        local l = ENT.SirenLights
        l[#l + 1] = { offset = offset, dir = dir, time = t, duration = 0.12, color = ORANGE, size = taille, lightRadius = rayon or 0 }
    end

    local function Rampe( x0, z0, lumiere )
        for _, cote in ipairs( { 1, -1 } ) do
            local debut = cote == 1 and 0 or 0.4
            for n, t in ipairs( { debut, debut + 0.2 } ) do
                for _, y in ipairs( { 18.5, 24.75 } ) do
                    Ajouter( Vector( x0 + 7.4, y * cote, z0 ), Vector( 1, 0, 0 ), t, 14 )
                    Ajouter( Vector( x0 - 4.7, y * cote, z0 ), Vector( -1, 0, 0 ), t, 14 )
                end

                Ajouter( Vector( x0 + 1.4, 29.4 * cote, z0 ), Vector( 0, cote, 0 ), t, 16, lumiere and n == 1 and 220 or 0 )
            end
        end
    end

    Rampe( 130, 125.5, true )
    Rampe( 40, 126, false )

    Ajouter( Vector( 171, 20, 61 ), Vector( 1, 0, 0 ), 0, 12 )
    Ajouter( Vector( 171, 20, 61 ), Vector( 1, 0, 0 ), 0.2, 12 )
    Ajouter( Vector( 171, -20, 61 ), Vector( 1, 0, 0 ), 0.4, 12 )
    Ajouter( Vector( 171, -20, 61 ), Vector( 1, 0, 0 ), 0.6, 12 )

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "hauler" )
    end

    local MODELE_VERS_GLIDE = Angle( 0, -90, 0 )

    function ENT:LPRemoveVisual()
        if IsValid( self.feuvertPlateau ) then self.feuvertPlateau:Remove() end
        self.feuvertPlateau = nil
        baseclass.Get( "feu_vert_base" ).LPRemoveVisual( self )
    end

    function ENT:LPDessinApres( csm )
        local P = self.FeuVertPlateau
        local b = self.feuvertPlateau
        if not IsValid( b ) then
            b = ClientsideModel( self:GetModel(), RENDERGROUP_OPAQUE )
            if not IsValid( b ) then return end
            b:SetNoDraw( true )
            b:SetBodygroup( 1, 1 )
            self.feuvertPlateau = b

            local mn, mx = self:OBBMins(), self:OBBMaxs()
            local r = math.max( -mn.x, mx.x, -mn.y, mx.y ) + P.glissement + 20
            self:SetRenderBounds( Vector( -r, -r, mn.z - 20 ), Vector( r, r, mx.z + 60 ) )
        end
        if b:GetSkin() ~= csm:GetSkin() then b:SetSkin( csm:GetSkin() ) end
        b:SetLOD( csm.lpLod or -1 )

        local cible = self:GetNW2Float( "FeuVertPlateau", 0 )
        self.feuvertS = self.feuvertS and Lerp( math.min( 1, FrameTime() * 12 ), self.feuvertS, cible ) or cible
        if math.abs( self.feuvertS - cible ) < 0.001 then self.feuvertS = cible end

        local lp, la = self:FeuVertPosePlateau( self.feuvertS, self:GetNW2Float( "FeuVertSol", 0 ) )
        local bp, ba = LocalToWorld( lp, la, self:GetPos(), self:GetAngles() )
        local mp, ma = LocalToWorld( vector_origin, MODELE_VERS_GLIDE, bp, ba )
        b:SetPos( mp )
        b:SetAngles( ma )
        b:SetupBones()

        local haut, avant = ba:Up(), ba:Forward()
        local ancien = render.EnableClipping( true )
        render.PushCustomClipPlane( haut, haut:Dot( bp + haut * P.coupe ) )
        render.PushCustomClipPlane( -avant, ( -avant ):Dot( bp + avant * P.coupeAvant ) )
        b:DrawModel()
        render.PopCustomClipPlane()
        render.PopCustomClipPlane()
        render.EnableClipping( ancien )
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 30 )
    ENT.ChassisMass = 2200

    ENT.LPSkin = 3
    ENT.LPBodygroups = { [1] = 0, [3] = 1 }

    ENT.LPSeats = {
        { pos = Vector( 112, 23, 57 ), ang = Angle( 0, 270, 0 ), exit = Vector( 112, 100, 10 ) },
        { pos = Vector( 117, -23, 57 ), ang = Angle( 0, 270, 0 ), exit = Vector( 117, -100, 10 ) },
    }

    ENT.LPEngine = {
        SuspensionLength = 10,
        SpringStrength = 1800,
        SpringDamper = 5000,
        BrakePower = 4800,
        ForwardTractionMax = 6000,
        SideTractionMultiplier = 85,
        SideTractionMaxAng = 25,
        SideTractionMax = 4500,
        SideTractionMin = 3500,
        MinRPMTorque = 5200,
        MaxRPMTorque = 6000,
        DifferentialRatio = 0.4,
        TransmissionEfficiency = 0.8,
        PowerDistribution = -0.7,
        MaxSteerAngle = 52,
        CounterSteer = 0.3,
        MaxRPM = 3800,
        TurboCharged = true,
    }
end

