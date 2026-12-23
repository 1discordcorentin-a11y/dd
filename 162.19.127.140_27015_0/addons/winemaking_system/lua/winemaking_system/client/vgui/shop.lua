-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/client/vgui/shop.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

local LocalPlayer = LocalPlayer

local matCart = Material( "materials/winemaking_system/cart.png", "smooth" )
local matDelete = Material( "materials/winemaking_system/delete.png", "smooth" )

local iSplitX = .54
local fLastOpen = 0

--[[

    Winemaking:OpenShop

]]--

local function openShopGUI( eNPC )
    if not IsValid( eNPC ) or ( eNPC:GetClass() ~= "wms_npc" ) then
        return
    end

    if IsValid( Winemaking.ShopUI ) or ( CurTime() < ( fLastOpen + .5 ) ) then
        return
    end

    fLastOpen = CurTime()

    local iMargin, iRoundness = TLib:ScaleVGUI()
    local iCartPrice = 0
    local iCartCount = 0
    local iCartCountW = 0
    local iCartCountH = 0
    local sCartPrice = TLib:FormatMoney( iCartPrice )

    local bCanAfford = true
    local tCart = {}

    local sCloseInfo = "[" .. string.upper( input.GetKeyName( Winemaking.Cfg.Keys[ "Inventory" ] ) ) .. "] " .. Winemaking:L( "Close" )
    local sInfoText = sCloseInfo

    -- Base
    local dShop = vgui.Create( "TLFrame" )
    dShop:SetSize( math.ceil( ScrH() * .8 ), math.ceil( ScrH() * .45 ) )
    dShop:SetPos( ( ScrW() * .5 ) - ( dShop:GetWide() * .5 ) , ( ScrH() * .5 ) - ( dShop:GetTall() * .5 ) )
    dShop:MakePopup()
    dShop:SetHeader( Winemaking:L( "ShopTitle" ), Winemaking:L( "ShopSubtitle" ) )
    dShop:SetBgBlur( false )

    Winemaking.ShopUI = dShop

    local iHeaderH = dShop.dHeader:GetTall()

    local dSubHeader = vgui.Create( "DPanel", dShop )
    dSubHeader:SetSize( dShop:GetWide() - ( iMargin * 2 ), ( dShop:GetTall() * .11 ) )
    dSubHeader:SetPos( iMargin, iHeaderH )

    local iLeftW = ( ( dSubHeader:GetWide() * iSplitX ) + iMargin )
    local iIconH = ( dSubHeader:GetTall() - ( iMargin * 2 ) )

    function dSubHeader:Paint( iW, iH )
        surface.SetDrawColor( TLib:C( 2 ) )
        surface.SetMaterial( matCart )
        surface.DrawTexturedRect( ( iW - iIconH - iMargin ), iMargin, iIconH, iIconH )

        surface.SetDrawColor( TLib:C( 1 ) )
        surface.DrawLine( ( iW * iSplitX ) + ( iMargin * 2 ), ( iH - 1 ), iW, ( iH - 1 ) )

        if ( iCartCount <= 0 ) then
            return
        end
        
        draw.RoundedBox( iRoundness, ( iW - iIconH - ( iMargin * 2 ) ) - ( iCartCountW * .5 ) + 2, ( iH * .4 ) - ( iCartCountH * .5 ) + 2, iCartCountW, iCartCountH, TLib:C( 7 ) )
        draw.RoundedBox( iRoundness, ( iW - iIconH - ( iMargin * 2 ) ) - ( iCartCountW * .5 ), ( iH * .4 ) - ( iCartCountH * .5 ), iCartCountW, iCartCountH, TLib:C( 4 ) )
        draw.SimpleText( iCartCount, "TLib.Small", ( iW - iIconH - ( iMargin * 2 ) ), ( iH * .4 ), TLib:C( 5 ), 1, 1 )
    end

    -- Left (items)
    local dItems = vgui.Create( "DPanel", dShop )
    dItems:SetPos( iMargin, ( iHeaderH + iMargin ) )
    dItems:SetSize( ( dShop:GetWide() * iSplitX ), dShop:GetTall() - iHeaderH - ( iMargin * 2 ) )
    dItems.Paint = nil

    local dScroll = vgui.Create( "TLScroll", dItems )
    dScroll:SetSize( dItems:GetWide(), dItems:GetTall() )

    iHeaderH = ( iHeaderH + dSubHeader:GetTall() + ( iMargin * .25 ) )

    -- Right (cart)
    local dCart = vgui.Create( "DPanel", dShop )
    dCart:SetPos( dItems:GetWide() + ( iMargin * 2 ), ( iHeaderH + iMargin ) )
    dCart:SetSize( dShop:GetWide() - dItems:GetWide() - ( iMargin * 3 ), dShop:GetTall() - iHeaderH - ( iMargin * 2 ) )

    function dCart:OnRemove()
        if IsValid( dCart.dPopup ) then
            dCart.dPopup:Close()
        end
    end

    local dBuy = vgui.Create( "TLButton", dCart )
    dBuy:SetSize( dCart:GetWide(), ( dCart:GetTall() * .12 ) )
    dBuy:SetPos( ( dCart:GetWide() - dBuy:GetWide() ), ( dCart:GetTall() - dBuy:GetTall() ) )
    dBuy:SetText( string.upper( Winemaking:L( "Buy" ) ) )
    dBuy:SetFont( "TLib.Big" )
    dBuy:SetVisible( false )
    dBuy:SetTextInset( 0, 1 )
    dBuy:SetBgColor( TLib:C( 3 ) )
    dBuy:SetBgHoverColor( TLib:SetBrightness( TLib:C( 3 ), 120 ) )
    dBuy:SetTitleColor( TLib:C( 1 ) )

    function dBuy:SetTemporaryText( sText, tColor )
        if self.bTextChanged then
            return
        end

        self.bTextChanged = true

        self.sOldText = self:GetText()
        self:SetText( sText )

        if tColor then
            self.tOldBgColor = self:GetBgColor()
            self.tOldBgHoverColor = self:GetBgHoverColor()

            self:SetBgColor( TLib:SetBrightness( tColor, 75 ) )
            self:SetBgHoverColor( tColor )
        end

        timer.Simple( 1, function()
            if IsValid( self ) then
                self:SetText( self.sOldText )
                self.sOldText = nil
 
                if self.tOldBgColor then
                    self:SetBgColor( self.tOldBgColor )
                end

                if self.tOldBgHoverColor then
                    self:SetBgHoverColor( self.tOldBgHoverColor )
                end

                self.tOldBgColor = nil
                self.tOldBgHoverColor = nil

                self.bTextChanged = nil
            end                
        end )
    end

    function dBuy:DoClick()
        if not bCanAfford then
            self:SetTemporaryText( Winemaking:L( "NotEnoughMoney" ), TLib:C( 4 ) )
            return
        end

        if table.IsEmpty( tCart ) then return end

        if IsValid( dCart.dPopup ) then
            dCart.dPopup:Remove()
        end

        sCartPrice = TLib:FormatMoney( iCartPrice )

        dCart.dPopup = vgui.Create( "TLToast" )
        dCart.dPopup:SetWide( ScrH() * .4 )
        dCart.dPopup:Center()
        dCart.dPopup:MakePopup()
        dCart.dPopup:SetBgBlur( true )
        dCart.dPopup:SetHeader( Winemaking:L( "AreYouSure" ), string.format( Winemaking:L( "ThisWillCost" ), sCartPrice ), "TLib.Big", "TLib.Small" )

        dCart.dPopup:AddChoice( Winemaking:L( "Yes" ), function( dChoice )
            if IsValid( eNPC ) and IsValid( dCart ) then
                net.Start( "WinemakingSystemNW" )
                    net.WriteUInt( 7, 4 )
                    net.WriteEntity( eNPC )
                    net.WriteString( util.TableToJSON( tCart ) )
                net.SendToServer()
            end

            if IsValid( dShop ) then
                dShop:Remove()
            end
        end )
        dCart.dPopup:AddChoice( Winemaking:L( "No" ), function( dChoice )
            if IsValid( dCart.dPopup ) then
                dCart.dPopup:Remove()
            end
        end )

        dCart.dPopup:Center()
    end

    local dCartScroll = vgui.Create( "TLScroll", dCart )
    dCartScroll:SetSize( dCart:GetWide(), dCart:GetTall() - dBuy:GetTall() - ( iHeaderH * .5 ) - iMargin )
    dCartScroll:SetPos( 0, 0 )

    dCart.iLineH = ( dCart:GetTall() - dBuy:GetTall() ) - ( iMargin * 7 )
    dCart.iTextH = ( dCart:GetTall() - dBuy:GetTall() - ( iMargin * 3 ) )

    local sTotal, sEmptyCart = Winemaking:L( "Total" ), Winemaking:L( "EmptyCart" )

    function dCart:Paint( iW, iH )
        if ( iCartPrice > 0 ) then
            surface.SetDrawColor( TLib:C( 1 ) )
            surface.DrawLine( 0, self.iLineH, iW, self.iLineH )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

            draw.SimpleText( sTotal, "TLib.BigItalic", 0, self.iTextH, TLib:C( 2 ), 0, 4 )
            draw.SimpleText( sCartPrice, "TLib.Big", iW, self.iTextH, TLib:C( bCanAfford and 5 or 4 ), 2, 4 )
        else
            surface.SetDrawColor( TLib:C( 1 ) )
            TLib:DrawLoader( ( iW * .25 ), ( iH * .2 ), ( iW * .5 ), ( iH * .6 ), 6 )

            draw.SimpleText( sEmptyCart, "TLib.Big", ( iW * .5 ), ( iH * .5 ), TLib:C( 2 ), 1, 1 )
        end
    end

    -- Shop (left)
    local tShop = Winemaking.Item
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

    for k, v in ipairs( tShop ) do
        local dItem = dScroll:Add( "TLButton" )
        dItem:SetSize( dScroll:GetWide(), math.floor( dScroll:GetTall() / 6 ) )
        dItem:SetText( v.name )
        dItem:SetContentAlignment( 4 )
        dItem:SetTextInset( iMargin, 0 )
        dItem:SetFont( "TLib.Standard" )
        dItem:SetBgColor( TLib:C( 0 ) )
        dItem:SetBgHoverColor( TLib:C( 1 ) )
        dItem:SetTitleColor( TLib:C( 2 ) )
        dItem:SetTitleHoverColor( TLib:C( 5 ) )

        function dItem:DoClick()
            if IsValid( dCart ) then
                dCart:AddItem( k )
                if IsValid( dCart.dPopup ) then
                    dCart.dPopup:Remove()
                end
            end

            if IsValid( dScroll ) then
                dScroll:ScrollToChild( self )
            end
        end

        function dItem:DoRightClick()
            if IsValid( dScroll ) then
                dScroll:ScrollToChild( self )
            end
        end

        local sPrice = TLib:FormatMoney( v.price )
        surface.SetFont( "TLib.Big" )
        local iPriceW, iPriceH = surface.GetTextSize( sPrice )
        iPriceW = iPriceW + ( iMargin * 2 )
        iPriceH = ( iPriceH - iMargin )

        local iCount = ( Winemaking:GetItemCount( nil, k ) or 0 )
        local iMax = ( Winemaking:GetItemLimit( k ) or 0 )

        local sCount = ( iCount .. "/" .. iMax )

        surface.SetFont( dItem:GetFont() )
        local iTitleW, iTitleH = surface.GetTextSize( dItem:GetText() )

        local iHoverOffset = 0
    
        function dItem:PaintOver( iW, iH )
            iHoverOffset = ( self.Hovered and iMargin or 0 )
            self:SetTextInset( iHoverOffset, 0 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

            draw.SimpleText( sCount, "TLib.Small", ( iW - iHoverOffset ), ( iH * .3 ), self:GetTextColor(), 2, 1 )

            TLib:TextShadow( sPrice, "TLib.Big", ( iW - iHoverOffset ), ( iH * .7 ) , self:GetTextColor(), 2, 1 )

--            surface.SetDrawColor( TLib:C( 1 ) )
--            surface.DrawLine( 0, ( iH - 1 ), ( iH * .5 ), ( iH - 1 ) )
--            surface.DrawLine( ( iW - ( iH * .5 ) ), ( iH - 1 ), iW, ( iH - 1 ) )
        end
    end

    dScroll:AlignContents( iMargin * .5 )

    --// Cart management (right)
    -- dCart:AddItem
    function dCart:AddItem( iItem )
        if not tShop[ iItem ] then
            return
        end

        tCart[ iItem ] = ( ( tCart[ iItem ] or 0 ) + 1 )

        self:UpdateCart()
    end

    -- dCart:RemoveItem
    function dCart:RemoveItem( iItem )
        if not tShop[ iItem ] then
            return
        end

        tCart[ iItem ] = ( ( tCart[ iItem ] or 0 ) - 1 )
        if ( tCart[ iItem ] <= 0 ) then
            tCart[ iItem ] = nil
        end

        self:UpdateCart()
    end

    -- dCart:UpdateCart
    function dCart:UpdateCart()
        self.fInitTime = CurTime()
        
        bCanAfford = TLib:CanAfford( LocalPlayer(), iCartPrice )
        iCartPrice = 0
        iCartCount = 0

        local iLoaderColor = TLib:C( 2 )
        local iLoaderH = 0

        local iDeleteIconH = ( draw.GetFontHeight( "TLib.Small" ) * .8 )

        dCartScroll:Clear()
        dBuy:SetVisible( false )

        for iItem, iAmount in pairs( tCart ) do
            local dItem = dCartScroll:Add( "DButton" )
            dItem:SetText( "" )
            dItem:SetSize( dCartScroll:GetWide(), ( dCartScroll:GetTall() / 4.6 ) )
            dItem.iID = iItem

            dItem.tTextColor = TLib:C( 2 )
            dItem.tContentColor = TLib:C( 2 )
            dItem.sName = tShop[ iItem ].name
            dItem.iTotalPrice = ( tShop[ iItem ].price * iAmount )
            dItem.sAmount = ( "x" .. iAmount .. "" )
            dItem.sTotalPrice = TLib:FormatMoney( dItem.iTotalPrice )

            iCartPrice = ( iCartPrice + dItem.iTotalPrice )
            iCartCount = ( iCartCount + iAmount )

            surface.SetFont( "TLib.Small" )
            iCartCountW, iCartCountH = surface.GetTextSize( iCartCount )
            iCartCountW = math.ceil( iCartCountW + ( iMargin * 1.8 ) )
            iCartCountH = math.ceil( iCartCountH - ( iMargin * .6 ) )

            surface.SetFont( "TLib.Big" )
            local iAmountW, iAmountH = surface.GetTextSize( dItem.sAmount )

            function dItem:Paint( iW, iH )
                if self.Hovered then
                    self.tTextColor = TLib:C( 5 )
                    self.tContentColor = TLib:C( 4 )
                else
                    self.tTextColor = TLib:C( 2 )
                    self.tContentColor = TLib:C( 2 )
                end

                draw.SimpleText( self.sName, "TLib.Small", 0, ( iH * .3 ), self.tTextColor, 0, 1 )

                draw.SimpleText( self.sAmount, "TLib.Big", 0, ( iH * .7 ) + 1, self.tTextColor, 0, 1 )
                draw.SimpleText( self.sTotalPrice, "TLib.SmallItalic", iAmountW + iMargin, ( iH * .7 ), self.tTextColor, 0, 1 )

                surface.SetDrawColor( self.tContentColor )
                surface.SetMaterial( matDelete )
                surface.DrawTexturedRect( ( iW - ( iDeleteIconH * 1.1 ) ), ( ( iH - iDeleteIconH ) * .5 ), iDeleteIconH, iDeleteIconH )
            end

            function dItem:DoClick()
                if IsValid( dCart ) then
                    if IsValid( dItem ) then
                        dCart:RemoveItem( dItem.iID )
                    end

                    if IsValid( dCart.dPopup ) then
                        dCart.dPopup:Remove()
                    end
                end

                TLib:Play2DSound( "tlib/click_01.mp3" )
            end

            function dItem:DoRightClick()
                if IsValid( dCartScroll ) then
                    dCartScroll:ScrollToChild( self )
                end
            end

            if IsValid( dBuy ) and not dBuy:IsVisible() then
                dBuy:SetVisible( true )
            end
        end

        sCartPrice = TLib:FormatMoney( iCartPrice )
        dCartScroll:AlignContents( iMargin  )
    end

    timer.Simple( 0, function()
        if IsValid( dScroll ) then
            dScroll:AlignContents( iMargin, 0 )
        end
        if IsValid( dCartScroll ) then
            dCartScroll:AlignContents( iMargin )
        end
    end )
end

--[[

    TLib:CloseShop

]]--

function TLib:CloseShop()
    if not IsValid( Winemaking.ShopUI ) then
        return
    end
end

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

    Winemaking:NPCToast

]]--

