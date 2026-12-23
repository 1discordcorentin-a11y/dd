-- oink.industries
-- lua source: addons/deceive/lua/entities/sent_disguise_crate/shared.lua
---@class DeceiveCrate : Entity
---@field CanDispense fun(self: DeceiveCrate, ply: Player): boolean
---@field ConsumeDisguise fun(self: DeceiveCrate)

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Caisse de déguisement"
ENT.Category = "Deceive - Disguise"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.WorldModel = "models/noundation/detail/crate_02.mdl"

-- Réplique l'état de la caisse aux joueurs proches.
function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Exhausted")
end

