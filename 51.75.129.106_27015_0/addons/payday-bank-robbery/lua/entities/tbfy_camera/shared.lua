-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_camera/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Category = "ToBadForYou"

ENT.Spawnable = false
ENT.PrintName		= "Security Camera"
ENT.Author			= "ToBadForYou"
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions	= ""
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Screen")
	self:NetworkVar("Angle", 0, "ManiB")
end

