-- oink.industries
-- lua source: addons/lp_gofast/lua/entities/lp_gofast_ballot.lua
--[[-------------------------------------------------------------------------
    lp_gofast_ballot : ballot au sol (posé, largué ou tombé d'un joueur mort)
    E : un équipier le reprend dans ses bras ; un agent en service le saisit (prime).
    Disparaît au bout de Config.BallotDuree.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ballot"
ENT.Spawnable = false

function ENT:Initialize()
    self:SetModel(LPGoFast.Config.ModeleBallot)
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)    -- ne bloque pas les véhicules
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:SetMass(25) ph:Wake() end
        self.LPFin = CurTime() + LPGoFast.Config.BallotDuree
        self:NextThink(CurTime() + 5)
    end
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPGoFast.UtiliserBallot(ply, self) end
    end
    function ENT:Think()
        if CurTime() > (self.LPFin or 0) then self:Remove() return end
        self:NextThink(CurTime() + 5)
        return true
    end
end

