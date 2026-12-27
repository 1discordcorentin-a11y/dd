-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_44abdc976eed.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_general.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel()
    function self.RefreshPanel()
        self:Clear()

        self.slots = nil
        if( self.grid and IsValid( self.grid ) ) then
            self.grid:Remove()
        end

        BRICKS_SERVER.Func.FillVariableConfigs( self, "GENERAL", "GENERAL", { ["Admin Permissions"] = { function()
            BRICKS_SERVER.Func.CreateGroupEditor( (BS_ConfigCopyTable.GENERAL.AdminPermissions or {}), function( userGroups ) 
                BS_ConfigCopyTable.GENERAL.AdminPermissions = userGroups or {}
                self.RefreshPanel()
                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
            end, function() end, true )
        end, BRICKS_SERVER.Func.L( "xAdminGroups", table.Count( BS_ConfigCopyTable.GENERAL.AdminPermissions or {} ) ) } } )
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_general", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_groups.lua",[=[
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
    local textX, textY = surface.GetTextSize( "Create Group" )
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

        draw.SimpleText( "Create Group", "BRICKS_SERVER_Font20", 12+iconSize+5, h/2, BRICKS_SERVER.Func.GetTheme( 6, 20+(235*(alpha/255)) ), 0, TEXT_ALIGN_CENTER )
    end
    createNewButton.DoClick = function()
        BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newGroupName" ), BRICKS_SERVER.Func.L( "groupName" ), function( text ) 
            for key, val in pairs( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Groups ) do
                if( val[1] == text ) then
                    BRICKS_SERVER.Func.CreateTopNotification( BRICKS_SERVER.Func.L( "groupAlreadyExists" ), 3, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
                    return
                end
            end
            
            table.insert( BS_ConfigCopyTable.GENERAL.Groups, { text, {} } )
            self:Refresh()
            BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
        end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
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

    local slotsWide = 3
    self.spacing = 10
    local gridWide = self.panelWide-50-10-self.spacing
    self.slotWide, self.slotTall = (gridWide-((slotsWide-1)*self.spacing))/slotsWide, 60+10+40+10+60

    self.slotPanels = {}
    for i = 1, slotsWide do
        self.slotPanels[i] = vgui.Create( "DPanel", self.scrollPanel )
        self.slotPanels[i]:SetPos( ((i-1)*(self.slotWide+self.spacing)), 0 )
        self.slotPanels[i]:SetSize( self.slotWide, 0 )
        self.slotPanels[i].slotCount = 0
        self.slotPanels[i].Paint = function() end
    end

    self:Refresh()
end

function PANEL:Refresh()
    local removeMat = Material( "materials/bricks_server/delete.png" )
    local editMat = Material( "materials/bricks_server/edit.png" )
    local upMat = Material( "materials/bricks_server/up.png" )
    local downMat = Material( "materials/bricks_server/down.png" )

    for k, v in ipairs( self.slotPanels ) do
        v:Clear()
        v:SetTall( 0 )
        v.slotCount = 0
    end

    for k, v in ipairs( BS_ConfigCopyTable.GENERAL.Groups ) do
        if( self.searchBar:GetValue() != "" and not string.find( string.lower( v[1] ), string.lower( self.searchBar:GetValue() ) ) ) then
            continue
        end

        local slotParent = self.slotPanels[1]
        for key, val in ipairs( self.slotPanels ) do
            if( val.slotCount < slotParent.slotCount ) then
                slotParent = val
                break
            end
        end

        slotParent.slotCount = slotParent.slotCount+1
        slotParent.targetHeight = slotParent:GetTall()+self.slotTall+(slotParent.slotCount == 1 and 0 or self.spacing)
        slotParent:SetTall( slotParent.targetHeight )

        surface.SetFont( "BRICKS_SERVER_Font25" )
        local headerX, headerY = surface.GetTextSize( v[1] )

        local groupCount = table.Count( v[2] )
        surface.SetFont( "BRICKS_SERVER_Font17" )
        local groupX, groupY = surface.GetTextSize( groupCount .. " User Group" .. (groupCount != 1 and "s" or "") )

        local contentH = headerY+groupY-10

        local topH = 60
        local groupBack = vgui.Create( "DPanel", slotParent )
        groupBack:Dock( TOP )
        groupBack:DockMargin( 0, 0, 0, self.spacing )
        groupBack:DockPadding( 0, topH, 0, 0 )
        groupBack:SetTall( self.slotTall )
        groupBack.targetHeight = self.slotTall
        groupBack.Paint = function( self2, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

            draw.RoundedBoxEx( 8, 0, 0, w, topH, BRICKS_SERVER.Func.GetTheme( 3 ), true, true, false, false )
            draw.RoundedBoxEx( 8, 0, 0, w, topH, BRICKS_SERVER.Func.GetTheme( 1, 75 ), true, true, false, false )

            draw.SimpleText( v[1] .. " - " .. k, "BRICKS_SERVER_Font25", w/2, (topH/2)-(contentH/2)-4, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
            draw.SimpleText( groupCount .. " User Group" .. (groupCount != 1 and "s" or ""), "BRICKS_SERVER_Font17", w/2, (topH/2)+(contentH/2), BRICKS_SERVER.Func.GetTheme( 6, 75 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
        end

        local actionBack = vgui.Create( "DPanel", groupBack )
        actionBack:Dock( TOP )
        actionBack:DockMargin( 10, 10, 10, 0 )
        actionBack:SetTall( 40 )
        actionBack:DockPadding( 0, 0, 10, 0 )
        actionBack.Paint = function( self2, w, h ) end
        actionBack.AddButton = function( self2, material, func )
            local button = vgui.Create( "DButton", self2 )
            button:Dock( LEFT )
            button:SetWide( self2:GetTall() )
            button:DockMargin( 0, 0, 5, 0 )
            button:SetText( "" )
            local alpha = 0
            local x, y = 0, 0
            button.Paint = function( self3, w, h )
                local toScreenX, toScreenY = self3:LocalToScreen( 0, 0 )
                if( x != toScreenX or y != toScreenY ) then
                    x, y = toScreenX, toScreenY
                end
        
                if( self3:IsHovered() ) then
                    alpha = math.Clamp( alpha+10, 0, 105 )
                else
                    alpha = math.Clamp( alpha-10, 0, 105 )
                end
        
                draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
                draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 150+alpha ) )
        
                surface.SetMaterial( material )
                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 150+alpha ) )
                local iconSize = 24
                surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
            end
            button.DoClick = function()
                func( x, y, button:GetWide(), button:GetWide() )
            end
        end

        actionBack:AddButton( removeMat, function( x, y, w, h )
            table.remove( BS_ConfigCopyTable.GENERAL.Groups, k )
            self:Refresh()
            BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
        end )
        actionBack:AddButton( editMat, function( x, y, w, h )
            actionBack.Menu = vgui.Create( "bricks_server_dmenu" )
            actionBack.Menu:AddOption( BRICKS_SERVER.Func.L( "editUserGroups" ), function()
                BRICKS_SERVER.Func.CreateGroupEditor( (v[2] or {}), function( userGroups ) 
                    BS_ConfigCopyTable.GENERAL.Groups[k][2] = userGroups or {}
                    self:Refresh()
                    BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                end, function() end, true )
            end )
            actionBack.Menu:AddOption( BRICKS_SERVER.Func.L( "editColor" ), function()
                BRICKS_SERVER.Func.ColorRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newGroupColor" ), (v[3] or BRICKS_SERVER.Func.GetTheme( 5 )), function( color ) 
                    BS_ConfigCopyTable.GENERAL.Groups[k][3] = color or BRICKS_SERVER.Func.GetTheme( 5 )
                    self:Refresh()
                    BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
            end )
            actionBack.Menu:AddOption( BRICKS_SERVER.Func.L( "editName" ), function()
                BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newGroupName" ), (v[1] or "GroupName"), function( text ) 
                    for key, val in pairs( BS_ConfigCopyTable.GENERAL.Groups ) do
                        if( val[1] == text ) then
                            notification.AddLegacy( BRICKS_SERVER.Func.L( "groupAlreadyExists" ), 1, 5 )
                            return
                        end
                    end
                    
                    BS_ConfigCopyTable.GENERAL.Groups[k][1] = text
                    self:Refresh()
                    BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
            end )
            actionBack.Menu:Open()
            actionBack.Menu:SetPos( x+w+5, y+(h/2)-(actionBack.Menu:GetTall()/2) )
        end )
        actionBack:AddButton( downMat, function( x, y, w, h )
            if( k+1 <= #BS_ConfigCopyTable.GENERAL.Groups ) then
                if( BS_ConfigCopyTable.GENERAL.Groups[k+1] ) then
                    BS_ConfigCopyTable.GENERAL.Groups[k] = BS_ConfigCopyTable.GENERAL.Groups[k+1]
                end

                BS_ConfigCopyTable.GENERAL.Groups[k+1] = v
                self:Refresh()
                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
            end
        end )
        actionBack:AddButton( upMat, function( x, y, w, h )
            if( k-1 >= 1 ) then
                if( BS_ConfigCopyTable.GENERAL.Groups[k-1] ) then
                    BS_ConfigCopyTable.GENERAL.Groups[k] = BS_ConfigCopyTable.GENERAL.Groups[k-1]
                end

                BS_ConfigCopyTable.GENERAL.Groups[k-1] = v
                self:Refresh()
                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
            end
        end )

        local rarityBox = vgui.Create( "bricks_server_raritybox", groupBack )
        rarityBox:SetSize( self.slotWide, 10 )
        rarityBox:Dock( BOTTOM )
        rarityBox:SetRarityInfo( (istable( v[3] ) and v[3][1] == "") and v[3] or { "", "SolidColor", (v[3] or BRICKS_SERVER.Func.GetTheme( 5 )) } )
        rarityBox:SetCornerRadius( 8 )
        rarityBox:SetRoundedBoxDimensions( false, -10, false, 20 )

        local userGroupsBack = vgui.Create( "DPanel", groupBack )
        userGroupsBack:Dock( TOP )
        userGroupsBack:DockMargin( 10, 10, 10, 10 )
        userGroupsBack:SetTall( 40 )
        userGroupsBack.Paint = function( self2, w, h ) 
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
        end

        userGroupsBack.expandButton = vgui.Create( "DButton", userGroupsBack )
        userGroupsBack.expandButton:Dock( TOP )
        userGroupsBack.expandButton:SetTall( userGroupsBack:GetTall() )
        userGroupsBack.expandButton:SetText( "" )
        local alpha = 0
        local arrow = Material( "bricks_server/down_16.png" )
        userGroupsBack.expandButton.textureRotation = -90
        userGroupsBack.expandButton.Paint = function( self2, w, h )
            local expanded = userGroupsBack:GetTall() > 40

            if( expanded ) then
                alpha = math.Clamp( alpha+5, 0, 75 )
            elseif( not self2:IsDown() and self2:IsHovered() ) then
                alpha = math.Clamp( alpha+5, 0, 100 )
            else
                alpha = math.Clamp( alpha-5, 0, 100 )
            end

            draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 150 ), true, true, not expanded, not expanded )

            surface.SetAlphaMultiplier( alpha/255 )
            draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), true, true, not expanded, not expanded )
            surface.SetAlphaMultiplier( 1 )

            draw.SimpleText( "Edit User Groups", "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
            surface.SetMaterial( arrow )
            local iconSize = 16
            surface.DrawTexturedRectRotated( w-((h-iconSize)/2)-(iconSize/2), h/2, iconSize, iconSize, math.Clamp( (self2.textureRotation or 0), -90, 0 ) )
        end
        userGroupsBack.expandButton.DoAnim = function( expanding )
            local anim = userGroupsBack.expandButton:NewAnimation( 0.2, 0, -1 )
        
            anim.Think = function( anim, pnl, fraction )
                if( expanding ) then
                    userGroupsBack.expandButton.textureRotation = (1-fraction)*-90
                else
                    userGroupsBack.expandButton.textureRotation = fraction*-90
                end
            end
        end
        userGroupsBack.expandButton.DoClick = function()
            userGroupsBack.Expanded = not userGroupsBack.Expanded

            if( userGroupsBack.Expanded ) then
                groupBack.targetHeight = groupBack.targetHeight+userGroupsBack.expandedExtraH
                slotParent.targetHeight = slotParent.targetHeight+userGroupsBack.expandedExtraH
                userGroupsBack:SizeTo( self.slotWide-20, 40+userGroupsBack.expandedExtraH, 0.2 )
                userGroupsBack.expandButton.DoAnim( true )
            else
                groupBack.targetHeight = groupBack.targetHeight-userGroupsBack.expandedExtraH
                slotParent.targetHeight = slotParent.targetHeight-userGroupsBack.expandedExtraH
                userGroupsBack:SizeTo( self.slotWide-20, 40, 0.2 )
                userGroupsBack.expandButton.DoAnim( false )
            end

            groupBack:SizeTo( self.slotWide, groupBack.targetHeight, 0.2 )
            slotParent:SizeTo( self.slotWide, slotParent.targetHeight, 0.2 )
        end

        userGroupsBack.searchBar = vgui.Create( "DPanel", userGroupsBack )
        userGroupsBack.searchBar:Dock( TOP )
        userGroupsBack.searchBar:SetTall( 30 )
        local search = Material( "materials/bricks_server/search_16.png" )
        local alpha = 0
        userGroupsBack.searchBar.Paint = function( self2, w, h )
            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, 100 ) )
            surface.DrawRect( 0, 0, w, h )
    
            if( self2.entry:IsEditing() ) then
                alpha = math.Clamp( alpha+5, 0, 100 )
            else
                alpha = math.Clamp( alpha-5, 0, 100 )
            end
            
            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2, alpha ) )
            surface.DrawRect( 0, 0, w, h )
        
            surface.SetDrawColor( 255, 255, 255, 20+((alpha/100)*255) )
            surface.SetMaterial( search )
            local size = 16
            surface.DrawTexturedRect( w-size-(h-size)/2, (h-size)/2, size, size )
        end
    
        userGroupsBack.searchBar.entry = vgui.Create( "bricks_server_search", userGroupsBack.searchBar )
        userGroupsBack.searchBar.entry:Dock( FILL )
        userGroupsBack.searchBar.entry:SetFont( "BRICKS_SERVER_Font20" )
        userGroupsBack.searchBar.entry.OnChange = function()
            userGroupsBack.list.RefreshEntries()
        end

        local userGroupTall, userGroupSpacing = 25, 10
        userGroupsBack.list = vgui.Create( "DPanel", userGroupsBack )
        userGroupsBack.list:Dock( TOP )
        userGroupsBack.list:SetTall( 0 )
        userGroupsBack.list:DockMargin( 0, userGroupSpacing, 0, userGroupSpacing )
        userGroupsBack.list.Paint = function( self2, w, h ) end
        userGroupsBack.list.RefreshEntries = function()
            userGroupsBack.list:Clear()
            userGroupsBack.list:SetTall( 0 )

            local possibleUserGroups = BRICKS_SERVER.Func.GetAdminSystemRanks()
            for key, val in pairs( v[2] ) do
                if( not possibleUserGroups[key] ) then
                    BS_ConfigCopyTable.GENERAL.Groups[k][2][key] = nil
                end
            end

            for key, val in pairs( possibleUserGroups ) do
                if( userGroupsBack.searchBar.entry:GetValue() != "" and not string.find( string.lower( val ), string.lower( userGroupsBack.searchBar.entry:GetValue() ) ) ) then
                    continue
                end

                local userGroupEntry = vgui.Create( "DPanel", userGroupsBack.list )
                userGroupEntry:Dock( TOP )
                userGroupEntry:DockMargin( 20, 0, 20, userGroupSpacing )
                userGroupEntry:SetTall( userGroupTall )
                userGroupEntry.Paint = function( self2, w, h )
                    draw.SimpleText( val, "BRICKS_SERVER_Font20", 0, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
                end

                local userGroupButton = vgui.Create( "bricks_server_dcheckbox", userGroupEntry )
                userGroupButton:Dock( RIGHT )
                userGroupButton:SetValue( v[2][key] )
                userGroupButton:SetTitle( "" )
                userGroupButton.backgroundCol = BRICKS_SERVER.Func.GetTheme( 2 )
                userGroupButton.OnChange = function( value )
                    if( value == true ) then
                        BS_ConfigCopyTable.GENERAL.Groups[k][2][key] = true
                    else
                        BS_ConfigCopyTable.GENERAL.Groups[k][2][key] = nil
                    end
                    BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                end

                userGroupsBack.list:SetTall( userGroupsBack.list:GetTall()+userGroupEntry:GetTall()+(userGroupsBack.list:GetTall() > 0 and userGroupSpacing or 0) )
            end

            if( userGroupsBack.Expanded ) then
                groupBack.targetHeight = groupBack.targetHeight-userGroupsBack.expandedExtraH
                slotParent.targetHeight = slotParent.targetHeight-userGroupsBack.expandedExtraH
    
                userGroupsBack.expandedExtraH = (userGroupSpacing*2)+userGroupsBack.list:GetTall()+userGroupsBack.searchBar:GetTall()

                groupBack.targetHeight = groupBack.targetHeight+userGroupsBack.expandedExtraH
                slotParent.targetHeight = slotParent.targetHeight+userGroupsBack.expandedExtraH
                
                userGroupsBack:SizeTo( self.slotWide-20, 40+userGroupsBack.expandedExtraH, 0.1 )
                groupBack:SizeTo( self.slotWide, groupBack.targetHeight, 0.1 )
                slotParent:SizeTo( self.slotWide, slotParent.targetHeight, 0.1 )
            else
                userGroupsBack.expandedExtraH = (userGroupSpacing*2)+userGroupsBack.list:GetTall()+userGroupsBack.searchBar:GetTall()
            end
        end
        userGroupsBack.list.RefreshEntries()
    end
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_groups", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_groups_old.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel()
    local removeMat = Material( "materials/bricks_server/delete.png" )
    local editMat = Material( "materials/bricks_server/edit.png" )
    local upMat = Material( "materials/bricks_server/up.png" )
    local downMat = Material( "materials/bricks_server/down.png" )
    
    function self.RefreshPanel()
        self:Clear()

        self.slots = nil
        if( self.grid and IsValid( self.grid ) ) then
            self.grid:Remove()
        end

        for k, v in ipairs( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Groups ) do
            local GroupBack = vgui.Create( "DPanel", self )
            GroupBack:Dock( TOP )
            GroupBack:DockMargin( 0, 0, 0, 5 )
            GroupBack:SetTall( 65 )
            GroupBack:DockPadding( 0, 0, 10, 0 )
            local groupString = ""
            for key, val in pairs( v[2] or {} ) do
                if( groupString == "" ) then
                    groupString = key
                else
                    groupString = groupString .. ", " .. key
                end
            end
            GroupBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.RoundedBoxEx( 5, 0, 0, 25, h, (v[3] or BRICKS_SERVER.Func.GetTheme( 5 )), true, false, true, false )

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                surface.DrawRect( 5, 0, 20, h )

                draw.SimpleText( v[1], "BRICKS_SERVER_Font33", 15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                if( v[2] and table.Count( v[2] ) > 0 ) then
                    draw.SimpleText( "User groups: " .. groupString, "BRICKS_SERVER_Font20", 18, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                else
                    draw.SimpleText( BRICKS_SERVER.Func.L( "noUserGroups" ), "BRICKS_SERVER_Font20", 18, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                end
            end
            GroupBack.AddButton = function( self2, material, func )
                local button = vgui.Create( "DButton", self2 )
                button:Dock( RIGHT )
                button:SetWide( 36 )
                button:DockMargin( 0, (self2:GetTall()-button:GetWide())/2, 0, (self2:GetTall()-button:GetWide())/2 )
                button:SetText( "" )
                local changeAlpha = 0
                local x, y = 0, 0
                button.Paint = function( self3, w, h )
                    local toScreenX, toScreenY = self3:LocalToScreen( 0, 0 )
                    if( x != toScreenX or y != toScreenY ) then
                        x, y = toScreenX, toScreenY
                    end
            
                    if( self3:IsDown() ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 0, 125 )
                    elseif( self3:IsHovered() ) then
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

            GroupBack:AddButton( removeMat, function( x, y, w, h )
                table.remove( BS_ConfigCopyTable.GENERAL.Groups, k )
                self.RefreshPanel()
                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
            end )
            GroupBack:AddButton( editMat, function( x, y, w, h )
                GroupBack.Menu = vgui.Create( "bricks_server_dmenu" )
                GroupBack.Menu:AddOption( BRICKS_SERVER.Func.L( "editUserGroups" ), function()
                    BRICKS_SERVER.Func.CreateGroupEditor( (v[2] or {}), function( userGroups ) 
                        BS_ConfigCopyTable.GENERAL.Groups[k][2] = userGroups or {}
                        self.RefreshPanel()
                        BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                    end, function() end, true )
                end )
                GroupBack.Menu:AddOption( BRICKS_SERVER.Func.L( "editColor" ), function()
                    BRICKS_SERVER.Func.ColorRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newGroupColor" ), (v[3] or BRICKS_SERVER.Func.GetTheme( 5 )), function( color ) 
                        BS_ConfigCopyTable.GENERAL.Groups[k][3] = color or BRICKS_SERVER.Func.GetTheme( 5 )
                        self.RefreshPanel()
                        BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
                end )
                GroupBack.Menu:AddOption( BRICKS_SERVER.Func.L( "editName" ), function()
                    BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newGroupName" ), (v[1] or "GroupName"), function( text ) 
                        for key, val in pairs( BS_ConfigCopyTable.GENERAL.Groups ) do
                            if( val[1] == text ) then
                                notification.AddLegacy( BRICKS_SERVER.Func.L( "groupAlreadyExists" ), 1, 5 )
                                return
                            end
                        end
                        
                        BS_ConfigCopyTable.GENERAL.Groups[k][1] = text
                        self.RefreshPanel()
                        BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
                end )
                GroupBack.Menu:Open()
                GroupBack.Menu:SetPos( x+w+5, y+(h/2)-(GroupBack.Menu:GetTall()/2) )
            end )
            GroupBack:AddButton( downMat, function( x, y, w, h )
                if( k+1 <= #BS_ConfigCopyTable.GENERAL.Groups ) then
                    if( BS_ConfigCopyTable.GENERAL.Groups[k+1] ) then
                        BS_ConfigCopyTable.GENERAL.Groups[k] = BS_ConfigCopyTable.GENERAL.Groups[k+1]
                    end

                    BS_ConfigCopyTable.GENERAL.Groups[k+1] = v
                    self.RefreshPanel()
                    BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                end
            end )
            GroupBack:AddButton( upMat, function( x, y, w, h )
                if( k-1 >= 1 ) then
                    if( BS_ConfigCopyTable.GENERAL.Groups[k-1] ) then
                        BS_ConfigCopyTable.GENERAL.Groups[k] = BS_ConfigCopyTable.GENERAL.Groups[k-1]
                    end

                    BS_ConfigCopyTable.GENERAL.Groups[k-1] = v
                    self.RefreshPanel()
                    BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
                end
            end )
        end

        local addNewGroup = vgui.Create( "DButton", self )
        addNewGroup:SetText( "" )
        addNewGroup:Dock( TOP )
        addNewGroup:DockMargin( 0, 0, 0, 5 )
        addNewGroup:SetTall( 40 )
        local changeAlpha = 0
        addNewGroup.Paint = function( self2, w, h )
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
    
            draw.SimpleText( BRICKS_SERVER.Func.L( "addNewGroup" ), "BRICKS_SERVER_Font20", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        addNewGroup.DoClick = function()
            BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newGroupName" ), BRICKS_SERVER.Func.L( "groupName" ), function( text ) 
                for key, val in pairs( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Groups ) do
                    if( val[1] == text ) then
                        notification.AddLegacy( BRICKS_SERVER.Func.L( "groupAlreadyExists" ), 1, 5 )
                        return
                    end
                end
                
                table.insert( BS_ConfigCopyTable.GENERAL.Groups, { text, {} } )
                self.RefreshPanel()
                BRICKS_SERVER.Func.ConfigChange( "GENERAL" )
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_groups_old", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_itemrarities.lua",[=[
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

    self.spacing = 5
    local gridWide = self.panelWide-50-10-self.spacing
    local wantedSlotSize = 125*(ScrW()/2560)
    self.slotsWide = math.floor( gridWide/wantedSlotSize )
    self.slotSize = (gridWide-((self.slotsWide-1)*self.spacing))/self.slotsWide

    self.grid = vgui.Create( "DIconLayout", self.scrollPanel )
    self.grid:Dock( TOP )
    self.grid:SetSpaceY( self.spacing )
    self.grid:SetSpaceX( self.spacing )

    self:Refresh()
end

function PANEL:Refresh()
    self.grid:Clear()

    local sortedItems = {}
    local rarityItems = BRICKS_SERVER.Func.GetRarityItems() or {}
    for k, v in pairs( rarityItems ) do
        if( self.searchBar:GetValue() != "" and not string.find( string.lower( v[1] or "" ), string.lower( self.searchBar:GetValue() ) ) ) then
            continue
        end

        local rarityInfo, rarityKey = {}, 0
        if( BS_ConfigCopyTable.INVENTORY.ItemRarities[k] ) then
            rarityInfo, rarityKey = BRICKS_SERVER.Func.GetRarityInfo( BS_ConfigCopyTable.INVENTORY.ItemRarities[k] )
        end

        local itemTable = table.Copy( v )
        itemTable.Key = k
        itemTable.Rarity = rarityKey or 0
        itemTable.RarityInfo = rarityInfo

        table.insert( sortedItems, itemTable )
    end

    table.sort( sortedItems, function( a, b ) return ((a or {}).Rarity or 0) > ((b or {}).Rarity or 0) end )

    local loadingIcon = Material( "materials/bricks_server/loading.png" )

    local modelsToLoad = {}
    for k, v in pairs( sortedItems ) do
        local slotBack = self.grid:Add( "DPanel" )
        slotBack:SetSize( self.slotSize, self.slotSize )
        local changeAlpha = 0
        slotBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            
            if( IsValid( self2.itemModel ) ) then
                if( self2.itemModel:IsDown() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 125 )
                elseif( self2.itemModel:IsHovered() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 95 )
                else
                    changeAlpha = math.Clamp( changeAlpha-10, 0, 95 )
                end
            else
                surface.SetDrawColor( 255, 255, 255, 255 )
                surface.SetMaterial( loadingIcon )
                local size = 32
                surface.DrawTexturedRectRotated( w/2, h/2, size, size, -(CurTime() % 360 * 250) )
            end

            surface.SetAlphaMultiplier( changeAlpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
            surface.SetAlphaMultiplier( 1 )

            draw.SimpleText( (v[1] or BRICKS_SERVER.Func.L( "nil" )), "BRICKS_SERVER_Font17", w/2, h-5, ((v.RarityInfo and BRICKS_SERVER.Func.GetRarityColor( v.RarityInfo )) or BRICKS_SERVER.Func.GetTheme( 6 )), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
        end

        table.insert( modelsToLoad, { slotBack, v.Key } )
    end

    local function loadModel( k )
        if( not modelsToLoad[k] ) then return end

        local parent, itemKey = modelsToLoad[k][1], modelsToLoad[k][2]
        local model, color = rarityItems[itemKey][2], rarityItems[itemKey][3]

        if( not IsValid( parent ) ) then return end

        if( model ) then
            parent.itemModel = vgui.Create( "DModelPanel", parent )
            parent.itemModel:Dock( FILL )
            parent.itemModel:SetModel( model )
            function parent.itemModel:LayoutEntity( Entity ) return end
            if( parent.itemModel.Entity and IsValid( parent.itemModel.Entity ) ) then
                local mn, mx = parent.itemModel.Entity:GetRenderBounds()
                local size = 0
                size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
                size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
                size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )
    
                parent.itemModel:SetFOV( 70 )
                parent.itemModel:SetCamPos( Vector( size, size, size ) )
                parent.itemModel:SetLookAt( (mn + mx) * 0.5 )
            end

            if( color ) then
                parent.itemModel:SetColor( color )
            end
        else
            parent.itemModel = vgui.Create( "DButton", parent )
            parent.itemModel:Dock( FILL )
            parent.itemModel:SetText( "" )
            parent.itemModel.Paint = function() end
        end

        parent.itemModel.DoClick = function()
            local options = {}
            for k, v in pairs( BS_ConfigCopyTable.GENERAL.Rarities ) do
                options[k] = v[1] or BRICKS_SERVER.Func.L( "nil" )
            end

            if( table.Count( options ) <= 0 ) then 
                notification.AddLegacy( BRICKS_SERVER.Func.L( "needToAddRarity" ), 1, 5 )
                return 
            end

            BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "whatRarityItem" ), BRICKS_SERVER.Func.L( "none" ), options, function( value, data ) 
                if( BS_ConfigCopyTable.GENERAL.Rarities[data] ) then
                    BS_ConfigCopyTable.INVENTORY.ItemRarities[itemKey] = value
                    self:Refresh()
                    BRICKS_SERVER.Func.ConfigChange( "INVENTORY" )
                else
                    notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidRarity" ), 1, 3 )
                end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
        end

        timer.Simple( 0.02, function()
            if( not IsValid( self ) ) then return end
            
            loadModel( k+1 )
        end )
    end

    timer.Simple( 0.02, function()
        if( not IsValid( self ) ) then return end

        loadModel( 1 )
    end )
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_itemrarities", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_itemwhitelist.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel()
    function self.RefreshPanel()
        self:Clear()

        self.slots = nil
        if( self.grid and IsValid( self.grid ) ) then
            self.grid:Remove()
        end

        local entitySearchBarBack = vgui.Create( "DPanel", self )
        entitySearchBarBack:Dock( TOP )
        entitySearchBarBack:DockMargin( 0, 0, 0, 5 )
        entitySearchBarBack:SetTall( 40 )
        local search = Material( "materials/bricks_server/search.png" )
        local Alpha = 0
        local Alpha2 = 20
        local color1 = BRICKS_SERVER.Func.GetTheme( 2 )
        local entitySearchBar
        entitySearchBarBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
    
            if( entitySearchBar:IsEditing() ) then
                Alpha = math.Clamp( Alpha+5, 0, 100 )
                Alpha2 = math.Clamp( Alpha2+20, 20, 255 )
            else
                Alpha = math.Clamp( Alpha-5, 0, 100 )
                Alpha2 = math.Clamp( Alpha2-20, 20, 255 )
            end
            
            draw.RoundedBox( 5, 0, 0, w, h, Color( color1.r, color1.g, color1.b, Alpha ) )
        
            surface.SetDrawColor( 255, 255, 255, Alpha2 )
            surface.SetMaterial(search)
            local size = 24
            surface.DrawTexturedRect( w-size-(h-size)/2, (h-size)/2, size, size )
        end
    
        entitySearchBar = vgui.Create( "bricks_server_search", entitySearchBarBack )
        entitySearchBar:Dock( FILL )
        
        local entitySpacing = 5
        local gridWide = (ScrW()*0.6)-BRICKS_SERVER.DEVCONFIG.MainNavWidth-20
        local wantedSlotSize = 125*(ScrW()/2560)
        local slotsWide = math.floor( gridWide/wantedSlotSize )
    
        local slotSize = (gridWide-((slotsWide-1)*entitySpacing))/slotsWide
    
        local entityGrid = vgui.Create( "DIconLayout", self )
        entityGrid:Dock( TOP )
        entityGrid:SetSpaceY( entitySpacing )
        entityGrid:SetSpaceX( entitySpacing )
        entityGrid:SetTall( slotSize )

        local function CreateSlot( header, text, doClick, key )
            entityGrid.slots = (entityGrid.slots or 0)+1
            local slots = entityGrid.slots
            local slotsTall = math.ceil( slots/slotsWide )
            local newTall = (slotsTall*slotSize)+((slotsTall-1)*entitySpacing)
            if( entityGrid:GetTall() != newTall ) then
                entityGrid:SetTall( newTall )
            end

            local slotBack = entityGrid:Add( "DButton" )
            slotBack:SetSize( slotSize, slotSize )
            slotBack:SetText( "" )
            local changeAlpha = 0
            local x, y, w, h = 0, 0, slotSize, slotSize
            slotBack.Paint = function( self2, w, h )
                local toScreenX, toScreenY = self2:LocalToScreen( 0, 0 )
                if( x != toScreenX or y != toScreenY ) then
                    x, y = toScreenX, toScreenY
                end

                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                if( key and BS_ConfigCopyTable.INVENTORY.Whitelist[key] ) then
                    draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
                end
                
                if( self2:IsDown() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 175 )
                elseif( self2:IsHovered() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 100 )
                else
                    changeAlpha = math.Clamp( changeAlpha-10, 0, 100 )
                end

                surface.SetAlphaMultiplier( changeAlpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
                surface.SetAlphaMultiplier( 1 )

                draw.SimpleText( header, "BRICKS_SERVER_Font17B", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
                draw.SimpleText( text, "BRICKS_SERVER_Font17", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
            end
            slotBack.DoClick = function( self2 )
                doClick( self2, x, y, w, h )
            end
        end

        function self.FillEntityList()
            entityGrid:Clear()

            if( not BS_ConfigCopyTable.INVENTORY.Whitelist ) then
                BS_ConfigCopyTable.INVENTORY.Whitelist = {}
            end

            entityGrid.slots = 1

            for k, v in pairs( list.Get( "SpawnableEntities" ) ) do
                if( (entitySearchBar:GetValue() or "") != "" and not string.find( string.lower( v.PrintName or "" ), string.lower( entitySearchBar:GetValue() or "" ) ) and not string.find( string.lower( k ), string.lower( entitySearchBar:GetValue() or "" ) ) ) then
                    continue
                end

                local actions = {}
                if( not BS_ConfigCopyTable.INVENTORY.Whitelist[k] ) then
                    actions[BRICKS_SERVER.Func.L( "whitelist" )] = function() 
                        BS_ConfigCopyTable.INVENTORY.Whitelist[k] = { true, true }
                        self.FillEntityList()
                        BRICKS_SERVER.Func.ConfigChange( "INVENTORY" )
                    end
                else
                    actions[BRICKS_SERVER.Func.L( "unWhitelist" )] = function() 
                        BS_ConfigCopyTable.INVENTORY.Whitelist[k] = nil
                        self.FillEntityList()
                        BRICKS_SERVER.Func.ConfigChange( "INVENTORY" )
                    end
                end

                CreateSlot( (v.PrintName or BRICKS_SERVER.Func.L( "nil" )), k, function( slotBack, x, y, w, h )
                    slotBack.Menu = vgui.Create( "bricks_server_dmenu" )
                    for key, val in pairs( actions ) do
                        slotBack.Menu:AddOption( key, val )
                    end
                    slotBack.Menu:Open()
                    slotBack.Menu:SetPos( x+w+5, y+(h/2)-(slotBack.Menu:GetTall()/2) )
                end, k )
            end

            for k, v in pairs( BS_ConfigCopyTable.INVENTORY.Whitelist ) do
                if( list.Get( "SpawnableEntities" )[k] ) then continue end

                if( (entitySearchBar:GetValue() or "") != "" and not string.find( string.lower( k ), string.lower( entitySearchBar:GetValue() or "" ) ) ) then
                    continue
                end

                local actions = {}
                actions[BRICKS_SERVER.Func.L( "remove" )] = function() 
                    BS_ConfigCopyTable.INVENTORY.Whitelist[k] = nil
                    self.FillEntityList()
                    BRICKS_SERVER.Func.ConfigChange( "INVENTORY" )
                end

                CreateSlot( BRICKS_SERVER.Func.L( "custom" ), k, function( slotBack, x, y, w, h )
                    slotBack.Menu = vgui.Create( "bricks_server_dmenu" )
                    for key, val in pairs( actions ) do
                        slotBack.Menu:AddOption( key, val )
                    end
                    slotBack.Menu:Open()
                    slotBack.Menu:SetPos( x+w+5, y+(h/2)-(slotBack.Menu:GetTall()/2) )
                end, k )
            end

            local addNewButton = entityGrid:Add( "DButton" )
            addNewButton:SetText( "" )
            addNewButton:SetSize( slotSize, slotSize )
            local changeAlpha = 0
            local newMat = Material( "materials/bricks_server/add_64.png")
            addNewButton.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                
                if( self2:IsDown() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 175 )
                elseif( self2:IsHovered() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 0, 100 )
                else
                    changeAlpha = math.Clamp( changeAlpha-10, 0, 100 )
                end

                surface.SetAlphaMultiplier( changeAlpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
                surface.SetAlphaMultiplier( 1 )

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
                surface.SetMaterial( newMat )
                local iconSize = 64
                surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )

                draw.SimpleText( BRICKS_SERVER.Func.L( "addCustom" ), "BRICKS_SERVER_Font17", w/2, h-10, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
            end
            addNewButton.DoClick = function()
                BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "entClassWhitelist" ), "", function( text ) 
                    if( list.Get( "SpawnableEntities" )[text] ) then
                        notification.AddLegacy( BRICKS_SERVER.Func.L( "entClassAlreadyOnList" ), 1, 5 )
                        return
                    end

                    BS_ConfigCopyTable.INVENTORY.Whitelist[text] = { true, true }
                    self.FillEntityList()
                    BRICKS_SERVER.Func.ConfigChange( "INVENTORY" )
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
            end
        end
        self.FillEntityList()

        entitySearchBar.OnChange = function()
            self.FillEntityList()
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_itemwhitelist", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_languages.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.margin = 0

    local panelWide = ScrW()*0.6-BRICKS_SERVER.DEVCONFIG.MainNavWidth
    local panelTall = (ScrH()*0.65)-40

    local function CreateEditPopout( languageKey )
        if( IsValid( self.popout ) ) then
            self.popout:Remove()
        end

        local popoutClose = vgui.Create( "DPanel", self )
        popoutClose:SetSize( panelWide, panelTall )
        popoutClose:SetAlpha( 0 )
        popoutClose:AlphaTo( 255, 0.2 )
        popoutClose.Paint = function( self2, w, h )
            surface.SetDrawColor( 0, 0, 0, 150 )
            surface.DrawRect( 0, 0, w, h )
            BRICKS_SERVER.Func.DrawBlur( self2, 2, 2 )
        end

        local popoutWide, popoutTall = panelWide-panelWide*0.1, panelTall-panelWide*0.1

        self.popout = vgui.Create( "DPanel", self )
        self.popout:SetSize( 0, 0 )
        self.popout:SizeTo( popoutWide, popoutTall, 0.2 )
        self.popout.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        end
        self.popout.OnSizeChanged = function( self2 )
            self2:SetPos( (panelWide/2)-(self2:GetWide()/2), (panelTall/2)-(self2:GetTall()/2) )
        end
        self.popout.ClosePopout = function()
            if( IsValid( self.popout ) ) then
                self.popout:SizeTo( 0, 0, 0.2, 0, -1, function()
                    if( IsValid( self.popout ) ) then
                        self.popout:Remove()
                    end
                end )
            end

            popoutClose:AlphaTo( 0, 0.2, 0, function()
                if( IsValid( popoutClose ) ) then
                    popoutClose:Remove()
                end
            end )
        end

        local popoutCloseButton = vgui.Create( "DButton", self.popout )
        popoutCloseButton:Dock( BOTTOM )
        popoutCloseButton:SetTall( 40 )
        popoutCloseButton:SetText( "" )
        popoutCloseButton:DockMargin( 25, 0, 25, 25 )
        local changeAlpha = 0
        popoutCloseButton.Paint = function( self2, w, h )
            if( not self2:IsDown() and self2:IsHovered() ) then
                changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
            else
                changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
            end
            
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
    
            surface.SetAlphaMultiplier( changeAlpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
            surface.SetAlphaMultiplier( 1 )

            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
            
            draw.SimpleText( BRICKS_SERVER.Func.L( "cancel" ), "BRICKS_SERVER_Font20", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        popoutCloseButton.DoClick = self.popout.ClosePopout

        local originalLanguageTable = table.Copy( BRICKS_SERVER.Languages[languageKey] or {} )

        local topBar = vgui.Create( "DPanel", self.popout )
        topBar:Dock( TOP )
        topBar:SetTall( 40 )
        topBar:DockMargin( 25, 25, 25, 0 )
        topBar.Paint = function( self2, w, h ) end

        local buttons = {
            {
                Title = "Auto Fill",
                Color = Color( 46, 204, 113 ),
                DoClick = function()
                    local options = { 
                        ["af"] = "Afrikaans",
                        ["ga"] = "Irish",
                        ["sq"] = "Albanian",
                        ["it"] = "Italian",
                        ["ja"] = "Japanese",
                        ["az"] = "Azerbaijani",
                        ["kn"] = "Kannada",
                        ["eu"] = "Basque",
                        ["ko"] = "Korean",
                        ["bn"] = "Bengali",
                        ["la"] = "Latin",
                        ["be"] = "Belarusian",
                        ["lv"] = "Latvian",
                        ["bg"] = "Bulgarian",
                        ["ca"] = "Catalan",
                        ["mk"] = "Macedonian",
                        ["zh-CN"] = "Chinese Simplified",
                        ["ms"] = "Malay",
                        ["zh-TW"] = "Chinese Traditional",
                        ["mt"] = "Maltese",
                        ["hr"] = "Croatian",
                        ["no"] = "Norwegian",
                        ["cs"] = "Czech",
                        ["fa"] = "Persian",
                        ["da"] = "Danish",
                        ["pl"] = "Polish",
                        ["nl"] = "Dutch",
                        ["ro"] = "Romanian",
                        ["eo"] = "Esperanto",
                        ["ru"] = "Russian",
                        ["et"] = "Estonian",
                        ["sr"] = "Serbian",
                        ["tl"] = "Filipino",
                        ["sk"] = "Slovak",
                        ["fi"] = "Finnish",
                        ["sl"] = "Slovenian",
                        ["fr"] = "French",
                        ["es"] = "Spanish",
                        ["gl"] = "Galician",
                        ["sw"] = "Swahili",
                        ["ka"] = "Georgian",
                        ["de"] = "German",
                        ["ta"] = "Tamil",
                        ["el"] = "Greek",
                        ["te"] = "Telugu",
                        ["gu"] = "Gujarati",
                        ["th"] = "Thai",
                        ["ht"] = "Haitian Creole",
                        ["tr"] = "Turkish",
                        ["iw"] = "Hebrew",
                        ["uk"] = "Ukrainian",
                        ["hi"] = "Hindi",
                        ["ur"] = "Urdu",
                        ["hu"] = "Hungarian",
                        ["vi"] = "Vietnamese",
                        ["is"] = "Icelandic",
                        ["cy"] = "Welsh",
                        ["id"] = "Indonesian",
                        ["yi"] = "Yiddish"
                    }
                    for k, v in pairs( {} ) do
                        options[k] = k
                    end
                    
                    BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), "What language would you like to auto fill?", "None", options, function( value, data ) 
                        if( options[data] ) then
                            local stringsToTranslate = {}
                            for k, v in pairs( BRICKS_SERVER.Languages["english"] ) do
                                local textEntry = self.popout.textEntries[k]
        
                                if( not IsValid( textEntry ) ) then continue end
        
                                table.insert( stringsToTranslate, { k, v, textEntry } )
                            end
        
                            local function translateNext()
                                if( not IsValid( self ) or not self:IsVisible() ) then return end
        
                                if( #stringsToTranslate <= 0 ) then return end
        
                                local nextStringTable = stringsToTranslate[1]
        
                                if( not nextStringTable ) then return end
        
                                if( not IsValid( nextStringTable[3] ) ) then
                                    table.remove( stringsToTranslate, 1 )
                                    translateNext()
                                    return
                                end
        
                                nextStringTable[3]:GetParent().translating = true
        
                                BRICKS_SERVER.Func.GetTranslatedString( data, nextStringTable[2], function( translatedString, errorMsg )
                                    if( not translatedString or errorMsg or not IsValid( nextStringTable[3] ) ) then
                                        print( "TRANSLATING ERROR: " .. (errorMsg or "UNKNOWN") )
        
                                        BRICKS_SERVER.Func.Message( "Your IP has been temporarily blocked by Google, please try again later.", BRICKS_SERVER.Func.L( "admin" ), "Confirm" )
        
                                        nextStringTable[3]:GetParent().translating = nil
                                        return
                                    else
                                        nextStringTable[3]:SetValue( translatedString )
                                    end
        
                                    table.remove( stringsToTranslate, 1 )
        
                                    timer.Simple( 0.5, function() 
                                        if( IsValid( nextStringTable[3] ) ) then
                                            nextStringTable[3]:GetParent().translating = nil
                                        end
        
                                        translateNext() 
                                    end )
                                end )
                            end
                            translateNext()
                        else
                            notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
                        end
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
                end
            },
            {
                Title = "Reset Changes",
                Color = Color( 231, 76, 60 ),
                DoClick = function()
                    if( not BS_ConfigCopyTable.LANGUAGE.Languages or not BS_ConfigCopyTable.LANGUAGE.Languages[languageKey] ) then return end
        
                    BS_ConfigCopyTable.LANGUAGE.Languages[languageKey][2] = {}
        
                    BRICKS_SERVER.Func.ConfigChange( "LANGUAGE" )
                    self.popout.RefreshLanguageStrings()
                end
            },
        }

        if( isnumber( languageKey ) ) then
            table.insert( buttons, {
                Title = "Delete",
                Color = Color( 231, 76, 60 ),
                DoClick = function()
                    if( not BS_ConfigCopyTable.LANGUAGE.Languages or not BS_ConfigCopyTable.LANGUAGE.Languages[languageKey] ) then return end
        
                    if( isnumber( languageKey ) ) then
                        BS_ConfigCopyTable.LANGUAGE.Languages[languageKey] = nil
                    end
        
                    BRICKS_SERVER.Func.ConfigChange( "LANGUAGE" )
                    self.popout.ClosePopout()

                    self.RefreshPanel()
                end
            } )

            table.insert( buttons, {
                Title = "Edit Name",
                Color = Color( 127, 140, 141 ),
                DoClick = function()
                    if( not BS_ConfigCopyTable.LANGUAGE.Languages or not BS_ConfigCopyTable.LANGUAGE.Languages[languageKey] ) then return end
        
                    if( isnumber( languageKey ) ) then
                        BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newNameQuery" ), (BS_ConfigCopyTable.LANGUAGE.Languages[languageKey][1] or ""), function( text ) 
                            BS_ConfigCopyTable.LANGUAGE.Languages[languageKey][1] = text
                            self.RefreshPanel()
                            BRICKS_SERVER.Func.ConfigChange( "LANGUAGE" )
                        end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
                    end
                end
            } )
        end

        for k, v in ipairs( buttons ) do
            surface.SetFont( "BRICKS_SERVER_Font20" )
            local textX, textY = surface.GetTextSize( v.Title )
    
            local button = vgui.Create( "DButton", topBar )
            button:Dock( RIGHT )
            button:DockMargin( 5, 0, 0, 0 )
            button:SetText( "" )
            button:SetWide( textX+20 )
            local changeAlpha = 0
            button.Paint = function( self2, w, h )
                if( self2:IsDown() or self2.m_bSelected ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 5, 50 )
                elseif( self2:IsHovered() ) then
                    changeAlpha = math.Clamp( changeAlpha+10, 5, 25 )
                else
                    changeAlpha = math.Clamp( changeAlpha-10, 5, 50 )
                end
        
                surface.SetAlphaMultiplier( changeAlpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, v.Color or BRICKS_SERVER.Func.GetTheme( 4 ) )
                surface.SetAlphaMultiplier( 1 )
        
                draw.SimpleText( v.Title, "BRICKS_SERVER_Font20", 10, h/2, (v.Color or BRICKS_SERVER.Func.GetTheme( 5 )), 0, TEXT_ALIGN_CENTER )
            end
            button.DoClick = v.DoClick
        end

        local searchBarBack = vgui.Create( "DPanel", topBar )
        searchBarBack:Dock( FILL )
        local search = Material( "materials/bricks_server/search.png" )
        local Alpha = 0
        local Alpha2 = 20
        local color1 = BRICKS_SERVER.Func.GetTheme( 2 )
        local searchBar
        searchBarBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
    
            if( searchBar:IsEditing() ) then
                Alpha = math.Clamp( Alpha+5, 0, 100 )
                Alpha2 = math.Clamp( Alpha2+20, 20, 255 )
            else
                Alpha = math.Clamp( Alpha-5, 0, 100 )
                Alpha2 = math.Clamp( Alpha2-20, 20, 255 )
            end
            
            draw.RoundedBox( 5, 0, 0, w, h, Color( color1.r, color1.g, color1.b, Alpha ) )
        
            surface.SetDrawColor( 255, 255, 255, Alpha2 )
            surface.SetMaterial(search)
            local size = 24
            surface.DrawTexturedRect( w-size-(h-size)/2, (h-size)/2, size, size )
        end
    
        searchBar = vgui.Create( "bricks_server_search", searchBarBack )
        searchBar:Dock( FILL )
        searchBar:SetFont( "BRICKS_SERVER_Font20" )

        local scrollPanel = vgui.Create( "bricks_server_scrollpanel_bar", self.popout )
        scrollPanel:Dock( FILL )
        scrollPanel:DockMargin( 25, 10, 25, 10 )

        function self.popout.RefreshLanguageStrings()
            scrollPanel:Clear()

            self.popout.textEntries = {}

            local languageTable = {}
            if( (BS_ConfigCopyTable.LANGUAGE.Languages or {})[languageKey] ) then
                table.Merge( languageTable, (BS_ConfigCopyTable.LANGUAGE.Languages or {})[languageKey][2] or {} )
            end

            local count = 0
            local languageStringCount = table.Count( BRICKS_SERVER.Languages["english"] )
            for k, v in pairs( BRICKS_SERVER.Languages["english"] ) do
                if( (searchBar:GetValue() or "") != "" and not string.find( string.lower( v ), string.lower( searchBar:GetValue() or "" ) ) and not string.find( string.lower( languageTable[k] or v ), string.lower( searchBar:GetValue() or "" ) ) ) then
                    continue
                end

                count = count+1

                local currentCount = count

                local languageBack = vgui.Create( "DPanel", scrollPanel )
                languageBack:Dock( TOP )
                languageBack:DockMargin( 0, 0, 10, 0 )
                languageBack:SetTall( 40 )
                languageBack.Paint = function( self2, w, h )
                    if( currentCount == 1 ) then
                        draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ), true, true, false, false )
                    elseif( currentCount >= languageStringCount ) then
                        draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ), false, false, true, true )
                    else
                        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 1 ) )
                        surface.DrawRect( 0, 0, w, h )
                    end

                    if( self2.translating ) then
                        if( currentCount == 1 ) then
                            draw.RoundedBoxEx( 5, w/2+1, 0, w/2-1, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, true, false, false )
                        elseif( currentCount >= languageStringCount ) then
                            draw.RoundedBoxEx( 5, w/2+1, 0, w/2-1, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, false, false, true )
                        else
                            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                            surface.DrawRect( w/2+1, 0, w/2-1, h )
                        end
                    end

                    if( currentCount < languageStringCount ) then
                        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 0 ) )
                        surface.DrawRect( 0, h-1, w, 1 )
                    end

                    surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 0 ) )
                    surface.DrawRect( w/2, 0, 1, h )
        
                    draw.SimpleText( v, "BRICKS_SERVER_Font20", 10, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
                end

                local languageTextEntry = vgui.Create( "bricks_server_textentry", languageBack )
                languageTextEntry:Dock( RIGHT )
                languageTextEntry:DockMargin( 0, 0, 10, 0 )
                languageTextEntry:SetWide( (popoutWide-50-20-30)/2 )
                languageTextEntry:SetValue( languageTable[k] or v )
                languageTextEntry:SetFont( "BRICKS_SERVER_Font20" )
                languageTextEntry:SetUpdateOnType( true )
                languageTextEntry.OnValueChange = function( self2, value )
                    if( not BS_ConfigCopyTable.LANGUAGE.Languages ) then
                        BS_ConfigCopyTable.LANGUAGE.Languages = {}
                    end

                    if( not BS_ConfigCopyTable.LANGUAGE.Languages[languageKey] ) then
                        BS_ConfigCopyTable.LANGUAGE.Languages[languageKey] = { false, {} }
                    end

                    if( languageTextEntry:GetValue() != originalLanguageTable[k] ) then
                        BS_ConfigCopyTable.LANGUAGE.Languages[languageKey][2][k] = languageTextEntry:GetValue()
                    else
                        BS_ConfigCopyTable.LANGUAGE.Languages[languageKey][2][k] = nil
                    end
        
                    BRICKS_SERVER.Func.ConfigChange( "LANGUAGE" )
                end

                self.popout.textEntries[k] = languageTextEntry
            end
        end
        self.popout.RefreshLanguageStrings()

        searchBar.OnChange = function()
            self.popout.RefreshLanguageStrings()
        end
    end

    local scrollPanel = vgui.Create( "bricks_server_scrollpanel", self )
    scrollPanel:Dock( FILL )
    scrollPanel:DockMargin( 10, 10, 10, 10 )

    local languageSpacing = 10
    local gridWide = (ScrW()*0.6)-BRICKS_SERVER.DEVCONFIG.MainNavWidth-20
    local slotSize = 320
    local slotsWide = math.floor( gridWide/slotSize )
    local actualSlotSize = (gridWide-((slotsWide-1)*languageSpacing))/slotsWide

    local slotTall = 125
    local languageGrid = vgui.Create( "DIconLayout", scrollPanel )
    languageGrid:Dock( TOP )
    languageGrid:SetSpaceY( languageSpacing )
    languageGrid:SetSpaceX( languageSpacing )
    languageGrid:SetTall( slotTall )

    function self.RefreshPanel()
        languageGrid:Clear()

        local languages = {}
        for k, v in pairs( BRICKS_SERVER.Languages ) do
            local key = table.insert( languages, { k, table.Copy( v ) } )

            if( (BS_ConfigCopyTable.LANGUAGE.Languages or {})[k] ) then
                table.Merge( languages[key][2], (BS_ConfigCopyTable.LANGUAGE.Languages or {})[k][2] )
            end
        end

        for k, v in pairs( BS_ConfigCopyTable.LANGUAGE.Languages or {} ) do
            if( not v[1] ) then continue end

            table.insert( languages, { k, v[2], v[1] } )
        end

        for k, v in pairs( languages ) do
            languageGrid.slots = (languageGrid.slots or 0)+1
            local slots = languageGrid.slots
            local slotsTall = math.ceil( slots/slotsWide )
            languageGrid:SetTall( (slotsTall*slotTall)+((slotsTall-1)*languageSpacing) )

            local missingLanguageStrings = math.max( 0, table.Count( BRICKS_SERVER.Languages["english"] or {} ) - table.Count( v[2] ) )

            local languageBack = vgui.Create( "DPanel", languageGrid )
            languageBack:SetSize( actualSlotSize, slotTall )
            languageBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                draw.SimpleText( string.upper( v[3] or v[1] ), "BRICKS_SERVER_Font25", w/2, h/3, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )

                if( missingLanguageStrings > 0 ) then
                    draw.SimpleText( missingLanguageStrings .. " missing language strings", "BRICKS_SERVER_Font20", w/2, h/3, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, TEXT_ALIGN_CENTER, 0 )
                else
                    draw.SimpleText( missingLanguageStrings .. " missing language strings", "BRICKS_SERVER_Font20", w/2, h/3, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green, TEXT_ALIGN_CENTER, 0 )
                end
            end

            local languageEditButton = vgui.Create( "DButton", languageBack )
            languageEditButton:SetSize( 36, 36 )
            languageEditButton:SetPos( actualSlotSize-10-languageEditButton:GetWide(), 10 )
            languageEditButton:SetText( "" )
            local alpha = 0
            local editMat = Material( "materials/bricks_server/edit.png" )
            languageEditButton.Paint = function( self2, w, h )
                if( not self2:IsDown() and self2:IsHovered() ) then
                    alpha = math.Clamp( alpha+10, 0, 95 )
                else
                    alpha = math.Clamp( alpha-10, 0, 95 )
                end

                surface.SetAlphaMultiplier( alpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
                surface.SetAlphaMultiplier( 1 )

                BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

                surface.SetMaterial( editMat )
                local size = 24
                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
                surface.DrawTexturedRect( (h-size)/2, (h-size)/2, size, size )
            end
            languageEditButton.DoClick = function()
                CreateEditPopout( v[1] )
            end

            local languageButton = vgui.Create( "DButton", languageBack )
            languageButton:Dock( BOTTOM )
            languageButton:DockMargin( 10, 10, 10, 10 )
            languageButton:SetTall( 40 )
            languageButton:SetText( "" )
            local alpha = 0
            languageButton.Paint = function( self2, w, h )
                local buttonText, buttonColor, buttonDownColor = BRICKS_SERVER.Func.L( "unselected" ), BRICKS_SERVER.Func.GetTheme( 2 ), BRICKS_SERVER.Func.GetTheme( 1 )

                if( (BS_ConfigCopyTable.LANGUAGE.Language or "english") == v[1] ) then
                    buttonText, buttonColor, buttonDownColor = BRICKS_SERVER.Func.L( "selected" ), BRICKS_SERVER.Func.GetTheme( 5 ), BRICKS_SERVER.Func.GetTheme( 4 )
                end

                if( not self2:IsDown() and self2:IsHovered() ) then
                    alpha = math.Clamp( alpha+5, 0, 200 )
                else
                    alpha = math.Clamp( alpha-5, 0, 255 )
                end

                draw.RoundedBox( 5, 0, 0, w, h, buttonColor )

                surface.SetAlphaMultiplier( alpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, buttonDownColor )
                surface.SetAlphaMultiplier( 1 )

                BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, buttonDownColor )

                draw.SimpleText( buttonText, "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
            languageButton.DoClick = function()
                if( (BS_ConfigCopyTable.LANGUAGE.Language or "") == v[1] ) then return end

                BS_ConfigCopyTable.LANGUAGE.Language = v[1]
                BRICKS_SERVER.Func.ConfigChange( "LANGUAGE" )
            end
        end

        -- Create new
        languageGrid.slots = (languageGrid.slots or 0)+1
        local slots = languageGrid.slots
        local slotsTall = math.ceil( slots/slotsWide )
        languageGrid:SetTall( (slotsTall*slotTall)+((slotsTall-1)*languageSpacing) )

        local createNewBack = vgui.Create( "DPanel", languageGrid )
        createNewBack:SetSize( actualSlotSize, slotTall )
        createNewBack.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

            draw.SimpleText( BRICKS_SERVER.Func.L( "createNew" ), "BRICKS_SERVER_Font25", w/2, h/3, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )

            draw.SimpleText( BRICKS_SERVER.Func.L( "createNewLanguage" ), "BRICKS_SERVER_Font20", w/2, h/3, BRICKS_SERVER.Func.GetTheme( 5 ), TEXT_ALIGN_CENTER, 0 )
        end

        local createNewButton = vgui.Create( "DButton", createNewBack )
        createNewButton:Dock( BOTTOM )
        createNewButton:DockMargin( 10, 10, 10, 10 )
        createNewButton:SetTall( 40 )
        createNewButton:SetText( "" )
        local alpha = 0
        createNewButton.Paint = function( self2, w, h )
            if( not self2:IsDown() and self2:IsHovered() ) then
                alpha = math.Clamp( alpha+5, 0, 200 )
            else
                alpha = math.Clamp( alpha-5, 0, 255 )
            end

            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )

            surface.SetAlphaMultiplier( alpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
            surface.SetAlphaMultiplier( 1 )

            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )

            draw.SimpleText( BRICKS_SERVER.Func.L( "create" ), "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        createNewButton.DoClick = function()
            if( not BS_ConfigCopyTable.LANGUAGE.Languages ) then
                BS_ConfigCopyTable.LANGUAGE.Languages = {}
            end

            table.insert( BS_ConfigCopyTable.LANGUAGE.Languages, { "New Language", {} } )
            self.RefreshPanel()

            BRICKS_SERVER.Func.ConfigChange( "LANGUAGE" )
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_config_languages", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_modules.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel()
    self.panelWide = ScrW()*0.6-BRICKS_SERVER.DEVCONFIG.MainNavWidth

    surface.SetFont( "BRICKS_SERVER_Font20" )
    local headerX, headerY = surface.GetTextSize( BRICKS_SERVER.Func.L( "changesServerRestart" ) )
    local fullWidth = 60+headerX+35

    self.topBar = vgui.Create( "DPanel", self )
    self.topBar:Dock( TOP )
    self.topBar:SetTall( 60 )
    local noticeMat = Material( "bricks_server/warning.png" )
    self.topBar.Paint = function( self, w, h ) 
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
        surface.DrawRect( 0, 0, w, h )

        -- Notice --
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
        surface.DrawRect( w-fullWidth, 0, fullWidth, h )
        
        surface.SetDrawColor( BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
        surface.DrawRect( w-fullWidth, 0, h, h )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
        surface.SetMaterial( noticeMat )
        local iconSize = 32
        surface.DrawTexturedRect( w-fullWidth+(h/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )

        draw.SimpleText( BRICKS_SERVER.Func.L( "changesServerRestart" ), "BRICKS_SERVER_Font20", w-fullWidth+60+((fullWidth-60)/2), h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end 

    self.searchBar = vgui.Create( "bricks_server_searchbar", self.topBar )
    self.searchBar:Dock( LEFT )
    self.searchBar:DockMargin( 25, 10, 10, 10 )
    self.searchBar:SetWide( math.min( ScrW()*0.2, self.panelWide-fullWidth-50 ) )
    self.searchBar:SetBackColor( BRICKS_SERVER.Func.GetTheme( 1 ) )
    self.searchBar:SetHighlightColor( BRICKS_SERVER.Func.GetTheme( 0 ) )
    self.searchBar.OnChange = function()
        self:Refresh()
    end

    self.scrollPanel = vgui.Create( "bricks_server_scrollpanel_bar", self )
    self.scrollPanel:Dock( FILL )
    self.scrollPanel:DockMargin( 25, 25, 25, 25 )
    self.scrollPanel.Paint = function( self, w, h ) end 

    local spacing = 10
    local gridWide = self.panelWide-50-10-spacing
    local slotSize = 320
    local slotsWide = math.floor( gridWide/slotSize )
    self.slotWide, self.slotTall = (gridWide-((slotsWide-1)*spacing))/slotsWide, 0

    self.grid = vgui.Create( "DIconLayout", self.scrollPanel )
    self.grid:Dock( TOP )
    self.grid:SetSpaceY( spacing )
    self.grid:SetSpaceX( spacing )
    self.grid:SetTall( ScrH()*0.65 )

    self:Refresh()
end

function PANEL:Refresh()
    self.grid:Clear()

    local modules = {}
    for k, v in pairs( BRICKS_SERVER.DLCMODULES or {} ) do
        if( self.searchBar:GetValue() != "" and not string.find( string.lower( v.Name ), string.lower( self.searchBar:GetValue() ) ) ) then
            continue
        end

        local addDLC = true

        for key, val in pairs( v.Modules ) do
            if( BRICKS_SERVER.Modules[val] ) then
                addDLC = false
                break
            end
        end

        if( not addDLC ) then continue end

        local module = v
        module.Key = k
        module.DLC = true

        table.insert( modules, module )
    end

    for k, v in pairs( BRICKS_SERVER.Modules or {} ) do
        if( self.searchBar:GetValue() != "" and not string.find( string.lower( v[1] ), string.lower( self.searchBar:GetValue() ) ) ) then
            continue
        end

        table.insert( modules, {
            Key = k,
            Name = v[1],
            Icon = v[2],
            SubModules = v[3]
        } )
    end

    local subModuleTall, subModuleSpacing, iconSpacing = 25, 10, 75
    for k, v in pairs( modules ) do
        surface.SetFont( "BRICKS_SERVER_Font25" )
        local textX, textY = surface.GetTextSize( v.Name )

        local defaultSize = 25+textY+5+iconSpacing+64+iconSpacing+40+10+40+25

        self.slotTall = math.max( defaultSize, self.slotTall )
    end

    for k, v in pairs( modules ) do
        local moduleBack = vgui.Create( "DPanel", self.grid )
        moduleBack:SetSize( self.slotWide, self.slotTall )
        moduleBack.Paint = function( self2, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
        end
        
        surface.SetFont( "BRICKS_SERVER_Font25" )
        local textX, textY = surface.GetTextSize( v.Name )

        local moduleName = vgui.Create( "DPanel", moduleBack )
        moduleName:Dock( TOP )
        moduleName:DockMargin( 0, 25, 0, 0 )
        moduleName:SetTall( textY+5 )
        local wide = textX+20
        moduleName.Paint = function( self2, w, h )
            draw.RoundedBox( 8, (w/2)-(wide/2), 0, wide, h, BRICKS_SERVER.Func.GetTheme( 5 ) )

            draw.SimpleText( v.Name, "BRICKS_SERVER_Font25", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end

        local moduleIcon = vgui.Create( "DPanel", moduleBack )
        moduleIcon:Dock( TOP )
        moduleIcon:DockMargin( 0, iconSpacing, 0, (not v.DLC and iconSpacing) or 0 )
        moduleIcon:SetTall( 64 )
        local iconMat = Material( v.Icon )
        moduleIcon.Paint = function( self2, w, h )
            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
            surface.SetMaterial( iconMat )
            local iconSize = 64
            surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        end

        local subModulesBack
        if( not v.DLC and table.Count( v.SubModules or {} ) > 0 ) then
            subModulesBack = vgui.Create( "DPanel", moduleBack )
            subModulesBack:Dock( v.Key != "default" and TOP or BOTTOM )
            subModulesBack:DockMargin( 10, 0, 10, v.Key != "default" and 0 or 10 )
            subModulesBack:SetTall( 40 )
            subModulesBack.Paint = function( self2, w, h ) end
            subModulesBack.FillSubModules = function( self2 )
                subModulesBack.list:Clear()

                for key, val in pairs( v.SubModules or {} ) do
                    local subModuleBack = vgui.Create( "DPanel", subModulesBack.list )
                    subModuleBack:Dock( TOP )
                    subModuleBack:DockMargin( 20, 0, 20, subModuleSpacing )
                    subModuleBack:SetTall( subModuleTall )
                    subModuleBack.Paint = function( self2, w, h )
                        draw.SimpleText( val, "BRICKS_SERVER_Font20", 0, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
                    end
        
                    local moduleTable = BS_ConfigCopyTable.MODULES[v.Key]
                    local subModuleEnabled = moduleTable and moduleTable[1] == true and moduleTable[2] and moduleTable[2][key] and moduleTable[2][key] == true
        
                    local subModuleButton = vgui.Create( "bricks_server_dcheckbox", subModuleBack )
                    subModuleButton:Dock( RIGHT )
                    subModuleButton:SetValue( subModuleEnabled )
                    subModuleButton:SetTitle( "" )
                    subModuleButton.backgroundCol = BRICKS_SERVER.Func.GetTheme( 2 )
                    subModuleButton.OnChange = function( value )
                        BS_ConfigCopyTable.MODULES[v.Key][2][key] = value
                        BRICKS_SERVER.Func.ConfigChange( "MODULES" )
                    end

                    if( not moduleTable or moduleTable[1] != true ) then
                        subModuleButton:SetDisabled( true )
                    end
                end
            end

            local subModulesExpand = vgui.Create( "DButton", subModulesBack )
            subModulesExpand:Dock( TOP )
            subModulesExpand:SetTall( subModulesBack:GetTall() )
            subModulesExpand:SetText( "" )
            local alpha = 0
            local arrow = Material( "bricks_server/down_16.png" )
            subModulesExpand.textureRotation = -90
            subModulesExpand.Paint = function( self2, w, h )
                local expanded = subModulesBack:GetTall() > 40

                if( not self2:IsDown() and self2:IsHovered() ) then
                    alpha = math.Clamp( alpha+5, 0, 150 )
                else
                    alpha = math.Clamp( alpha-5, 0, 150 )
                end

                draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ), true, true, not expanded, not expanded )

                surface.SetAlphaMultiplier( alpha/255 )
                draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ), true, true, not expanded, not expanded )
                surface.SetAlphaMultiplier( 1 )

                BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 1 ), 8 )

                draw.SimpleText( table.Count( v.SubModules or {} ) .. " Sub Modules", "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
                surface.SetMaterial( arrow )
                local iconSize = 16
                surface.DrawTexturedRectRotated( w-((h-iconSize)/2)-(iconSize/2), h/2, iconSize, iconSize, math.Clamp( (self2.textureRotation or 0), -90, 0 ) )
            end
            subModulesExpand.DoAnim = function( expanding )
                local anim = subModulesExpand:NewAnimation( 0.2, 0, -1 )
            
                anim.Think = function( anim, pnl, fraction )
                    if( expanding ) then
                        subModulesExpand.textureRotation = (1-fraction)*-90
                    else
                        subModulesExpand.textureRotation = fraction*-90
                    end
                end
            end
            subModulesExpand.DoClick = function()
                if( table.Count( v.SubModules or {} ) <= 0 ) then return end

                subModulesBack.Expanded = not subModulesBack.Expanded

                if( subModulesBack.Expanded ) then
                    subModulesBack.FillSubModules()

                    local listTall = (table.Count( v.SubModules or {} )*(subModuleTall+subModuleSpacing))+subModuleSpacing
                    subModulesBack:SizeTo( self.slotWide-20, 40+listTall, 0.2 )
                    moduleBack:SizeTo( self.slotWide, self.slotTall+listTall, 0.2 )
                    subModulesExpand.DoAnim( true )
                else
                    subModulesBack:SizeTo( self.slotWide-20, 40, 0.2, 0, -1, function() 
                        if( not IsValid( subModulesBack.list ) ) then return end

                        subModulesBack.list:Clear()
                    end )

                    moduleBack:SizeTo( self.slotWide, self.slotTall, 0.2 )

                    subModulesExpand.DoAnim( false )
                end
            end

            subModulesBack.list = vgui.Create( "DPanel", subModulesBack )
            subModulesBack.list:Dock( FILL )
            subModulesBack.list:DockPadding( 0, subModuleSpacing, 0, 0 )
            subModulesBack.list.Paint = function( self2, w, h ) 
                draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ), false, false, true, true )
            end
        end
 
        if( v.Key != "default" ) then
            local moduleButton = vgui.Create( "DButton", moduleBack )
            moduleButton:Dock( BOTTOM )
            moduleButton:DockMargin( 10, 0, 10, 10 )
            moduleButton:SetTall( 40 )
            moduleButton:SetText( "" )
            local alpha = 0
            moduleButton.Paint = function( self2, w, h )
                local buttonText, buttonColor, buttonDownColor = BRICKS_SERVER.Func.L( "purchase" ), BRICKS_SERVER.Func.GetTheme( 5 ), BRICKS_SERVER.Func.GetTheme( 4 )

                if( not v.DLC ) then
                    local moduleEnabled = ((BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).MODULES or {})[v.Key] and ((BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).MODULES or {})[v.Key][1] == true

                    buttonText = (moduleEnabled and BRICKS_SERVER.Func.L( "enabled" )) or BRICKS_SERVER.Func.L( "disabled" )
                    buttonColor = (moduleEnabled and BRICKS_SERVER.DEVCONFIG.BaseThemes.Green) or BRICKS_SERVER.DEVCONFIG.BaseThemes.Red
                    buttonDownColor = (moduleEnabled and BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen) or BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed
                elseif( not v.Link ) then
                    buttonText = BRICKS_SERVER.Func.L( "comingSoon" )
                    buttonColor = BRICKS_SERVER.Func.GetTheme( 2 )
                    buttonDownColor = BRICKS_SERVER.Func.GetTheme( 1 )
                end

                if( not self2:IsDown() and self2:IsHovered() ) then
                    alpha = math.Clamp( alpha+5, 0, 200 )
                else
                    alpha = math.Clamp( alpha-5, 0, 255 )
                end

                draw.RoundedBox( 5, 0, 0, w, h, buttonColor )

                surface.SetAlphaMultiplier( alpha/255 )
                draw.RoundedBox( 5, 0, 0, w, h, buttonDownColor )
                surface.SetAlphaMultiplier( 1 )

                BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, buttonDownColor )

                draw.SimpleText( buttonText, "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
            moduleButton.DoClick = function()
                if( not v.DLC ) then
                    BS_ConfigCopyTable.MODULES[v.Key] = BS_ConfigCopyTable.MODULES[v.Key] or {}
                    BS_ConfigCopyTable.MODULES[v.Key][1] = not BS_ConfigCopyTable.MODULES[v.Key][1]
                    BS_ConfigCopyTable.MODULES[v.Key][2] = BS_ConfigCopyTable.MODULES[v.Key][2] or {}
                    BRICKS_SERVER.Func.ConfigChange( "MODULES" )

                    if( IsValid( subModulesBack ) and subModulesBack.Expanded ) then
                        subModulesBack.FillSubModules()
                    end
                elseif( v.Link ) then
                    gui.OpenURL( v.Link )
                end
            end
        end

        if( v.Description ) then
            local moduleIcon = vgui.Create( "DPanel", moduleBack )
            moduleIcon:Dock( TOP )
            moduleIcon:DockMargin( 0, 35, 0, 0 )
            moduleIcon:SetTall( 20 )
            moduleIcon.Paint = function( self2, w, h )
                draw.SimpleText( BRICKS_SERVER.Func.L( "features" ), "BRICKS_SERVER_Font17", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 5 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end

            local moduleDescription = vgui.Create( "DPanel" , moduleBack )
            moduleDescription:Dock( FILL )
            moduleDescription:DockMargin( 25, 5, 25, 5 )
            moduleDescription.Paint = function( self2, w, h )
                local description = BRICKS_SERVER.Func.TextWrap( v.Description, "BRICKS_SERVER_Font17", w )

                BRICKS_SERVER.Func.DrawNonParsedText( description, "BRICKS_SERVER_Font17", 0, 0, BRICKS_SERVER.Func.GetTheme( 6 ), 0 )
            end
        end
    end
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_config_modules", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config_npcs.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel()
    local itemActions = {
        [1] = { BRICKS_SERVER.Func.L( "edit" ), function( k, v )
            BRICKS_SERVER.Func.CreateNPCEditor( k, v, function( NPCTable ) 
                BS_ConfigCopyTable.NPCS[k] = NPCTable
                BRICKS_SERVER.Func.ConfigChange( "NPCS" )
                self.RefreshPanel()
            end, function() end )
        end }
    }
    
    BS_ConfigCopyTable.NPCS = BS_ConfigCopyTable.NPCS or {}
    function self.RefreshPanel()
        self:Clear()

        self.slots = nil
        if( self.grid and IsValid( self.grid ) ) then
            self.grid:Remove()
        end

        BRICKS_SERVER.Func.FillVariableConfigs( self, "NPCS", "NPCS" )

        for k, v in pairs( BS_ConfigCopyTable.NPCS or {} ) do
            local itemBack = vgui.Create( "DPanel", self )
            itemBack:Dock( TOP )
            itemBack:DockMargin( 0, 0, 0, 5 )
            itemBack:SetTall( 100 )
            itemBack:DockPadding( 0, 0, 25, 0 )
            itemBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.RoundedBox( 5, 5, 5, h-10, h-10, BRICKS_SERVER.Func.GetTheme( 2 ) )

                draw.SimpleText( v.Name, "BRICKS_SERVER_Font33", h+15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                draw.SimpleText( v.Type, "BRICKS_SERVER_Font20", h+15, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end

            local itemIcon = vgui.Create( "DModelPanel" , itemBack )
            itemIcon:SetPos( 5, 5 )
            itemIcon:SetSize( itemBack:GetTall()-10, itemBack:GetTall()-10 )
            itemIcon:SetModel( v.Model or "models/breen.mdl" )
            itemIcon:SetCamPos( itemIcon:GetCamPos()+Vector( 40, 0, 0 ) )
            itemIcon:SetColor( v.ModelColor or Color( 255, 255, 255 ) )
            function itemIcon:LayoutEntity(ent) return end

            if( IsValid( itemIcon.Entity ) ) then
                local eyepos = itemIcon.Entity:GetBonePosition( (itemIcon.Entity:LookupBone("ValveBiped.Bip01_Head1") or 1) ) or Vector( 0, 0, 0 )
                eyepos:Add(Vector(0, 0, 2))	-- Move up slightly
                itemIcon:SetLookAt(eyepos)
                itemIcon:SetCamPos(eyepos-Vector(-20, 0, 0))	-- Move cam in front of eyes
                itemIcon.Entity:SetEyeTarget(eyepos-Vector(-12, 0, 0))
            end

            local newItemActions = table.Copy( itemActions )
            if( BRICKS_SERVER.DEVCONFIG.NPCTypes[(v.Type or "")] and BRICKS_SERVER.DEVCONFIG.NPCTypes[(v.Type or "")].TypeDataFunction ) then
                newItemActions[2] = { (BRICKS_SERVER.Func.L( "edit" ) .. " " .. (BRICKS_SERVER.DEVCONFIG.NPCTypes[(v.Type or "")].TypeDataName or "Data")), function( k, v )
                    if( BRICKS_SERVER.DEVCONFIG.NPCTypes[(v.Type or "")] and BRICKS_SERVER.DEVCONFIG.NPCTypes[(v.Type or "")].TypeDataFunction ) then
                        BRICKS_SERVER.DEVCONFIG.NPCTypes[(v.Type or "")].TypeDataFunction( k, v )
                        BRICKS_SERVER.Func.ConfigChange( "NPCS" )
                    end
                end }
                newItemActions[3] = { BRICKS_SERVER.Func.L( "remove" ), function( k, v )
                    BS_ConfigCopyTable.NPCS[k] = nil
                    BRICKS_SERVER.Func.ConfigChange( "NPCS" )
                    self.RefreshPanel()
                end, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed }
            else
                newItemActions[2] = { BRICKS_SERVER.Func.L( "remove" ), function( k, v )
                    BS_ConfigCopyTable.NPCS[k] = nil
                    BRICKS_SERVER.Func.ConfigChange( "NPCS" )
                    self.RefreshPanel()
                end, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed }
            end

            for key2, val2 in ipairs( newItemActions ) do
                local itemAction = vgui.Create( "DButton", itemBack )
                itemAction:Dock( RIGHT )
                itemAction:SetText( "" )
                itemAction:DockMargin( 5, 25, 0, 25 )
                surface.SetFont( "BRICKS_SERVER_Font25" )
                local textX, textY = surface.GetTextSize( val2[1] )
                textX = textX+20
                itemAction:SetWide( math.max( (ScrW()/2560)*150, textX ) )
                local changeAlpha = 0
                itemAction.Paint = function( self2, w, h )
                    if( self2:IsDown() ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 0, 125 )
                    elseif( self2:IsHovered() ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
                    else
                        changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
                    end
                    
                    if( val2[3] ) then
                        draw.RoundedBox( 5, 0, 0, w, h, val2[3] )
                    else
                        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
                    end
            
                    surface.SetAlphaMultiplier( changeAlpha/255 )
                        if( val2[4] ) then
                            draw.RoundedBox( 5, 0, 0, w, h, val2[4] )
                        else
                            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                        end
                    surface.SetAlphaMultiplier( 1 )
            
                    draw.SimpleText( val2[1], "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end
                itemAction.DoClick = function()
                    val2[2]( k, v )
                end
            end
        end

        local addNewNPC = vgui.Create( "DButton", self )
        addNewNPC:Dock( TOP )
        addNewNPC:SetText( "" )
        addNewNPC:SetTall( 40 )
        local changeAlpha = 0
        addNewNPC.Paint = function( self2, w, h )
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
    
            draw.SimpleText( BRICKS_SERVER.Func.L( "addNPC" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        addNewNPC.DoClick = function()
            BS_ConfigCopyTable.NPCS = BS_ConfigCopyTable.NPCS or {}
            local newNPC = {
                Name = BRICKS_SERVER.Func.L( "newNPC" )
            }
            table.insert( BS_ConfigCopyTable.NPCS, newNPC )
            BRICKS_SERVER.Func.ConfigChange( "NPCS" )
            self.RefreshPanel()
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_npcs", PANEL, "bricks_server_scrollpanel" )]=])

