-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/entities/lbdh_biere_vide.lua
-- Bouteille vide laissée au sol après la dernière gorgée (retirée au bout d'une minute).

AddCSLuaFile()

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Bouteille vide"
ENT.Author    = "LBDH"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Variante")
end

function ENT:Initialize()
    self:SetModel("models/casual/food/w_heineken.mdl")
    self:SetBodygroup(0, 1) -- bouteille pleine masquée
    self:SetBodygroup(1, 1) -- capsule retirée
    self:SetBodygroup(2, 1) -- bouteille vide
    if CLIENT then return end
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:Wake() end
end

if not CLIENT then return end

function ENT:Draw(flags)
    if not self.MateriauxPoses then
        local v = LBDH_BC and LBDH_BC.Bieres[self:GetVariante()]
        local i, j = LBDH_BC.IndexMateriau(self, "sticker"), LBDH_BC.IndexMateriau(self, "cap")
        if v and i and j then
            self:SetSubMaterial(i, v.etiquette)
            self:SetSubMaterial(j, v.capsule)
            self.MateriauxPoses = true
        end
    end
    self:DrawModel(flags)
end

