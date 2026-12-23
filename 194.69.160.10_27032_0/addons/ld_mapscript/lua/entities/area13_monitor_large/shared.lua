-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_monitor_large/shared.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Monitor (Large)"
ENT.Category = "Other"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "MonitorType" )
    self:NetworkVar("Int", 1, "CoreHealth" )

    self:NetworkVar("String", 0, "Data_Str1" )
    self:NetworkVar("String", 1, "Data_Str2" )
    self:NetworkVar("String", 2, "Data_Str3" )
    self:NetworkVar("String", 3, "Data_Str4" )

    self:NetworkVar("Float", 1, "Data_Float1" )
    self:NetworkVar("Float", 2, "Data_Float2" )
    self:NetworkVar("Float", 3, "Data_Float3" )
end
