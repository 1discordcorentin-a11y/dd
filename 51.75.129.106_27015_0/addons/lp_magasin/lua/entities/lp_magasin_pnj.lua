-- oink.industries
-- lua source: addons/lp_magasin/lua/entities/lp_magasin_pnj.lua
--[[-------------------------------------------------------------------------
    lp_magasin_pnj : vendeur général (E : boutique, ou braquage — lp_magasin). Posé par lp_magasin_poser.
    Animation : attente, ou peur pendant un braquage (NW2Bool LPMag_Peur). Nom affiché seulement de près.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Vendeur"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

local REPOS = { "LineIdle01", "idle_subtle", "idle_all_01", "idle" }
local PEUR = { "cower_Idle", "cower", "Fear_Reaction_Idle", "pose_ducking_01" }

local function sequence(ent, liste)
    for _, n in ipairs(liste) do
        local s = ent:LookupSequence(n)
        if s and s >= 0 then return s end
    end
end

function ENT:Initialize()
    if SERVER then
        self:SetModel(LPMagasin and LPMagasin.Config.Modele or "models/Humans/Group01/male_07.mdl")
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
    end
    self.LPPeur = nil
end

function ENT:Think()
    local peur = self:GetNW2Bool("LPMag_Peur", false)
    if peur ~= self.LPPeur then
        self.LPPeur = peur
        local s = sequence(self, peur and PEUR or REPOS)
        if s then self:ResetSequence(s) end
    end
    self:NextThink(CurTime() + 0.2)
    return true
end

if SERVER then
    function ENT:Use(ply)
        if LPMagasin and LPMagasin.Utiliser then LPMagasin.Utiliser(ply, self) end
    end
    function ENT:OnTakeDamage() return 0 end
    function ENT:OnRemove()
        if LPMagasin and LPMagasin.EnBraquage(self) and LPMagasin.FinirBraquage then LPMagasin.FinirBraquage(self, false, "vendeur retiré") end
        if self.LPMagSon then self.LPMagSon:Stop() end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    function ENT:Draw()
        self:DrawModel()
        if LPMagasin and LPMagasin.DessinerPNJ then LPMagasin.DessinerPNJ(self) end
    end
end

