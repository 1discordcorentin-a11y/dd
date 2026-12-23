-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_bucket/cl_init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

include( "shared.lua" )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

ENT.PrintName = "Bucket"
ENT.Category = "Winemaking System"
ENT.Author = "Timmy"
ENT.Contact	= "http://steamcommunity.com/id/alshulgin"

local LocalPlayer = LocalPlayer

local sEquipped = false
local sEquip = false
local sInspect = false
local sInvKey = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

--[[

    ENT:Draw
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

]]--

function ENT:DrawTranslucent()
    self:DrawModel()

    if not TLib:IsEntityInRange( self, 9200, 1 ) then
        return
    end

    if not self.bSubMatReady then
        Winemaking:SetupGrapeSubMaterial( self )
        return
    end

    if not sInvKey then
        sEquipped = Winemaking:L( "BucketAlreadyEquipped" )
        sEquip = Winemaking:L( "Equip" )
        sInspect = Winemaking:L( "Inspect" )
        sInvKey = string.upper( input.GetKeyName( Winemaking.Cfg.Keys[ "Inventory" ] ) )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec
        
        return
    end

    local tToScreen = ( self:GetPos() + ( self:GetUp() * 10 ) ):ToScreen()

    cam.Start2D()
        if LocalPlayer().bHasGrapeBucket then
            TLib:TextShadow( sEquipped, "TLib.Standard", tToScreen.x, tToScreen.y, TLib:C( 5 ), 1, 1 )
        else
            TLib:KeyTooltip( "E", sEquip, tToScreen.x, tToScreen.y )

            if ( LocalPlayer():GetEyeTrace().Entity == self ) then
                TLib:KeyTooltip( sInvKey, sInspect, tToScreen.x, tToScreen.y + ( ScrH() * .025 ) )
            end
        end
    cam.End2D()
end

