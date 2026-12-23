-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/client/vgui/receiver.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

--[[

    Winemaking:AddReceiver
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

]]--

function Winemaking:AddEntReceiver( eEntity, matIcon, iIconSize )
    if not IsValid( eEntity ) then
        return
    end

    local iMargin, iRoundness = TLib:ScaleVGUI()
    local iReceiverH = ( ScrH() * .07 )

    local tShadowColor = TLib:C( 7 )
    local tMainColor = TLib:C( 5 )

    local dReceiver = vgui.Create( "DPanel" )
    dReceiver:SetSize( iReceiverH, iReceiverH )
    dReceiver:SetPos( ( ( ScrW() - iReceiverH ) * .5 ), ( ( ScrW() - iReceiverH ) * .5 ) )
    dReceiver.fLerpScale = 0
    dReceiver.matIcon = ( matIcon or nil )
    dReceiver.tBgColor = ColorAlpha( TLib:C( 5 ), 10 )

    local iEdgeH = ( dReceiver:GetTall() * .2 )
    local iEdgeS = ( dReceiver:GetTall() * .04 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

    local iIconH = ( dReceiver:GetTall() * iIconSize )

    -- dReceiver:Paint
    function dReceiver:Paint( iW, iH )
        local iEdgeX = ( ( iW - self.fLerpScale ) * .5 )
        local iEdgeY = ( ( iH - self.fLerpScale ) * .5 )

        self.fLerpScale = Lerp( RealFrameTime() * 6, self.fLerpScale, iH )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

        surface.SetDrawColor( self.tBgColor )
        surface.DrawRect( ( ( iH - self.fLerpScale ) * .5 ) + iEdgeS, ( ( iH - self.fLerpScale ) * .5 ) + iEdgeS, self.fLerpScale - ( iEdgeS * 2 ), self.fLerpScale - ( iEdgeS * 2 ) )

        --surface.SetDrawColor( tShadowColor )
        --TLib:DrawEdges( ( iEdgeX + 2 ), ( iEdgeY + 2 ), self.fLerpScale, self.fLerpScale, iEdgeH, iEdgeH, iEdgeS )

        surface.SetDrawColor( tMainColor )
        TLib:DrawEdges( iEdgeX, iEdgeY, self.fLerpScale, self.fLerpScale, iEdgeH, iEdgeH, iEdgeS )

        if not dReceiver.matIcon then
            return
        end

        surface.SetMaterial( self.matIcon )
        surface.SetDrawColor( tShadowColor )
        surface.DrawTexturedRect( ( iW - iIconH ) * .5 + 2, ( iH - iIconH ) * .5 + 2, iIconH, iIconH )

        surface.SetDrawColor( tMainColor )
        surface.DrawTexturedRect( ( iW - iIconH ) * .5, ( iH - iIconH ) * .5, iIconH, iIconH )       
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

    -- dReceiver:Receiver
    dReceiver:Receiver( "WMS_EntityDND", function( dPanel, tPanels, bDoDrop, iIndex, iX, iY )
        if bDoDrop and tPanels[ 1 ] and IsValid( tPanels[ 1 ] ) then
            local iType = tPanels[ 1 ].iVariety
            if not iType then
                return
            end

            local bMaxTransfert = ( tPanels[ 1 ].bMaxTransfert or false )

            net.Start( "WinemakingSystemNW" )
                net.WriteUInt( 10, 4 )
                net.WriteUInt( iType, 4 )
                net.WriteEntity( eEntity )
                net.WriteBool( bMaxTransfert )
            net.SendToServer()

            dPanel.fLerpScale = ( dPanel.fLerpScale * .5 )
        end
    end )

    return dReceiver
end

