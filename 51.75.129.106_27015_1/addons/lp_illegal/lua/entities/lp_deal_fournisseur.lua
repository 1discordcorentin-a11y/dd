-- oink.industries
-- lua source: addons/lp_illegal/lua/entities/lp_deal_fournisseur.lua
--[[-------------------------------------------------------------------------
    lp_illegal : fournisseur du deal de rue (PNJ posé par le staff : lp_deal_fournisseur_poser) — 1.6.0
    E par un Dealer : fenêtre d'achat de lots de weed / meth pour son stock de rue (moins de marge qu'avec
    la marchandise d'un producteur). Les autres joueurs : « Je ne te connais pas. »
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fournisseur"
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
        local K = LPIllegal and LPIllegal.Config.Deal
        local mdl = K and K.Fournisseur.Modele or "models/player/Group03/male_07.mdl"
        if not util.IsValidModel(mdl) then mdl = "models/player/Group03/male_07.mdl" end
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
        if LPIllegal and LPIllegal.Deal and LPIllegal.Deal.OuvrirFournisseur then LPIllegal.Deal.OuvrirFournisseur(ply, self) end
    end

    function ENT:CanTool() return false end
    function ENT:OnTakeDamage() end
else
    function ENT:Initialize() self:Animer() end
    local DIST = 250 * 250
    function ENT:Draw()
        self:DrawModel()
        if EyePos():DistToSqr(self:GetPos()) > DIST then return end
        if LocalPlayer().Team and TEAM_DEALER and LocalPlayer():Team() == TEAM_DEALER and LPInv and LPInv.DessinerEtiquette then
            LPInv.DessinerEtiquette(self, "Fournisseur", "E : acheter du stock")
        end
    end
end

