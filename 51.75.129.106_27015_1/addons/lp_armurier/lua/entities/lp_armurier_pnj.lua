-- oink.industries
-- lua source: addons/lp_armurier/lua/entities/lp_armurier_pnj.lua
--[[-------------------------------------------------------------------------
    lp_armurier_pnj : vendeur d'armes itinérant (créé et retiré par lp_armurier, jamais posé à la main)
    E : boutique (lp_armurier). Invulnérable. Étiquette « Vendeur d'armes · part dans m:ss » de près.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Vendeur d'armes"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- HL2 (LineIdle…) puis modèles de joueur (idle_all_01, idle_passive…) : le premier qui existe
local REPOS = { "LineIdle02", "LineIdle01", "idle_subtle", "idle_all_01", "idle_passive", "pose_standing_02", "idle" }

function ENT:Initialize()
    if SERVER then
        local c = LPArm and LPArm.Config or {}
        local m = c.Modele or "models/Humans/Group03/male_04.mdl"
        if not util.IsValidModel(m) then
            ErrorNoHalt("[lp_armurier] modèle introuvable sur le serveur : " .. m .. " (modèle de secours utilisé)\n")
            m = c.ModeleSecours or "models/Humans/Group03/male_04.mdl"
        end
        self:SetModel(m)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
    end
    local trouve = false
    for _, n in ipairs(REPOS) do
        local s = self:LookupSequence(n)
        if s and s >= 0 then self:ResetSequence(s) trouve = true break end
    end
    if not trouve then
        local s = self:SelectWeightedSequence(ACT_IDLE)
        if s and s >= 0 then self:ResetSequence(s) end
    end
end

function ENT:Think()
    self:NextThink(CurTime() + 0.5)
    return true
end

if SERVER then
    function ENT:Use(ply)
        if LPArm and LPArm.Utiliser then LPArm.Utiliser(ply, self) end
    end
    function ENT:OnTakeDamage() return 0 end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    function ENT:Draw()
        self:DrawModel()
        if LPArm and LPArm.DessinerPNJ then LPArm.DessinerPNJ(self) end
    end
end

