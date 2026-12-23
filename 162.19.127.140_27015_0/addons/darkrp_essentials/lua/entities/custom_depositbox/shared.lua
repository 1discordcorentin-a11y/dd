-- oink.industries
-- lua source: addons/darkrp_essentials/lua/entities/custom_depositbox/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName		= "Deposit Boxes"
ENT.Category 		= "DarkRP Essentials"
ENT.Author			= "BrickWall"
ENT.Contact			= "BrickWall@YT"
ENT.Purpose			= "Store valuables."
ENT.Instructions	= "Use to rob and steal valuables from."

ENT.Spawnable		= true
ENT.AdminSpawnable	= true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "RobTimeLeft")
	self:NetworkVar("Int", 1, "TimeLeftTillRobbery")
	self:NetworkVar("Bool", 0, "RobberyState")
	self:NetworkVar("Entity", 0, "Robber")
end

