-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/scp009_crystal/cl_init.lua
-- SCP-009 Red Ice Made by Tyrex --
-- https://steamcommunity.com/id/tyrex_de/ --
-- Made for the Community of ShadowFall334´s SCP Maps --

-- LEAVE THIS FILE ALONE UNLESS YOU KNOW WHAT YOU ARE DOING --

include("shared.lua")

function ENT:Draw() 
    self:DrawModel() 
    local dlight = DynamicLight(self:EntIndex())
    if dlight then
        dlight.pos = self:GetPos()
        dlight.r = 255
        dlight.g = 0
        dlight.b = 0
        dlight.brightness = 0.5
        dlight.Decay = 1000
        dlight.Size = 64
        dlight.DieTime = CurTime() + 0.1
    end
end
