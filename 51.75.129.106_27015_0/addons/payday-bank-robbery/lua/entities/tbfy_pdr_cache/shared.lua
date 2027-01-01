-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_cache/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Category = "ToBadForYou"

ENT.Spawnable = false
ENT.PrintName		= "Cache"
ENT.Author			= "ToBadForYou"
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions	= ""

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "CacheTaken")
	self:NetworkVar("Bool", 1, "Unlocked")
end
