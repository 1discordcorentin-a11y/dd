-- oink.industries
-- lua source: addons/lp_gofast/lua/entities/lp_gofast_bloc.lua
--[[-------------------------------------------------------------------------
    lp_gofast_bloc : un bloc de marchandise au sol (posé, porteur tué, menotté, tasé…) — v3
    E : un équipier le reprend dans ses mains (avant le départ) ; un agent en service le saisit.
    Modèle zgo2_weedblock (addon de drogue zgo2 du serveur ; secours HL2 s'il manque).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bloc de marchandise"
ENT.Spawnable = false

function ENT:Initialize()
    local cfg = LPGoFast.Config
    self:SetModel(LPGoFast.Modele(cfg.ModeleBloc, cfg.ModeleBlocSecours))
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)    -- ne bloque pas les véhicules
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:SetMass(10) ph:Wake() end
        self.LPFin = CurTime() + 20 * 60                  -- sécurité : un bloc oublié finit par disparaître
        self:NextThink(CurTime() + 10)
    end
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPGoFast.UtiliserBloc(ply, self) end
    end
    function ENT:Think()
        if CurTime() > (self.LPFin or 0) then self:Remove() return end
        self:NextThink(CurTime() + 10)
        return true
    end
else
    function ENT:Draw() self:DrawModel() end
end

