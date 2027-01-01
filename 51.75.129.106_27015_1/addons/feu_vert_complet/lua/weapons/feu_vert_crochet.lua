-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/feu_vert_crochet.lua
AddCSLuaFile()

SWEP.PrintName = "Crochet du treuil"
SWEP.Author = "Feu Vert"
SWEP.Instructions = "Clic gauche sur un véhicule : fixer le crochet\nClic droit : lâcher le crochet"
SWEP.Category = "Feu Vert"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 5
SWEP.SlotPos = 2

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_junk/meathook001a.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 60
SWEP.HoldType = "slam"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local MODELE = "models/props_junk/meathook001a.mdl"
local ECHELLE = 0.35

function SWEP:Initialize()
    self:SetHoldType( self.HoldType )
end

function SWEP:Reload() end

if CLIENT then
    function SWEP:PrimaryAttack() end
    function SWEP:SecondaryAttack() end
    function SWEP:DrawHUD() FeuVert.DessinerAide( self ) end

    local function Crochet( self )
        if not IsValid( self.FeuVertModele ) then
            self.FeuVertModele = ClientsideModel( MODELE, RENDERGROUP_OPAQUE )
            if not IsValid( self.FeuVertModele ) then return end
            self.FeuVertModele:SetNoDraw( true )
            self.FeuVertModele:SetModelScale( ECHELLE, 0 )
        end
        return self.FeuVertModele
    end

    function SWEP:PostDrawViewModel( vm )
        local m = Crochet( self )
        if not IsValid( m ) then return end
        local pos, ang = EyePos(), EyeAngles()
        m:SetPos( pos + ang:Forward() * 22 + ang:Right() * 9 - ang:Up() * 9 )
        local a = Angle( ang )
        a:RotateAroundAxis( a:Up(), 100 )
        a:RotateAroundAxis( a:Forward(), -15 )
        m:SetAngles( a )
        m:DrawModel()
    end

    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        local m = Crochet( self )
        if not IsValid( m ) then return end
        if IsValid( ply ) then
            local os = ply:LookupBone( "ValveBiped.Bip01_R_Hand" )
            if os then
                local p, a = ply:GetBonePosition( os )
                m:SetPos( p + a:Forward() * 4 + a:Right() * 2 )
                a:RotateAroundAxis( a:Right(), 180 )
                m:SetAngles( a )
                m:DrawModel()
                return
            end
        end
        m:SetPos( self:GetPos() )
        m:SetAngles( self:GetAngles() )
        m:DrawModel()
    end

    function SWEP:OnRemove()
        if IsValid( self.FeuVertModele ) then self.FeuVertModele:Remove() end
    end
    return
end

local PORTEE = 160

local function VehiculeProche( ply )
    local tr = util.TraceLine( {
        start = ply:EyePos(), endpos = ply:EyePos() + ply:GetAimVector() * PORTEE,
        filter = ply, mask = MASK_SHOT,
    } )
    local ent = FeuVert.VehiculeRacine( tr.Entity )
    if IsValid( ent ) and FeuVert.TypeVehicule( ent ) then return ent end
end

function SWEP:Deploy()
    local ply = self:GetOwner()
    if IsValid( ply ) and FeuVert.EstDepanneuse( ply.FeuVertSource ) then
        FeuVert.CrochetPris( ply, ply.FeuVertSource )
    end
    return true
end

function SWEP:OnRemove()
    local ply = self:GetOwner()
    local camion = IsValid( ply ) and ply.FeuVertSource
    if IsValid( camion ) and camion.FeuVertCrochet == ply then FeuVert.CrochetRendu( camion ) end
end

function SWEP:Holster()

    local ply = self:GetOwner()
    timer.Simple( 0, function()
        if IsValid( ply ) and IsValid( self ) and ply:GetActiveWeapon() ~= self then
            FeuVert.RangerOutil( ply, true )
        end
    end )
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire( CurTime() + 0.8 )
    local ply = self:GetOwner()
    if not IsValid( ply ) then return end
    local camion = ply.FeuVertSource
    local car = VehiculeProche( ply )
    if not car then
        FeuVert.Refuser( ply, "Approchez-vous du véhicule et visez-le." )
        return
    end
    local ok, raison = FeuVert.Accrocher( ply, camion, car )
    if not ok then
        FeuVert.Refuser( ply, raison )
        return
    end
    ply:SetAnimation( PLAYER_ATTACK1 )
    FeuVert.Notifier( ply, "Crochet fixé. Allez à la commande du treuil.", "camion" )

    timer.Simple( 0, function()
        if IsValid( ply ) then FeuVert.RangerOutil( ply, true ) end
    end )
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire( CurTime() + 0.8 )
    local ply = self:GetOwner()
    if not IsValid( ply ) then return end
    if FeuVert.AltRecent( ply ) then return end
    FeuVert.Notifier( ply, "Crochet lâché : il repart au treuil.", "camion" )
    timer.Simple( 0, function()
        if IsValid( ply ) then FeuVert.RangerOutil( ply ) end
    end )
end

function SWEP:Think()
    if ( self.FeuVertAideT or 0 ) > CurTime() then return end
    self.FeuVertAideT = CurTime() + 0.25
    local ply = self:GetOwner()
    if not IsValid( ply ) then return end
    local lignes = {}
    if VehiculeProche( ply ) then lignes[#lignes + 1] = { "Clic G", "fixer le crochet au véhicule" } end
    lignes[#lignes + 1] = { "Clic D", "lâcher le crochet" }
    FeuVert.Aide( self, lignes )
end

