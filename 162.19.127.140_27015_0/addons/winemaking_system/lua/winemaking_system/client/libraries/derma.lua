-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/client/libraries/derma.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

local matRotLeft = Material( "materials/winemaking_system/rot_left.png", "smooth" )
local matRotRight = Material( "materials/winemaking_system/rot_right.png", "smooth" )

--[[

    PANEL:Init

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

function PANEL:Init()
    self.iYaw = 0
    self.fLerpYaw = self.iYaw

    self.fLerpIconH = 0
end

--[[

    PANEL:AdjustModelPos

]]--

function PANEL:AdjustModelPos()
    local tMinB, tMaxB = self.Entity:GetModelBounds()
 
    self:SetCamPos( tMinB:Distance( tMaxB ) * Vector( .6, .6, .6 ) )
    self:SetLookAt( ( tMaxB + tMinB ) / 2 + Vector( 0, 0, 7 ) )

    self.Entity:SetAngles( Angle( 0, 0, 0 ) )
    self.Entity:SetPos( Vector( 0, 0, 7 ) )
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

--[[

    PANEL:OnMouseWheeled

]]--

function PANEL:OnMouseWheeled( iScroll )
    self:SetFOV( math.Clamp( ( self:GetFOV() - iScroll ), 70, 100 ) )
end

--[[

    PANEL:LayoutEntity

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

function PANEL:PaintOver( iW, iH )
    if self:IsDown() then
        self.fLerpIconH = Lerp( RealFrameTime() * 6, self.fLerpIconH, ( iH * .1 ) )
    else
        self.fLerpIconH = Lerp( RealFrameTime() * 6, self.fLerpIconH, 0 )
    end

    if ( self.fLerpIconH <= 0 ) then
        return
    end

    surface.SetDrawColor( TLib:C( 2 ) )

    if ( self.iYaw < 0 ) then
        if not self.bLeft then
            self.fLerpIconH = 0
            self.bLeft = true
        end

        surface.SetMaterial( matRotLeft )
        surface.DrawTexturedRectRotated( ( iW * .8 ), ( iH * .9 ), self.fLerpIconH, self.fLerpIconH, 0 )
    else
        if self.bLeft then
            self.fLerpIconH = 0
            self.bLeft = nil
        end

        surface.SetMaterial( matRotRight )
        surface.DrawTexturedRectRotated( ( iW * .2 ), ( iH * .9 ), self.fLerpIconH, self.fLerpIconH, 0 )
    end
end

--[[

    PANEL:LayoutEntity                                                                                                                                                                                                                                                                                                                                                                                                              76561198107512648

]]--

function PANEL:LayoutEntity( eEntity )
    if self:IsDown() then
        self.iYaw = ( ( self:CursorPos() * 360 ) / ( ScrW() * .5 ) )
    else
        self.iYaw = 0
    end

    if not self.fLerpYaw then
        self.fLerpYaw = self.iYaw
    end

    self.fLerpYaw = Lerp( RealFrameTime() * 6, self.fLerpYaw, self.iYaw )
    eEntity:SetAngles( Angle( 0, self.fLerpYaw, 0 ) )
end

vgui.Register( "WMSModelPanel", PANEL, "DModelPanel" )

