-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_tank/shared.lua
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

    ENT:SetupDataTables
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

]]--

function ENT:SetupDataTables()
    self:NetworkVar( "Bool", 0, "OpenValve" )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

    self:NetworkVar( "Int", 0, "Variety" )
    self:NetworkVar( "Int", 1, "Weight" )

    if CLIENT then
        self:NetworkVarNotify( "Weight", self.OnVarChanged )
        self:NetworkVarNotify( "OpenValve", self.OnValveStateChanged )
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

