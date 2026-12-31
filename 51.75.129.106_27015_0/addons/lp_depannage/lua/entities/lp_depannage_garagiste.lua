-- oink.industries
-- lua source: addons/lp_depannage/lua/entities/lp_depannage_garagiste.lua
--[[-------------------------------------------------------------------------
    lp_depannage : garagiste PNJ (1.4.0) — posé par le staff : lp_depannage_poser garagiste
    E : devis et réparation des véhicules garés devant lui, seulement quand aucun dépanneur n'est en ville
    (logique : sv_garagiste.lua ; fenêtre et effets : cl_garagiste.lua).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Garagiste"
ENT.Category = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

local function repos(self)
    local seq = self:LookupSequence("idle_all_01")
    if not seq or seq < 0 then seq = self:SelectWeightedSequence(ACT_HL2MP_IDLE) end
    if seq and seq >= 0 then self:ResetSequence(seq) self:SetPlaybackRate(1) end
end

if SERVER then
    function ENT:Initialize()
        local G = LPDep and LPDep.Config.Garagiste or {}
        local mdl = G.Modele
        if not mdl or not util.IsValidModel(mdl) then mdl = G.ModeleSecours or "models/player/Group03/male_07.mdl" end
        self:SetModel(mdl)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetUseType(SIMPLE_USE)
        repos(self)
        self.LPMaison, self.LPMaisonAng = self:GetPos(), self:GetAngles()
    end
    function ENT:Think()
        self:NextThink(CurTime() + 0.1)
        return true
    end
    function ENT:Use(ply)
        if LPDep and LPDep.UtiliserGaragiste then LPDep.UtiliserGaragiste(ply, self) end
    end
    function ENT:CanTool() return false end
    function ENT:OnTakeDamage() end
else
    function ENT:Initialize() repos(self) end
    local DIST = 300 * 300
    function ENT:Draw()
        self:DrawModel()
        if EyePos():DistToSqr(self:GetPos()) > DIST or not (LPInv and LPInv.DessinerEtiquette) then return end
        local phase = self:GetNW2Int("LPGPhase", 0)
        local sous
        if phase ~= 0 then sous = "Occupé"
        elseif LPDep and LPDep.DepanneursEnVille and LPDep.DepanneursEnVille() > 0 then sous = "Fermé · un dépanneur est en service (16)"
        else sous = "E : réparer ton véhicule" end
        LPInv.DessinerEtiquette(self, "Garagiste", sous)
    end
end

