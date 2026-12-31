-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/fva_pistolet.lua
AddCSLuaFile()

SWEP.PrintName = "Pistolet à peinture"
SWEP.Author = "Feu Vert"
SWEP.Instructions = "Clic gauche : peindre · Clic droit : relever la couleur d'un véhicule · R : choisir la couleur"
SWEP.Category = "Feu Vert"
SWEP.Spawnable = false
SWEP.Slot = 5
SWEP.SlotPos = 3
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/feu_vert_atelier/pistolet_peinture.mdl"
SWEP.UseHands = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local P = FVA.Config.Peinture

function SWEP:Initialize()
    self:SetHoldType( "pistol" )
end

function SWEP:Compresseur() return self:GetNW2Entity( "Compresseur" ) end

function SWEP:CouleurCible()
    local v = self:GetOwner():GetNWVector( "FVA_Couleur", Vector( 255, 255, 255 ) )
    return Color( v.x, v.y, v.z )
end

local function Racine( ent )
    for _ = 1, 3 do
        if not IsValid( ent ) or ent.IsGlideVehicle then break end
        ent = ent:GetParent()
    end
    return FVA.EstVehicule( ent ) and ent or nil
end

function SWEP:Pret()
    local c, ply = self:Compresseur(), self:GetOwner()
    if not IsValid( c ) or not IsValid( ply ) then return false, "Le pistolet n'est relié à aucun compresseur." end
    if not c:GetNW2Bool( "Marche" ) then return false, "Le compresseur est arrêté." end
    if ply:GetPos():Distance( c:GetPos() ) > P.Tuyau then return false, "Le tuyau est trop court." end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire( CurTime() + 0.1 )
    if CLIENT then return end
    local ply = self:GetOwner()
    local ok, raison = self:Pret()
    if not ok then
        self:SetNW2Bool( "Pulve", false )
        FVA.Refuser( ply, raison )
        return
    end
    self:SetNW2Bool( "Pulve", true )
    self.FinPulve = CurTime() + 0.2

    local tr = util.TraceLine( { start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * P.Portee, filter = ply } )
    local veh = Racine( tr.Entity )
    if not veh then return end
    local c, cible = veh:GetColor(), self:CouleurCible()
    local k = P.Vitesse
    local function Pas( a, b ) return math.Round( math.Approach( a, b, math.max( math.abs( b - a ) * k, 1 ) ) ) end
    veh:SetColor( Color( Pas( c.r, cible.r ), Pas( c.g, cible.g ), Pas( c.b, cible.b ), c.a ) )
    FVA.MemoriserPeinture( veh )
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire( CurTime() + 0.5 )
    if CLIENT then return end
    local ply = self:GetOwner()
    local tr = util.TraceLine( { start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * P.Portee * 1.5, filter = ply } )
    local veh = Racine( tr.Entity )
    if not veh then return end
    local c = veh:GetColor()
    ply:SetNWVector( "FVA_Couleur", Vector( c.r, c.g, c.b ) )
    FVA.Notifier( ply, string.format( "Couleur relevée : #%02X%02X%02X", c.r, c.g, c.b ) )
end

function SWEP:Reload()
    if CLIENT and IsFirstTimePredicted() and ( self.ProchainMenu or 0 ) < RealTime() then
        self.ProchainMenu = RealTime() + 0.6
        FVA.OuvrirCouleur()
    end
end

function SWEP:Think()
    if SERVER and self:GetNW2Bool( "Pulve" ) and CurTime() > ( self.FinPulve or 0 ) then
        self:SetNW2Bool( "Pulve", false )
    end
end

function SWEP:Holster()
    if SERVER then self:SetNW2Bool( "Pulve", false ) end
    return true
end

function SWEP:OnRemove()
    if IsValid( self.Pistolet ) then self.Pistolet:Remove() end
end

if SERVER then return end

local function Modele( self )
    if not IsValid( self.Pistolet ) then
        self.Pistolet = ClientsideModel( self.WorldModel, RENDERGROUP_OPAQUE )
        if IsValid( self.Pistolet ) then self.Pistolet:SetNoDraw( true ) end
    end
    return self.Pistolet
end

