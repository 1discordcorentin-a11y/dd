-- oink.industries
-- lua source: addons/lp_gofast/lua/entities/lp_gofast_acheteur.lua
--[[-------------------------------------------------------------------------
    lp_gofast_acheteur : l'acheteur (PNJ) de la livraison — 3.1.0 (17/12/2026)
    Créé par le contrat sur un point « livraison » à la fin du chrono, supprimé à la fin du go-fast.
    E avec un bloc dans les mains : le bloc lui est remis (LPGoFast.Remettre, tout est revérifié par le serveur).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "L'acheteur"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
    self:SetModel(LPGoFast.Config.AcheteurModele or LPGoFast.Config.ContactModele)
    if SERVER then
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
    end
    local seq = self:LookupSequence("idle_all_01")
    if not seq or seq < 0 then seq = self:LookupSequence("idle_all_02") end
    if seq and seq >= 0 then self:ResetSequence(seq) end
end

function ENT:Think()
    self:NextThink(CurTime() + 0.1)
    return true
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPGoFast.Remettre(ply, self) end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    function ENT:Draw() self:DrawModel() end
end

