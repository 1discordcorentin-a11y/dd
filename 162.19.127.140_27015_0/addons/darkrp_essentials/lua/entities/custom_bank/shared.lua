-- oink.industries
-- lua source: addons/darkrp_essentials/lua/entities/custom_bank/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName		= "Bank"
ENT.Category 		= "DarkRP Essentials"
ENT.Author			= "BrickWall"
ENT.Contact			= "BrickWall@YT"
ENT.Purpose			= "Store money."
ENT.Instructions	= "Use to rob and steal cash from."

ENT.Spawnable		= true
ENT.AdminSpawnable	= true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "MoneyInVault")
	self:NetworkVar("Int", 1, "TimeLeft")
	self:NetworkVar("Int", 2, "RobTimeLeft")
	self:NetworkVar("Int", 3, "TimeLeftTillRobbery")
	self:NetworkVar("Bool", 0, "RobberyState")
	self:NetworkVar("Entity", 0, "Robber")
end

