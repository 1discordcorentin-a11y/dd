-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_piece.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Équipement Feu Vert"
ENT.Spawnable = false
ENT.FVA_Piece = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

if SERVER then
    function ENT:Initialize()
        self:PhysicsInit( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:SetSolid( SOLID_VPHYSICS )
        self:SetUseType( SIMPLE_USE )
        local phys = self:GetPhysicsObject()
        if IsValid( phys ) then phys:EnableMotion( false ) end
    end

    function ENT:Use( ply )
        local m = self:GetNWEntity( "FVA_Maitre" )
        if IsValid( m ) and m.Use then m:Use( ply ) end
    end
    return
end

function ENT:Draw()
    self:DrawModel()
    local m = self:GetNWEntity( "FVA_Maitre" )
    if IsValid( m ) and m.DessinPiece then m:DessinPiece( self, self:GetNWString( "FVA_Role" ) ) end
end

