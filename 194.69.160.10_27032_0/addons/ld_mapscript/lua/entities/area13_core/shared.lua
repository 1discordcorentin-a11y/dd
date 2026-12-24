-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_core/shared.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Meltdown"
ENT.Category = "Other"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar( "Float", 0, "Radius" )
    self:NetworkVar( "Float", 1, "MaxRadius") 
    self:NetworkVar("Int", 0, "CoreHealth")
    self:NetworkVar("Float", 2, "Temp")
    self:NetworkVar("Float", 3, "TempLerp")

	if SERVER then
		self:SetRadius(1)
        self:SetMaxRadius(3)
        self:SetCoreHealth(5)
        self:SetTemp(500)
        self:SetTempLerp(500)
	end
end
