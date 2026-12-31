-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_safe/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Category = "ToBadForYou"

ENT.Spawnable = false
ENT.PrintName		= "Safe"
ENT.Author			= "ToBadForYou"
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions	= ""

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "SpawnTime")
	if SERVER then
		self:SetSpawnTime(CurTime())
	end	
end
