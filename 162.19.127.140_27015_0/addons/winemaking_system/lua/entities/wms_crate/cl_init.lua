-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_crate/cl_init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

include( "shared.lua" )

ENT.PrintName = "Crate"
ENT.Category = "Winemaking System"
ENT.Author = "Timmy"
ENT.Contact	= "http://steamcommunity.com/id/alshulgin"

local sInfo = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

--[[

    ENT:DrawTranslucent

]]--

function ENT:DrawTranslucent()
    self:DrawModel()

    if not TLib:IsEntityInRange( self, 14000 ) then
        return
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

    if not sInfo then
        sInfo = Winemaking:L( "Open" )
        return
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

    local tToScreen = ( self:GetPos() + ( self:GetUp() * 25 ) ):ToScreen()

    cam.Start2D()
        TLib:KeyTooltip( "E", sInfo, tToScreen.x, tToScreen.y )
    cam.End2D()
end

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

    ENT:OnRemove
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

]]--

function ENT:OnRemove()
    Winemaking:SimulateGibs( self:GetPos(), 12 )
end

