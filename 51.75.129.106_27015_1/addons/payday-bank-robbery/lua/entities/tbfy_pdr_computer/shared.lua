-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_computer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Category = "ToBadForYou"

ENT.Spawnable = false
ENT.PrintName		= "Computer"
ENT.Author			= "ToBadForYou"
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions	= ""

function ENT:SetupDataTables()
	self:DTVar("Float", 0, "StartTime");
end

