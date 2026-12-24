-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_meltdown/shared.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Meltdown"
ENT.Category = "Other"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar( "Float", 0, "Radius" )
    self:NetworkVar( "Float", 1, "MaxRadius") 
	if SERVER then
		self:SetRadius(1)
        self:SetMaxRadius(25)
	end
end
