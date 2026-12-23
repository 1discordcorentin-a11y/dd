-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_bottle/shared.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

ENT.Spawnable = true
ENT.AdminSpawnable = true

--[[

    ENT:SetupDataTables
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

function ENT:SetupDataTables()
    self:NetworkVar( "Int", 0, "Variety" )
    self:NetworkVar( "Int", 1, "DrinkSteps" )
    self:NetworkVar( "Bool", 0, "Filled" )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

    if CLIENT then
        self:NetworkVarNotify( "Variety", self.OnVarChanged )
        self:NetworkVarNotify( "DrinkSteps", self.OnVarChanged )
        self:NetworkVarNotify( "Filled", self.OnVarChanged )
    end
end

