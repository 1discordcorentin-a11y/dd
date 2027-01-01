-- oink.industries
-- lua source: addons/lp_convoyeur/lua/entities/lp_convoyeur_collecte.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur_collecte : mallette du commerçant, point de collecte posé par le staff (lp_convoyeur_poser collecte <nom>).
    Arrêt possible d'une tournée (action G « Collecter les fonds »). Invulnérable, fixe.
    1.0.1 : n'existe que lorsqu'au moins un convoyeur de fonds est connecté (LPConv.MajCollectes).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Point de collecte"
ENT.Spawnable = false

function ENT:Initialize()
    if SERVER then
        local c = LPConv and LPConv.Config.Modeles or {}
        self:SetModel(LPConv and LPConv.Modele(c.Collecte, c.CollecteSecours) or "models/props_c17/BriefCase001a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:EnableMotion(false) end
    end
end

if SERVER then
    function ENT:OnTakeDamage() return 0 end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    function ENT:Draw()
        self:DrawModel()
        if LPConv and LPConv.Etiquette and LPConv.EstConvoyeur(LocalPlayer()) then
            local n = self:GetNW2String("LPConv_Nom", "")
            LPConv.Etiquette(self, "Collecte de fonds" .. (n ~= "" and (" · " .. n) or ""), self:OBBMaxs().z + 12)
        end
    end
end

