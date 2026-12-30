-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hoshigaki_prison/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Hoshigaki Prison du Requin"
ENT.Author = "Arkaia"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:GetPrisonZoneCenter()
    return self:LocalToWorld(self:OBBCenter())
end

function ENT:HoshiPrison_PlayIdle()
    self:SetAutomaticFrameAdvance(true)
    local sid = self:LookupSequence("idle")
    if sid and sid >= 0 then
        self:ResetSequence(sid)
    elseif self:GetSequenceCount() > 0 then
        self:ResetSequence(0)
    end
    self:SetPlaybackRate(1)
end

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "ShouldRemove")
    self:NetworkVar("Bool", 1, "ShowDebugWireframe")
    self:NetworkVar("Float", 0, "ZoneRadius")
    self:NetworkVar("Entity", 0, "IsOwner")
end

