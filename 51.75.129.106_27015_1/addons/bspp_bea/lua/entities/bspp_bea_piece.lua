-- oink.industries
-- lua source: addons/bspp_bea/lua/entities/bspp_bea_piece.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pièce du BEA"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true

function ENT:CanTool()
    return false
end

function ENT:CanProperty()
    return false
end

function ENT:SetupDataTables()
    self:NetworkVar( "Int", "Sorte" )
end

function ENT:Initialize()
    if SERVER then
        self:SetModel( "models/props_junk/popcan01a.mdl" )
        self:DrawShadow( false )
        self:SetUseType( SIMPLE_USE )
    end

    local info = BSPP_BEA.PIECES[self:GetSorte()]
    if not info then return end

    local a, b = info.mins, info.maxs

    self:PhysicsInitConvex( {
        Vector( a[1], a[2], a[3] ), Vector( a[1], a[2], b[3] ),
        Vector( a[1], b[2], a[3] ), Vector( a[1], b[2], b[3] ),
        Vector( b[1], a[2], a[3] ), Vector( b[1], a[2], b[3] ),
        Vector( b[1], b[2], a[3] ), Vector( b[1], b[2], b[3] )
    } )

    self:SetSolid( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_NONE )
    self:EnableCustomCollisions( true )

    local phys = self:GetPhysicsObject()

    if IsValid( phys ) then
        phys:EnableMotion( false )
        phys:EnableCollisions( false )
    end
end

if CLIENT then
    function ENT:Draw() end

    return
end

function ENT:Use( ply )
    local camion = self:GetParent()
    if not IsValid( camion ) or not camion.bras then return end

    if self:EstNacelle() and camion:GetCalage() ~= BSPP_BEA.RENTRE then
        camion:MonterNacelle( ply )
    else
        camion:Use( ply )
    end
end

function ENT:EstNacelle()
    local info = BSPP_BEA.PIECES[self:GetSorte()]
    return info ~= nil and info.nom == "nacelle"
end

function ENT:OnTakeDamage( degats )
    local camion = self:GetParent()
    if IsValid( camion ) then camion:TakeDamageInfo( degats ) end
end

