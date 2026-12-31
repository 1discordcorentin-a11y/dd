-- oink.industries
-- lua source: addons/lp_illegal/lua/entities/lp_illegal_receleur.lua
--[[-------------------------------------------------------------------------
    lp_illegal : receleur (PNJ posé par le staff : lp_receleur_poser) — 1.8.0 (21/12/2026)
    E : rachète la marchandise VOLÉE (meth, weed) posée à côté de lui, à prix cassé (Config.Vol).
    Visible par tous ; la police en service n'obtient rien.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Receleur"
ENT.Category = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Animer()
    local seq = self:LookupSequence("idle_all_01")
    if not seq or seq < 0 then seq = self:SelectWeightedSequence(ACT_HL2MP_IDLE) end
    if seq and seq >= 0 then
        self:ResetSequence(seq)
        self:SetPlaybackRate(1)
    end
end

if SERVER then
    function ENT:Initialize()
        local V = LPIllegal and LPIllegal.Config.Vol
        local mdl = V and V.Modele or "models/player/Group03/male_09.mdl"
        if not util.IsValidModel(mdl) then mdl = "models/player/Group03/male_09.mdl" end
        self:SetModel(mdl)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetUseType(SIMPLE_USE)
        self:Animer()
    end

    function ENT:Think()
        self:NextThink(CurTime() + 0.1)
        return true
    end

    function ENT:Use(ply)
        if LPIllegal and LPIllegal.Receler then LPIllegal.Receler(ply, self) end
    end

    function ENT:CanTool() return false end
    function ENT:OnTakeDamage() end
else
    function ENT:Initialize() self:Animer() end
    local DIST = 250 * 250
    function ENT:Draw()
        self:DrawModel()
        if EyePos():DistToSqr(self:GetPos()) > DIST then return end
        if LPInv and LPInv.DessinerEtiquette then
            local V = LPIllegal and LPIllegal.Config.Vol
            LPInv.DessinerEtiquette(self, V and V.Nom or "Receleur", "Pose la marchandise volée à côté · E : vendre")
        end
    end
end

