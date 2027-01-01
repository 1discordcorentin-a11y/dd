-- oink.industries
-- lua source: addons/lp_convoyeur/lua/entities/lp_convoyeur_charge.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur_charge : charge C4 posée (lp_convoyeur). Le serveur gère le compte à rebours et l'explosion
    (LPConv.TickCharges) ; le client dessine le voyant et les secondes restantes (NW2Float « LPConv_Fin »).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Charge"
ENT.Spawnable = false

function ENT:Initialize()
    if SERVER then
        local c = LPConv and LPConv.Config.Modeles or {}
        self:SetModel(LPConv and LPConv.Modele(c.Charge, c.ChargeSecours) or "models/weapons/w_c4_planted.mdl")
        self:SetSolid(SOLID_NONE)
        self:SetMoveType(MOVETYPE_NONE)
    end
end

if SERVER then
    function ENT:OnTakeDamage() return 0 end
else
    local mat = Material("sprites/light_glow02_add")
    function ENT:Draw()
        self:DrawModel()
        local reste = self:GetNW2Float("LPConv_Fin", 0) - CurTime()
        if reste <= 0 then return end
        local cadence = reste < 5 and 6 or 2
        if math.floor(CurTime() * cadence) % 2 == 0 then
            render.SetMaterial(mat)
            render.DrawSprite(self:GetPos() + self:GetUp() * 4, 16, 16, Color(255, 40, 40))
        end
        if LPConv and LPConv.Etiquette then LPConv.Etiquette(self, string.format("%d s", math.ceil(reste)), 18, true) end
    end
end

