-- oink.industries
-- lua source: addons/lp_convoyeur/lua/entities/lp_convoyeur_coffre.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur_coffre : porte de la salle forte du dépôt (lp_convoyeur_poser salle). Invulnérable (seule une
    charge C4 posée par lp_convoyeur l'ouvre). NW2Bool « LPConv_Ouvert ».
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Salle forte"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

function ENT:Initialize()
    if SERVER then
        local c = LPConv and LPConv.Config.Modeles or {}
        self:SetModel(LPConv and LPConv.Modele(c.Coffre, c.CoffreSecours) or "models/props_lab/securitybank.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:EnableMotion(false) end
    end
    self.LPOuvert = nil
end

function ENT:Think()
    -- porte : séquence « ouverte » / « fermée » du modèle de Cash Logistics (2 = ouvrir, 3 = fermer) si elle existe
    local o = self:GetNW2Bool("LPConv_Ouvert", false)
    if o ~= self.LPOuvert then
        self.LPOuvert = o
        local s = self:LookupSequence(o and "open" or "close")
        if not s or s < 0 then s = o and 2 or 3 end
        if s < self:GetSequenceCount() then self:ResetSequence(s) end
    end
    self:NextThink(CurTime() + 0.5)
    return true
end

if SERVER then
    function ENT:OnTakeDamage() return 0 end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    function ENT:Draw()
        self:DrawModel()
        if LPConv and LPConv.Etiquette then
            -- 1.0.8 : contenu restant et consigne quand elle est ouverte
            local reste = self:GetNW2Int("LPConv_Reste", 0)
            LPConv.Etiquette(self, self:GetNW2Bool("LPConv_Ouvert", false)
                and ("Salle forte OUVERTE · " .. (LPHud and LPHud.Argent and LPHud.Argent(reste) or (reste .. " €")) .. " · " .. (LPHud and LPHud.Config.Actions.NomTouche or "G") .. " pour prendre une mallette")
                or "Salle forte", self:OBBMaxs().z + 14,
                self:GetNW2Bool("LPConv_Ouvert", false))
        end
    end
end

