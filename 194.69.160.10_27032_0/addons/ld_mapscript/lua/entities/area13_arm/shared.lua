-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_arm/shared.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Arm"
ENT.Category = "Other"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "State" )
    self:NetworkVar("Int", 1, "WireID")

	if SERVER then
        self:NetworkVarNotify("State", self.OnStateChanged)
	end
end
