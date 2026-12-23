-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_7f22f9ab8072.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_rarities.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.margin = 0
end

function PANEL:FillPanel()
    self.panelWide, self.panelTall = ScrW()*0.6-BRICKS_SERVER.DEVCONFIG.MainNavWidth, ScrH()*0.65-40

    self.topBar = vgui.Create( "DPanel", self )
    self.topBar:Dock( TOP )
    self.topBar:SetTall( 60 )
    self.topBar.Paint = function( self, w, h ) 
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
        surface.DrawRect( 0, 0, w, h )
    end 

    surface.SetFont( "BRICKS_SERVER_Font20" )
    local textX, textY = surface.GetTextSize( "Create Rarity" )
    local totalContentW = 16+5+textX

    local createNewButton = vgui.Create( "DButton", self.topBar )
    createNewButton:Dock( RIGHT )
    createNewButton:DockMargin( 10, 10, 25, 10 )
    createNewButton:SetWide( totalContentW+27 )
    createNewButton:SetText( "" )
    local alpha = 0
    local addMat = Material( "bricks_server/add_16.png" )
    createNewButton.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

        if( not self2:IsDown() and self2:IsHovered() ) then
            alpha = math.Clamp( alpha+10, 0, 255 )
        else
            alpha = math.Clamp( alpha-10, 0, 255 )
        end

        surface.SetAlphaMultiplier( alpha/255 )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
        surface.SetAlphaMultiplier( 1 )

        BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ) )
        surface.SetMaterial( addMat )
        local iconSize = 16
        surface.DrawTexturedRect( 12, (h/2)-(iconSize/2), iconSize, iconSize )

        draw.SimpleText( "Create Rarity", "BRICKS_SERVER_Font20", 12+iconSize+5, h/2, BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ), 0, TEXT_ALIGN_CENTER )
    end
    createNewButton.DoClick = function()
        BS_ConfigCopyTable.GENERAL.Rarities = BS_ConfigCopyTable.GENERAL.Rarities or {}
        table.insert( BS_ConfigCopyTable.GENERAL.Rarities, 1, { BRICKS_SERVER.Func.L( "newRarity" ) .. " " .. (#BS_ConfigCopyTable.GENERAL.Rarities or 0)+1, "SolidColor", Color( 125, 125, 125 ) } )
        self:Refresh()
        BRICKS_SERVER.Func.ConfigChange( "GENERAL" )

        BRICKS_SERVER.Func.CreateTopNotification( "New rarity added!", 3, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )
    end

    self.searchBar = vgui.Create( "bricks_server_searchbar", self.topBar )
    self.searchBar:Dock( LEFT )
    self.searchBar:DockMargin( 25, 10, 10, 10 )
    self.searchBar:SetWide( ScrW()*0.2 )
    self.searchBar:SetBackColor( BRICKS_SERVER.Func.GetTheme( 1 ) )
    self.searchBar:SetHighlightColor( BRICKS_SERVER.Func.GetTheme( 0 ) )
    self.searchBar.OnChange = function()
        self:Refresh()
    end

    self.scrollPanel = vgui.Create( "bricks_server_scrollpanel_bar", self )
    self.scrollPanel:Dock( FILL )
    self.scrollPanel:DockMargin( 25, 25, 25, 25 )
    self.scrollPanel.Paint = function( self, w, h ) end 

    self.spacing = 25
    local gridWide = self.panelWide-50-10-10
    self.slotsWide = 2
    self.slotWide, self.slotTall = (gridWide-((self.slotsWide-1)*self.spacing))/self.slotsWide, 150

    self.grid = vgui.Create( "DIconLayout", self.scrollPanel )
    self.grid:Dock( TOP )
    self.grid:SetSpaceY( 10 )
    self.grid:SetSpaceX( self.spacing )

    self:Refresh()
end

function PANEL:Refresh()
    self.grid:Clear()

    local sortedItems = {}
    for k, v in pairs( BS_ConfigCopyTable.GENERAL.Rarities or {} ) do
        if( self.searchBar:GetValue() != "" and not string.find( string.lower( v[1] ), string.lower( self.searchBar:GetValue() ) ) ) then
            continue
        end

        local itemTable = table.Copy( v )
        itemTable.Key = k

        table.insert( sortedItems, itemTable)
    end

    table.sort( sortedItems, function( a, b ) return ((a or {}).Key or 0) > ((b or {}).Key or 0) end )

    for k, v in pairs( sortedItems ) do
        local rarityBack = vgui.Create( "DPanel", self.grid )
        rarityBack:SetSize( self.slotWide, self.slotTall )
        rarityBack.Paint = function( self2, w, h ) end

        local rarityNum = vgui.Create( "DPanel", rarityBack )
        rarityNum:Dock( LEFT )
        rarityNum:DockMargin( 0, 0, 10, 0 )
        rarityNum:SetWide( 35 )
        rarityNum.Paint = function( self2, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 125 ) )
    
            draw.SimpleText( #(BS_ConfigCopyTable.GENERAL.Rarities or {})-v.Key+1, "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6, 20 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end

        local rarityUpButton = vgui.Create( "DButton", rarityNum )
        rarityUpButton:SetText( "" )
        rarityUpButton:Dock( TOP )
        rarityUpButton:SetTall( rarityNum:GetWide() )
        local alpha = 0
        local upMat = Material( "materials/bricks_server/up_16.png" )
        rarityUpButton.Paint = function( self2, w, h )
            if( not self2:IsDown() and self2:IsHovered() ) then
                alpha = math.Clamp( alpha+10, 0, 255 )
            else
                alpha = math.Clamp( alpha-10, 0, 255 )
            end
    
            surface.SetAlphaMultiplier( alpha/255 )
            draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), true, true, false, false )
            surface.SetAlphaMultiplier( 1 )
    
            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), 8 )

            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ) )
            surface.SetMaterial( upMat )
            local iconSize = 16
            surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
        end
        rarityUpButton.DoClick = function()
            if( v.Key >= #BS_ConfigCopyTable.GENERAL.Rarities ) then return end

            local targetTable = BS_ConfigCopyTable.GENERAL.Rarities[v.Key+1]

            if( not targetTable ) then return end

            BS_ConfigCopyTable.GENERAL.Rarities[v.Key+1] = v
            BS_ConfigCopyTable.GENERAL.Rarities[v.Key] = targetTable

            self:Refresh()
            BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
        end

        local rarityDownButton = vgui.Create( "DButton", rarityNum )
        rarityDownButton:SetText( "" )
        rarityDownButton:Dock( BOTTOM )
        rarityDownButton:SetTall( rarityNum:GetWide() )
        local alpha = 0
        local downMat = Material( "materials/bricks_server/down_16.png" )
        rarityDownButton.Paint = function( self2, w, h )
            if( not self2:IsDown() and self2:IsHovered() ) then
                alpha = math.Clamp( alpha+10, 0, 255 )
            else
                alpha = math.Clamp( alpha-10, 0, 255 )
            end
    
            surface.SetAlphaMultiplier( alpha/255 )
            draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, false, true, true )
            surface.SetAlphaMultiplier( 1 )
    
            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), 8 )

            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ) )
            surface.SetMaterial( downMat )
            local iconSize = 16
            surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
        end
        rarityDownButton.DoClick = function()
            if( v.Key <= 1 ) then return end

            local targetTable = BS_ConfigCopyTable.GENERAL.Rarities[v.Key-1]

            if( not targetTable ) then return end

            BS_ConfigCopyTable.GENERAL.Rarities[v.Key-1] = v
            BS_ConfigCopyTable.GENERAL.Rarities[v.Key] = targetTable

            self:Refresh()
            BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
        end

        local rarityPanel = vgui.Create( "DPanel", rarityBack )
        rarityPanel:Dock( FILL )
        rarityPanel.Paint = function( self2, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
    
            draw.SimpleText( v[1], "BRICKS_SERVER_Font30", 10+15, 10, BRICKS_SERVER.Func.GetRarityColor( v ), 0, 0 )
            draw.SimpleText( BRICKS_SERVER.DEVCONFIG.RarityTypes[v[2]].Title, "BRICKS_SERVER_Font21", 10+15, 32, BRICKS_SERVER.Func.GetTheme( 6, 125 ), 0, 0 )
        end

        surface.SetFont( "BRICKS_SERVER_Font30" )
        local nameX, nameY = surface.GetTextSize( v[1] )

        local rarityEditNameButton = vgui.Create( "DButton", rarityPanel )
        rarityEditNameButton:SetText( "" )
        rarityEditNameButton:SetSize( 16, 16 )
        rarityEditNameButton:SetPos( 10+15+nameX+5, 10+(nameY/2)-6 )
        local alpha = 20
        local editMat = Material( "materials/bricks_server/edit_16.png" )
        rarityEditNameButton.Paint = function( self2, w, h )
            if( not self2:IsDown() and self2:IsHovered() ) then
                alpha = math.Clamp( alpha+10, 20, 255 )
            else
                alpha = math.Clamp( alpha-10, 20, 255 )
            end
    
            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, alpha ) )
            surface.SetMaterial( editMat )
            local iconSize = 16
            surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
        end
        rarityEditNameButton.DoClick = function()
            BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), "What should the new rarity name be?", v[1], function( text ) 
                if( text == v[1] ) then return end

                BS_ConfigCopyTable.GENERAL.Rarities[v.Key][1] = text
                self:Refresh()
                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
        end
    
        local rarityBox = vgui.Create( "bricks_server_raritybox", rarityPanel )
        rarityBox:SetSize( 10, rarityBack:GetTall() )
        rarityBox:SetPos( 0, 0 )
        rarityBox:SetRarityName( v[1], 1 )
        rarityBox:SetCornerRadius( 8 )
        rarityBox:SetRoundedBoxDimensions( false, false, 20, false )

        surface.SetFont( "BRICKS_SERVER_Font20" )
        local typeX, typeY = surface.GetTextSize( "Edit Type" )

        local editTypeButton = vgui.Create( "DButton", rarityPanel )
        editTypeButton:SetText( "" )
        editTypeButton:SetSize( typeX+25, 35 )
        editTypeButton:SetPos( rarityBack:GetWide()-rarityNum:GetWide()-10-10-40-editTypeButton:GetWide()-5, rarityBack:GetTall()-10-editTypeButton:GetTall() )
        local alpha = 0
        editTypeButton.Paint = function( self2, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

            if( not self2:IsDown() and self2:IsHovered() ) then
                alpha = math.Clamp( alpha+10, 0, 255 )
            else
                alpha = math.Clamp( alpha-10, 0, 255 )
            end
    
            surface.SetAlphaMultiplier( alpha/255 )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
            surface.SetAlphaMultiplier( 1 )
    
            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 0 ), 8 )

            draw.SimpleText( "Edit Type", "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        editTypeButton.DoClick = function()
			local options = {}
			for k, v in pairs( BRICKS_SERVER.DEVCONFIG.RarityTypes ) do
				options[k] = v.Title
            end
            
			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), "What should the rarity color type be?", v[2], options, function( value, data ) 
				if( BRICKS_SERVER.DEVCONFIG.RarityTypes[data] ) then
                    if( data == v[2] ) then return end

                    local oldColors = BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3]
                    if( data == "Rainbow" ) then
                        BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3] = nil
                    elseif( data == "SolidColor" ) then
                        BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3] = (oldColors and (((istable( oldColors ) and not oldColors.r) and oldColors[1]) or oldColors)) or Color( 125, 125, 125 )
                    else
                        BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3] = ((istable( oldColors ) and not oldColors.r) and oldColors) or { oldColors, oldColors }
                    end

                    BS_ConfigCopyTable.GENERAL.Rarities[v.Key][2] = data
                    self:Refresh()
                    BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
        end

        local deleteButton = vgui.Create( "DButton", rarityPanel )
        deleteButton:SetText( "" )
        deleteButton:SetSize( 40, 40 )
        deleteButton:SetPos( rarityBack:GetWide()-rarityNum:GetWide()-10-10-deleteButton:GetWide(), rarityBack:GetTall()-10-deleteButton:GetTall() )
        local alpha = 0
        local deleteMat = Material( "materials/bricks_server/delete.png" )
        deleteButton.Paint = function( self2, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

            if( not self2:IsDown() and self2:IsHovered() ) then
                alpha = math.Clamp( alpha+10, 0, 255 )
            else
                alpha = math.Clamp( alpha-10, 0, 255 )
            end
    
            surface.SetAlphaMultiplier( alpha/255 )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
            surface.SetAlphaMultiplier( 1 )
    
            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 4 ), 8 )

            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ) )
            surface.SetMaterial( deleteMat )
            local iconSize = 24
            surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
        end
        deleteButton.DoClick = function()
            BRICKS_SERVER.Func.CreatePopoutQuery( "Are you sure you want to remove this rarity?", self, self.panelWide, self.panelTall, "Confirm", "Cancel", function()
                table.remove( BS_ConfigCopyTable.GENERAL.Rarities, v.Key )
                self:Refresh()
                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )

                BRICKS_SERVER.Func.CreateTopNotification( "Rarity successfully removed!", 3, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
            end )
        end

        if( v[2] == "Gradient" or v[2] == "Fade" or v[2] == "SolidColor" ) then
            local colorsBack = vgui.Create( "DPanel", rarityPanel )
            colorsBack:SetSize( 0, 30 )
            colorsBack:SetPos( 10+10, rarityBack:GetTall()-10-colorsBack:GetTall() )
            colorsBack.Paint = function( self2, w, h ) end
            colorsBack.AddColor = function( color, doClick )
                colorsBack:SetWide( colorsBack:GetWide()+colorsBack:GetTall()+((colorsBack:GetWide() > 0 and 5) or 0) )

                local colorButton = vgui.Create( "DButton", colorsBack )
                colorButton:SetText( "" )
                colorButton:Dock( LEFT )
                colorButton:DockMargin( 0, 0, 5, 0 )
                colorButton:SetWide( colorsBack:GetTall() )
                local alpha = 0
                local x, y, w, h = 0, 0, colorButton:GetWide(), colorButton:GetWide()
                colorButton.Paint = function( self2, w, h )
                    local toScreenX, toScreenY = self2:LocalToScreen( 0, 0 )
                    if( x != toScreenX or y != toScreenY ) then
                        x, y = toScreenX, toScreenY
                    end

                    draw.RoundedBox( 8, 0, 0, w, h, color )
        
                    if( not self2:IsDown() and self2:IsHovered() ) then
                        alpha = math.Clamp( alpha+10, 0, 125 )
                    else
                        alpha = math.Clamp( alpha-10, 0, 125 )
                    end
            
                    surface.SetAlphaMultiplier( alpha/255 )
                    draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
                    surface.SetAlphaMultiplier( 1 )
                end
                colorButton.DoClick = function()
                    doClick( colorButton, x+w-5, y+(h/2) )
                end
            end

            if( v[2] == "Gradient" or v[2] == "Fade" ) then
                for key, val in pairs( v[3] ) do
                    colorsBack.AddColor( val, function( colorButton, x, y )
                        colorButton.Menu = vgui.Create( "bricks_server_popupdmenu" )
                        colorButton.Menu:AddOption( "Edit Color", function() 
                            BRICKS_SERVER.Func.ColorRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newColorQuery" ), val, function( color ) 
                                BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3][key] = color
                                self:Refresh()
                                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
                        end )
                        if( #v[3] > 2 ) then
                            colorButton.Menu:AddOption( "Remove", function() 
                                if( #v[3] <= 2 ) then return end

                                table.remove( BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3], key )
                                self:Refresh()
                                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                            end )
                        end
                        colorButton.Menu:Open( colorButton, x, y-(colorButton.Menu:GetTall()/2) )
                    end )
                end

                colorsBack:SetWide( colorsBack:GetWide()+colorsBack:GetTall()+((colorsBack:GetWide() > 0 and 5) or 0) )

                local colorAddButton = vgui.Create( "DButton", colorsBack )
                colorAddButton:SetText( "" )
                colorAddButton:Dock( LEFT )
                colorAddButton:DockMargin( 0, 0, 5, 0 )
                colorAddButton:SetWide( colorsBack:GetTall() )
                local alpha = 0
                local addMat = Material( "materials/bricks_server/add_16_thin.png" )
                colorAddButton.Paint = function( self2, w, h )
                    draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
        
                    if( not self2:IsDown() and self2:IsHovered() ) then
                        alpha = math.Clamp( alpha+10, 0, 255 )
                    else
                        alpha = math.Clamp( alpha-10, 0, 255 )
                    end
            
                    surface.SetAlphaMultiplier( alpha/255 )
                    draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
                    surface.SetAlphaMultiplier( 1 )
            
                    BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 0 ), 8 )
        
                    surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ) )
                    surface.SetMaterial( addMat )
                    local iconSize = 16
                    surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
                end
                colorAddButton.DoClick = function()
                    BRICKS_SERVER.Func.ColorRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newColorQuery" ), Color( 125, 125, 125 ), function( color ) 
                        table.insert( BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3], color )
                        self:Refresh()
                        BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
                end
            else
                colorsBack.AddColor( v[3], function()
                    BRICKS_SERVER.Func.ColorRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newColorQuery" ), v[3], function( color ) 
                        BS_ConfigCopyTable.GENERAL.Rarities[v.Key][3] = color
                        self:Refresh()
                        BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
                end )
            end
        end
    end
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_rarities", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_themes.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel()
    function self.RefreshPanel()
        self:Clear()

        for k, v in pairs( BRICKS_SERVER.BASECONFIG.THEME ) do
            local themeBack = vgui.Create( "DPanel", self )
            themeBack:Dock( TOP )
            themeBack:DockMargin( 0, 0, 0, 5 )
            themeBack:SetTall( 100 )
            local displayColor = BRICKS_SERVER.Func.GetTheme( k ) or Color( 155, 155, 155 )
            themeBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, Color( 0, 0, 0 ) )
                draw.RoundedBox( 5, 2, 2, w-4, h-4, displayColor )

                if( k != 6 ) then
                    draw.SimpleText( BRICKS_SERVER.Func.L( "themeColorX", k ), "BRICKS_SERVER_Font33", 15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                else
                    local textCol = BRICKS_SERVER.Func.GetTheme( 6 )
                    draw.SimpleText( BRICKS_SERVER.Func.L( "themeTextColor" ), "BRICKS_SERVER_Font33", 15, 5, Color( math.abs( textCol.r-255 ), math.abs( textCol.g-255 ), math.abs( textCol.b-255 ) ), 0, 0 )
                end
            end

            local themeMixer = vgui.Create( "DColorMixer", themeBack )
            themeMixer:Dock( RIGHT )
            themeMixer:DockMargin( 5, 5, 5, 5 )
            themeMixer:SetWide( 250 )
            themeMixer:SetPalette( false )
            themeMixer:SetAlphaBar( false) 
            themeMixer:SetWangs( true )
            themeMixer:SetColor( BRICKS_SERVER.Func.GetTheme( k ) )
            themeMixer.ValueChanged = function()
                displayColor = themeMixer:GetColor() or Color( 155, 155, 155 )
                BS_ConfigCopyTable.THEME[k] = themeMixer:GetColor() or Color( 155, 155, 155 )
                BRICKS_SERVER.Func.ConfigChange( "THEME" )
            end
        end

        local accentBack = vgui.Create( "DPanel", self )
        accentBack:Dock( TOP )
        accentBack:DockMargin( 0, 0, 0, 5 )
        accentBack:SetTall( 100 )
        accentBack:DockPadding( 0, 0, 30, 0 )
        accentBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
            draw.RoundedBox( 5, 5, 45, w-10, h-45-5, BRICKS_SERVER.Func.GetTheme( 2 ) )

            draw.SimpleText( BRICKS_SERVER.Func.L( "presetAccents" ), "BRICKS_SERVER_Font33", 15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
        end

        local first = true
        for k, v in pairs( BRICKS_SERVER.DEVCONFIG.AccentThemes ) do
            local accentButton = vgui.Create( "DButton", accentBack )
            accentButton:Dock( LEFT )
            accentButton:SetText( "" )
            if( first ) then
                accentButton:DockMargin( 10, 50, 0, 10 )
                first = false
            else
                accentButton:DockMargin( 5, 50, 0, 10 )
            end
            accentButton:SetWide( 40 )
            local changeAlpha = 0
            accentButton.Paint = function( self2, w, h )
                if( self2:IsHovered() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 100 )
                else
                    changeAlpha = math.Clamp( changeAlpha-10, 0, 100 )
                end
                
                draw.RoundedBox( 5, 0, 0, w, h, v[1] )
        
                surface.SetAlphaMultiplier( changeAlpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                surface.SetAlphaMultiplier( 1 )
            end
            accentButton.DoClick = function()
                BS_ConfigCopyTable.THEME[4] = v[1]
                BS_ConfigCopyTable.THEME[5] = v[2]
                BRICKS_SERVER.Func.ConfigChange( "THEME" )
                self.RefreshPanel()
            end
        end

        local backgroundBack = vgui.Create( "DPanel", self )
        backgroundBack:Dock( TOP )
        backgroundBack:DockMargin( 0, 0, 0, 5 )
        backgroundBack:SetTall( 100 )
        backgroundBack:DockPadding( 0, 0, 30, 0 )
        backgroundBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
            draw.RoundedBox( 5, 5, 45, w-10, h-45-5, BRICKS_SERVER.Func.GetTheme( 2 ) )

            draw.SimpleText( BRICKS_SERVER.Func.L( "presetBackgrounds" ), "BRICKS_SERVER_Font33", 15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
        end

        local first = true
        for k, v in pairs( BRICKS_SERVER.DEVCONFIG.BackgroundThemes ) do
            local backgroundButton = vgui.Create( "DButton", backgroundBack )
            backgroundButton:Dock( LEFT )
            backgroundButton:SetText( "" )
            if( first ) then
                backgroundButton:DockMargin( 10, 50, 0, 10 )
                first = false
            else
                backgroundButton:DockMargin( 5, 50, 0, 10 )
            end
            backgroundButton:SetWide( 40 )
            local changeAlpha = 0
            backgroundButton.Paint = function( self2, w, h )
                if( self2:IsHovered() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 100 )
                else
                    changeAlpha = math.Clamp( changeAlpha-10, 0, 100 )
                end
                
                draw.RoundedBox( 5, 0, 0, w, h, v[1] )
        
                surface.SetAlphaMultiplier( changeAlpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                surface.SetAlphaMultiplier( 1 )
            end
            backgroundButton.DoClick = function()
                BS_ConfigCopyTable.THEME[0] = v[1]
                BS_ConfigCopyTable.THEME[1] = v[2]
                BS_ConfigCopyTable.THEME[2] = v[3]
                BS_ConfigCopyTable.THEME[3] = v[4]
                BS_ConfigCopyTable.THEME[6] = v[6]
                BRICKS_SERVER.Func.ConfigChange( "THEME" )
                self.RefreshPanel()
            end
        end

        local themeReset = vgui.Create( "DButton", self )
        themeReset:Dock( TOP )
        themeReset:SetText( "" )
        themeReset:DockMargin( 0, 0, 0, 5 )
        themeReset:SetTall( 40 )
        local changeAlpha = 0
        themeReset.Paint = function( self2, w, h )
            if( self2:IsDown() ) then
                changeAlpha = math.Clamp( changeAlpha+10, 0, 125 )
            elseif( self2:IsHovered() ) then
                changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
            else
                changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
            end
            
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
    
            surface.SetAlphaMultiplier( changeAlpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            surface.SetAlphaMultiplier( 1 )
    
            draw.SimpleText( BRICKS_SERVER.Func.L( "resetToBaseThemes" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        themeReset.DoClick = function()
            BS_ConfigCopyTable.THEME = table.Copy( BRICKS_SERVER.BASECONFIG.THEME )
            BRICKS_SERVER.Func.ConfigChange( "THEME" )
            self.RefreshPanel()
        end

        local themeResetPrevious = vgui.Create( "DButton", self )
        themeResetPrevious:Dock( TOP )
        themeResetPrevious:SetText( "" )
        themeResetPrevious:DockMargin( 0, 0, 0, 5 )
        themeResetPrevious:SetTall( 40 )
        local changeAlpha = 0
        themeResetPrevious.Paint = function( self2, w, h )
            if( self2:IsDown() ) then
                changeAlpha = math.Clamp( changeAlpha+10, 0, 125 )
            elseif( self2:IsHovered() ) then
                changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
            else
                changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
            end
            
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
    
            surface.SetAlphaMultiplier( changeAlpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            surface.SetAlphaMultiplier( 1 )
    
            draw.SimpleText( BRICKS_SERVER.Func.L( "resetToCurrentThemes" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        themeResetPrevious.DoClick = function()
            BS_ConfigCopyTable.THEME = table.Copy( BRICKS_SERVER.CONFIG.THEME )
            BRICKS_SERVER.Func.ConfigChange( "THEME" )
            self.RefreshPanel()
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_themes", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dcategorycollapse.lua",[=[

local PANEL = {

	Init = function( self )

		self:SetContentAlignment( 4 )
		self:SetTextInset( 5, 0 )
		self:SetFont( "DermaDefaultBold" )

	end,

	DoClick = function( self )

		self:GetParent():Toggle()

	end,

	UpdateColours = function( self, skin )

		if ( !self:GetParent():GetExpanded() ) then
			self:SetExpensiveShadow( 0, Color( 0, 0, 0, 200 ) )
			return self:SetTextStyleColor( skin.Colours.Category.Header_Closed )
		end

		self:SetExpensiveShadow( 1, Color( 0, 0, 0, 100 ) )
		return self:SetTextStyleColor( skin.Colours.Category.Header )

	end,

	Paint = function( self )

		-- Do nothing!

	end,

	GenerateExample = function()

		-- Do nothing!

	end

}

derma.DefineControl( "bricks_server_dcategoryheader", "Category Header", PANEL, "DButton" )

local PANEL = {}

AccessorFunc( PANEL, "m_bSizeExpanded",		"Expanded", FORCE_BOOL )
AccessorFunc( PANEL, "m_iContentHeight",	"StartHeight" )
AccessorFunc( PANEL, "m_fAnimTime",			"AnimTime" )
AccessorFunc( PANEL, "m_bDrawBackground",	"PaintBackground", FORCE_BOOL )
AccessorFunc( PANEL, "m_bDrawBackground",	"DrawBackground", FORCE_BOOL ) -- deprecated
AccessorFunc( PANEL, "m_iPadding",			"Padding" )
AccessorFunc( PANEL, "m_pList",				"List" )

function PANEL:Init()

	self.Header = vgui.Create( "bricks_server_dcategoryheader", self )
	self.Header:Dock( TOP )
	self.Header:SetSize( 20, 40 )

	self:SetSize( 16, 16 )
	self:SetExpanded( true )
	self:SetMouseInputEnabled( true )

	self:SetAnimTime( 0.2 )
	self.animSlide = Derma_Anim( "Anim", self, self.AnimSlide )

	self:SetPaintBackground( true )
	self:DockMargin( 0, 0, 0, 5 )
	self:DockPadding( 0, 0, 0, 0 )

end

function PANEL:Add( strName )

	local button = vgui.Create( "DButton", self )
	button.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "CategoryButton", panel, w, h ) end
	button.UpdateColours = function( button, skin )

		if ( button.AltLine ) then

			if ( button.Depressed || button.m_bSelected ) then	return button:SetTextStyleColor( skin.Colours.Category.LineAlt.Text_Selected ) end
			if ( button.Hovered ) then							return button:SetTextStyleColor( skin.Colours.Category.LineAlt.Text_Hover ) end
			return button:SetTextStyleColor( skin.Colours.Category.LineAlt.Text )

		end

		if ( button.Depressed || button.m_bSelected ) then	return button:SetTextStyleColor( skin.Colours.Category.Line.Text_Selected ) end
		if ( button.Hovered ) then							return button:SetTextStyleColor( skin.Colours.Category.Line.Text_Hover ) end
		return button:SetTextStyleColor( skin.Colours.Category.Line.Text )

	end

	button:SetHeight( 40 )
	button:SetTextInset( 4, 0 )

	button:SetContentAlignment( 4 )
	button.DoClickInternal = function()

		if ( self:GetList() ) then
			self:GetList():UnselectAll()
		else
			self:UnselectAll()
		end

		button:SetSelected( true )

	end

	button:Dock( TOP )
	button:SetText( strName )

	self:InvalidateLayout( true )
	self:UpdateAltLines()

	return button

end

function PANEL:UnselectAll()

	local children = self:GetChildren()
	for k, v in pairs( children ) do

		if ( v.SetSelected ) then
			v:SetSelected( false )
		end

	end

end

function PANEL:UpdateAltLines()

	local children = self:GetChildren()
	for k, v in pairs( children ) do
		v.AltLine = k % 2 != 1
	end

end

function PANEL:Think()

	self.animSlide:Run()

end

function PANEL:SetLabel( strLabel )

	self.Header:SetText( strLabel )

end

function PANEL:Paint( w, h )
	draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
	draw.RoundedBox( 5, 0, 0, w, 40, BRICKS_SERVER.Func.GetTheme( 3 ) )

	BRICKS_SERVER.Func.DrawPartialRoundedBox( 5, 0, 0, 3, 40, (self.backColor or BRICKS_SERVER.Func.GetTheme( 4 )), 10, 40 )

	draw.SimpleText( (self.headerText or BRICKS_SERVER.Func.L( "nil" )), "BRICKS_SERVER_Font20", 15, 40/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
end

function PANEL:AddButton( material, func )
	local button = vgui.Create( "DButton", self.Header )
	button:Dock( RIGHT )
	button:DockMargin( 2, 2, 2, 2 )
	button:SetWide( 36 )
	button:SetText( "" )
	local changeAlpha = 0
	local x, y = 0, 0
	button.Paint = function( self2, w, h )
		local toScreenX, toScreenY = self2:LocalToScreen( 0, 0 )
		if( x != toScreenX or y != toScreenY ) then
			x, y = toScreenX, toScreenY
		end

		if( self2:IsDown() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 125 )
		elseif( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
		surface.SetAlphaMultiplier( 1 )

		surface.SetMaterial( material )
		local size = 24
		surface.SetDrawColor( 0, 0, 0, 255 )
		surface.DrawTexturedRect( (h-size)/2-1, (h-size)/2+1, size, size )

		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawTexturedRect( (h-size)/2, (h-size)/2, size, size )
	end
	button.DoClick = function()
		func( x, y, button:GetWide(), button:GetWide() )
	end
end

function PANEL:SetContents( pContents )

	self.Contents = pContents
	self.Contents:SetParent( self )
	self.Contents:Dock( FILL )

	if ( !self:GetExpanded() ) then

		self.OldHeight = self:GetTall()

	elseif ( self:GetExpanded() && IsValid( self.Contents ) && self.Contents:GetTall() < 1 ) then

		self.Contents:SizeToChildren( false, true )
		self.OldHeight = self.Contents:GetTall()
		self:SetTall( self.OldHeight )

	end

	self:InvalidateLayout( true )

end

function PANEL:SetExpanded( expanded )

	self.m_bSizeExpanded = tobool( expanded )

	if ( !self:GetExpanded() ) then
		if ( !self.animSlide.Finished && self.OldHeight ) then return end
		self.OldHeight = self:GetTall()
	end

end

function PANEL:Toggle()

	self:SetExpanded( !self:GetExpanded() )

	self.animSlide:Start( self:GetAnimTime(), { From = self:GetTall() } )

	self:InvalidateLayout( true )
	self:GetParent():InvalidateLayout()
	self:GetParent():GetParent():InvalidateLayout()

	local open = "1"
	if ( !self:GetExpanded() ) then open = "0" end
	self:SetCookie( "Open", open )

	self:OnToggle( self:GetExpanded() )

end

function PANEL:OnToggle( expanded )

	-- Do nothing / For developers to overwrite

end

function PANEL:DoExpansion( b )

	if ( self:GetExpanded() == b ) then return end
	self:Toggle()

end

function PANEL:PerformLayout()

	if ( IsValid( self.Contents ) ) then

		if ( self:GetExpanded() ) then
			self.Contents:InvalidateLayout( true )
			self.Contents:SetVisible( true )
		else
			self.Contents:SetVisible( false )
		end

	end

	if ( self:GetExpanded() ) then

		if ( IsValid( self.Contents ) && #self.Contents:GetChildren() > 0 ) then self.Contents:SizeToChildren( false, true ) end
		self:SizeToChildren( false, true )

	else

		if ( IsValid( self.Contents ) && !self.OldHeight ) then self.OldHeight = self.Contents:GetTall() end
		self:SetTall( self.Header:GetTall() )

	end

	-- Make sure the color of header text is set
	self.Header:ApplySchemeSettings()

	self.animSlide:Run()
	self:UpdateAltLines()

end

function PANEL:OnMousePressed( mcode )

	if ( !self:GetParent().OnMousePressed ) then return end

	return self:GetParent():OnMousePressed( mcode )

end

function PANEL:AnimSlide( anim, delta, data )

	self:InvalidateLayout()
	self:InvalidateParent()

	if ( anim.Started ) then
		if ( !IsValid( self.Contents ) && ( self.OldHeight || 0 ) < self.Header:GetTall() ) then
			-- We are not using self.Contents and our designated height is less
			-- than the header size, something is clearly wrong, try to rectify
			self.OldHeight = 0
			for id, pnl in pairs( self:GetChildren() ) do
				self.OldHeight = self.OldHeight + pnl:GetTall()
			end
		end

		if ( self:GetExpanded() ) then
			data.To = math.max( self.OldHeight, self:GetTall() )
		else
			data.To = self:GetTall()
		end
	end

	if ( IsValid( self.Contents ) ) then self.Contents:SetVisible( true ) end

	self:SetTall( Lerp( delta, data.From, data.To ) )

end

function PANEL:LoadCookies()

	local Open = self:GetCookieNumber( "Open", 1 ) == 1

	self:SetExpanded( Open )
	self:InvalidateLayout( true )
	self:GetParent():InvalidateLayout()
	self:GetParent():GetParent():InvalidateLayout()

end

derma.DefineControl( "bricks_server_dcollapsiblecategory", "Collapsable Category Panel", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dcategorylist.lua",[=[

local PANEL = {}

function PANEL:Init()

	self.pnlCanvas:DockPadding( 0, 0, 0, 0 )

end

function PANEL:AddItem( item )

	item:Dock( TOP )
	DScrollPanel.AddItem( self, item )
	self:InvalidateLayout()

end

function PANEL:Add( name, backColor, fillBackColor )

	local Category = vgui.Create( "bricks_server_dcollapsiblecategory", self )
	Category:SetLabel( "" )
	Category:SetList( self )
	Category.backColor = backColor
	Category.headerText = name
	Category.fillBackColor = fillBackColor

	self:AddItem( Category )

	return Category

end

function PANEL:Paint( w, h )

end

function PANEL:UnselectAll()

	for k, v in pairs( self:GetChildren() ) do

		if ( v.UnselectAll ) then
			v:UnselectAll()
		end

	end

end

derma.DefineControl( "bricks_server_dcategorylist", "", PANEL, "bricks_server_scrollpanel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dcheckbox.lua",[=[
local PANEL = {}

function PANEL:Init()
	self:SetSize( 45, 50 )

	self.toggle = vgui.Create( "DButton", self )
	self.toggle:Dock( LEFT )
	self.toggle:SetWide( 45 )
	self.toggle:SetText( "" )
	self.toggle.xPos = 0
	self.toggle.Paint = function( self2, w, h )
		local backH = 16
		local circleRadius = math.min( h/2, (backH/2)*1.35 )
		self2.minXPos, self2.maxXPos = circleRadius, w-circleRadius

		draw.RoundedBox( backH/2, 0, (h/2)-(backH/2), w, backH, (self.backgroundCol or BRICKS_SERVER.Func.GetTheme( 3 )) )
		
		if( self.toggled ) then
			self2.xPos = math.Clamp( self2.xPos+3, self2.minXPos, self2.maxXPos )
		else
			self2.xPos = math.Clamp( self2.xPos-3, self2.minXPos, self2.maxXPos )
		end

		BRICKS_SERVER.Func.DrawCircle( self2.xPos, h/2, circleRadius, (self.toggled and BRICKS_SERVER.DEVCONFIG.BaseThemes.Green) or BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
	end
	self.toggle.DoClick = function()
		self.toggled = not self.toggled

		if( self.OnChange ) then
			self.OnChange( self.toggled )
		end
	end
end

function PANEL:SetValue( value )
	if( value ) then
		self.toggle.xPos = self.toggle.maxXPos or 0
		self.toggled = true
	else
		self.toggle.xPos = self.toggle.minXPos or 0
		self.toggled = false
	end
end

function PANEL:SetDisabled( value )
	self.toggle:SetDisabled( value )
end

function PANEL:SetTitle( title )
	self.title = title

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local titleX, titleY = surface.GetTextSize( self.title or BRICKS_SERVER.Func.L( "toggle" ) )

	if( title != "" ) then
		self:SetWide( 45+5+titleX )
	else
		self:SetWide( 45 )
	end
end

function PANEL:Paint( w, h )
	draw.SimpleText( (self.title or BRICKS_SERVER.Func.L( "toggle" )), "BRICKS_SERVER_Font20", self.toggle:GetWide()+5, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
end
 
vgui.Register( "bricks_server_dcheckbox", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dframe.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:MakePopup()
    self:SetTitle( "" )
    self:SetDraggable( false )
    self:ShowCloseButton( false )
    self.headerHeight = 40
    self:DockPadding( 0, self.headerHeight, 0, 0 )

    self.removeOnClose = true
    self:CreateCloseButton()
end

function PANEL:CloseFrame()
    if( self.onCloseFunc ) then
        self.onCloseFunc()
    end

    if( self.removeOnClose or BRS_REMOVEONCLOSE ) then
        self:Remove()
    else
        self:SetVisible( false )
    end
end

function PANEL:CreateCloseButton()
    local size = 24

    if( IsValid( self.closeButton ) ) then
        self.closeButton:SetSize( size, size )
        self.closeButton:SetPos( self:GetWide()-size-((self.headerHeight-size)/2), (self.headerHeight/2)-(size/2) )
        return
    end

    self.closeButton = vgui.Create( "DButton", self )
	self.closeButton:SetSize( size, size )
	self.closeButton:SetPos( self:GetWide()-size-((self.headerHeight-size)/2), (self.headerHeight/2)-(size/2) )
	self.closeButton:SetText( "" )
    local CloseMat = Material( "materials/bricks_server/close.png" )
    local textColor = BRICKS_SERVER.Func.GetTheme( 6 )
	self.closeButton.Paint = function( self2, w, h )
		if( self2:IsHovered() and !self2:IsDown() ) then
			surface.SetDrawColor( textColor.r*0.6, textColor.g*0.6, textColor.b*0.6 )
		elseif( self2:IsDown() || self2.m_bSelected ) then
			surface.SetDrawColor( textColor.r*0.8, textColor.g*0.8, textColor.b*0.8 )
		else
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
		end

		surface.SetMaterial( CloseMat )
		surface.DrawTexturedRect( 0, 0, w, h )
	end
    self.closeButton.DoClick = function()
        self:CloseFrame()
    end
end

function PANEL:OnSizeChanged( newW, newH )
    self:CreateCloseButton()

    if( self.centerOnSizeChanged ) then
        self:Center()
    end
end

function PANEL:SetHeader( header )
    self.header = header
end

local rounded = 5
function PANEL:Paint( w, h )
    BRICKS_SERVER.BSHADOWS.BeginShadow()
    local x, y = self:LocalToScreen( 0, 0 )
    draw.RoundedBox( rounded, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )			
    BRICKS_SERVER.BSHADOWS.EndShadow( 1, 2, 2, 255, 0, 0, false )

    draw.RoundedBoxEx( rounded, 0, 0, w, self.headerHeight, BRICKS_SERVER.Func.GetTheme( 0 ), true, true, false, false )

    draw.SimpleText( (self.header or BRICKS_SERVER.Func.L( "menu" )), "BRICKS_SERVER_Font30", 10, (self.headerHeight or 40)/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
end

vgui.Register( "bricks_server_dframe", PANEL, "DFrame" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dframepanel.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.headerHeight = 40
    self:DockPadding( 0, self.headerHeight, 0, 0 )

    self.removeOnClose = true
    self:CreateCloseButton()
end

function PANEL:CreateCloseButton()
    if( self.dontShowClose ) then return end

    local size = 24

    if( IsValid( self.closeButton ) ) then
        self.closeButton:SetSize( size, size )
        self.closeButton:SetPos( self:GetWide()-size-((self.headerHeight-size)/2), (self.headerHeight/2)-(size/2) )
        return
    end

    self.closeButton = vgui.Create( "DButton", self )
	self.closeButton:SetSize( size, size )
	self.closeButton:SetPos( self:GetWide()-size-((self.headerHeight-size)/2), (self.headerHeight/2)-(size/2) )
	self.closeButton:SetText( "" )
    local CloseMat = Material( "materials/bricks_server/close.png" )
    local textColor = BRICKS_SERVER.Func.GetTheme( 6 )
	self.closeButton.Paint = function( self2, w, h )
		if( self2:IsHovered() and !self2:IsDown() ) then
			surface.SetDrawColor( textColor.r*0.6, textColor.g*0.6, textColor.b*0.6 )
		elseif( self2:IsDown() || self2.m_bSelected ) then
			surface.SetDrawColor( textColor.r*0.8, textColor.g*0.8, textColor.b*0.8 )
		else
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
		end

		surface.SetMaterial( CloseMat )
		surface.DrawTexturedRect( 0, 0, w, h )
	end
    self.closeButton.DoClick = function()
        if( self.onCloseFunc ) then
            self.onCloseFunc()
        end

        if( self.removeOnClose or BRS_REMOVEONCLOSE ) then
            self:Remove()
        else
            self:SetVisible( false )
        end
    end
end

function PANEL:OnSizeChanged( newW, newH )
    self:CreateCloseButton()
end

function PANEL:SetHeader( header )
    self.header = header
end

function PANEL:DisableClose()
    self.dontShowClose = true

    if( IsValid( self.closeButton ) ) then
        self.closeButton:Remove()
    end
end

local rounded = 5
function PANEL:Paint( w, h )
    BRICKS_SERVER.BSHADOWS.BeginShadow()
    local x, y = self:LocalToScreen( 0, 0 )
    draw.RoundedBox( rounded, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )			
    BRICKS_SERVER.BSHADOWS.EndShadow( 1, 2, 2, 255, 0, 0, false )

    draw.RoundedBoxEx( rounded, 0, 0, w, self.headerHeight, BRICKS_SERVER.Func.GetTheme( 0 ), true, true, false, false )

    draw.SimpleText( (self.header or BRICKS_SERVER.Func.L( "menu" )), "BRICKS_SERVER_Font30", 10, (self.headerHeight or 40)/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
end

vgui.Register( "bricks_server_dframepanel", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dmenu.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "m_bBorder",			"DrawBorder" )
AccessorFunc( PANEL, "m_bDeleteSelf",		"DeleteSelf" )
AccessorFunc( PANEL, "m_iMinimumWidth",		"MinimumWidth" )
AccessorFunc( PANEL, "m_bDrawColumn",		"DrawColumn" )
AccessorFunc( PANEL, "m_iMaxHeight",		"MaxHeight" )

AccessorFunc( PANEL, "m_pOpenSubMenu",		"OpenSubMenu" )

function PANEL:Init()

	self:SetIsMenu( true )
	self:SetDrawBorder( true )
	self:SetPaintBackground( true )
	self:SetMinimumWidth( 150 )
	self:SetDrawOnTop( true )
	self:SetMaxHeight( ScrH() * 0.9 )
	self:SetDeleteSelf( true )

	self:SetPadding( 0 )

	-- Automatically remove this panel when menus are to be closed
	RegisterDermaMenuForClose( self )

end

function PANEL:AddPanel( pnl )

	self:AddItem( pnl )
	pnl.ParentMenu = self

end

function PANEL:AddOption( strText, funcFunction, extraData )
	self.optionCount = (self.optionCount or 0)+1

	local pnl = vgui.Create( "bricks_server_dmenuoption", self )
	pnl:SetMenu( self )
	pnl:SetText( "" )
	pnl.label = strText
	pnl.position = self.optionCount
	pnl.parentPanel = self
	if ( funcFunction ) then 
		pnl.DoClick = function()
			funcFunction( extraData )
		end
	end

	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddCVar( strText, convar, on, off, funcFunction )

	local pnl = vgui.Create( "bricks_server_dmenuoptioncvar", self )
	pnl:SetMenu( self )
	pnl:SetText( strText )
	if ( funcFunction ) then pnl.DoClick = funcFunction end

	pnl:SetConVar( convar )
	pnl:SetValueOn( on )
	pnl:SetValueOff( off )

	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddSpacer( strText, funcFunction )

	local pnl = vgui.Create( "DPanel", self )
	pnl.Paint = function( p, w, h )
		derma.SkinHook( "Paint", "MenuSpacer", p, w, h )
	end

	pnl:SetTall( 1 )
	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddSubMenu( strText, funcFunction )

	local pnl = vgui.Create( "bricks_server_dmenuoption", self )
	local SubMenu = pnl:AddSubMenu( strText, funcFunction )

	pnl:SetText( strText )
	if ( funcFunction ) then pnl.DoClick = funcFunction end

	self:AddPanel( pnl )

	return SubMenu, pnl

end

function PANEL:Hide()

	local openmenu = self:GetOpenSubMenu()
	if ( openmenu ) then
		openmenu:Hide()
	end

	self:SetVisible( false )
	self:SetOpenSubMenu( nil )

end

function PANEL:OpenSubMenu( item, menu )

	-- Do we already have a menu open?
	local openmenu = self:GetOpenSubMenu()
	if ( IsValid( openmenu ) && openmenu:IsVisible() ) then

		-- Don't open it again!
		if ( menu && openmenu == menu ) then return end

		-- Close it!
		self:CloseSubMenu( openmenu )

	end

	if ( !IsValid( menu ) ) then return end

	local x, y = item:LocalToScreen( self:GetWide(), 0 )
	menu:Open( x - 3, y, false, item )

	self:SetOpenSubMenu( menu )

end

function PANEL:CloseSubMenu( menu )

	menu:Hide()
	self:SetOpenSubMenu( nil )

end

function PANEL:Paint( w, h )

	if ( !self:GetPaintBackground() ) then return end

	if( not self.dontRoundTop and not self.dontRoundBottom ) then
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
	else
		draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ), (not self.dontRoundTop), (not self.dontRoundTop), (not self.dontRoundBottom), (not self.dontRoundBottom) )
	end
	return true

end

function PANEL:ChildCount()
	return #self:GetCanvas():GetChildren()
end

function PANEL:GetChild( num )
	return self:GetCanvas():GetChildren()[ num ]
end

function PANEL:PerformLayout()

	local w = self:GetMinimumWidth()

	-- Find the widest one
	for k, pnl in pairs( self:GetCanvas():GetChildren() ) do

		pnl:PerformLayout()
		w = math.max( w, pnl:GetWide() )

	end

	self:SetWide( w )

	local y = 0 -- for padding

	for k, pnl in pairs( self:GetCanvas():GetChildren() ) do

		pnl:SetWide( w )
		pnl:SetPos( 0, y )
		pnl:InvalidateLayout( true )

		y = y + pnl:GetTall()

	end

	y = math.min( y, self:GetMaxHeight() )

	self:SetTall( y )

	derma.SkinHook( "Layout", "Menu", self )

	DScrollPanel.PerformLayout( self )

end

--[[---------------------------------------------------------
	Open - Opens the menu.
	x and y are optional, if they're not provided the menu
		will appear at the cursor.
-----------------------------------------------------------]]
function PANEL:Open( x, y, skipanimation, ownerpanel )
	if( IsValid( BRS_TOOLTIP ) ) then
		BRS_TOOLTIP:Remove()
	end

	RegisterDermaMenuForClose( self )

	local maunal = x && y

	x = x or gui.MouseX()
	y = y or gui.MouseY()

	local OwnerHeight = 0
	local OwnerWidth = 0

	if ( ownerpanel ) then
		OwnerWidth, OwnerHeight = ownerpanel:GetSize()
	end

	self:PerformLayout()

	local w = self:GetWide()
	local h = self:GetTall()

	self:SetSize( w, h )

	if ( y + h > ScrH() ) then y = ( ( maunal && ScrH() ) or ( y + OwnerHeight ) ) - h end
	if ( x + w > ScrW() ) then x = ( ( maunal && ScrW() ) or x ) - w end
	if ( y < 1 ) then y = 1 end
	if ( x < 1 ) then x = 1 end

	self:SetPos( x, y )

	-- Popup!
	self:MakePopup()

	-- Make sure it's visible!
	self:SetVisible( true )

	-- Keep the mouse active while the menu is visible.
	self:SetKeyboardInputEnabled( false )

end

--
-- Called by bricks_server_dmenuoption
--
function PANEL:OptionSelectedInternal( option )

	self:OptionSelected( option, option:GetText() )

end

function PANEL:OptionSelected( option, text )

	-- For override

end

function PANEL:ClearHighlights()

	for k, pnl in pairs( self:GetCanvas():GetChildren() ) do
		pnl.Highlight = nil
	end

end

function PANEL:HighlightItem( item )

	for k, pnl in pairs( self:GetCanvas():GetChildren() ) do
		if ( pnl == item ) then
			pnl.Highlight = true
		end
	end

end

derma.DefineControl( "bricks_server_dmenu", "A Menu", PANEL, "bricks_server_scrollpanel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dmenubar.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "m_bBackground",		"PaintBackground",	FORCE_BOOL )
AccessorFunc( PANEL, "m_bBackground",		"DrawBackground",	FORCE_BOOL ) -- deprecated
AccessorFunc( PANEL, "m_bIsMenuComponent",	"IsMenu",			FORCE_BOOL )

Derma_Hook( PANEL, "Paint", "Paint", "MenuBar" )

function PANEL:Init()

	self:Dock( TOP )
	self:SetTall( 24 )

	self.Menus = {}

end

function PANEL:GetOpenMenu()

	for k, v in pairs( self.Menus ) do
		if ( v:IsVisible() ) then return v end
	end

	return nil

end

function PANEL:AddOrGetMenu( label )

	if ( self.Menus[ label ] ) then return self.Menus[ label ] end
	return self:AddMenu( label )

end

function PANEL:AddMenu( label )

	local m = DermaMenu()
	m:SetDeleteSelf( false )
	m:SetDrawColumn( true )
	m:Hide()
	self.Menus[ label ] = m

	local b = self:Add( "DButton" )
	b:SetText( label )
	b:Dock( LEFT )
	b:DockMargin( 5, 0, 0, 0 )
	b:SetIsMenu( true )
	b:SetPaintBackground( false )
	b:SizeToContentsX( 16 )
	b.DoClick = function()

		if ( m:IsVisible() ) then
			m:Hide()
			return
		end

		local x, y = b:LocalToScreen( 0, 0 )
		m:Open( x, y + b:GetTall(), false, b )

	end

	b.OnCursorEntered = function()
		local opened = self:GetOpenMenu()
		if ( !IsValid( opened ) || opened == m ) then return end
		opened:Hide()
		b:DoClick()
	end

	return m

end

function PANEL:OnRemove()

	for id, pnl in pairs( self.Menus ) do
		pnl:Remove()
	end

end

derma.DefineControl( "bricks_server_dmenubar", "", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dmenuoption.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "m_pMenu", "Menu" )
AccessorFunc( PANEL, "m_bChecked", "Checked" )
AccessorFunc( PANEL, "m_bCheckable", "IsCheckable" )

function PANEL:Init()

	self:SetContentAlignment( 4 )
	self:SetChecked( false )

end

function PANEL:SetSubMenu( menu )

	self.SubMenu = menu

	if ( !IsValid( self.SubMenuArrow ) ) then

		self.SubMenuArrow = vgui.Create( "DPanel", self )
		self.SubMenuArrow.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "MenuRightArrow", panel, w, h ) end

	end

end

function PANEL:AddSubMenu()

	local SubMenu = DermaMenu( self )
	SubMenu:SetVisible( false )
	SubMenu:SetParent( self )

	self:SetSubMenu( SubMenu )

	return SubMenu

end

function PANEL:OnCursorEntered()

	if ( IsValid( self.ParentMenu ) ) then
		self.ParentMenu:OpenSubMenu( self, self.SubMenu )
		return
	end

	self:GetParent():OpenSubMenu( self, self.SubMenu )

end

function PANEL:OnCursorExited()
end

function PANEL:Paint( w, h )
	if( self:IsHovered() ) then
		self.changeAlpha = math.Clamp( (self.changeAlpha or 0)+10, 0, 255 )
	else
		self.changeAlpha = math.Clamp( (self.changeAlpha or 0)-10, 0, 255 )
	end

	surface.SetAlphaMultiplier( (self.changeAlpha or 0)/255 )
	if( self.parentPanel.optionCount > 1 and self.position == 1 and not self.ParentMenu.dontRoundTop ) then
		draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ), true, true, false, false )
	elseif( self.parentPanel.optionCount > 1 and self.position == self.parentPanel.optionCount ) then
		draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ), false, false, true, true )
	elseif( self.parentPanel.optionCount == 1 ) then
		if( not self.ParentMenu.dontRoundTop ) then
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		else
			draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ), false, false, true, true )
		end
	else
		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.DrawRect( 0, 0, w, h )
	end
	surface.SetAlphaMultiplier( 1 )

	draw.SimpleText( self.label or BRICKS_SERVER.Func.L( "error" ), "BRICKS_SERVER_Font20", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	--
	-- Draw the button text
	--
	return false

end

function PANEL:OnMousePressed( mousecode )

	self.m_MenuClicking = true

	DButton.OnMousePressed( self, mousecode )

end

function PANEL:OnMouseReleased( mousecode )

	DButton.OnMouseReleased( self, mousecode )

	if ( self.m_MenuClicking && mousecode == MOUSE_LEFT ) then

		self.m_MenuClicking = false
		CloseDermaMenus()

	end

end

function PANEL:DoRightClick()

	if ( self:GetIsCheckable() ) then
		self:ToggleCheck()
	end

end

function PANEL:DoClickInternal()

	if ( self:GetIsCheckable() ) then
		self:ToggleCheck()
	end

	if ( self.m_pMenu ) then

		self.m_pMenu:OptionSelectedInternal( self )

	end

end

function PANEL:ToggleCheck()

	self:SetChecked( !self:GetChecked() )
	self:OnChecked( self:GetChecked() )

end

function PANEL:OnChecked( b )
end

function PANEL:PerformLayout()

	self:SizeToContents()
	self:SetWide( self:GetWide() + 30 )

	local w = math.max( self:GetParent():GetWide(), self:GetWide() )

	self:SetSize( w, 40 )

	if ( IsValid( self.SubMenuArrow ) ) then

		self.SubMenuArrow:SetSize( 15, 15 )
		self.SubMenuArrow:CenterVertical()
		self.SubMenuArrow:AlignRight( 4 )

	end

	DButton.PerformLayout( self )

end

function PANEL:GenerateExample()

	-- Do nothing!

end

derma.DefineControl( "bricks_server_dmenuoption", "Menu Option Line", PANEL, "DButton" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dmenuoptioncvar.lua",[=[

local PANEL = {}

DEFINE_BASECLASS( "bricks_server_dmenuoption" )

AccessorFunc( PANEL, "m_strConVar", "ConVar" )
AccessorFunc( PANEL, "m_strValueOn", "ValueOn" )
AccessorFunc( PANEL, "m_strValueOff", "ValueOff" )

function PANEL:Init()

	self:SetChecked( false )
	self:SetIsCheckable( true )

	self:SetValueOn( "1" )
	self:SetValueOff( "0" )

end

function PANEL:Think()

	if ( !self.m_strConVar ) then return end
	local strValue = GetConVarString( self.m_strConVar )

	self:SetChecked( strValue == self.m_strValueOn )

end

function PANEL:OnChecked( b )

	if ( !self.m_strConVar ) then return end

	if ( b ) then
		RunConsoleCommand( self.m_strConVar, self.m_strValueOn )
	else
		RunConsoleCommand( self.m_strConVar, self.m_strValueOff )
	end

end

derma.DefineControl( "bricks_server_dmenuoptioncvar", "", PANEL, "bricks_server_dmenuoption" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dnumslider.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "m_fDefaultValue", "DefaultValue" )

function PANEL:Init()
	self.TextArea = self:Add( "DTextEntry" )
	self.TextArea:Dock( RIGHT )
	self.TextArea:DockMargin( 20, 0, 0, 0 )
	self.TextArea:SetPaintBackground( false )
	self.TextArea:SetWide( 45 )
	self.TextArea:SetNumeric( true )
	self.TextArea:SetTextColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
	self.TextArea:SetFont( "BRICKS_SERVER_Font17" )
	self.TextArea.OnChange = function( textarea, val ) self:SetValue( self.TextArea:GetText() ) end

	self.Slider = self:Add( "bricks_server_dslider", self )
	self.Slider:SetLockY( 0.5 )
	self.Slider.TranslateValues = function( slider, x, y ) return self:TranslateSliderValues( x, y ) end
	self.Slider:Dock( FILL )
	self.Slider:SetHeight( 16 )
	self.Slider.Knob.OnMousePressed = function( panel, mcode )
		if ( mcode == MOUSE_MIDDLE ) then
			self:ResetToDefaultValue()
			return
		end
		self.Slider:OnMousePressed( mcode )
	end

	self:SetTall( 32 )

	self:SetMin( 0 )
	self:SetMax( 1 )
	self:SetValue( 1 )
	self.Slider:SetSlideX( 0 )
end

function PANEL:SetMinMax( min, max )
	self:UpdateNotches()
end

function PANEL:GetMin()
	return self.min or 0
end

function PANEL:GetMax()
	return self.max or 1
end

function PANEL:GetRange()
	return self:GetMax() - self:GetMin()
end

function PANEL:ResetToDefaultValue()
	if ( !self:GetDefaultValue() ) then return end
	self:SetValue( self:GetDefaultValue() )
end

function PANEL:SetMin( min )

	if ( !min ) then min = 0 end

	self.min = tonumber( min )
	self:UpdateNotches()

end

function PANEL:SetMax( max )

	if ( !max ) then max = 0 end

	self.max = tonumber( max )
	self:UpdateNotches()

end

function PANEL:SetValue( val )

	val = math.Clamp( tonumber( val ) || 0, self:GetMin(), self:GetMax() )

	if ( self:GetValue() == val ) then return end

	self.value = val

	self:ValueChanged( self:GetValue() ) -- In most cases this will cause double execution of OnValueChanged

end

function PANEL:GetFloatValue()
	return self.value or 0
end

function PANEL:GetValue()
	return self.value or 0
end

--
-- Are we currently changing the value?
--
function PANEL:IsEditing()

	return self.TextArea:IsEditing() || self.Slider:IsEditing()

end

function PANEL:IsHovered()

	return self.TextArea:IsHovered() || self.Slider:IsHovered() || vgui.GetHoveredPanel() == self

end

function PANEL:PerformLayout()
	self.Slider:PerformLayout()
end

function PANEL:ValueChanged( val )

	val = math.Clamp( tonumber( val ) || 0, self:GetMin(), self:GetMax() )

	self.Slider:SetSlideX( self.value/self.max )

	self:OnValueChanged( val )
	self.TextArea:SetText( math.floor( val ) )
end

function PANEL:OnValueChanged( val )

	-- For override

end

function PANEL:TranslateSliderValues( x, y )

	self:SetValue( self:GetMin() + ( x * self:GetRange() ) )

	return (self:GetValue()-self:GetMin())/self:GetRange(), y

end

function PANEL:GetTextArea()

	return self.TextArea

end

function PANEL:UpdateNotches()

	local range = self:GetRange()
	self.Slider:SetNotches( nil )

	if ( range < self:GetWide() / 4 ) then
		return self.Slider:SetNotches( range )
	else
		self.Slider:SetNotches( self:GetWide() / 4 )
	end

end

function PANEL:SetEnabled( b )
	self.Slider:SetEnabled( b )
	FindMetaTable( "Panel" ).SetEnabled( self, b ) -- There has to be a better way!
end

derma.DefineControl( "bricks_server_dnumslider", "Menu Option Line", table.Copy( PANEL ), "Panel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dslider.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "NumSlider", "NumSlider" )

AccessorFunc( PANEL, "m_fSlideX", "SlideX" )
AccessorFunc( PANEL, "m_fSlideY", "SlideY" )

AccessorFunc( PANEL, "m_iLockX", "LockX" )
AccessorFunc( PANEL, "m_iLockY", "LockY" )

AccessorFunc( PANEL, "Dragging", "Dragging" )
AccessorFunc( PANEL, "m_bTrappedInside", "TrapInside" )
AccessorFunc( PANEL, "m_iNotches", "Notches" )

function PANEL:Init()
	self:SetMouseInputEnabled( true )
	self:SetTrapInside( true )

	self:SetSlideX( 0 )
	self:SetSlideY( 0.5 )

	self.Knob = vgui.Create( "DButton", self )
	self.Knob:SetText( "" )
	self.Knob:SetSize( 20, 20 )
	self.Knob.Paint = function( panel, w, h )
		BRICKS_SERVER.Func.DrawCircle( w/2, h/2, h/2, BRICKS_SERVER.Func.GetTheme( 5, 75 ) )
		BRICKS_SERVER.Func.DrawCircle( w/2, h/2, h/2-2, BRICKS_SERVER.Func.GetTheme( 5 ) )
	end
	self.Knob.OnCursorMoved = function( panel, x, y )
		local x, y = panel:LocalToScreen( x, y )
		x, y = self:ScreenToLocal( x, y )
		self:OnCursorMoved( x, y )
	end

	self:SetLockY( 0.5 )
end

function PANEL:Paint( w, h )
	surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
	surface.DrawRect( 10, (h/2)-1, w-20, 2 )
end

--
-- We we currently editing?
--
function PANEL:IsEditing()

	return self.Dragging || self.Knob.Depressed

end

function PANEL:SetBackground( img )

	if ( !self.BGImage ) then
		self.BGImage = vgui.Create( "DImage", self )
	end

	self.BGImage:SetImage( img )
	self:InvalidateLayout()

end

function PANEL:SetImage( strImage )
	-- RETIRED
end

function PANEL:SetImageColor( color )
	-- RETIRED
end

function PANEL:SetEnabled( b )
	self.Knob:SetEnabled( b )
	FindMetaTable( "Panel" ).SetEnabled( self, b ) -- There has to be a better way!
end

function PANEL:OnCursorMoved( x, y )

	if ( !self.Dragging && !self.Knob.Depressed ) then return end

	local w, h = self:GetSize()
	local iw, ih = self.Knob:GetSize()

	if ( self.m_bTrappedInside ) then

		w = w - iw
		h = h - ih

		x = x - iw * 0.5
		y = y - ih * 0.5

	end

	x = math.Clamp( x, 0, w ) / w
	y = math.Clamp( y, 0, h ) / h

	if ( self.m_iLockX ) then x = self.m_iLockX end
	if ( self.m_iLockY ) then y = self.m_iLockY end

	x, y = self:TranslateValues( x, y )

	self:SetSlideX( x )
	self:SetSlideY( y )

	self:InvalidateLayout()

end

function PANEL:TranslateValues( x, y )

	-- Give children the chance to manipulate the values..
	return x, y

end

function PANEL:OnMousePressed( mcode )

	if ( !self:IsEnabled() ) then return true end

	-- When starting dragging with not pressing on the knob.
	self.Knob.Hovered = true

	self:SetDragging( true )
	self:MouseCapture( true )

	local x, y = self:CursorPos()
	self:OnCursorMoved( x, y )

end

function PANEL:OnMouseReleased( mcode )

	-- This is a hack. Panel.Hovered is not updated when dragging a panel (Source's dragging, not Lua Drag'n'drop)
	self.Knob.Hovered = vgui.GetHoveredPanel() == self.Knob

	self:SetDragging( false )
	self:MouseCapture( false )

end

function PANEL:PerformLayout()

	local w, h = self:GetSize()
	local iw, ih = self.Knob:GetSize()

	if ( self.m_bTrappedInside ) then

		w = w - iw
		h = h - ih
		self.Knob:SetPos( ( self.m_fSlideX || 0 ) * w, ( self.m_fSlideY || 0 ) * h )

	else

		self.Knob:SetPos( ( self.m_fSlideX || 0 ) * w - iw * 0.5, ( self.m_fSlideY || 0 ) * h - ih * 0.5 )

	end

	if ( self.BGImage ) then
		self.BGImage:StretchToParent( 0, 0, 0, 0 )
		self.BGImage:SetZPos( -10 )
	end

end

function PANEL:SetSlideX( i )
	self.m_fSlideX = i
	self:InvalidateLayout()
end

function PANEL:SetSlideY( i )
	self.m_fSlideY = i
	self:InvalidateLayout()
end

function PANEL:GetDragging()
	return self.Dragging || self.Knob.Depressed
end

derma.DefineControl( "bricks_server_dslider", "", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_dvscrollbar.lua",[=[
--[[

	DVScrollBar

	Usage:

	Place this control in your panel. You will ideally have another panel or
		control which is bigger than the original panel. This is the Canvas.

	scrollbar:SetUp( _barsize_, _canvassize_ ) should be called whenever
		the size of your 'canvas' changes.

	scrollbar:GetOffset() can be called to get the offset of the canvas.
		You should call this in your PerformLayout function and set the Y
		pos of your canvas to this value.

	Example:

	function PANEL:PerformLayout()

		local Wide = self:GetWide()
		local YPos = 0

		-- Place the scrollbar
		self.VBar:SetPos( self:GetWide() - 16, 0 )
		self.VBar:SetSize( 16, self:GetTall() )

		-- Make sure the scrollbar knows how big our canvas is
		self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )

		-- Get data from the scrollbar
		YPos = self.VBar:GetOffset()

		-- If the scrollbar is enabled make the canvas thinner so it will fit in.
		if ( self.VBar.Enabled ) then Wide = Wide - 16 end

		-- Position the canvas according to the scrollbar's data
		self.pnlCanvas:SetPos( self.Padding, YPos + self.Padding )
		self.pnlCanvas:SetSize( Wide - self.Padding * 2, self.pnlCanvas:GetTall() )

	end

--]]

local PANEL = {}

function PANEL:Init()
	self.Offset = 0
	self.Scroll = 0
	self.CanvasSize = 1
	self.BarSize = 1
	self.cornerRadius = 5

	self.btnGrip = vgui.Create( "DScrollBarGrip", self )
	local Alpha = 0
	self.btnGrip.Paint = function( self2, w, h )
		if( h >= self.BarSize-1 ) then return end

		if( self2:IsHovered() ) then
			Alpha = math.Clamp( Alpha+10, 0, 100 )
		else
			Alpha = math.Clamp( Alpha-10, 0, 100 )
		end
	
		if( self.roundedBoxEx ) then
			draw.RoundedBoxEx( self.cornerRadius, 0, 0, w, h, (self.barColor or BRICKS_SERVER.Func.GetTheme( 3 )), self.roundTopLeft, self.roundTopRight, self.roundBottomLeft, self.roundBottomRight )
		else
			draw.RoundedBox( self.cornerRadius, 0, 0, w, h, (self.barColor or BRICKS_SERVER.Func.GetTheme( 3 )) )
		end

		surface.SetAlphaMultiplier( Alpha/255 )
		if( self.roundedBoxEx ) then
			draw.RoundedBoxEx( self.cornerRadius, 0, 0, w, h, (self.barDownColor or BRICKS_SERVER.Func.GetTheme( 2 )), self.roundTopLeft, self.roundTopRight, self.roundBottomLeft, self.roundBottomRight )
		else
			draw.RoundedBox( self.cornerRadius, 0, 0, w, h, (self.barDownColor or BRICKS_SERVER.Func.GetTheme( 2 )) )
		end
		surface.SetAlphaMultiplier( 1 )
	end

	self:SetSize( 10, 15 )
	self:SetEnabled( true )
end

function PANEL:SetRoundedCorners( roundTopLeft, roundTopRight, roundBottomLeft, roundBottomRight )
	self.roundedBoxEx = true
	self.roundTopLeft, self.roundTopRight, self.roundBottomLeft, self.roundBottomRight = roundTopLeft, roundTopRight, roundBottomLeft, roundBottomRight
end

function PANEL:SetRounded( cornerRadius )
	self.cornerRadius = cornerRadius
end

function PANEL:SetEnabled( b )

	if ( !b ) then

		self.Offset = 0
		self:SetScroll( 0 )
		self.HasChanged = true

	end

	self:SetMouseInputEnabled( b )
	self:SetVisible( b )

	-- We're probably changing the width of something in our parent
	-- by appearing or hiding, so tell them to re-do their layout.
	if ( self.Enabled != b ) then

		self:GetParent():InvalidateLayout()

		if ( self:GetParent().OnScrollbarAppear ) then
			self:GetParent():OnScrollbarAppear()
		end

	end

	self.Enabled = b

end

function PANEL:Value()

	return self.Pos

end

function PANEL:BarScale()

	if ( self.BarSize == 0 ) then return 1 end

	return self.BarSize / ( self.CanvasSize + self.BarSize )

end

function PANEL:SetUp( _barsize_, _canvassize_ )

	self.BarSize = _barsize_
	self.CanvasSize = math.max( _canvassize_ - _barsize_, 1 )

	self:InvalidateLayout()

end

function PANEL:OnMouseWheeled( dlta )

	if ( !self:IsVisible() ) then return false end

	-- We return true if the scrollbar changed.
	-- If it didn't, we feed the mousehweeling to the parent panel

	if( self.btnGrip:GetTall() >= self.BarSize-1 ) then return end

	return self:AddScroll( dlta * -2 )

end

function PANEL:AddScroll( dlta )

	local OldScroll = self:GetScroll()

	dlta = dlta * 25
	self:SetScroll( self:GetScroll() + dlta )

	return OldScroll != self:GetScroll()

end

function PANEL:SetScroll( scrll )

	if ( !self.Enabled ) then self.Scroll = 0 return end
	
	self.Scroll = math.Clamp( scrll, 0, self.CanvasSize )

	self:InvalidateLayout()

	-- If our parent has a OnVScroll function use that, if
	-- not then invalidate layout (which can be pretty slow)

	local func = self:GetParent().OnVScroll
	if ( func ) then

		func( self:GetParent(), self:GetOffset() )

	else

		self:GetParent():InvalidateLayout()

	end

end

function PANEL:AnimateTo( scrll, length, delay, ease )

	local anim = self:NewAnimation( length, delay, ease )
	anim.StartPos = self.Scroll
	anim.TargetPos = scrll
	anim.Think = function( anim, pnl, fraction )

		pnl:SetScroll( Lerp( fraction, anim.StartPos, anim.TargetPos ) )

	end

end

function PANEL:GetScroll()

	if ( !self.Enabled ) then self.Scroll = 0 end
	return self.Scroll

end

function PANEL:GetOffset()

	if ( !self.Enabled ) then return 0 end
	return self.Scroll * -1

end

function PANEL:Think()
end

function PANEL:Paint( w, h )
	if( self.roundedBoxEx ) then
		draw.RoundedBoxEx( self.cornerRadius, 0, 0, w, h, (self.backColor or BRICKS_SERVER.Func.GetTheme( 2 )), self.roundTopLeft, self.roundTopRight, self.roundBottomLeft, self.roundBottomRight )
	else
		draw.RoundedBox( self.cornerRadius, 0, 0, w, h, (self.backColor or BRICKS_SERVER.Func.GetTheme( 2 )) )
	end
end

function PANEL:OnMousePressed()

	local x, y = self:CursorPos()

	local PageSize = self.BarSize

	if ( y > self.btnGrip.y ) then
		self:SetScroll( self:GetScroll() + PageSize )
	else
		self:SetScroll( self:GetScroll() - PageSize )
	end

end

function PANEL:OnMouseReleased()

	self.Dragging = false
	self.DraggingCanvas = nil
	self:MouseCapture( false )

	self.btnGrip.Depressed = false

end

function PANEL:OnCursorMoved( x, y )

	if ( !self.Enabled ) then return end
	if ( !self.Dragging ) then return end

	local x, y = self:ScreenToLocal( 0, gui.MouseY() )

	-- Uck.
	y = y - self.HoldPos

	local TrackSize = self:GetTall() - self.btnGrip:GetTall()

	y = y / TrackSize

	self:SetScroll( y * self.CanvasSize )

end

function PANEL:Grip()

	if ( !self.Enabled ) then return end
	if ( self.BarSize == 0 ) then return end

	self:MouseCapture( true )
	self.Dragging = true

	local x, y = self.btnGrip:ScreenToLocal( 0, gui.MouseY() )
	self.HoldPos = y

	self.btnGrip.Depressed = true

end

function PANEL:PerformLayout()

	local Wide = self:GetWide()
	local Scroll = self:GetScroll() / self.CanvasSize
	local BarSize = math.max( self:BarScale() * ( self:GetTall() ), 10 )
	local Track = self:GetTall() - BarSize
	Track = Track + 1

	Scroll = Scroll * Track

	self.btnGrip:SetPos( 0, Scroll )
	self.btnGrip:SetSize( Wide, BarSize )
end

derma.DefineControl( "bricks_server_dvscrollbar", "A Scrollbar", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_gradientanim.lua",[=[
local PANEL = {}

function PANEL:Init()

	self.movePanel = vgui.Create( "DPanel", self )
	self.movePanel:SetPos( 0, 0 )
	self.movePanel.Paint = function( self2, w, h )
		local movePanelX, movePanelY = self2:GetPos()

		BRICKS_SERVER.Func.DrawRoundedMask( (self.cornerRadius or 5), -movePanelX+(self.roundedBoxX or 0), -movePanelY+(self.roundedBoxY or 0), (self.roundedBoxW or self:GetWide()), (self.roundedBoxH or self:GetTall()), function()
			if( not BRICKS_SERVER.CONFIG.GENERAL["Use Textured Gradients (Better FPS)"] ) then
				if( self.direction != 1 ) then
					BRICKS_SERVER.Func.DrawGradientBox( 0, 0, self.animSize, h, self.direction, unpack( self.colors ) )
					BRICKS_SERVER.Func.DrawGradientBox( self.animSize, 0, self.animSize, h, self.direction, unpack( table.Reverse( self.colors ) ) )
					BRICKS_SERVER.Func.DrawGradientBox( self.animSize*2, 0, self.animSize, h, self.direction, unpack( self.colors ) )
				else
					BRICKS_SERVER.Func.DrawGradientBox( 0, 0, w, self.animSize, self.direction, unpack( self.colors ) )
					BRICKS_SERVER.Func.DrawGradientBox( 0, self.animSize, w, self.animSize, self.direction, unpack( table.Reverse( self.colors ) ) )
					BRICKS_SERVER.Func.DrawGradientBox( 0, self.animSize*2, w, self.animSize, self.direction, unpack( self.colors ) )
				end
			else
				if( self.direction != 1 ) then
					BRICKS_SERVER.Func.DrawTexturedGradientBox( 0, 0, self.animSize, h, self.direction, unpack( self.colors ) )
					BRICKS_SERVER.Func.DrawTexturedGradientBox( self.animSize, 0, self.animSize, h, self.direction, unpack( table.Reverse( self.colors ) ) )
					BRICKS_SERVER.Func.DrawTexturedGradientBox( self.animSize*2, 0, self.animSize, h, self.direction, unpack( self.colors ) )
				else
					BRICKS_SERVER.Func.DrawTexturedGradientBox( 0, 0, w, self.animSize, self.direction, unpack( self.colors ) )
					BRICKS_SERVER.Func.DrawTexturedGradientBox( 0, self.animSize, w, self.animSize, self.direction, unpack( table.Reverse( self.colors ) ) )
					BRICKS_SERVER.Func.DrawTexturedGradientBox( 0, self.animSize*2, w, self.animSize, self.direction, unpack( self.colors ) )
				end
			end
		end )
	end

	self:SetColors( Color( 255, 255, 255 ), Color( 0, 0, 0 ) )
	self:SetDirection( 0 )
	self:SetAnimTime( 2 )
end

function PANEL:StartAnim()
	self.movePanel:MoveTo( ((self.direction != 1 and -(self.animSize*2)) or 0), ((self.direction == 1 and -(self.animSize*2)) or 0), self.animTime, 0, 1, function()
		self.movePanel:SetPos( 0, 0 )
		self:StartAnim()
	end )
end

function PANEL:OnSizeChanged( w, h )
	if( self.direction != 1 ) then
		self.movePanel:SetTall( h )
	else
		self.movePanel:SetWide( w )
	end

	self:SetAnimSize( (self.direction != 1 and w) or h )
end

function PANEL:SetAnimSize( animSize )
	self.animSize = animSize
	
	if( self.direction != 1 ) then
		self.movePanel:SetWide( self.animSize*3 )
	else
		self.movePanel:SetTall( self.animSize*3 )
	end
end

function PANEL:SetColors( ... )
	self.colors = { ... }
end

function PANEL:SetCornerRadius( cornerRadius )
    self.cornerRadius = cornerRadius
end

function PANEL:SetAnimTime( animTime )
    self.animTime = animTime
end

function PANEL:SetDirection( direction )
	self.direction = direction

	self:SetAnimSize( (self.direction != 1 and self:GetWide()) or self:GetTall() )
end

function PANEL:SetRoundedBoxDimensions( roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH )
    self.roundedBoxX, self.roundedBoxY, self.roundedBoxW, self.roundedBoxH = roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH
end

function PANEL:TasteTheRainbow()
    self:SetAnimTime( 5 )
    self:SetAnimSize( ((self.direction != 1 and self:GetWide()) or self:GetTall())*6 )

    local rainbowColors, range = {}, 10
    for i = 1, range do
        table.insert( rainbowColors, HSVToColor( (i/range)*360, 1, 1 ) )
	end

    self:SetColors( unpack( rainbowColors ) )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gradientanim", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_loading_square.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.loadingDuration = 0.6
    self.finishFadeDuration = 0.5

    self:SetSize( BRICKS_SERVER.Func.Repeat( BRICKS_SERVER.Func.ScreenScale( 50 ), 2 ) )
    self.boxPositions = {}
    self.loadingX, self.loadingY = 0, 0
    self.oldX, self.oldY = 0, 0
    self.targetBox = 1
    self.loadingStart = 0
end

function PANEL:BeginAnimation()
    local size = (self:GetWide()-BRICKS_SERVER.UI.Margin5)/2

    for i = 1, 4 do
        local loadingBox = vgui.Create( "DPanel", self )
        loadingBox:SetSize( BRICKS_SERVER.Func.Repeat( size, 2 ) )
        loadingBox:SetPos( i % 2 == 0 and size+BRICKS_SERVER.UI.Margin5 or 0, i > 2 and size+BRICKS_SERVER.UI.Margin5 or 0 )
        loadingBox.index = i
        loadingBox.Paint = function( self2, w, h ) 
            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
            surface.DrawRect( 0, 0, w, h )

            if( self.finished ) then 
                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 4, (CurTime()-self.finishTime)/self.finishFadeDuration*255 ) )
                surface.DrawRect( 0, 0, w, h )
                return 
            end

            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 4 ) )
            local x, y = self2:ScreenToLocal( self:LocalToScreen( self.loadingX, self.loadingY ) )
            surface.DrawRect( x, y, w, h )
        end

        table.insert( self.boxPositions, { loadingBox:GetPos() } )
    end

    self:MoveLoadingBox( 2 )
end

function PANEL:MoveLoadingBox( target )
    self.targetBox = target > 4 and 1 or target
    self.oldX, self.oldY = self.loadingX, self.loadingY
    self.loadingStart = CurTime()

    timer.Simple( self.loadingDuration, function()
        if( not IsValid( self ) ) then return end
        self:MoveLoadingBox( (self.targetBox == 1 and 2) or (self.targetBox == 2 and 4) or (self.targetBox == 4 and 3) or 1 )
    end )
end

function PANEL:FinishLoading()
    self.finishTime = CurTime()
    self.finished = true
    self:SizeTo( 0, 0, 0.2, self.finishFadeDuration+0.2, -1, function()
        self:Remove()
    end )
end

function PANEL:OnSizeChanged( w, h )
    if( not self.finished ) then return end
    self:SetPos( self.centerX-w/2, self.centerY-h/2 )

    local size = (self:GetWide()-PROJECT0.UI.Margin5)/2
    for k, v in ipairs( self:GetChildren() ) do
        v:SetSize( BRICKS_SERVER.Func.Repeat( size, 2 ) )
        v:SetPos( k % 2 == 0 and size+PROJECT0.UI.Margin5 or 0, k > 2 and size+PROJECT0.UI.Margin5 or 0 )
    end
end

function PANEL:PerformLayout( width, height )
    if( self.finished ) then return end
    self.centerX, self.centerY = self:GetX()+width/2, self:GetY()+height/2
end

function PANEL:Think()
    local percent = math.Clamp( (CurTime()-self.loadingStart)/self.loadingDuration, 0, 1 )
    self.loadingX, self.loadingY = Lerp( percent, self.oldX, self.boxPositions[self.targetBox][1] ), Lerp( percent, self.oldY, self.boxPositions[self.targetBox][2] )
end

vgui.Register( "bricks_server_loading_square", PANEL, "Panel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_menu.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:SetSize( ScrW()*0.6, ScrH()*0.65 )
    self:Center()
    self:SetHeader( BRICKS_SERVER.CONFIG.GENERAL["Server Name"] )
    self.removeOnClose = false
    self.centerOnSizeChanged = true

    self.onCloseFunc = function()
        if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
            BRICKS_SERVER.Func.SendAdminConfig()
        end
    end

    if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
		BS_ConfigCopyTable = table.Copy( BRICKS_SERVER.CONFIG )
	end
end

function PANEL:FillTabs()
    if( IsValid( self.sheet ) ) then
        if( IsValid( self.sheet.ActiveButton ) ) then
            self.previousSheet = self.sheet.ActiveButton.label
        end
        self.sheet:Remove()
    end

    local originalW, originalH = ScrW()*0.6, ScrH()*0.65 
    local newW = originalW+200

    self.sheet = vgui.Create( "bricks_server_colsheet", self )
    self.sheet:Dock( FILL )
    self.sheet.OnSheetChange = function( active )
        if( active.label == BRICKS_SERVER.Func.L( "config" ) and (self:GetWide() != newW or self:GetTall() != originalH) ) then
            self:SizeTo( newW, originalH, 0.2 )
        elseif( active.label != BRICKS_SERVER.Func.L( "config" ) and (self:GetWide() != originalW or self:GetTall() != originalH) ) then
            self:SizeTo( originalW, originalH, 0.2 )
        end
    end

    local donationRank
    for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
        if( BRICKS_SERVER.Func.IsInGroup( LocalPlayer(), v[1] ) ) then
            donationRank = k
            break
        end
    end

    local height = 55
    local avatarBackSize = height
    local textStartPos = 65
    
    local avatarBack = vgui.Create( "DPanel", self.sheet.Navigation )
    avatarBack:Dock( TOP )
    avatarBack:DockMargin( 10, 10, 0, 10 )
    avatarBack:SetTall( height )
    avatarBack.Paint = function( self2, w, h )
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
        draw.NoTexture()
        BRICKS_SERVER.Func.DrawCircle( (h-avatarBackSize)/2+(avatarBackSize/2), h/2, avatarBackSize/2, 45 )

        draw.SimpleText( LocalPlayer():Nick(), "BRICKS_SERVER_Font23", textStartPos, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )

        if( BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank] ) then
            draw.SimpleText( BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank][1], "BRICKS_SERVER_Font20", textStartPos, h/2-2, (BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank][3] or BRICKS_SERVER.Func.GetTheme( 5 )), 0, 0 )
        else
            draw.SimpleText( BRICKS_SERVER.Func.GetAdminGroup( LocalPlayer() ), "BRICKS_SERVER_Font20", textStartPos, h/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
        end
    end

    local distance = 2

    local avatarIcon = vgui.Create( "bricks_server_circle_avatar" , avatarBack )
    avatarIcon:SetPos( (height-avatarBackSize)/2+distance, (height-avatarBackSize)/2+distance )
    avatarIcon:SetSize( avatarBackSize-(2*distance), avatarBackSize-(2*distance) )
    avatarIcon:SetPlayer( LocalPlayer(), 64 )

    local profilePage = vgui.Create( "bricks_server_profile", self.sheet )
    profilePage:Dock( FILL )
    profilePage:DockMargin( 10, 10, 10, 10 )
    profilePage:FillPanel( self )
    profilePage.Paint = function( self, w, h ) end 
    self.sheet:AddSheet( BRICKS_SERVER.Func.L( "profile" ), profilePage, false, "profile_24.png" )

    local settingsPage = vgui.Create( "bricks_server_settings", self.sheet )
    settingsPage:Dock( FILL )
    settingsPage:DockMargin( 10, 10, 10, 10 )
    settingsPage.Paint = function( self, w, h ) end 
    self.sheet:AddSheet( BRICKS_SERVER.Func.L( "settings" ), settingsPage, false, "settings_24.png" )

    self.adminCreated = nil
    
    function self.RefreshAdminPerms()
        if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) and not self.adminCreated ) then
            self.sheet:AddLinebreak()
            
            -- PLAYERS PAGE --
            local adminPlayersPanelBack = vgui.Create( "bricks_server_admin", self.sheet )
            adminPlayersPanelBack:Dock( FILL )
            adminPlayersPanelBack.Paint = function( self, w, h ) end 
            self.sheet:AddSheet( BRICKS_SERVER.Func.L( "players" ), adminPlayersPanelBack, false, "players_24.png" )

            -- MODULES PAGE --
            local adminModulesPanel = vgui.Create( "bricks_server_config_modules", self.sheet )
            adminModulesPanel:Dock( FILL )
            adminModulesPanel.Paint = function( self, w, h ) end 
            self.sheet:AddSheet( BRICKS_SERVER.Func.L( "modules" ), adminModulesPanel, function()
                adminModulesPanel:FillPanel() 
            end, "modules_24.png" )

            -- CONFIG PAGE --
            local adminConfigPanel = vgui.Create( "bricks_server_config", self.sheet )
            adminConfigPanel:Dock( FILL )
            adminConfigPanel.Paint = function( self, w, h ) end 
            self.sheet:AddSheet( BRICKS_SERVER.Func.L( "config" ), adminConfigPanel, function()
                adminConfigPanel:FillPanel() 
            end, "admin_24.png" )

            self.adminCreated = true
        end
    end
    self.RefreshAdminPerms()

    if( self.previousSheet ) then
        self.sheet:SetActiveSheet( self.previousSheet )
    end
end

vgui.Register( "bricks_server_menu", PANEL, "bricks_server_dframe" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_navcategorycollapse.lua",[=[

local PANEL = {}

function PANEL:Init()
	self:SetContentAlignment( 4 )
	self:SetTextInset( 5, 0 )
	self:SetFont( "DermaDefaultBold" )

	self.changeAlpha = 0
end

function PANEL:DoClick()
	self:GetParent():Toggle()
	
	if( self:GetParent().OnNavCollapse ) then
		self:GetParent().OnNavCollapse( self.headerText, not self:GetParent():GetExpanded() )
	end
end

function PANEL:Paint( w, h )
	if( self:IsDown() ) then
		self.changeAlpha = 100
	elseif( self:IsHovered() ) then
		self.changeAlpha = math.Clamp( self.changeAlpha+10, 50, 75 )
	else
		self.changeAlpha = math.Clamp( self.changeAlpha-10, 50, 100 )
	end

	surface.SetAlphaMultiplier( self.changeAlpha/255 )
		surface.SetDrawColor( self.backColor or BRICKS_SERVER.Func.GetTheme( 4 ) )
		surface.DrawRect( 0, 0, w, h )
	surface.SetAlphaMultiplier( 1 )

	draw.SimpleText( (self.headerText or BRICKS_SERVER.Func.L( "nil" )), "BRICKS_SERVER_Font20", 10, h/2, (self.backColor or BRICKS_SERVER.Func.GetTheme( 5 )), 0, TEXT_ALIGN_CENTER )
end

derma.DefineControl( "bricks_server_navcategoryheader", "Category Header", PANEL, "DButton" )

local PANEL = {}

AccessorFunc( PANEL, "m_bSizeExpanded",		"Expanded", FORCE_BOOL )
AccessorFunc( PANEL, "m_iContentHeight",	"StartHeight" )
AccessorFunc( PANEL, "m_fAnimTime",			"AnimTime" )
AccessorFunc( PANEL, "m_bDrawBackground",	"PaintBackground", FORCE_BOOL )
AccessorFunc( PANEL, "m_bDrawBackground",	"DrawBackground", FORCE_BOOL ) -- deprecated
AccessorFunc( PANEL, "m_iPadding",			"Padding" )
AccessorFunc( PANEL, "m_pList",				"List" )

function PANEL:Init()
	self.Header = vgui.Create( "bricks_server_navcategoryheader", self )
	self.Header:Dock( TOP )
	self.Header:SetSize( 20, 30 )
	self.Header:SetText( "" )

	self:SetSize( 16, 16 )
	self:SetExpanded( true )
	self:SetMouseInputEnabled( true )

	self:SetAnimTime( 0.2 )
	self.animSlide = Derma_Anim( "Anim", self, self.AnimSlide )

	self:SetPaintBackground( true )
	self:DockPadding( 0, 0, 0, 5 )
end

function PANEL:UnselectAll()

	local children = self:GetChildren()
	for k, v in pairs( children ) do

		if ( v.SetSelected ) then
			v:SetSelected( false )
		end

	end

end

function PANEL:UpdateAltLines()

	local children = self:GetChildren()
	for k, v in pairs( children ) do
		v.AltLine = k % 2 != 1
	end

end

function PANEL:Think()

	self.animSlide:Run()

end

function PANEL:SetLabel( strLabel )
	self.Header.headerText = strLabel
end

function PANEL:GetLabel()
	return self.Header.headerText or ""
end

function PANEL:SetBackColor( color )
	self.Header.backColor = color
end

function PANEL:Paint( w, h )

end

function PANEL:SetContents( pContents )

	self.Contents = pContents
	self.Contents:SetParent( self )
	self.Contents:Dock( FILL )

	if ( !self:GetExpanded() ) then

		self.OldHeight = self:GetTall()

	elseif ( self:GetExpanded() && IsValid( self.Contents ) && self.Contents:GetTall() < 1 ) then

		self.Contents:SizeToChildren( false, true )
		self.OldHeight = self.Contents:GetTall()
		self:SetTall( self.OldHeight )

	end

	self:InvalidateLayout( true )

end

function PANEL:SetExpanded( expanded )
	self.m_bSizeExpanded = tobool( expanded )

	if ( !self:GetExpanded() ) then
		if ( !self.animSlide.Finished && self.OldHeight ) then return end
		self.OldHeight = self:GetTall()
	end
end

function PANEL:Toggle()
	self:SetExpanded( !self:GetExpanded() )

	self.animSlide:Start( self:GetAnimTime(), { From = self:GetTall() } )

	self:InvalidateLayout( true )
	self:GetParent():InvalidateLayout()
	self:GetParent():GetParent():InvalidateLayout()

	local open = "1"
	if ( !self:GetExpanded() ) then open = "0" end
	self:SetCookie( "Open", open )

	self:OnToggle( self:GetExpanded() )
end

function PANEL:OnToggle( expanded )

	-- Do nothing / For developers to overwrite

end

function PANEL:DoExpansion( b )

	if ( self:GetExpanded() == b ) then return end
	self:Toggle()

end

function PANEL:PerformLayout()

	if ( IsValid( self.Contents ) ) then

		if ( self:GetExpanded() ) then
			self.Contents:InvalidateLayout( true )
			self.Contents:SetVisible( true )
		else
			self.Contents:SetVisible( false )
		end

	end

	if ( self:GetExpanded() ) then

		if ( IsValid( self.Contents ) && #self.Contents:GetChildren() > 0 ) then self.Contents:SizeToChildren( false, true ) end
		self:SizeToChildren( false, true )

	else

		if ( IsValid( self.Contents ) && !self.OldHeight ) then self.OldHeight = self.Contents:GetTall() end
		self:SetTall( self.Header:GetTall() )

	end

	-- Make sure the color of header text is set
	self.Header:ApplySchemeSettings()

	self.animSlide:Run()
	self:UpdateAltLines()

end

function PANEL:OnMousePressed( mcode )

	if ( !self:GetParent().OnMousePressed ) then return end

	return self:GetParent():OnMousePressed( mcode )

end

function PANEL:AnimSlide( anim, delta, data )

	self:InvalidateLayout()
	self:InvalidateParent()

	if ( anim.Started ) then
		if ( !IsValid( self.Contents ) && ( self.OldHeight || 0 ) < self.Header:GetTall() ) then
			-- We are not using self.Contents and our designated height is less
			-- than the header size, something is clearly wrong, try to rectify
			self.OldHeight = 0
			for id, pnl in pairs( self:GetChildren() ) do
				self.OldHeight = self.OldHeight + pnl:GetTall()
			end
		end

		if ( self:GetExpanded() ) then
			data.To = math.max( self.OldHeight, self:GetTall() )
		else
			data.To = self:GetTall()
		end
	end

	if ( IsValid( self.Contents ) ) then self.Contents:SetVisible( true ) end

	self:SetTall( Lerp( delta, data.From, data.To ) )

end

function PANEL:LoadCookies()

	local Open = self:GetCookieNumber( "Open", 1 ) == 1

	self:SetExpanded( Open )
	self:InvalidateLayout( true )
	self:GetParent():InvalidateLayout()
	self:GetParent():GetParent():InvalidateLayout()

end

derma.DefineControl( "bricks_server_navcategorycollapse", "Collapsable Category Panel", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_numberwang.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "m_numMin",		"Min" )
AccessorFunc( PANEL, "m_numMax",		"Max" )
AccessorFunc( PANEL, "m_iDecimals",		"Decimals" ) -- The number of decimal places in the output
AccessorFunc( PANEL, "m_fFloatValue",	"FloatValue" )
AccessorFunc( PANEL, "m_iInterval",		"Interval" )

-- AnchorValue and UnAnchorValue functions are internally used for "drag-changing" the value
local function AnchorValue( wang, button, mcode )

	button:OldOnMousePressed( mcode )
	wang.mouseAnchor = gui.MouseY()
	wang.valAnchor = wang:GetValue()

end

local function UnAnchorValue( wang, button, mcode )

	button:OldOnMouseReleased( mcode )
	wang.mouseAnchor = nil
	wang.valAnchor = nil

end

-- ScrollValue function is internally used for "scrolling" the value using mouse wheel
local function ScrollValue( wang, button, delta )

	wang:SetValue( wang:GetValue() + delta )

end

function PANEL:Init()

	self:SetDecimals( 2 )
	self:SetTall( 20 )
	self:SetMinMax( 0, 100 )

	self:SetInterval( 1 )

	self:SetUpdateOnType( true )
	self:SetNumeric( true )

	self.OnChange = function() self:OnValueChanged( self:GetValue() ) end

	self.Up = vgui.Create( "DButton", self )
	self.Up:SetText( "" )
	self.Up.DoClick = function( button, mcode ) self:SetValue( self:GetValue() + self:GetInterval() ) end
	self.Up.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "NumberUp", panel, w, h ) end

	self.Up.OldOnMousePressed = self.Up.OnMousePressed
	self.Up.OldOnMouseReleased = self.Up.OnMouseReleased
	self.Up.OnMousePressed = function( button, mcode ) AnchorValue( self, button, mcode ) end
	self.Up.OnMouseReleased = function( button, mcode ) UnAnchorValue( self, button, mcode ) end
	self.Up.OnMouseWheeled = function( button, delta ) self:SetValue( self:GetValue() + delta ) end

	self.Down = vgui.Create( "DButton", self )
	self.Down:SetText( "" )
	self.Down.DoClick = function( button, mcode ) self:SetValue( self:GetValue() - self:GetInterval() ) end
	self.Down.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "NumberDown", panel, w, h ) end

	self.Down.OldOnMousePressed = self.Down.OnMousePressed
	self.Down.OldOnMouseReleased = self.Down.OnMouseReleased
	self.Down.OnMousePressed = function( button, mcode ) AnchorValue( self, button, mcode ) end
	self.Down.OnMouseReleased = function( button, mcode ) UnAnchorValue( self, button, mcode ) end
	self.Down.OnMouseWheeled = function( button, delta ) self:SetValue( self:GetValue() + delta ) end

	self:SetValue( 0 )

end

function PANEL:HideWang()

	self.Up:Hide()
	self.Down:Hide()

end

function PANEL:Think()

	if ( self.mouseAnchor ) then
		self:SetValue( self.valAnchor + self.mouseAnchor - gui.MouseY() )
	end

end

function PANEL:SetDecimals( num )

	self.m_iDecimals = num
	self:SetValue( self:GetValue() )

end

function PANEL:SetMinMax( min, max )

	self:SetMin( min )
	self:SetMax( max )

end

function PANEL:SetMin( min )

	self.m_numMin = tonumber( min )

end

function PANEL:SetMax( max )

	self.m_numMax = tonumber( max )

end

function PANEL:GetFloatValue( max )

	if ( !self.m_fFloatValue ) then self.m_fFloatValue = 0 end

	return tonumber( self.m_fFloatValue ) or 0

end

function PANEL:SetValue( val )

	if ( val == nil ) then return end

	local OldValue = val
	val = tonumber( val )
	val = val or 0

	if ( self.m_numMax != nil ) then
		val = math.min( self.m_numMax, val )
	end

	if ( self.m_numMin != nil ) then
		val = math.max( self.m_numMin, val )
	end

	if ( self.m_iDecimals == 0 ) then

		val = Format( "%i", val )

	elseif ( val != 0 ) then

		val = Format( "%." .. self.m_iDecimals .. "f", val )

		-- Trim trailing 0's and .'s 0 this gets rid of .00 etc
		val = string.TrimRight( val, "0" )
		val = string.TrimRight( val, "." )

	end

	--
	-- Don't change the value while we're typing into it!
	-- It causes confusion!
	--
	if ( !self:HasFocus() ) then
		self:SetText( val )
		self:ConVarChanged( val )
	end

	self:OnValueChanged( tonumber( val ) )

end

local meta = FindMetaTable( "Panel" )

function PANEL:GetValue()

	return tonumber( meta.GetValue( self ) ) or 0

end

function PANEL:PerformLayout()

	local s = math.floor( self:GetTall() * 0.5 )

	self.Up:SetSize( s, s - 1 )
	self.Up:AlignRight( 3 )
	self.Up:AlignTop( 0 )

	self.Down:SetSize( s, s - 1 )
	self.Down:AlignRight( 3 )
	self.Down:AlignBottom( 2 )

end

function PANEL:SizeToContents()

	-- Size based on the max number and max amount of decimals

	local chars = 0

	local min = math.Round( self:GetMin(), self:GetDecimals() )
	local max = math.Round( self:GetMax(), self:GetDecimals() )

	local minchars = string.len( "" .. min .. "" )
	local maxchars = string.len( "" .. max .. "" )

	chars = chars + math.max( minchars, maxchars )

	if ( self:GetDecimals() && self:GetDecimals() > 0 ) then

		chars = chars + 1 -- .
		chars = chars + self:GetDecimals()

	end

	self:InvalidateLayout( true )
	self:SetWide( chars * 6 + 10 + 5 + 5 )
	self:InvalidateLayout()

end

function PANEL:GetFraction( val )

	local Value = val or self:GetValue()

	local Fraction = ( Value - self.m_numMin ) / ( self.m_numMax - self.m_numMin )
	return Fraction

end

function PANEL:SetFraction( val )

	local Fraction = self.m_numMin + ( (self.m_numMax - self.m_numMin) * val )
	self:SetValue( Fraction )

end

function PANEL:OnValueChanged( val )

end

function PANEL:GetTextArea()

	return self

end

function PANEL:GenerateExample( ClassName, PropertySheet, Width, Height )

	local ctrl = vgui.Create( ClassName )
	ctrl:SetDecimals( 0 )
	ctrl:SetMinMax( 0, 255 )
	ctrl:SetValue( 3 )

	PropertySheet:AddSheet( ClassName, ctrl, nil, true, true )

end

derma.DefineControl( "bricks_server_numberwang", "Menu Option Line", PANEL, "bricks_server_textentry" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_popupdmenu.lua",[=[
local PANEL = {}

AccessorFunc( PANEL, "m_bDeleteSelf", "DeleteSelf" )

function PANEL:Init()
	self:SetSize( 150, 45 )

	self:SetAlpha( 0 )
	self:AlphaTo( 255, 0.05, 0 )

	self.optionCount = 0
end

local optionH = 45
function PANEL:AddOption( label, onClick, ... )
	local args = { ... }

	self.optionCount = self.optionCount+1

	self:SetTall( self.optionCount*optionH )
	
	local optionButton = vgui.Create( "DButton", self )
	optionButton:Dock( TOP )
	optionButton:SetTall( optionH )
	optionButton:SetText( "" )
	optionButton.OptionPos = self.optionCount
	local alpha = 0
	optionButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			alpha = math.Clamp( alpha+20, 0, 255 )
		else
			alpha = math.Clamp( alpha-20, 0, 255 )
		end

		if( self2.OptionPos == 1 and self.optionCount > 1 ) then
			draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, alpha ), true, true, false, false)
		elseif( self2.OptionPos == self.optionCount and self.optionCount > 1 ) then
			draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, alpha ), false, false, true, true)
		elseif( self.optionCount <= 1 ) then
			draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, alpha ) )
		else
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, alpha ) )
			surface.DrawRect( 0, 0, w, h )
		end

		draw.SimpleText( label, "BRICKS_SERVER_Font20", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 1, 1 )
	end
    optionButton.DoClick = function()
        onClick( unpack( args ) )
        self:Remove()
    end
end

function PANEL:Open( parent, x, y )
	self.parent = parent

	self:MakePopup()
	self:SetPos( x, y )
end

function PANEL:Think()
	if( not self:HasFocus() ) then
		if( not self.removeTime ) then
			self.removeTime = CurTime()+0.1
		end
	elseif( self.removeTime ) then
		self.removeTime = nil
	end

	if( not IsValid( self.parent ) or not self.parent:IsVisible() or (self.removeTime and CurTime() >= self.removeTime) ) then
		self:Remove()
	end
end

function PANEL:Paint( w, h )
	local x, y = self:LocalToScreen( 0, 0 )

	BRICKS_SERVER.BSHADOWS.BeginShadow()
	draw.RoundedBox( 8, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )	
	BRICKS_SERVER.BSHADOWS.EndShadow(2, 2, 1, 255, 0, 0, false )
end

vgui.Register( "bricks_server_popupdmenu", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_profile.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( f4Panel, sheetButton )
    if( not IsValid( f4Panel ) ) then return end

    function f4Panel.FillProfile()
        if( not IsValid( self ) ) then return end
        
        self:Clear()
        
        local profileModelBack = vgui.Create( "DPanel", self )
        profileModelBack:Dock( LEFT )
        profileModelBack:DockMargin( 0, 0, 5, 0 )
        profileModelBack:SetWide( (f4Panel:GetWide()-BRICKS_SERVER.DEVCONFIG.MainNavWidth-20-5)/2 )
        local plyName = LocalPlayer():Nick()
        surface.SetFont( "BRICKS_SERVER_Font25" )
        local textX, textY = surface.GetTextSize( plyName )
        local donationRank
        for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
            if( BRICKS_SERVER.Func.IsInGroup( LocalPlayer(), v[1] ) ) then
                donationRank = k
                break
            end
        end

        surface.SetFont( "BRICKS_SERVER_Font20" )
        local donationTextX, donationTextY = surface.GetTextSize( (BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank] or {})[1] or "" )
        donationTextX = donationTextX+10
        local totalW = textX+donationTextX+5
        profileModelBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

            draw.SimpleText( plyName, "BRICKS_SERVER_Font25", (w/2)-(totalW/2), h-(h/10), BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )

            if( BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank] ) then
                draw.RoundedBox( 5, (w/2)-(totalW/2)+textX+5, h-(h/10)-(donationTextY/2)+1.5, donationTextX, donationTextY, (BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank][3] or BRICKS_SERVER.Func.GetTheme( 5 ))  )
                draw.SimpleText( BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank][1], "BRICKS_SERVER_Font20", (w/2)-(totalW/2)+textX+5+(donationTextX/2), h-(h/10), BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
        end

        local profileModelBack = vgui.Create( "DModelPanel", profileModelBack )
        profileModelBack:Dock( FILL )
        profileModelBack:DockMargin( 10, 10, 10, 10 )
        profileModelBack:SetModel( LocalPlayer():GetModel() or "" )
        function profileModelBack:LayoutEntity( Entity ) return end

        local dataToShow = {
            [1] = { BRICKS_SERVER.Func.L( "name" ), LocalPlayer():Nick() },
            [2] = { BRICKS_SERVER.Func.L( "steamID64" ), LocalPlayer():SteamID64() },
            [3] = { BRICKS_SERVER.Func.L( "donationRank" ), (BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank] or {})[1] or BRICKS_SERVER.Func.L( "none" ) },
            [4] = { BRICKS_SERVER.Func.L( "staffRank" ), BRICKS_SERVER.Func.GetAdminGroup( LocalPlayer() ) }
        }

        if( DarkRP ) then
            table.insert( dataToShow, { BRICKS_SERVER.Func.L( "currentJob" ), LocalPlayer():getDarkRPVar( "job" ) or BRICKS_SERVER.Func.L( "none" ) } )
            table.insert( dataToShow, { BRICKS_SERVER.Func.L( "wallet" ), DarkRP.formatMoney( LocalPlayer():getDarkRPVar( "money" ) or 0 ) } )
        end
    
        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "levelling" ) ) then
            table.insert( dataToShow, { BRICKS_SERVER.Func.L( "level" ), BRS_LEVEL or 0 } )
            table.insert( dataToShow, { BRICKS_SERVER.Func.L( "experience" ), string.Comma( math.Round( BRS_EXPERIENCE or 0 ) ) } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "default", "currencies" ) ) then
            for k, v in pairs( BRICKS_SERVER.CONFIG.CURRENCIES or {} ) do
                if( not BRICKS_SERVER.DEVCONFIG.Currencies["custom_" .. k] ) then continue end

                local currencyTable = BRICKS_SERVER.DEVCONFIG.Currencies["custom_" .. k]

                table.insert( dataToShow, { v.Name, currencyTable.formatFunction( currencyTable.getFunction( LocalPlayer() ) or 0 ) } )
            end
        end
        
        local profileInfoBack = vgui.Create( "DPanel", self )
        profileInfoBack:Dock( FILL )
        local initialSpacer = 50
        local spacing = 30
        profileInfoBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

            for k, v in ipairs( dataToShow ) do
                local pos = k
                if( k % 2 == 0 ) then
                    pos = k-1
                    draw.SimpleText( v[1], "BRICKS_SERVER_Font25", (w/4)*3, initialSpacer+(spacing*(pos-1)), BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                    draw.SimpleText( v[2], "BRICKS_SERVER_Font20", (w/4)*3, initialSpacer+(spacing*(pos-1))+20, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                else
                    draw.SimpleText( v[1], "BRICKS_SERVER_Font25", (w/4)*1, initialSpacer+(spacing*(pos-1)), BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                    draw.SimpleText( v[2], "BRICKS_SERVER_Font20", (w/4)*1, initialSpacer+(spacing*(pos-1))+20, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end
            end
        end
    end
    f4Panel.FillProfile()

    hook.Add( "OnPlayerChangedTeam", "BRS.OnPlayerChangedTeam.F4Profile", function()
        timer.Simple( 1, function()
            -- SUNSET PERF 22/12/2026 : pas menu ferme, sa reouverture refait deja le profil (cl_main.lua)
            if( IsValid( f4Panel ) and f4Panel:IsVisible() and f4Panel.FillProfile ) then
                f4Panel.FillProfile()
            end
        end )
    end )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_profile", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_raritybox.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:SetRarityName( rarityName, direction, rarityInfo )
	self:Clear()

	self.rarityInfo = rarityInfo or BRICKS_SERVER.Func.GetRarityInfo( rarityName )

	if( not self.rarityInfo ) then return end

	self.rarityType = self.rarityInfo[2]

	if( (self.rarityType == "Gradient" or self.rarityType == "Fade") and (not self.rarityInfo[3] or #self.rarityInfo[3] <= 1) ) then
		self.rarityType = "SolidColor"
	end

	if( self.rarityType == "Gradient" or self.rarityType == "Rainbow" ) then
		self.colorPanel = vgui.Create( "bricks_server_gradientanim", self )
		self.colorPanel:SetPos( 0, 0 )
		self.colorPanel:SetSize( self:GetSize() )

		if( direction ) then
			self.colorPanel:SetDirection( direction )
		end
		
		if( self.rarityType == "Rainbow" ) then
			self.colorPanel:TasteTheRainbow()
		else
			self.colorPanel:SetColors( unpack( self.rarityInfo[3] ) )
		end

		self.colorPanel:StartAnim()
	else
		local panelColors
		if( self.rarityType == "Fade" ) then
			panelColors = self.rarityInfo[3]
		else
			panelColors = { self.rarityInfo[3] }
		end

		local fadeTime = 3
		local changeTime, currentColor, nextColor = CurTime()+fadeTime, 1, 2

		self.colorPanel = vgui.Create( "DPanel", self )
		self.colorPanel:SetPos( 0, 0 )
		self.colorPanel:SetSize( self:GetSize() )
		self.colorPanel.Paint = function( self2, w, h )
			local panelColor = panelColors[1]
			if( self.rarityType == "Fade" ) then
				if( CurTime() >= changeTime ) then
					changeTime, currentColor, nextColor = CurTime()+fadeTime, nextColor, ((panelColors[nextColor+1] and nextColor+1) or 1)
				end

				local curColor, nextColor = panelColors[currentColor], panelColors[nextColor]
				local percent = (fadeTime-(changeTime-CurTime()))/fadeTime

				panelColor = Color( Lerp( percent, curColor.r, nextColor.r ), Lerp( percent, curColor.g, nextColor.g ), Lerp( percent, curColor.b, nextColor.b ) )
			end
			
			if( self.cornerRadius > 0 ) then
				draw.RoundedBox( self.cornerRadius, (self.roundedBoxX or 0), (self.roundedBoxY or 0), (self.roundedBoxW or w), (self.roundedBoxH or h), panelColor )
			else
				surface.SetDrawColor( panelColor )
				surface.DrawRect( (self.roundedBoxX or 0), (self.roundedBoxY or 0), (self.roundedBoxW or w), (self.roundedBoxH or h) )
			end
		end
	end
end

function PANEL:SetRarityInfo( rarityInfo, direction )
	self:SetRarityName( false, direction, rarityInfo )
end

function PANEL:OnSizeChanged( w, h )
	if( IsValid( self.colorPanel ) ) then
		self.colorPanel:SetSize( w, h )
	end
end

function PANEL:SetCornerRadius( cornerRadius )
	self.cornerRadius = cornerRadius

	if( self.rarityType != "Gradient" and self.rarityType != "Rainbow" ) then return end

    self.colorPanel:SetCornerRadius( cornerRadius )
end

function PANEL:SetRoundedBoxDimensions( roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH )
	self.roundedBoxX, self.roundedBoxY, self.roundedBoxW, self.roundedBoxH = roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH

	if( self.rarityType != "Gradient" and self.rarityType != "Rainbow" ) then return end

	self.colorPanel:SetRoundedBoxDimensions( roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_raritybox", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_rounded_avatar.lua",[=[
local PANEL = {}

function PANEL:Init()
	self.avatar = vgui.Create( "AvatarImage", self )
	self.avatar:SetPaintedManually( true )
end

function PANEL:PerformLayout()
	self.avatar:SetSize( self:GetWide(), self:GetTall() )
end

function PANEL:SetPlayer( ply, size )
	self.avatar:SetPlayer( ply, size )
end

function PANEL:SetSteamID( steamID, size )
	self.avatar:SetSteamID( steamID, size )
end

-- Credits: https://github.com/Facepunch/garrysmod/blob/master/garrysmod/lua/includes/modules/draw.lua, https://gist.github.com/MysteryPancake/e8d367988ef05e59843f669566a9a59f

local whiteColor = Color( 255, 255, 255 )
local renderTarget, previousRenderTarget
function PANEL:Paint( w, h )
	if( not renderTarget ) then
		renderTarget = GetRenderTargetEx( "BRS_GRADIENT_ROUNDEDAVATAR", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_NONE, 2, CREATERENDERTARGETFLAGS_UNFILTERABLE_OK, IMAGE_FORMAT_RGBA8888 )
	end

	if( not previousRenderTarget ) then
		previousRenderTarget = render.GetRenderTarget() 
	end

	render.PushRenderTarget( renderTarget )
	render.OverrideAlphaWriteEnable( true, true )
	render.Clear( 0, 0, 0, 0 ) 

	self.avatar:PaintManual()

	--Draw the mask
	render.OverrideBlendFunc( true, BLEND_ZERO, BLEND_SRC_ALPHA, BLEND_DST_ALPHA, BLEND_ZERO )
	draw.RoundedBox( (self.rounded or 0), 0, 0, w, h, whiteColor )
	render.OverrideBlendFunc( false )
	render.OverrideAlphaWriteEnable( false )
	render.PopRenderTarget() 

	--Update material
	BRICKS_SERVER.MaskMaterial:SetTexture( "$basetexture", renderTarget )

	--Clear material for upcoming draw calls
	draw.NoTexture()

	surface.SetDrawColor( 255, 255, 255, 255 ) 
	surface.SetMaterial( BRICKS_SERVER.MaskMaterial ) 
	render.SetMaterial( BRICKS_SERVER.MaskMaterial )
	render.DrawScreenQuad() 
end
 
vgui.Register( "bricks_server_rounded_avatar", PANEL )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_scrollpanel.lua",[=[
local PANEL = {}

AccessorFunc( PANEL, "Padding", "Padding" )
AccessorFunc( PANEL, "pnlCanvas", "Canvas" )

function PANEL:Init()

	self.pnlCanvas = vgui.Create( "Panel", self )
	self.pnlCanvas.OnMousePressed = function( self, code ) self:GetParent():OnMousePressed( code ) end
	self.pnlCanvas:SetMouseInputEnabled( true )
	self.pnlCanvas.PerformLayout = function( pnl )

		self:PerformLayoutInternal()
		self:InvalidateParent()

	end

	-- Create the scroll bar
	self.VBar = vgui.Create( "DVScrollBar", self )
	self.VBar:Dock( RIGHT )
	self.VBar:SetWide( 0 )

	self:SetPadding( 0 )
	self:SetMouseInputEnabled( true )

	-- This turns off the engine drawing
	self:SetPaintBackgroundEnabled( false )
	self:SetPaintBorderEnabled( false )
	self:SetPaintBackground( false )

end

function PANEL:AddItem( pnl )

	pnl:SetParent( self:GetCanvas() )

end

function PANEL:OnChildAdded( child )

	self:AddItem( child )

end

function PANEL:SizeToContents()

	self:SetSize( self.pnlCanvas:GetSize() )

end

function PANEL:GetVBar()

	return self.VBar

end

function PANEL:GetCanvas()

	return self.pnlCanvas

end

function PANEL:InnerWidth()

	return self:GetCanvas():GetWide()

end

function PANEL:Rebuild()

	self:GetCanvas():SizeToChildren( false, true )

	-- Although this behaviour isn't exactly implied, center vertically too
	if ( self.m_bNoSizing && self:GetCanvas():GetTall() < self:GetTall() ) then

		self:GetCanvas():SetPos( 0, ( self:GetTall() - self:GetCanvas():GetTall() ) * 0.5 )

	end

end

function PANEL:OnMouseWheeled( dlta )

	return self.VBar:OnMouseWheeled( dlta )

end

function PANEL:OnVScroll( iOffset )

	self.pnlCanvas:SetPos( 0, iOffset )

end

function PANEL:ScrollToChild( panel )

	self:InvalidateLayout( true )

	local x, y = self.pnlCanvas:GetChildPosition( panel )
	local w, h = panel:GetSize()

	y = y + h * 0.5
	y = y - self:GetTall() * 0.5

	self.VBar:AnimateTo( y, 0.5, 0, 0.5 )

end

-- Avoid an infinite loop
function PANEL:PerformLayoutInternal()

	local Tall = self.pnlCanvas:GetTall()
	local Wide = self:GetWide()
	local YPos = 0

	self:Rebuild()

	self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
	YPos = self.VBar:GetOffset()

	if ( self.VBar.Enabled ) then Wide = Wide - self.VBar:GetWide() end

	self.pnlCanvas:SetPos( 0, YPos )
	self.pnlCanvas:SetWide( Wide )

	self:Rebuild()

	if ( Tall != self.pnlCanvas:GetTall() ) then
		self.VBar:SetScroll( self.VBar:GetScroll() ) -- Make sure we are not too far down!
	end

end

function PANEL:PerformLayout()

	self:PerformLayoutInternal()

end

function PANEL:Clear()

	return self.pnlCanvas:Clear()

end

derma.DefineControl( "bricks_server_scrollpanel", "", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_scrollpanel_bar.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "Padding", "Padding" )
AccessorFunc( PANEL, "pnlCanvas", "Canvas" )

function PANEL:Init()

	self.pnlCanvas = vgui.Create( "Panel", self )
	self.pnlCanvas.OnMousePressed = function( self, code ) self:GetParent():OnMousePressed( code ) end
	self.pnlCanvas:SetMouseInputEnabled( true )
	self.pnlCanvas.PerformLayout = function( pnl )

		self:PerformLayout()
		self:InvalidateParent()

	end

	-- Create the scroll bar
	self.VBar = vgui.Create( "bricks_server_dvscrollbar", self )
	self.VBar:Dock( RIGHT )

	self:SetPadding( 0 )
	self:SetMouseInputEnabled( true )

	-- This turns off the engine drawing
	self:SetPaintBackgroundEnabled( false )
	self:SetPaintBorderEnabled( false )
	self:SetPaintBackground( false )

end

function PANEL:SetBarBackColor( color )
	self.VBar.backColor = color
end

function PANEL:SetBarColor( color )
	self.VBar.barColor = color
end

function PANEL:SetBarDownColor( color )
	self.VBar.barDownColor = color
end

function PANEL:AddItem( pnl )

	pnl:SetParent( self:GetCanvas() )

end

function PANEL:OnChildAdded( child )

	self:AddItem( child )

end

function PANEL:SizeToContents()

	self:SetSize( self.pnlCanvas:GetSize() )

end

function PANEL:GetVBar()

	return self.VBar

end

function PANEL:GetCanvas()

	return self.pnlCanvas

end

function PANEL:InnerWidth()

	return self:GetCanvas():GetWide()

end

function PANEL:Rebuild()

	self:GetCanvas():SizeToChildren( false, true )

	-- Although this behaviour isn't exactly implied, center vertically too
	if ( self.m_bNoSizing && self:GetCanvas():GetTall() < self:GetTall() ) then

		self:GetCanvas():SetPos( 0, ( self:GetTall() - self:GetCanvas():GetTall() ) * 0.5 )

	end

end

function PANEL:OnMouseWheeled( dlta )

	return self.VBar:OnMouseWheeled( dlta )

end

function PANEL:OnVScroll( iOffset )

	self.pnlCanvas:SetPos( 0, iOffset )

end

function PANEL:ScrollToChild( panel )

	self:PerformLayout()

	local x, y = self.pnlCanvas:GetChildPosition( panel )
	local w, h = panel:GetSize()

	y = y + h * 0.5
	y = y - self:GetTall() * 0.5

	self.VBar:AnimateTo( y, 0.5, 0, 0.5 )

end

function PANEL:PerformLayout()
	local Tall = self.pnlCanvas:GetTall()
	local Wide = self:GetWide()
	local YPos = 0

	self:Rebuild()

	self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
	YPos = self.VBar:GetOffset()

	if ( self.VBar.Enabled ) then Wide = Wide - self.VBar:GetWide() end

	self.pnlCanvas:SetPos( 0, YPos )
	self.pnlCanvas:SetWide( Wide )

	self:Rebuild()

	if ( Tall != self.pnlCanvas:GetTall() ) then
		self.VBar:SetScroll( self.VBar:GetScroll() ) -- Make sure we are not too far down!
	end
end

function PANEL:Clear()

	return self.pnlCanvas:Clear()

end

derma.DefineControl( "bricks_server_scrollpanel_bar", "", PANEL, "DPanel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_search.lua",[=[

local PANEL = {}

local strAllowedNumericCharacters = "1234567890.-"

AccessorFunc( PANEL, "m_bAllowEnter", "EnterAllowed", FORCE_BOOL )
AccessorFunc( PANEL, "m_bUpdateOnType", "UpdateOnType", FORCE_BOOL ) -- Update the convar as we type
AccessorFunc( PANEL, "m_bNumeric", "Numeric", FORCE_BOOL )
AccessorFunc( PANEL, "m_bHistory", "HistoryEnabled", FORCE_BOOL )
AccessorFunc( PANEL, "m_bDisableTabbing", "TabbingDisabled", FORCE_BOOL )

AccessorFunc( PANEL, "m_FontName", "Font" )
AccessorFunc( PANEL, "m_bBorder", "DrawBorder" )
AccessorFunc( PANEL, "m_bBackground", "PaintBackground" )
AccessorFunc( PANEL, "m_bBackground", "DrawBackground" ) -- Deprecated

AccessorFunc( PANEL, "m_colText", "TextColor" )
AccessorFunc( PANEL, "m_hintText", "HintText" )
AccessorFunc( PANEL, "m_colHighlight", "HighlightColor" )
AccessorFunc( PANEL, "m_colCursor", "CursorColor" )

AccessorFunc( PANEL, "m_colPlaceholder", "PlaceholderColor" )
AccessorFunc( PANEL, "m_txtPlaceholder", "PlaceholderText" )

Derma_Install_Convar_Functions( PANEL )

function PANEL:Init()

	self:SetHistoryEnabled( false )
	self.History = {}
	self.HistoryPos = 50

	--
	-- We're going to draw these ourselves in
	-- the skin system - so disable them here.
	-- This will leave it only drawing text.
	--
	self:SetPaintBorderEnabled( false )
	self:SetPaintBackgroundEnabled( false )

	--
	-- These are Lua side commands
	-- Defined above using AccessorFunc
	--
	self:SetDrawBorder( true )
	self:SetPaintBackground( true )
	self:SetEnterAllowed( true )
	self:SetUpdateOnType( false )
	self:SetNumeric( false )
	self:SetAllowNonAsciiCharacters( true )

	-- Nicer default height
	self:SetTall( 20 )

	-- Clear keyboard focus when we click away
	self.m_bLoseFocusOnClickAway = true

	-- Beam Me Up Scotty
	self:SetCursor( "beam" )

	self:SetFont( "BRICKS_SERVER_Font25" )
	self:SetText( "" )
	self:SetTextColor( Color( 255, 255, 255, 20 ) )
	self:SetCursorColor( Color( 255, 255, 255 ) )
	self:DockMargin( 10, 0, 0, 0 )
end

function PANEL:IsEditing()
	return self == vgui.GetKeyboardFocus()
end

function PANEL:OnKeyCodeTyped( code )

	self:OnKeyCode( code )

	if ( code == KEY_ENTER && !self:IsMultiline() && self:GetEnterAllowed() ) then

		if ( IsValid( self.Menu ) ) then
			self.Menu:Remove()
		end

		self:FocusNext()
		self:OnEnter()
		self.HistoryPos = 0

	end

	if ( self.m_bHistory || IsValid( self.Menu ) ) then

		if ( code == KEY_UP ) then
			self.HistoryPos = self.HistoryPos - 1
			self:UpdateFromHistory()
		end

		if ( code == KEY_DOWN || code == KEY_TAB ) then
			self.HistoryPos = self.HistoryPos + 1
			self:UpdateFromHistory()
		end

	end

end

function PANEL:OnKeyCode( code )
end

function PANEL:ApplySchemeSettings()

	self:SetFontInternal( self.m_FontName )

	derma.SkinHook( "Scheme", "TextEntry", self )

end

function PANEL:GetTextColor()

	return self.m_colText || self:GetSkin().colTextEntryText

end

function PANEL:GetHintText()

	return self.m_hintText

end

function PANEL:GetPlaceholderColor()

	return self.m_colPlaceholder || self:GetSkin().colTextEntryTextPlaceholder

end

function PANEL:GetHighlightColor()

	return self.m_colHighlight || self:GetSkin().colTextEntryTextHighlight

end

function PANEL:GetCursorColor()

	return self.m_colCursor || self:GetSkin().colTextEntryTextCursor

end

function PANEL:UpdateFromHistory()

	if ( IsValid( self.Menu ) ) then
		return self:UpdateFromMenu()
	end

	local pos = self.HistoryPos
	-- Is the Pos within bounds?
	if ( pos < 0 ) then pos = #self.History end
	if ( pos > #self.History ) then pos = 0 end

	local text = self.History[ pos ]
	if ( !text ) then text = "" end

	self:SetText( text )
	self:SetCaretPos( text:len() )

	self:OnTextChanged()

	self.HistoryPos = pos

end

function PANEL:UpdateFromMenu()

	local pos = self.HistoryPos
	local num = self.Menu:ChildCount()

	self.Menu:ClearHighlights()

	if ( pos < 0 ) then pos = num end
	if ( pos > num ) then pos = 0 end

	local item = self.Menu:GetChild( pos )
	if ( !item ) then
		self:SetText( "" )
		self.HistoryPos = pos
		return
	end

	self.Menu:HighlightItem( item )

	local txt = item:GetText()

	self:SetText( txt )
	self:SetCaretPos( txt:len() )

	self:OnTextChanged( true )

	self.HistoryPos = pos

end

function PANEL:OnTextChanged( noMenuRemoval )

	self.HistoryPos = 0

	if ( self:GetUpdateOnType() ) then
		self:UpdateConvarValue()
		self:OnValueChange( self:GetText() )
	end

	if ( IsValid( self.Menu ) && !noMenuRemoval ) then
		self.Menu:Remove()
	end

	local tab = self:GetAutoComplete( self:GetText() )
	if ( tab ) then
		self:OpenAutoComplete( tab )
	end

	self:OnChange()

end

function PANEL:OnChange()
end

function PANEL:OpenAutoComplete( tab )

	if ( !tab ) then return end
	if ( #tab == 0 ) then return end

	self.Menu = DermaMenu()

	for k, v in pairs( tab ) do

		self.Menu:AddOption( v, function() self:SetText( v ) self:SetCaretPos( v:len() ) self:RequestFocus() end )

	end

	local x, y = self:LocalToScreen( 0, self:GetTall() )
	self.Menu:SetMinimumWidth( self:GetWide() )
	self.Menu:Open( x, y, true, self )
	self.Menu:SetPos( x, y )
	self.Menu:SetMaxHeight( ( ScrH() - y ) - 10 )

end

local Alpha = 20
function PANEL:Think()

	self:ConVarStringThink()

	if( self:IsEditing() and Alpha != 255 ) then
		Alpha = math.Clamp( Alpha+20, 20, 255 )
	elseif( not self:IsEditing() and Alpha != 20 ) then
		Alpha = math.Clamp( Alpha-20, 20, 255 )
	end

	if( self:GetTextColor() != Color( 255, 255, 255, 255 ) or self:GetTextColor() != Color( 255, 255, 255, 20 ) ) then
		self:SetTextColor( Color( 255, 255, 255, Alpha ) )
	end
end

function PANEL:OnEnter()

	-- For override
	self:UpdateConvarValue()
	self:OnValueChange( self:GetText() )

end

function PANEL:UpdateConvarValue()

	-- This only kicks into action if this variable has
	-- a ConVar associated with it.
	self:ConVarChanged( self:GetValue() )

end

function PANEL:Paint( w, h )
	local panel = self

	if ( panel.GetPlaceholderText && panel.GetPlaceholderColor && panel:GetPlaceholderText() && panel:GetPlaceholderText():Trim() != "" && panel:GetPlaceholderColor() && ( !panel:GetText() || panel:GetText() == "" ) ) then

		local oldText = panel:GetText()

		local str = panel:GetPlaceholderText()
		if ( str:StartWith( "#" ) ) then str = str:sub( 2 ) end
		str = language.GetPhrase( str )

		panel:SetText( str )
		panel:DrawTextEntryText( panel:GetPlaceholderColor(), panel:GetHighlightColor(), panel:GetCursorColor() )
		panel:SetText( oldText )

		return
	end

	panel:DrawTextEntryText( panel:GetTextColor(), panel:GetHighlightColor(), panel:GetCursorColor() )

	if( not self:IsEditing() and self:GetText() == "" ) then
		draw.SimpleText( (self.backText or BRICKS_SERVER.Func.L( "search" )), self:GetFont(), 0, h/2, (self.backTextColor or Color( 255, 255, 255, 20 )), 0, TEXT_ALIGN_CENTER )
	end
end

function PANEL:PerformLayout()

	derma.SkinHook( "Layout", "TextEntry", self )

end

function PANEL:SetValue( strValue )

	-- Don't update if we're typing into it!
	-- I'm sure a lot of people will want to reverse this behaviour :(
	if ( vgui.GetKeyboardFocus() == self ) then return end

	local CaretPos = self:GetCaretPos()

	self:SetText( strValue )
	self:OnChange( strValue )

	self:SetCaretPos( CaretPos )

end

function PANEL:OnValueChange( strValue )
	-- For Override
end

function PANEL:CheckNumeric( strValue )

	-- Not purely numeric, don't run the check
	if ( !self:GetNumeric() ) then return false end

	-- God I hope numbers look the same in every language
	if ( !string.find( strAllowedNumericCharacters, strValue, 1, true ) ) then

		-- Noisy Error?
		return true

	end

	return false

end

function PANEL:SetDisabled( bDisabled )
	self:SetEnabled( !bDisabled )
end

function PANEL:GetDisabled( bDisabled )
	return !self:IsEnabled()
end

function PANEL:AllowInput( strValue )

	-- This is layed out like this so you can easily override and
	-- either keep or remove this numeric check.
	if ( self:CheckNumeric( strValue ) ) then return true end

end

function PANEL:SetEditable( b )

	self:SetKeyboardInputEnabled( b )
	self:SetMouseInputEnabled( b )

end

function PANEL:OnGetFocus()

	--
	-- These hooks are here for the sake of things like the spawn menu
	-- which don't have key focus until you click on one of the text areas.
	--
	-- If you make a control for the spawnmenu that requires keyboard input
	-- You should have these 3 functions in your panel, so it can handle it.
	--

	hook.Run( "OnTextEntryGetFocus", self )

end

function PANEL:OnLoseFocus()

	self:UpdateConvarValue()

	hook.Call( "OnTextEntryLoseFocus", nil, self )

end

function PANEL:OnMousePressed( mcode )

	self:OnGetFocus()

end

function PANEL:AddHistory( txt )

	if ( !txt || txt == "" ) then return end

	table.RemoveByValue( self.History, txt )
	table.insert( self.History, txt )

end

function PANEL:GetAutoComplete( txt )
	-- for override. Return a table of strings.
end

function PANEL:GetInt()

	return math.floor( tonumber( self:GetText() ) + 0.5 )

end

function PANEL:GetFloat()

	return tonumber( self:GetText() )

end

derma.DefineControl( "bricks_server_search", "A simple TextEntry control", PANEL, "TextEntry" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_searchbar.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.search = vgui.Create( "bricks_server_search", self )
    self.search:Dock( FILL )
    self.search.OnChange = function()
        if( self.OnChange ) then
            self.OnChange()
        end
    end
    self.search.OnEnter = function()
        if( self.OnEnter ) then
            self.OnEnter()
        end
    end

    self:SetCornerRadius( 5 )
    self:SetRoundedCorners( true, true, true, true )
end

function PANEL:SetValue( val )
    return self.search:SetValue( val )
end

function PANEL:GetValue()
    return self.search:GetValue()
end

function PANEL:SetBackColor( color )
    self.backColor = color
end

function PANEL:SetHighlightColor( color )
    self.highlightColor = color
end

function PANEL:SetCornerRadius( cornerRadius )
    self.cornerRadius = cornerRadius
end

function PANEL:SetRoundedCorners( roundTopLeft, roundTopRight, roundBottomLeft, roundBottomRight )
    self.roundTopLeft, self.roundTopRight, self.roundBottomLeft, self.roundBottomRight = roundTopLeft, roundTopRight, roundBottomLeft, roundBottomRight
end

local search = Material( "materials/bricks_server/search.png" )
local alpha, alpha2 = 0, 20
function PANEL:Paint( w, h )
    draw.RoundedBoxEx( self.cornerRadius, 0, 0, w, h, (self.backColor or BRICKS_SERVER.Func.GetTheme( 3 )), self.roundTopLeft, self.roundTopRight, self.roundBottomLeft, self.roundBottomRight )

    if( self.search:IsEditing() ) then
        alpha = math.Clamp( alpha+5, 0, 100 )
        alpha2 = math.Clamp( alpha2+20, 20, 255 )
    else
        alpha = math.Clamp( alpha-5, 0, 100 )
        alpha2 = math.Clamp( alpha2-20, 20, 255 )
    end
    
    surface.SetAlphaMultiplier( alpha/255 )
    draw.RoundedBoxEx( self.cornerRadius, 0, 0, w, h, (self.highlightColor or BRICKS_SERVER.Func.GetTheme( 2 )), self.roundTopLeft, self.roundTopRight, self.roundBottomLeft, self.roundBottomRight )
    surface.SetAlphaMultiplier( 1 )

    surface.SetDrawColor( 255, 255, 255, alpha2 )
    surface.SetMaterial( search )
    local size = 24
    surface.DrawTexturedRect( w-size-(h-size)/2, (h-size)/2, size, size )
end

vgui.Register( "bricks_server_searchbar", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_settings.lua",[=[
local PANEL = {}

function PANEL:FillSettings()
    self:Clear()

    for k, v in pairs( BRICKS_SERVER.BASECLIENTCONFIG ) do
        local type = v[2] or ""
        if( type == "string" or type == "number" or type == "bind" or type == "bool" ) then
            local displayValue = BRICKS_SERVER.Func.GetClientConfig( k ) or BRICKS_SERVER.Func.L( "emptyValue" )
            if( type == "bind" and BRICKS_SERVER.DEVCONFIG.KEY_BINDS[displayValue] ) then
                displayValue = string.upper( BRICKS_SERVER.DEVCONFIG.KEY_BINDS[displayValue] )
            elseif( type == "bool" ) then
                displayValue = string.upper( tostring( BRICKS_SERVER.Func.GetClientConfig( k ) or false ) )
            end

            local variableBack = vgui.Create( "DPanel", self )
            variableBack:Dock( TOP )
            variableBack:DockMargin( 0, 0, 0, 5 )
            variableBack:SetTall( 65 )
            variableBack:DockPadding( 0, 0, 30, 0 )
            variableBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                draw.SimpleText( v[1] or k, "BRICKS_SERVER_Font33", 15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                draw.SimpleText( displayValue, "BRICKS_SERVER_Font20", 18, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end

            local variableAction = vgui.Create( "DButton", variableBack )
            variableAction:SetPos( 0, 0 )
            variableAction:SetSize( (ScrW()*0.6)-BRICKS_SERVER.DEVCONFIG.MainNavWidth-20, variableBack:GetTall() )
            variableAction:SetText( "" )
            local changeAlpha = 0
            variableAction.Paint = function( self2, w, h ) 
                if( self2:IsDown() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 125 )
                elseif( self2:IsHovered() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
                else
                    changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
                end

                surface.SetAlphaMultiplier( changeAlpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
                surface.SetAlphaMultiplier( 1 )
            end
            variableAction.DoClick = function( self2 )
                if( type == "bind" ) then
                    self2:RequestFocus()
                    displayValue = BRICKS_SERVER.Func.L( "pressKey" )
                elseif( type == "bool" ) then
                    BRICKS_SERVER.Func.ChangeClientConfig( k, not (BRICKS_SERVER.Func.GetClientConfig( k ) or false) )
                    self:FillSettings()
                elseif( type == "number" ) then
                    BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newValueQuery" ), BRICKS_SERVER.Func.GetClientConfig( k ) or 0, function( number ) 
                        BRICKS_SERVER.Func.ChangeClientConfig( k, number )
                        self:FillSettings()
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
                elseif( type == "string" ) then
                    BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newValueQuery" ), BRICKS_SERVER.Func.GetClientConfig( k ) or "", function( text ) 
                        BRICKS_SERVER.Func.ChangeClientConfig( k, text )
                        self:FillSettings()
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
                end
            end

            if( type == "bind" ) then
                variableAction.OnKeyCodeReleased = function( self, text )
                    BRICKS_SERVER.Func.ChangeClientConfig( k, text )
                    self:FocusNext()
                    displayValue = BRICKS_SERVER.Func.GetClientConfig( k ) or BRICKS_SERVER.Func.L( "emptyValue" )
                    if( BRICKS_SERVER.DEVCONFIG.KEY_BINDS[displayValue] ) then
                        displayValue = string.upper( BRICKS_SERVER.DEVCONFIG.KEY_BINDS[displayValue] )
                    end
                end
            end
        end
    end
end

function PANEL:Init()
    self:FillSettings()
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_settings", PANEL, "bricks_server_scrollpanel" )]=])

