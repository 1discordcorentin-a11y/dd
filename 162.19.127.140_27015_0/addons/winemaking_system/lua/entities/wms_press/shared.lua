-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_press/shared.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.Spawnable = true
ENT.AdminSpawnable = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

    ENT:SetupDataTables
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

]]--

function ENT:SetupDataTables()
    self:NetworkVar( "Int", 0, "Variety" )
    self:NetworkVar( "Int", 1, "Weight" )
    self:NetworkVar( "Int", 2, "Raw" )
    self:NetworkVar( "Int", 3, "Processed" )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

	if CLIENT then
		self:NetworkVarNotify( "Variety", self.OnVarChanged )
        self:NetworkVarNotify( "Weight", self.OnVarChanged )
        self:NetworkVarNotify( "Raw", self.OnVarChanged )
        self:NetworkVarNotify( "Processed", self.OnVarChanged )
	end
end

