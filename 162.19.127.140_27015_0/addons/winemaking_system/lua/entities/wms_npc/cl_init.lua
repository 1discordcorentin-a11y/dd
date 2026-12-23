-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_npc/cl_init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

include( "shared.lua" )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

ENT.PrintName = "NPC"
ENT.Category = "Winemaking System"
ENT.Author = "Timmy"
ENT.Contact	= "http://steamcommunity.com/id/alshulgin"

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

	ENT:Draw
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

]]--

local sInfo = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

function ENT:DrawTranslucent()
    self:DrawModel()

    if not TLib:IsEntityInRange( self, 12000 ) then
        return 
    end

    if not sInfo then
        sInfo = Winemaking:L( "NPCName" )
        return
    end

    local tToScreen = ( self:GetPos() + ( self:GetUp() * 74 ) ):ToScreen()

    cam.Start2D()
        TLib:KeyTooltip( "E", sInfo, tToScreen.x, tToScreen.y )
    cam.End2D()
end

