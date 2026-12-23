-- oink.industries
-- lua source: addons/darkrp_essentials/lua/entities/custom_health_station/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName		= "Health Station"
ENT.Category 		= "DarkRP Essentials"
ENT.Author			= "BrickWall"
ENT.Contact			= "BrickWall@YT"
ENT.Purpose			= "Heal players."
ENT.Instructions	= "Use to gain health."

ENT.Spawnable		= true
ENT.AdminSpawnable	= true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
end

