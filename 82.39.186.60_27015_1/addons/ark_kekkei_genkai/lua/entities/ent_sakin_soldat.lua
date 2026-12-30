-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_sakin_soldat.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : un soldat de la Phalange d'Or. Invisible : dessine par cl_sakin_6_phalange.lua, qui lit ici sa place et son role.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sakin : Soldat de la Phalange"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.RenderGroup = RENDERGROUP_OTHER
ENT.ArkDamageableSummon = true           -- frappable par toutes les techniques
ENT.ArkEpargneMaitre = true              -- les poings de son lanceur ne le prennent jamais pour cible

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Int", 0, "Rang")
    self:NetworkVar("Bool", 0, "Attaque")            -- faux : il garde, bouclier vers le dehors
    self:NetworkVar("Bool", 1, "Dessous")            -- sous le sable, ou il y plonge
    self:NetworkVar("Float", 0, "Depuis")            -- heure de la derniere plongee ou sortie
    self:NetworkVar("Float", 1, "Arme")              -- heure ou sa lance frappe
end

-- On le frappe, on ne bute pas dedans.
function ENT:Initialize()
    self:DrawShadow(false)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)
    self:SetCollisionBounds(Vector(-40, -40, 0), Vector(40, 40, 180))
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    if CLIENT and SAKIN_PHALANGE and SAKIN_PHALANGE.Naitre then SAKIN_PHALANGE.Naitre(self) end
end

if SERVER then
    function ENT:Alive() return self.soldat ~= nil and not self.soldat.tombe and not self.soldat.sous end
    function ENT:OnTakeDamage(d) SAKIN.SoldatFrappe(self, d:GetAttacker(), d:GetDamage()) end
    function ENT:CanTool() return false end
    function ENT:CanProperty() return false end
else
    function ENT:Draw() end               -- dessine par cl_sakin_6_phalange.lua
    function ENT:OnRemove(complet)
        if not complet and SAKIN_PHALANGE and SAKIN_PHALANGE.Tomber then SAKIN_PHALANGE.Tomber(self) end
    end
end

