-- oink.industries
-- lua source: addons/hackable server/lua/entities/hacktool_server/sh_init.lua
DEFINE_BASECLASS( "base_anim" )

ENT.PrintName = "Hackable server cabinet"
ENT.Spawnable = true
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "ReferenceEntity")
	self:NetworkVar( "Bool", 0, "IsOpen")
	self:NetworkVar( "Bool", 1, "Alert")
	self:NetworkVar( "Float", 0, "HackChance")

	if SERVER then
		self:NetworkVarNotify("IsOpen", self.OnOpenStateChanged)
		self:NetworkVarNotify("Alert", self.OnAlertChange)
	end
end



