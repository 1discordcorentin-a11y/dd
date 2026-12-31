-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/fva_outil_base.lua
AddCSLuaFile()

SWEP.PrintName = "Outil Feu Vert"
SWEP.Author = "Feu Vert"
SWEP.Category = "Feu Vert"
SWEP.Spawnable = false
SWEP.Slot = 5
SWEP.SlotPos = 4
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_c17/tools_wrench01a.mdl"
SWEP.UseHands = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Portee = 140
SWEP.Echelle = 1
SWEP.VuePos = Vector( 16, -7, -9 )
SWEP.VueAng = Angle( 0, 0, 0 )
SWEP.MainPos = Vector( 3, -1.5, 0 )
SWEP.MainAng = Angle( 0, 0, 0 )

function SWEP:Initialize()
    self:SetHoldType( self.HoldType )
end

function SWEP:Viser()
    local ply = self:GetOwner()
    local oeil = ply:EyePos()
    return util.TraceLine( { start = oeil, endpos = oeil + ply:GetAimVector() * self.Portee, filter = ply } )
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire( CurTime() + 0.6 )
    if CLIENT or not self.Action then return end
    local ply = self:GetOwner()
    if IsValid( ply ) and not ply.FVA_MJ then self:Action( ply, self:Viser() ) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire( CurTime() + 0.6 )
    if CLIENT or not self.Action2 then return end
    local ply = self:GetOwner()
    if IsValid( ply ) then self:Action2( ply, self:Viser() ) end
end

function SWEP:Reload()
    if SERVER and self.DansMallette then FVA.RangerDansMallette( self:GetOwner(), self ) end
end

function SWEP:OnRemove()
    if IsValid( self.Modele ) then self.Modele:Remove() end
end

if SERVER then return end

local function Modele( self )
    if not IsValid( self.Modele ) then
        self.Modele = ClientsideModel( self.WorldModel, RENDERGROUP_OPAQUE )
        if IsValid( self.Modele ) then
            self.Modele:SetNoDraw( true )
            if self.Echelle ~= 1 then self.Modele:SetModelScale( self.Echelle ) end
        end
    end
    return self.Modele
end

local function Placer( m, pos, ang, dpos, dang )
    local p, a = LocalToWorld( dpos, dang, pos, ang )
    m:SetPos( p )
    m:SetAngles( a )
    m:SetupBones()
    m:DrawModel()
end

function SWEP:PreDrawViewModel()
    local m = Modele( self )
    if IsValid( m ) then Placer( m, EyePos(), EyeAngles(), self.VuePos, self.VueAng ) end
    return true
end

function SWEP:DrawWorldModel()
    local ply = self:GetOwner()
    if not IsValid( ply ) then
        self:DrawModel()
        return
    end
    local os = ply:LookupBone( "ValveBiped.Bip01_R_Hand" )
    local m = Modele( self )
    if not os or not IsValid( m ) then return end
    local pos, ang = ply:GetBonePosition( os )
    if self.Suspendu then
        Placer( m, pos - Vector( 0, 0, self.Suspendu ), Angle( 0, ply:GetAngles().y + 90, 0 ), vector_origin, angle_zero )
        return
    end
    if self.Pointe then
        local a = ply:EyeAngles()
        a.p = math.Clamp( a.p, -40, 40 )
        Placer( m, pos, a, self.MainPos, self.MainAng )
        return
    end
    Placer( m, pos, ang, self.MainPos, self.MainAng )
end

