-- oink.industries
-- lua source: lua/entities/pn_accessoire.lua
-- Ceinturon ou holster accroché au personnage : suit ses os, disparaît avec lui.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Accessoire Police Nationale"
ENT.Author = "Bastien Carter (USSF)"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true

function ENT:Initialize()
    if CLIENT then return end
    self:SetMoveType( MOVETYPE_NONE )
    self:SetSolid( SOLID_NONE )
end

function ENT:Porter( ent )
    self:SetPos( ent:GetPos() )
    self:SetParent( ent )
    self:AddEffects( bit.bor( EF_BONEMERGE, EF_BONEMERGE_FASTCULL, EF_PARENT_ANIMATES ) )
    ent:DeleteOnRemove( self )
end

if SERVER then return end

function ENT:Draw()
    local porteur = self:GetParent()
    if not IsValid( porteur ) or porteur:GetNoDraw() then return end

    if porteur:IsPlayer() then
        -- mort : c'est son corps qui porte l'accessoire (voir pn_options.lua)
        if not porteur:Alive() then return end
        if porteur == LocalPlayer() and not porteur:ShouldDrawLocalPlayer() then return end
    end

    self:DrawModel()
end
