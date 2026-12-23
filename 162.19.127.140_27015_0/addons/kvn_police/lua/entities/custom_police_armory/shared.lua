-- oink.industries
-- lua source: addons/kvn_police/lua/entities/custom_police_armory/shared.lua









ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Armurerie de la gendarmerie"
ENT.Author = "Kaven RP"
ENT.Category = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true

ENT.Modele = "models/sterling/weapon_locker_v2.mdl"
ENT.Delai = 600

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "EndRobbery")
	self:NetworkVar("Bool", 1, "CanRob")
	self:NetworkVar("Bool", 2, "RobberyState")
	self:NetworkVar("Entity", 0, "Robber")
	self:NetworkVar("Int", 0, "TimeLeft")
end

