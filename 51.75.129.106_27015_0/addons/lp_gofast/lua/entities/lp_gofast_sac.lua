-- oink.industries
-- lua source: addons/lp_gofast/lua/entities/lp_gofast_sac.lua
--[[-------------------------------------------------------------------------
    lp_gofast_sac : le sac du go-fast au sol (lâché, porteur tué, menotté, tasé…) — v2
    E : un équipier le reprend (le chrono continue) ; un agent en service le saisit.
    Au sol, il est immobile : la règle des 30 s continue de compter (sv_contrat).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sac de marchandise"
ENT.Spawnable = false

function ENT:Initialize()
    local cfg = LPGoFast.Config
    self:SetModel(LPGoFast.Modele(cfg.ModeleSac, cfg.ModeleSacSecours))
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)    -- ne bloque pas les véhicules
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:SetMass(20) ph:Wake() end
        self.LPFin = CurTime() + 20 * 60                  -- sécurité : un sac oublié finit par disparaître
        self:NextThink(CurTime() + 10)
    end
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPGoFast.UtiliserSac(ply, self) end
    end
    function ENT:Think()
        if CurTime() > (self.LPFin or 0) then self:Remove() return end
        self:NextThink(CurTime() + 10)
        return true
    end
else
    function ENT:Draw() self:DrawModel() end
end