function Winemaking:NPCToast( eNPC, iSellPrice, iDonatorBonus, iResalePrice )
    local iMargin = TLib:ScaleVGUI()

    local dToast = vgui.Create( "TLToast" )
    dToast:SetSize( ( ScrH() * .42 ), ( ScrH() * .2 ) )
    dToast:Center()
    dToast:MakePopup()
    dToast:SetBgBlur( false )
    dToast:SetHeader( self:L( "NPCName" ), nil, "TLib.Big" )

    -- Wine selling
    if iSellPrice and ( iSellPrice ~= 0 ) then
        local dChoice = dToast:AddChoice( string.format( self:L( "SellWine" ), TLib:FormatMoney( iSellPrice ) ), function( dChoice )
            if IsValid( dToast.dClose ) then
                dToast.dClose:DoClickInternal()
            end

            net.Start( "WinemakingSystemNW" )
                net.WriteUInt( 14, 4 )
                net.WriteEntity( eNPC )
                net.WriteBool( false )
            net.SendToServer()
        end )

        dChoice:SetContentAlignment( 4 )
        dChoice:SetTextInset( iMargin, 0 )

        if iDonatorBonus then
            local sDonatorBonus = string.format( self:L( "DonatorBonus" ), TLib:FormatMoney( iDonatorBonus ) )

            function dChoice:PaintOver( iW, iH )
                draw.SimpleText( sDonatorBonus, "TLib.Small", iW - iMargin, ( iH * .5 ), TLib:C( 3 ), 2, 1 )
            end
        end
    end

    -- Tools resale
    if iResalePrice and ( iResalePrice ~= 0 ) then
        local dChoice = dToast:AddChoice( Winemaking:L( "ResellTools" ) .. " (-" .. ( 100 - ( Winemaking.Cfg.ItemResalePercentage * 100 ) ) .. "%)", function( dChoice )
            local dConfirm = vgui.Create( "TLToast" )
            dConfirm:SetSize( ( ScrH() * .42 ), ( ScrH() * .2 ) )
            dConfirm:Center()
            dConfirm:MakePopup()
            dConfirm:SetBgBlur( false )
            dConfirm:SetHeader( self:L( "AreYouSure" ), Winemaking:L( "ItemsWillBeDestroyed" ), "TLib.Big", "TLib.Small" )

            local dChoice = dConfirm:AddChoice( Winemaking:L( "Yes" ), function( dChoice )
                if IsValid( dChoice ) and IsValid( dChoice:GetParent() ) then
                    dChoice:GetParent():Remove()
                end

                if IsValid( dToast.dClose ) then
                    dToast.dClose:DoClickInternal()
                end

                net.Start( "WinemakingSystemNW" )
                    net.WriteUInt( 14, 4 )
                    net.WriteEntity( eNPC )
                    net.WriteBool( true )
                net.SendToServer()
            end )

            local dChoice = dConfirm:AddChoice( Winemaking:L( "No" ), function( dChoice )
                if IsValid( dChoice ) and IsValid( dChoice:GetParent() ) then
                    dChoice:GetParent():Remove()
                end
            end )

            dConfirm:Center()
        end )

        dChoice:SetContentAlignment( 4 )
        dChoice:SetTextInset( iMargin, 0 )

        local sResalePrice = Winemaking:L( "Resale" ) .. ": +" .. TLib:FormatMoney( iResalePrice )

        function dChoice:PaintOver( iW, iH )
            draw.SimpleText( sResalePrice, "TLib.Small", iW - iMargin, ( iH * .5 ), TLib:C( 3 ), 2, 1 )
        end
    end

    -- Shop
    if not Winemaking.Cfg.EnableNPCShop then
        dToast:Center()
        return 
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

    local dChoice2 = dToast:AddChoice( self:L( "VisitShop" ), function( dChoice )
        if IsValid( dToast ) then
            dToast:Remove()
        end

        openShopGUI( eNPC )
    end )

    if iDonatorBonus and IsValid( dChoice2 ) then
        dChoice2:SetContentAlignment( 4 )
        dChoice2:SetTextInset( iMargin, 0 )
    end

    dToast:Center()
end                                                                                                                                                                                                                                                                 -- 76561198107512648

