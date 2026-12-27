-- oink.industries
-- lua source: @paradox/gamemode/librairies/inventory/sh_entities.lua
local bank = { Type = "anim", Base = "base_anim", PrintName = "Banque", Category = "Paradox", Spawnable = true, AdminOnly = true }
function bank:Initialize()
if not SERVER then return end
self:SetModel("models/props_c17/Lockers001a.mdl")
self:PhysicsInit(SOLID_VPHYSICS)
self:SetMoveType(MOVETYPE_VPHYSICS)
self:SetSolid(SOLID_VPHYSICS)
self:SetUseType(SIMPLE_USE)
end
function bank:Use(ply)
if not SERVER or not IsValid(ply) or not ply:IsPlayer() then return end
Paradox.Inventory.OpenBank(ply, self)
end
scripted_ents.Register(bank, "paradox_bank")

local loot = { Type = "anim", Base = "base_anim", PrintName = "Objet", Category = "Paradox", Spawnable = false }
function loot:Initialize()
if not SERVER then return end
self:PhysicsInit(SOLID_VPHYSICS)
self:SetMoveType(MOVETYPE_VPHYSICS)
self:SetSolid(SOLID_VPHYSICS)
self:SetUseType(SIMPLE_USE)
local physics = self:GetPhysicsObject()
if IsValid(physics) then physics:Wake() end
end
function loot:Use(ply)
if not SERVER or self.paradoxInventoryPending or not IsValid(ply) or not ply:IsPlayer() then return end
if not ply:InChar() or not ply:Alive() or not ply.InventoryObject then return end
if self:GetPos():DistToSqr(ply:GetPos()) > 200 * 200 then return end
self.paradoxInventoryPending = true
local added = ply.InventoryObject:Add(self.item_classname, false, self.item_metadata, 1, function()
if IsValid(self) then self:Remove() end
end, function()
if IsValid(self) then self.paradoxInventoryPending = nil end
end)
if not added then self.paradoxInventoryPending = nil end
end
scripted_ents.Register(loot, "paradox_loot")

