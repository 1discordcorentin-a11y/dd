-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_screen/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Category = "ToBadForYou"

ENT.Spawnable = false
ENT.PrintName		= "Camera Screen"
ENT.Author			= "ToBadForYou"
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions	= ""

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Camera")
	self:NetworkVar("Bool", 0, "CamBroken")
end