function SWEP:PreDrawViewModel( vm, arme, ply )
    local m = Modele( self )
    if not IsValid( m ) then return true end
    local a = EyeAngles()
    local pos = EyePos() + a:Forward() * 15 + a:Right() * 6.5 - a:Up() * 8
    local ang = Angle( a )
    ang:RotateAroundAxis( ang:Up(), -4 )
    if self:GetNW2Bool( "Pulve" ) then pos = pos + VectorRand() * 0.04 end
    m:SetPos( pos )
    m:SetAngles( ang )
    m:SetupBones()
    m:DrawModel()
    return true
end

function SWEP:DrawWorldModel()
    local ply = self:GetOwner()
    if not IsValid( ply ) then
        self:DrawModel()
        return
    end
    local os = ply:LookupBone( "ValveBiped.Bip01_R_Hand" )
    if not os then return end
    local m = Modele( self )
    if not IsValid( m ) then return end
    local pos = ply:GetBonePosition( os )
    local ang = ply:EyeAngles()
    m:SetPos( pos + ang:Forward() * 1.5 - ang:Up() * 1.2 )
    m:SetAngles( ang )
    m:SetupBones()
    m:DrawModel()
end

function SWEP:DrawWorldModelTranslucent() self:DrawWorldModel() end

local emetteur
local GRAVITE = Vector( 0, 0, -20 )
local DIST_NUAGE = 2000 * 2000

local function Nuage( ply, arme )
    emetteur = emetteur or ParticleEmitter( vector_origin )
    local dir = ply:GetAimVector()
    local base = FVA.BusePistolet( ply ) + dir * 6
    local c = arme:CouleurCible()
    for _ = 1, 3 do
        local p = emetteur:Add( "particle/particle_smokegrenade", base )
        if p then
            p:SetVelocity( dir * math.Rand( 180, 300 ) + VectorRand() * 25 )
            p:SetDieTime( math.Rand( 0.5, 0.9 ) )
            p:SetStartAlpha( 110 )
            p:SetEndAlpha( 0 )
            p:SetStartSize( 1 )
            p:SetEndSize( math.Rand( 8, 14 ) )
            p:SetColor( c.r, c.g, c.b )
            p:SetAirResistance( 160 )
            p:SetGravity( GRAVITE )
            p:SetCollide( true )
            p:SetRoll( math.Rand( 0, 360 ) )
        end
    end
end

local bruits = {}

hook.Add( "Think", "FVA_Peinture", function()
    local t, oeil = CurTime(), EyePos()
    for _, ply in player.Iterator() do
        local arme = ply:GetActiveWeapon()
        if IsValid( arme ) and arme:GetClass() == "fva_pistolet" then
            if arme:GetNW2Bool( "Pulve" ) then
                if not bruits[arme] then
                    bruits[arme] = CreateSound( ply, "ambient/gas/steam2.wav" )
                    bruits[arme]:PlayEx( 0.25, 170 )
                end
                if ( arme.ProchainNuage or 0 ) < t and ply:GetPos():DistToSqr( oeil ) < DIST_NUAGE then
                    arme.ProchainNuage = t + 0.02
                    Nuage( ply, arme )
                end
            end
        end
    end
    for arme, son in pairs( bruits ) do
        local ply = IsValid( arme ) and arme:GetOwner()
        if not IsValid( ply ) or not ply:IsPlayer() or ply:GetActiveWeapon() ~= arme or not arme:GetNW2Bool( "Pulve" ) then
            son:Stop()
            bruits[arme] = nil
        end
    end
end )

local ORANGE = Color( 255, 200, 120 )

function SWEP:DrawHUD()
    local v = self:GetOwner():GetNWVector( "FVA_Couleur", vector_origin )
    local cx, cy = ScrW() / 2, ScrH() / 2
    surface.SetDrawColor( 0, 0, 0, 180 )
    surface.DrawRect( cx + 26, cy + 16, 22, 22 )
    if v == vector_origin then surface.SetDrawColor( 255, 255, 255 ) else surface.SetDrawColor( v.x, v.y, v.z ) end
    surface.DrawRect( cx + 28, cy + 18, 18, 18 )
    local ok, raison = self:Pret()
    if not ok then
        draw.SimpleTextOutlined( raison, "DermaDefaultBold", cx, cy + 52, ORANGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black )
    end
end

