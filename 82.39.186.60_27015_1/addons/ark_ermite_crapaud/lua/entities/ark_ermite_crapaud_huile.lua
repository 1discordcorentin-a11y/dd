-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/entities/ark_ermite_crapaud_huile.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Crapaud (huile)"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

local MODELE = "models/slayn/arkaia/arkaia_ermite_01/kuchiyose/gamachu.mdl"

if CLIENT then
    function ENT:Draw() self:DrawModel() end
    return
end

function ENT:Initialize()
    self:SetModel(MODELE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:SetModelScale(self.Echelle or 1, 0)
    self:Jouer("idle")

    self:SetNoDraw(true)
    timer.Simple(self.Cache or 0.15, function() if IsValid(self) then self:SetNoDraw(false) end end)
    SafeRemoveEntityDelayed(self, 4)
end

function ENT:Jouer(nom)
    local seq = self:LookupSequence(nom)
    if seq and seq >= 0 then
        self:ResetSequence(seq)
        self:SetCycle(0)
        self:SetPlaybackRate(1)
    end
end

function ENT:PosBouche()
    local id = self:LookupAttachment("bouche")
    if id and id > 0 then
        local a = self:GetAttachment(id)
        if a then return a.Pos end
    end
    return self:GetPos() + Vector(0, 0, 60) * (self.Echelle or 1) + self:GetForward() * 40
end

function ENT:Think()
    self:NextThink(CurTime())
    return true
end

