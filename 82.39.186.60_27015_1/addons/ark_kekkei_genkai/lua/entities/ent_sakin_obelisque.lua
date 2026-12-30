-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_sakin_obelisque.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : un obelisque de la Pyramide du Roi. Le casser retire un quart de l'invulnerabilite du Roi (sakin_roi.lua).
-- Dessine par cl_sakin_9_roi.lua.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sakin : Obélisque du Roi"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.RenderGroup = RENDERGROUP_OTHER
ENT.ArkDamageableSummon = true           -- frappable par toutes les techniques

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Float", 0, "Vie")               -- 1 intact, 0 casse
    self:NetworkVar("Float", 1, "Depuis")            -- heure ou il sort du sol
end

-- On le frappe, on ne bute pas dedans.
function ENT:Initialize()
    self:DrawShadow(false)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)
    self:SetCollisionBounds(Vector(-55, -55, 0), Vector(55, 55, 330))
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    if CLIENT and SAKIN_ROI and SAKIN_ROI.Naitre then SAKIN_ROI.Naitre(self) end
end

if SERVER then
    function ENT:Alive() return (self.pv or 0) > 0 end
    function ENT:OnTakeDamage(d) SAKIN.ObelisqueFrappe(self, d:GetAttacker(), d:GetDamage()) end
    function ENT:CanTool() return false end
    function ENT:CanProperty() return false end
else
    function ENT:Draw() end
    function ENT:OnRemove(complet)
        if not complet and SAKIN_ROI and SAKIN_ROI.Tomber then SAKIN_ROI.Tomber(self) end
    end
end

