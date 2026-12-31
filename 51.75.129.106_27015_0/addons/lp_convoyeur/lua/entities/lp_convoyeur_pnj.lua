-- oink.industries
-- lua source: addons/lp_convoyeur/lua/entities/lp_convoyeur_pnj.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur_pnj : régulateur du dépôt de fonds (posé par lp_convoyeur_poser depot).
    Action G : « Commencer une tournée » / « Abandonner la tournée » (lp_convoyeur). Invulnérable.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Régulateur"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

local REPOS = { "LineIdle01", "LineIdle02", "idle_subtle", "idle_all_01", "idle" }

function ENT:Initialize()
    if SERVER then
        local c = LPConv and LPConv.Config.Modeles or {}
        self:SetModel(c.Regulateur or "models/Humans/Group02/male_08.mdl")
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
    end
    for _, n in ipairs(REPOS) do
        local s = self:LookupSequence(n)
        if s and s >= 0 then self:ResetSequence(s) break end
    end
end

function ENT:Think() self:NextThink(CurTime() + 0.5) return true end

if SERVER then
    function ENT:OnTakeDamage() return 0 end
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() and LPConv then
            LPConv.Notifier(ply, 0, "Vise-moi et maintiens ta touche d’interaction pour commencer une tournée.", 4)
        end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    function ENT:Draw()
        self:DrawModel()
        if LPConv and LPConv.Etiquette then LPConv.Etiquette(self, "Régulateur · Transport de fonds", 84) end
    end
end

