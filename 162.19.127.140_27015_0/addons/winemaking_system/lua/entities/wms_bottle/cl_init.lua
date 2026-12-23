-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_bottle/cl_init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

include( "shared.lua" )

ENT.PrintName = "Bottle"
ENT.Category = "Winemaking System"
ENT.Author = "Timmy"
ENT.Contact	= "http://steamcommunity.com/id/alshulgin"

--[[

    ENT:DrawTranslucent

]]--

local iMargin = 4

function ENT:DrawTranslucent()
    self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

    if not TLib:IsEntityInRange( self, 12000 ) then
        if self.bInitialized then
            self.sWineName = nil
            self.sWorth = nil

            self.bInitialized = nil
        end

        return
    end

    if not self:GetFilled() then
        return
    end

    if not self.bInitialized then
        self.iVariety = self:GetVariety()

        if Winemaking.WineVariety[ self.iVariety ] then
            self.sWineName = ( Winemaking.WineVariety[ self.iVariety ].name or "Unknown wine" )
            self.sWorth = Winemaking:L( "Value" ) .. ": " .. TLib:FormatMoney( Winemaking.WineVariety[ self.iVariety ].sellPrice or 0 )
        else
            self.sWineName = nil
            self.sWorth = nil
        end

        iMargin = math.ceil( ScrH() * .02 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

        if self.iPercentLeft then
            self.sWorth = nil
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

        self.bInitialized = true
    end

    if ( self.iVariety == 0 ) then
        return
    end

    local tToScreen = TLib:DrawEntOverhead( self, self.sWineName, self.sWorth )

    cam.Start2D()
        if self.iPercentLeft and ( self.iPercentLeft ~= 100 ) then
            TLib:DrawProgressBar( tToScreen.x - 50, tToScreen.y - iMargin, 100, 2, self.iPercentLeft )
        end
        TLib:KeyTooltip( "E", "Drink", tToScreen.x, tToScreen.y + iMargin )
    cam.End2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

--[[

    ENT:OnVarChanged

]]--

function ENT:OnVarChanged( sName, xOld, xNew )
    timer.Simple( 0, function()
        self.iVariety = self:GetVariety()

        if ( sName == "DrinkSteps" ) then
            self.iPercentLeft = ( xNew * 100 / Winemaking.Cfg.WineDrinkSteps )
            self.sWorth = nil
            
            return
        end

        if Winemaking.WineVariety[ self.iVariety ] then
            self.sWineName = ( Winemaking.WineVariety[ self.iVariety ].name or "Unknown wine" )
            self.sWorth = Winemaking:L( "Value" ) .. ": " .. TLib:FormatMoney( Winemaking.WineVariety[ self.iVariety ].sellPrice or 0 )
        else
            self.sWineName = nil
            self.sWorth = nil
        end
    end )
end

