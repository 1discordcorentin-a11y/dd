-- oink.industries
-- lua source: addons/lp_gofast/lua/entities/lp_gofast_contact.lua
--[[-------------------------------------------------------------------------
    lp_gofast_contact : le Contact (PNJ) — E pour lui parler (fenêtre du contrat)
    Placé par le serveur sur une cachette (points « contact »), change de place toutes les heures.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Le Contact"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
    self:SetModel(LPGoFast.Config.ContactModele)
    if SERVER then
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
    end
    local seq = self:LookupSequence("idle_all_02")
    if not seq or seq < 0 then seq = self:LookupSequence("idle_all_01") end
    if seq and seq >= 0 then self:ResetSequence(seq) end
end

function ENT:Think()
    self:NextThink(CurTime() + 0.1)
    return true
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPGoFast.OuvrirContact(ply, self) end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    function ENT:Draw() self:DrawModel() end
end

