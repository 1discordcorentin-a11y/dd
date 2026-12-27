-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_732244d10bd6.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/associations/vgui/bricks_server_gangmenu_associations.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( gangTable )
    local panelTall = (ScrH()*0.65)-40

    local function CreateLoadingPopout()
        if( IsValid( self.popout ) ) then
            self.popout:Remove()
        end

        local popoutClose = vgui.Create( "DPanel", self )
        popoutClose:SetSize( self.panelWide, panelTall )
        popoutClose:SetAlpha( 0 )
        popoutClose:AlphaTo( 255, 0.2 )
        popoutClose.Paint = function( self2, w, h )
            surface.SetDrawColor( 0, 0, 0, 150 )
            surface.DrawRect( 0, 0, w, h )
            BRICKS_SERVER.Func.DrawBlur( self2, 2, 2 )
        end

        local popoutWide, popoutTall = self.panelWide*0.65, panelTall*0.25

        self.popout = vgui.Create( "DPanel", self )
        self.popout:SetSize( 0, 0 )
        self.popout:SizeTo( popoutWide, popoutTall, 0.2 )
        self.popout.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        end
        self.popout.OnSizeChanged = function( self2 )
            self2:SetPos( (self.panelWide/2)-(self2:GetWide()/2), (panelTall/2)-(self2:GetTall()/2) )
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

        local actionButton = vgui.Create( "DButton", self.popout )
        actionButton:Dock( BOTTOM )
        actionButton:SetTall( 40 )
        actionButton:SetText( "" )
        actionButton:DockMargin( 25, 0, 25, 25 )
        local changeAlpha = 0
        actionButton.Paint = function( self2, w, h )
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
        actionButton.DoClick = self.popout.ClosePopout

        local loadingPanel = vgui.Create( "DPanel", self.popout )
        loadingPanel:Dock( FILL )
        loadingPanel:DockMargin( 25, 10, 25, 10 )
        local loadingIcon = Material( "materials/bricks_server/loading.png" )
        loadingPanel.Paint = function( self2, w, h )
            surface.SetDrawColor( 255, 255, 255, 255 )
            surface.SetMaterial( loadingIcon )
            local size = 32
            surface.DrawTexturedRectRotated( w/2, h/2, size, size, -(CurTime() % 360 * 250) )
        
            draw.SimpleText( BRICKS_SERVER.Func.L( "loading" ), "BRICKS_SERVER_Font20", w/2, h/2+(size/2)+5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
        end
    end

    local topBar = vgui.Create( "DPanel", self )
    topBar:Dock( TOP )
    topBar:DockMargin( 10, 10, 10, 5 )
    topBar:SetTall( 40 )
    topBar.Paint = function( self2, w, h ) end

    local searchBarBack = vgui.Create( "DPanel", topBar )
    searchBarBack:Dock( FILL )
    local search = Material( "materials/bricks_server/search.png" )
    local Alpha = 0
    local Alpha2 = 20
    local searchBar
    local color1 = BRICKS_SERVER.Func.GetTheme( 2 )
    searchBarBack.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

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
    searchBar.OnEnter = function()
        CreateLoadingPopout()

        local canRequest, errorMsg, waitTime = BRICKS_SERVER.Func.RequestAssociationGangs( searchBar:GetValue() or "" )

        if( not canRequest ) then
            timer.Create( "BRS_ASSOCIATION_WAIT_" .. tostring( self ), (waitTime or 3), 1, function()
                local canRequest2, errorMsg2, waitTime2 = BRICKS_SERVER.Func.RequestAssociationGangs( searchBar:GetValue() or "" )
                if( not canRequest2 ) then
                    BRICKS_SERVER.Func.Message( errorMsg, BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                end
            end )
        end
    end

    local scrollPanel = vgui.Create( "bricks_server_scrollpanel", self )
    scrollPanel:Dock( FILL )
    scrollPanel:DockMargin( 10, 0, 10, 10 )
    scrollPanel.Paint = function( self, w, h ) end 

    BRICKS_SERVER.Func.RequestAssociationGangs( "" )

    function self.RefreshPanel( gangTables )
        scrollPanel:Clear()

        if( not gangTables or table.Count( gangTables or {} ) <= 0 ) then
            local text = BRICKS_SERVER.Func.L( "gangNoneFound" )
            surface.SetFont( "BRICKS_SERVER_Font25" )
            local textX, textY = surface.GetTextSize( text )
            textX, textY = textX+30, textY+20

            scrollPanel.Paint = function( self, w, h ) 
                draw.RoundedBox( 5, (w/2)-(textX/2), (h/2)-(textY/2), textX, textY, BRICKS_SERVER.Func.GetTheme( 3 ) )

                draw.SimpleText( text, "BRICKS_SERVER_Font23", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end 
        else
            scrollPanel.Paint = function( self, w, h ) end 
            
            for k, v in pairs( gangTables ) do
                local associationType = BRICKS_SERVER.Func.GangsGetAssociation( LocalPlayer():GetGangID(), k )

                local itemBack = vgui.Create( "DPanel", scrollPanel )
                itemBack:Dock( TOP )
                itemBack:DockMargin( 0, 0, 0, 5 )
                itemBack:SetTall( 100 )
                itemBack.Paint = function( self2, w, h )
                    draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                end

                if( LocalPlayer():GangHasPermission( "RequestAssociations" ) ) then
                    for key, val in pairs( BRICKS_SERVER.DEVCONFIG.GangAssociationTypes ) do
                        local associationButton = vgui.Create( "DButton", itemBack )
                        associationButton:Dock( RIGHT )
                        associationButton:DockMargin( 0, 10, 10, 10 )
                        associationButton:SetWide( itemBack:GetTall()-20 )
                        associationButton:SetText( "" )
                        local Alpha, iconAlpha = 0, 0
                        local iconMat
                        BRICKS_SERVER.Func.GetImage( val.Icon or "flag.png", function( mat ) 
                            iconMat = mat 
                        end )
                        local isAssociation = associationType == key
                        associationButton.Paint = function( self2, w, h )
                            if( self2:IsHovered() and not self2:IsDown() ) then
                                Alpha = math.Clamp( Alpha+5, 0, 50 )
                            else
                                Alpha = math.Clamp( Alpha-5, 0, 50 )
                            end
        
                            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        
                            surface.SetAlphaMultiplier( Alpha/255 )
                                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                            surface.SetAlphaMultiplier( 1 )

                            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
        
                            if( (self2:IsHovered() or isAssociation) and not self2:IsDown() ) then
                                iconAlpha = math.Clamp( iconAlpha+5, 20, 255 )
                            else
                                iconAlpha = math.Clamp( iconAlpha-5, 20, 255 )
                            end

                            surface.SetAlphaMultiplier( iconAlpha/255 )
                                draw.SimpleText( string.upper( key ), "BRICKS_SERVER_Font15", w/2, h-5, ((isAssociation and val.Color) or BRICKS_SERVER.Func.GetTheme( 6 )), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
                            surface.SetAlphaMultiplier( 1 )
                        end
                        associationButton.DoClick = function()
                            if( not isAssociation ) then
                                BRICKS_SERVER.Func.Query( val.Query, BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                                    net.Start( "BRS.Net.RequestGangAssociation" )
                                        net.WriteString( key )
                                        net.WriteUInt( k, 16 )
                                    net.SendToServer()
                                end )
                            else
                                BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangDissolveAssociation" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                                    net.Start( "BRS.Net.DissolveGangAssociation" )
                                        net.WriteUInt( k, 16 )
                                    net.SendToServer()
                                end )
                            end
                        end
                    end
                end

                local avatarBack = vgui.Create( "DPanel", itemBack )
                avatarBack:Dock( FILL )
                avatarBack:DockMargin( 15, 15, 15, 15 )
                local avatarBackSize = 70
                avatarBack.Paint = function( self2, w, h )
                    local textStartPos = avatarBackSize+15

                    surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
                    draw.NoTexture()
                    BRICKS_SERVER.Func.DrawCircle( (h-avatarBackSize)/2+(avatarBackSize/2), h/2, avatarBackSize/2, 45 )
            
                    draw.SimpleText( (v.Name or BRICKS_SERVER.Func.L( "gangNone" )), "BRICKS_SERVER_Font23", textStartPos, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )
            
                    draw.SimpleText( BRICKS_SERVER.Func.L( "gangAssociationStatus", ((associationType and associationType) or BRICKS_SERVER.Func.L( "gangNeutral" )) ), "BRICKS_SERVER_Font17", textStartPos, h/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                end

            end
        end

        if( IsValid( self.popout ) ) then
            self.popout.ClosePopout()
        end
    end

    hook.Add( "BRS.Hooks.RefreshGangAssociations", self, function( self, gangTables )
        if( IsValid( self ) ) then
            if( gangTables ) then
                self.RefreshPanel( gangTables )
            else
                BRICKS_SERVER.Func.RequestAssociationGangs( searchBar:GetValue() or "" )
            end
        else
            hook.Remove( "BRS.Hooks.RefreshGangAssociations", self )
        end
    end )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_associations", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/leaderboards/client/cl_gang_leaderboards.lua",[=[
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "gangLeaderboards" ), "bricks_server_config_gang_leaderboards", "gangs" )

net.Receive( "BRS.Net.SendGangLeaderboardTables", function()
    BRS_GANG_LEADERBOARDS = net.ReadTable() or {}

    hook.Run( "BRS.Hooks.RefreshGangLeaderboards" )
end )

net.Receive( "BRS.Net.SendLeaderboardGangTables", function()
    if( not BRICKS_SERVER_GANGS ) then
        BRICKS_SERVER_GANGS = {}
    end

    for k, v in pairs( net.ReadTable() or {} ) do
        if( not BRICKS_SERVER_GANGS[k] ) then
            BRICKS_SERVER_GANGS[k] = {}
        end

        for key, val in pairs( v ) do
            BRICKS_SERVER_GANGS[k][key] = val
        end
    end

    hook.Run( "BRS.Hooks.RefreshGangLeaderboards" )
end )

function BRICKS_SERVER.Func.RequestLeaderboardGangs()
    if( CurTime() < (BRS_REQUEST_LEADERBOARDGANG_COOLDOWN or 0) ) then return end

    BRS_REQUEST_LEADERBOARDGANG_COOLDOWN = CurTime()+10

    net.Start( "BRS.Net.RequestLeaderboardGangs" )
    net.SendToServer()
end

function BRICKS_SERVER.Func.RequestGangLeaderboards()
    if( CurTime() < (BRS_REQUEST_GANGLEADERBOARDS_COOLDOWN or 0) ) then return end

    BRS_REQUEST_GANGLEADERBOARDS_COOLDOWN = CurTime()+1

    net.Start( "BRS.Net.RequestGangLeaderboards" )
    net.SendToServer()
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/leaderboards/vgui/bricks_server_config_gang_leaderboards.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( configPanel )
    function self.RefreshPanel()
        self:Clear()

        for k, v in pairs( BS_ConfigCopyTable.GANGS.Leaderboards or {} ) do
            local itemActions = {
                [1] = { BRICKS_SERVER.Func.L( "edit" ), function()
                    BRICKS_SERVER.Func.CreateLeaderboardEditor( v, function( leaderboardTable ) 
                        BS_ConfigCopyTable.GANGS.Leaderboards[k] = leaderboardTable
                        BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                        self.RefreshPanel()
                    end, function() end )
                end },
                [2] = { BRICKS_SERVER.Func.L( "remove" ), function()
                    BS_ConfigCopyTable.GANGS.Leaderboards[k] = nil
                    BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                    self.RefreshPanel()
                end, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed }
            }

            local devConfigTable = BRICKS_SERVER.DEVCONFIG.GangLeaderboards[(v.Type or "")] or {}

            local itemBack = vgui.Create( "DPanel", self )
            itemBack:Dock( TOP )
            itemBack:DockMargin( 0, 0, 0, 5 )
            itemBack:SetTall( 100 )
            itemBack:DockPadding( 0, 0, 25, 0 )
            itemBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.RoundedBoxEx( 5, 0, 0, 25, h, (v.Color or BRICKS_SERVER.Func.GetTheme( 5 )), true, false, true, false )

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                surface.DrawRect( 5, 0, 20, h )

                draw.SimpleText( v.Name, "BRICKS_SERVER_Font33", 20, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                draw.SimpleText( BRICKS_SERVER.Func.L( "type" ) .. ": " .. (devConfigTable.Name or BRICKS_SERVER.Func.L( "nil" )), "BRICKS_SERVER_Font20", 20, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end

            for key2, val2 in ipairs( itemActions ) do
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
                    if( self2:IsHovered() and not self2:IsDown() ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
                    else
                        changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
                    end
                    
                    draw.RoundedBox( 5, 0, 0, w, h, val2[3] or BRICKS_SERVER.Func.GetTheme( 2 ) )
            
                    surface.SetAlphaMultiplier( changeAlpha/255 )
                        draw.RoundedBox( 5, 0, 0, w, h, val2[4] or BRICKS_SERVER.Func.GetTheme( 3 ) )
                    surface.SetAlphaMultiplier( 1 )

                    BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, val2[4] or BRICKS_SERVER.Func.GetTheme( 3 ) )
            
                    draw.SimpleText( val2[1], "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end
                itemAction.DoClick = function()
                    val2[2]()
                end
            end
        end

        local addNewButton = vgui.Create( "DButton", self )
        addNewButton:Dock( TOP )
        addNewButton:SetText( "" )
        addNewButton:DockMargin( 0, 0, 0, 5 )
        addNewButton:SetTall( 40 )
        local changeAlpha = 0
        addNewButton.Paint = function( self2, w, h )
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
    
            draw.SimpleText( BRICKS_SERVER.Func.L( "gangAddLeaderboard" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        addNewButton.DoClick = function()
            local options = {}
			for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangLeaderboards ) do
				options[k] = v.Name
			end

			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "gangNewLeaderboardType" ), "", options, function( value, data ) 
				if( options[data] and BRICKS_SERVER.DEVCONFIG.GangLeaderboards[data] ) then
                    table.insert( BS_ConfigCopyTable.GANGS.Leaderboards, {
                        Name = BRICKS_SERVER.Func.L( "gangNewLeaderboard" ), 
                        Type = data
                    } )

                    BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                    self.RefreshPanel()
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
				end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_gang_leaderboards", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/leaderboards/vgui/bricks_server_gangmenu_leaderboards.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:DockMargin( 10, 10, 10, 10 )
end

function PANEL:FillPanel( gangTable )
    BRICKS_SERVER.Func.RequestGangLeaderboards()

    function self.RefreshPanel()
        self:Clear()

        for k, v in pairs( BRICKS_SERVER.CONFIG.GANGS.Leaderboards or {} ) do
            local leaderboardTable = (BRS_GANG_LEADERBOARDS or {})[k] or {}

            local itemBack = vgui.Create( "DPanel", self )
            itemBack:Dock( TOP )
            itemBack:DockMargin( 0, 0, 0, 5 )
            itemBack:SetTall( 140 )
            itemBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            end

            local topBar = vgui.Create( "DPanel", itemBack )
            topBar:Dock( TOP )
            topBar:SetTall( 40 )
            surface.SetFont( "BRICKS_SERVER_Font20" )
            local nameX, nameY = surface.GetTextSize( v.Name )
            topBar.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                BRICKS_SERVER.Func.DrawPartialRoundedBox( 5, 0, 0, 3, h, (v.Color or BRICKS_SERVER.Func.GetTheme( 5 )), 10, h )
            
                draw.SimpleText( v.Name, "BRICKS_SERVER_Font20", 15, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
            end

            local occupyingGangTable = {}
            if( leaderboardTable.GangID ) then
                if( BRICKS_SERVER_GANGS[leaderboardTable.GangID or 0] ) then
                    occupyingGangTable = BRICKS_SERVER_GANGS[leaderboardTable.GangID or 0]
                else
                    BRICKS_SERVER.Func.RequestLeaderboardGangs()
                end
            end

            local rightBackTall = itemBack:GetTall()-topBar:GetTall()

            local rightBack = vgui.Create( "DPanel", itemBack )
            rightBack:Dock( RIGHT )
            rightBack:DockMargin( 0, 0, 15, 0 )
            rightBack:SetWide( 150 )
            rightBack.Paint = function( self2, w, h ) end

            local noticeBack = vgui.Create( "DPanel", rightBack )
            noticeBack:SetSize( 0, 35 )
            noticeBack:SetPos( (rightBack:GetWide()/2)-(noticeBack:GetWide()/2), (rightBackTall/2)-(noticeBack:GetTall()/2) )
            noticeBack.Paint = function( self2, w, h ) end

            local itemNotices = {}

            local devConfig = BRICKS_SERVER.DEVCONFIG.GangLeaderboards[v.Type]

            if( devConfig ) then
                table.insert( itemNotices, { devConfig.FormatDescription( leaderboardTable.SortValue or 0 ), devConfig.Color } )
            end

            for k, v in pairs( itemNotices ) do
                surface.SetFont( "BRICKS_SERVER_Font23" )
                local textX, textY = surface.GetTextSize( v[1] )
                local boxW, boxH = textX+15, textY+5

                local itemInfoNotice = vgui.Create( "DPanel", noticeBack )
                itemInfoNotice:Dock( LEFT )
                itemInfoNotice:DockMargin( 0, 0, 5, 0 )
                itemInfoNotice:SetWide( boxW )
                itemInfoNotice.Paint = function( self2, w, h ) 
                    draw.RoundedBox( 5, 0, 0, w, h, (v[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )
                    draw.SimpleText( v[1], "BRICKS_SERVER_Font23", w/2, (h/2)-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                if( noticeBack:GetWide() <= 5 ) then
                    noticeBack:SetSize( noticeBack:GetWide()+boxW, boxH )
                else
                    noticeBack:SetSize( noticeBack:GetWide()+5+boxW, boxH )
                end

                if( noticeBack:GetWide() > rightBack:GetWide() ) then
                    rightBack:SetWide( noticeBack:GetWide() )
                end

                noticeBack:SetPos( (rightBack:GetWide()/2)-(noticeBack:GetWide()/2), (rightBackTall/2)-(noticeBack:GetTall()/2) )
            end

            local avatarBack = vgui.Create( "DPanel", itemBack )
            avatarBack:Dock( FILL )
            avatarBack:DockMargin( 15, 15, 15, 15 )
            local avatarBackSize = 70
            local avatarSize = (occupyingGangTable.Icon and avatarBackSize*0.6) or 32
            avatarBack.Paint = function( self2, w, h )
                local textStartPos = avatarBackSize+15

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.NoTexture()
                BRICKS_SERVER.Func.DrawCircle( (h-avatarBackSize)/2+(avatarBackSize/2), h/2, avatarBackSize/2, 45 )
        
                draw.SimpleText( (occupyingGangTable.Name or BRICKS_SERVER.Func.L( "gangNone" )), "BRICKS_SERVER_Font23", textStartPos, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )
        
                draw.SimpleText( BRICKS_SERVER.Func.L( "gangID", (leaderboardTable.GangID or 0) ), "BRICKS_SERVER_Font17", textStartPos, h/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end
            
        end
    end
    self.RefreshPanel()

    hook.Add( "BRS.Hooks.RefreshGangLeaderboards", self, function()
        if( IsValid( self ) ) then
            self.RefreshPanel()
        else
            hook.Remove( "BRS.Hooks.RefreshGangLeaderboards", self )
        end
    end )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_leaderboards", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/territories/client/cl_gang_territories.lua",[=[
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "gangTerritories" ), "bricks_server_config_gang_territories", "gangs" )

BRS_GANG_TERRITORIES = BRS_GANG_TERRITORIES or {}
net.Receive( "BRS.Net.SendGangTerritoriesTable", function()
    BRS_GANG_TERRITORIES = net.ReadTable() or {}

    hook.Run( "BRS.Hooks.RefreshGangTerritories" )
end )

net.Receive( "BRS.Net.SendGangTerritoriesValue", function()
    if( not BRS_GANG_TERRITORIES ) then
        BRS_GANG_TERRITORIES = {}
    end

    BRS_GANG_TERRITORIES[net.ReadUInt( 8 ) or 0] = net.ReadTable() or {}

    hook.Run( "BRS.Hooks.RefreshGangTerritories" )
end )

net.Receive( "BRS.Net.SendTerritoryGangTables", function()
    if( not BRICKS_SERVER_GANGS ) then
        BRICKS_SERVER_GANGS = {}
    end

    for k, v in pairs( net.ReadTable() or {} ) do
        if( not BRICKS_SERVER_GANGS[k] ) then
            BRICKS_SERVER_GANGS[k] = {}
        end

        for key, val in pairs( v ) do
            BRICKS_SERVER_GANGS[k][key] = val
        end
    end

    hook.Run( "BRS.Hooks.RefreshGangTerritories" )
end )

function BRICKS_SERVER.Func.RequestTerritoryGangs()
    if( CurTime() < (BRS_REQUEST_TERRITORYGANG_COOLDOWN or 0) ) then return end

    BRS_REQUEST_TERRITORYGANG_COOLDOWN = CurTime()+10

    net.Start( "BRS.Net.RequestTerritoryGangs" )
    net.SendToServer()
end

function BRICKS_SERVER.Func.RequestTerritoryIconMat( territoryKey )
    if( CurTime() < (BRS_REQUEST_TERRITORYICONMAT_COOLDOWN or 0) ) then return end

    BRS_REQUEST_TERRITORYICONMAT_COOLDOWN = CurTime()+10

    local gangID = (BRS_GANG_TERRITORIES[territoryKey] or {}).GangID

    if( not BRICKS_SERVER_GANGS ) then return end
    
    local iconURL = (BRICKS_SERVER_GANGS[gangID] or {}).Icon
    if( not iconURL or not BRICKS_SERVER.Func.CheckGangIconURL( iconURL ) ) then return end

    if( not string.StartWith( iconURL, "http" ) ) then
        BRS_GANG_TERRITORIES[territoryKey].IconMat = Material( iconURL, "noclamp smooth" )
    end

    BRICKS_SERVER.Func.GetImage( iconURL, function( mat ) 
        BRS_GANG_TERRITORIES[territoryKey].IconMat = mat 
    end )
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/territories/client/cl_gang_territory_hud.lua",[=[
-- Territoires en zones : HUD haut d'écran (zone où tu te trouves + famille propriétaire + barre de capture)
-- et contour 3D de la zone. Remplace l'affichage des drapeaux.

BRS_GANG_ZONES = BRS_GANG_ZONES or {}            -- [key] = { min = Vector, max = Vector }
BRS_GANG_ZONE_CONTEST = BRS_GANG_ZONE_CONTEST or {} -- [key] = { g = gangID, name = string, pct = 0-100 }

net.Receive( "BRS.Net.SendGangZones", function()
    BRS_GANG_ZONES = net.ReadTable() or {}

    -- Le menu Territoires ne liste que les territoires ayant une zone : on le rafraîchit à réception.
    hook.Run( "BRS.Hooks.RefreshGangTerritories" )
end )

net.Receive( "BRS.Net.SendGangZoneContest", function()
    BRS_GANG_ZONE_CONTEST = net.ReadTable() or {}
end )

-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de carte
-- bleu nuit, un trait de la couleur du territoire, le nom, « Contrôlé par … » et la barre de capture
-- sans fond. La place en haut à gauche est donnée par Sunset.Epure.Pile (sous le rappel des touches,
-- la radio et une annonce de famille, au-dessus des notifications).
local cTxt    = Color( 238, 240, 255 )
local cMuted  = Color( 204, 209, 232 )
local cGold   = Color( 255, 194, 75 )
local cGreen  = Color( 46, 230, 168 )

local function InBox( p, mn, mx )
    return p.x >= mn.x and p.x <= mx.x and p.y >= mn.y and p.y <= mx.y and p.z >= mn.z and p.z <= mx.z
end

-- Infos d'affichage d'une zone (nom + couleur), portées par la zone elle-même.
local function ZoneInfo( key )
    local z = (BRS_GANG_ZONES or {})[key]
    if( not z ) then return nil end

    local col = cGold
    if( istable( z.color ) ) then
        col = Color( z.color[1] or 255, z.color[2] or 255, z.color[3] or 255 )
    end

    return { name = z.name or "?", color = col }
end

-- Zone dans laquelle se trouve le joueur local (nil sinon).
local function CurrentZoneKey()
    local ply = LocalPlayer()
    if( not IsValid( ply ) ) then return nil end

    local pos = ply:GetPos()
    for key, z in pairs( BRS_GANG_ZONES ) do
        if( z.min and z.max and InBox( pos, z.min, z.max ) ) then
            return key
        end
    end
    return nil
end

--[[ ------------------------------------------------- HUD haut d'écran ]]--

hook.Add( "HUDPaint", "BRS_GangZoneHUD", function()
    local key = CurrentZoneKey()
    if( not key ) then return end

    local cfg = ZoneInfo( key )
    if( not cfg ) then return end

    local terrColor = cfg.color or cGold
    local terr = BRS_GANG_TERRITORIES[key] or {}
    local contest = BRS_GANG_ZONE_CONTEST[key]

    -- Nom du propriétaire
    local ownerName, ownerFree = nil, true
    if( terr.Claimed and terr.GangID ) then
        ownerFree = false
        local gt = (BRICKS_SERVER_GANGS or {})[terr.GangID]
        ownerName = (gt and gt.Name) or nil
        if( not ownerName and isfunction( BRICKS_SERVER.Func.RequestTerritoryGangs ) ) then
            BRICKS_SERVER.Func.RequestTerritoryGangs()
            ownerName = "..."
        end
    end

    local E = Sunset and Sunset.Epure
    if( not E ) then return end
    local U = E.U

    local fTitre, fSous, fPetit = Sunset:CreateFont( "Bold", 20 ), Sunset:CreateFont( "Bold", 15 ), Sunset:CreateFont( "Bold", 14 )
    local _, hTitre = E.Largeur( "A", fTitre )
    local _, hSous = E.Largeur( "A", fSous )
    local _, hPetit = E.Largeur( "A", fPetit )
    local hBarre = math.max( 4, U( 5 ) )
    local hHaut = hTitre + hSous
    local h = hHaut + (contest and (U( 6 ) + hPetit + U( 4 ) + hBarre + 1) or 0)

    -- En haut a gauche : le centre est pris par la barre du HUD, la droite par le logo
    local x = U( 25 )
    local y = E.Pile( "hg", "famille_territoire", 4, h )

    -- trait de la couleur du territoire (le long du titre + propriétaire)
    local tx = x + E.Trait( x, y, hHaut, terrColor ) + U( 10 )
    E.Texte( string.upper( cfg.name or "?" ), fTitre, tx, y, cTxt, nil, TEXT_ALIGN_TOP )

    if( ownerFree ) then
        E.Texte( BRICKS_SERVER.Func.L( "gangZoneOwnerNone" ), fSous, tx, y + hTitre, cMuted, nil, TEXT_ALIGN_TOP )
    else
        local ow = E.Texte( "Contrôlé par ", fSous, tx, y + hTitre, cMuted, nil, TEXT_ALIGN_TOP )
        E.Texte( ownerName or "?", fSous, tx + ow, y + hTitre, cGold, nil, TEXT_ALIGN_TOP )
    end

    -- Barre de capture (contestation en cours), sous le nom
    if( contest ) then
        local bw = U( 260 )
        local by = y + hHaut + U( 6 )

        E.Texte( BRICKS_SERVER.Func.L( "gangZoneCapturing" ) .. " · " .. (contest.name or "?"), fPetit, x, by, cGreen, nil, TEXT_ALIGN_TOP )
        E.Texte( (contest.pct or 0) .. " %", fPetit, x + bw, by, cGreen, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
        E.Barre( x, by + hPetit + U( 4 ), bw, hBarre, (contest.pct or 0) / 100, cGreen )
    end
end )

--[[ ------------------------------------------------- contour 3D des zones proches ]]--

hook.Add( "PostDrawTranslucentRenderables", "BRS_GangZoneBoxes", function( bDepth, bSkybox )
    if( bSkybox ) then return end

    local ply = LocalPlayer()
    if( not IsValid( ply ) ) then return end

    -- RP : le contour n'est visible que quand on tient l'outil de zones (Territory Placer).
    local wep = ply:GetActiveWeapon()
    if( not IsValid( wep ) or wep:GetClass() ~= "gmod_tool" ) then return end
    if( ply:GetInfo( "gmod_toolmode" ) ~= "bricks_server_territory_placer" ) then return end

    local eyePos = ply:EyePos()
    local renderDist = BRICKS_SERVER.DEVCONFIG.GangZoneRenderDistance or 4000
    local renderDistSqr = renderDist * renderDist

    for key, z in pairs( BRS_GANG_ZONES ) do
        if( not z.min or not z.max ) then continue end

        local center = (z.min + z.max) * 0.5
        if( eyePos:DistToSqr( center ) > renderDistSqr ) then continue end

        local col = istable( z.color ) and Color( z.color[1] or 255, z.color[2] or 255, z.color[3] or 255 ) or cGold

        render.DrawWireframeBox( vector_origin, angle_zero, z.min, z.max, Color( col.r, col.g, col.b, 220 ), true )
    end
end )
]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/territories/shared/sh_gang_territories.lua",[=[
function BRICKS_SERVER.Func.GangTerritoryExists( territoryKey )
    if( territoryKey and BRS_GANG_TERRITORIES and BRS_GANG_TERRITORIES[territoryKey] ) then return BRS_GANG_TERRITORIES[territoryKey] end

    if( BRICKS_SERVER.CONFIG.GANGS.Territories[territoryKey] ) then
        if( not BRS_GANG_TERRITORIES ) then
            BRS_GANG_TERRITORIES = {}
        end

        BRS_GANG_TERRITORIES[territoryKey] = { 
            Claimed = false
        }

        return BRS_GANG_TERRITORIES[territoryKey]
    end

    return false
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/territories/vgui/bricks_server_config_gang_territories.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( configPanel )
    function self.RefreshPanel()
        self:Clear()

        for k, v in pairs( BS_ConfigCopyTable.GANGS.Territories or {} ) do
            local itemActions = {
                [1] = { BRICKS_SERVER.Func.L( "edit" ), function()
                    BRICKS_SERVER.Func.CreateTerritoryEditor( v, function( territoryTable ) 
                        BS_ConfigCopyTable.GANGS.Territories[k] = territoryTable
                        BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                        self.RefreshPanel()
                    end, function() end )
                end },
                [2] = { BRICKS_SERVER.Func.L( "remove" ), function()
                    BS_ConfigCopyTable.GANGS.Territories[k] = nil
                    BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                    self.RefreshPanel()
                end, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed }
            }

            local itemBack = vgui.Create( "DPanel", self )
            itemBack:Dock( TOP )
            itemBack:DockMargin( 0, 0, 0, 5 )
            itemBack:SetTall( 100 )
            itemBack:DockPadding( 0, 0, 25, 0 )
            itemBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.RoundedBoxEx( 5, 0, 0, 25, h, (v.Color or BRICKS_SERVER.Func.GetTheme( 5 )), true, false, true, false )

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                surface.DrawRect( 5, 0, 20, h )

                draw.SimpleText( v.Name, "BRICKS_SERVER_Font33", 20, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end

            for key2, val2 in ipairs( itemActions ) do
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
                    if( self2:IsHovered() and not self2:IsDown() ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
                    else
                        changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
                    end
                    
                    draw.RoundedBox( 5, 0, 0, w, h, val2[3] or BRICKS_SERVER.Func.GetTheme( 2 ) )
            
                    surface.SetAlphaMultiplier( changeAlpha/255 )
                        draw.RoundedBox( 5, 0, 0, w, h, val2[4] or BRICKS_SERVER.Func.GetTheme( 3 ) )
                    surface.SetAlphaMultiplier( 1 )

                    BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, val2[4] or BRICKS_SERVER.Func.GetTheme( 3 ) )
            
                    draw.SimpleText( val2[1], "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end
                itemAction.DoClick = function()
                    val2[2]()
                end
            end

            surface.SetFont( "BRICKS_SERVER_Font33" )
            local nameX, nameY = surface.GetTextSize( v.Name )

            local noticeBack = vgui.Create( "DPanel", itemBack )
            noticeBack:SetSize( 0, 35 )
            noticeBack:SetPos( 20, 5+nameY+10 )
            noticeBack.Paint = function( self2, w, h ) end

            local itemNotices = {}

            for key, val in pairs( v.Rewards or {} ) do
                local devConfig = BRICKS_SERVER.DEVCONFIG.GangRewards[key]

                if( not devConfig ) then continue end

                table.insert( itemNotices, { devConfig.FormatDescription( val ), devConfig.Color } )
            end

            for k, v in pairs( itemNotices ) do
                surface.SetFont( "BRICKS_SERVER_Font23" )
                local textX, textY = surface.GetTextSize( v[1] )
                local boxW, boxH = textX+10, textY

                local itemInfoNotice = vgui.Create( "DPanel", noticeBack )
                itemInfoNotice:Dock( LEFT )
                itemInfoNotice:DockMargin( 0, 0, 5, 0 )
                itemInfoNotice:SetWide( boxW )
                itemInfoNotice.Paint = function( self2, w, h ) 
                    draw.RoundedBox( 5, 0, 0, w, h, (v[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )
                    draw.SimpleText( v[1], "BRICKS_SERVER_Font23", w/2, (h/2)-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                if( noticeBack:GetWide() <= 5 ) then
                    noticeBack:SetSize( noticeBack:GetWide()+boxW, boxH )
                else
                    noticeBack:SetSize( noticeBack:GetWide()+5+boxW, boxH )
                end
            end
        end

        local addNewButton = vgui.Create( "DButton", self )
        addNewButton:Dock( TOP )
        addNewButton:SetText( "" )
        addNewButton:DockMargin( 0, 0, 0, 5 )
        addNewButton:SetTall( 40 )
        local changeAlpha = 0
        addNewButton.Paint = function( self2, w, h )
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
    
            draw.SimpleText( BRICKS_SERVER.Func.L( "gangAddTerritory" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        addNewButton.DoClick = function()
            if( not BS_ConfigCopyTable.GANGS.Territories ) then
                BS_ConfigCopyTable.GANGS.Territories = {}
            end

            table.insert( BS_ConfigCopyTable.GANGS.Territories, {
                Name = BRICKS_SERVER.Func.L( "gangNewTerritory" ), 
                Color = BRICKS_SERVER.Func.GetTheme( 5 ),
                RewardTime = 60,
                Rewards = {}
            } )

            BRICKS_SERVER.Func.ConfigChange( "GANGS" )
            self.RefreshPanel()
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_gang_territories", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/submodules/territories/vgui/bricks_server_gangmenu_territories.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:DockMargin( 10, 10, 10, 10 )
end

function PANEL:FillPanel( gangTable )
    function self.RefreshPanel()
        self:Clear()

        for k, v in pairs( BRICKS_SERVER.CONFIG.GANGS.Territories or {} ) do
            local territoryTable = (BRS_GANG_TERRITORIES or {})[k] or {}
            local claimed = territoryTable.Claimed

            local itemBack = vgui.Create( "DPanel", self )
            itemBack:Dock( TOP )
            itemBack:DockMargin( 0, 0, 0, 5 )
            itemBack:SetTall( 140 )
            itemBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            end

            local topBar = vgui.Create( "DPanel", itemBack )
            topBar:Dock( TOP )
            topBar:SetTall( 40 )
            surface.SetFont( "BRICKS_SERVER_Font20" )
            local nameX, nameY = surface.GetTextSize( v.Name )
            topBar.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                BRICKS_SERVER.Func.DrawPartialRoundedBox( 5, 0, 0, 3, h, (v.Color or BRICKS_SERVER.Func.GetTheme( 5 )), 10, h )
            
                draw.SimpleText( v.Name, "BRICKS_SERVER_Font20", 15, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )

                local text = (claimed and BRICKS_SERVER.Func.L( "gangClaimed" )) or BRICKS_SERVER.Func.L( "gangUnclaimed" )

                surface.SetFont( "BRICKS_SERVER_Font20" )
                local textX, textY = surface.GetTextSize( text )
                local boxW, boxH = textX+10, textY+3

                draw.RoundedBox( 5, 15+nameX+10, (h/2)-(boxH/2), boxW, boxH, (claimed and BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen) or BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
                draw.SimpleText( text, "BRICKS_SERVER_Font20", 15+nameX+10+(boxW/2), h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

                if( claimed ) then
                    local timeSince = math.max( 0, math.floor( os.time()-(territoryTable.ClaimedAt or 0) ) )

                    draw.SimpleText( BRICKS_SERVER.Func.L( "gangClaimedAgo", BRICKS_SERVER.Func.FormatWordTime( timeSince ) ), "BRICKS_SERVER_Font20", w-10, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                end
            end

            local rewardsBackTall = itemBack:GetTall()-topBar:GetTall()

            local rewardsBack = vgui.Create( "DPanel", itemBack )
            rewardsBack:Dock( RIGHT )
            rewardsBack:DockMargin( 0, 0, 15, 0 )
            rewardsBack:SetWide( 150 )
            local noticeBack
            rewardsBack.Paint = function( self2, w, h ) 
                if( v.Rewards and table.Count( v.Rewards ) > 0 ) then
                    if( not IsValid( noticeBack ) ) then return end

                    local noticeX, noticeY = noticeBack:GetPos()
                    local noticeW, noticeH = noticeBack:GetSize()

                    draw.SimpleText( BRICKS_SERVER.Func.L( "gangRewards" ), "BRICKS_SERVER_Font23", w/2, noticeY-5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )

                    draw.SimpleText( BRICKS_SERVER.Func.L( "gangRewardsEvery", BRICKS_SERVER.Func.FormatWordTime( v.RewardTime ) ), "BRICKS_SERVER_Font17", w/2, noticeY+noticeH+5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
                else
                    draw.SimpleText( BRICKS_SERVER.Func.L( "gangRewards" ), "BRICKS_SERVER_Font23", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
                    draw.SimpleText( BRICKS_SERVER.Func.L( "none" ), "BRICKS_SERVER_Font17", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
                end
            end

            noticeBack = vgui.Create( "DPanel", rewardsBack )
            noticeBack:SetSize( 0, 35 )
            noticeBack:SetPos( (rewardsBack:GetWide()/2)-(noticeBack:GetWide()/2), (rewardsBackTall/2)-(noticeBack:GetTall()/2) )
            noticeBack.Paint = function( self2, w, h ) end

            local itemNotices = {}

            for key, val in pairs( v.Rewards or {} ) do
                local devConfig = BRICKS_SERVER.DEVCONFIG.GangRewards[key]

                if( not devConfig ) then continue end

                table.insert( itemNotices, { devConfig.FormatDescription( val ), devConfig.Color } )
            end

            for k, v in pairs( itemNotices ) do
                surface.SetFont( "BRICKS_SERVER_Font23" )
                local textX, textY = surface.GetTextSize( v[1] )
                local boxW, boxH = textX+10, textY

                local itemInfoNotice = vgui.Create( "DPanel", noticeBack )
                itemInfoNotice:Dock( LEFT )
                itemInfoNotice:DockMargin( 0, 0, 5, 0 )
                itemInfoNotice:SetWide( boxW )
                itemInfoNotice.Paint = function( self2, w, h ) 
                    draw.RoundedBox( 5, 0, 0, w, h, (v[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )
                    draw.SimpleText( v[1], "BRICKS_SERVER_Font23", w/2, (h/2)-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                if( noticeBack:GetWide() <= 5 ) then
                    noticeBack:SetSize( noticeBack:GetWide()+boxW, boxH )
                else
                    noticeBack:SetSize( noticeBack:GetWide()+5+boxW, boxH )
                end

                if( noticeBack:GetWide() > rewardsBack:GetWide() ) then
                    rewardsBack:SetWide( noticeBack:GetWide() )
                end

                noticeBack:SetPos( (rewardsBack:GetWide()/2)-(noticeBack:GetWide()/2), (rewardsBackTall/2)-(noticeBack:GetTall()/2) )
            end

            local claimedGangTable = {}
            if( claimed ) then
                if( BRICKS_SERVER_GANGS[territoryTable.GangID or 0] ) then
                    claimedGangTable = BRICKS_SERVER_GANGS[territoryTable.GangID or 0]
                else
                    BRICKS_SERVER.Func.RequestTerritoryGangs()
                end
            end

            local avatarBack = vgui.Create( "DPanel", itemBack )
            avatarBack:Dock( FILL )
            avatarBack:DockMargin( 15, 15, 15, 15 )
            local avatarBackSize = 70
            local avatarSize = (claimedGangTable.Icon and avatarBackSize*0.6) or 32
            avatarBack.Paint = function( self2, w, h )
                local textStartPos = avatarBackSize+15

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.NoTexture()
                BRICKS_SERVER.Func.DrawCircle( (h-avatarBackSize)/2+(avatarBackSize/2), h/2, avatarBackSize/2, 45 )
        
                draw.SimpleText( (claimedGangTable.Name or BRICKS_SERVER.Func.L( "gangNone" )), "BRICKS_SERVER_Font23", textStartPos, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )
        
                draw.SimpleText( BRICKS_SERVER.Func.L( "gangID", (claimedGangTable.GangID or 0) ), "BRICKS_SERVER_Font17", textStartPos, h/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end
        end
    end
    self.RefreshPanel()

    hook.Add( "BRS.Hooks.RefreshGangTerritories", self, function()
        if( IsValid( self ) ) then
            self.RefreshPanel()
        else
            hook.Remove( "BRS.Hooks.RefreshGangTerritories", self )
        end
    end )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_territories", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_colsheet_ranks.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "ActiveButton", "ActiveButton" )

function PANEL:Init()
	self.Navigation = vgui.Create( "bricks_server_scrollpanel", self )
	self.Navigation:Dock( LEFT )
	self.Navigation:SetWidth( 200 )
	self.Navigation.Paint = function( self2, w, h )
		surface.SetAlphaMultiplier( 200/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
		surface.SetAlphaMultiplier( 1 )
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )

	self.Items = {}
end

function PANEL:UseButtonOnlyStyle()
	self.ButtonOnly = true
end

function PANEL:AddSheet( label, panel, color )

	if ( !IsValid( panel ) ) then return end

	local Sheet = {}
	Sheet.Button = vgui.Create( "DButton", self.Navigation )
	Sheet.Button.Target = panel
	Sheet.Button:Dock( TOP )
	Sheet.Button:DockMargin( 5, 0, 5, 0 )
	Sheet.Button:SetText( "" )
	Sheet.Button:SetTall( 30 )
	local changeAlpha = 0
	Sheet.Button.Paint = function( self2, w, h )
		local backColor = (isfunction( color ) and color()) or color

		if( self2:IsDown() or self2.m_bSelected ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 50 )
		elseif( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 10 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 50 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, backColor or BRICKS_SERVER.Func.GetTheme( 4 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( ((isfunction( label ) and label()) or label), "BRICKS_SERVER_Font20", 10, h/2, (backColor or BRICKS_SERVER.Func.GetTheme( 5 )), 0, TEXT_ALIGN_CENTER )
	end

	Sheet.Button.DoClick = function( self2 )
		if( not Sheet.Button.m_bSelected ) then
			changeAlpha = 0
		end

		self:SetActiveButton( Sheet.Button )
	end

	Sheet.Button.label = ((isfunction( label ) and label()) or label)

	Sheet.Panel = panel
	Sheet.Panel:SetParent( self.Content )
	Sheet.Panel:SetVisible( false )

	if ( self.ButtonOnly ) then
		Sheet.Button:SizeToContents()
	end

	table.insert( self.Items, Sheet )

	if ( !IsValid( self.ActiveButton ) ) then
		self:SetActiveButton( Sheet.Button )
	end
	
	return Sheet
end

function PANEL:Think()
	for k, v in pairs( self.Items ) do
		if( v.Think ) then
			v.Think()
		end
	end
end

function PANEL:SetActiveButton( active )
	if ( self.ActiveButton == active ) then return end

	if ( self.ActiveButton && self.ActiveButton.Target ) then
		local targetPanel = self.ActiveButton.Target
		targetPanel:SetVisible( false )
		self.ActiveButton:SetSelected( false )
		self.ActiveButton:SetToggle( false )
	end

	self.ActiveButton = active
	active.Target:SetVisible( true )
	active:SetSelected( true )
	active:SetToggle( true )

	if( active.onLoad ) then
		active.onLoad()
	end

	self.Content:InvalidateLayout()
end

function PANEL:SetActiveSheet( sheetLabel )
	if( not sheetLabel ) then return end

	for k, v in pairs( self.Items ) do
		if( v.Button and v.Button.label and v.Button.label == sheetLabel ) then
			self:SetActiveButton( v.Button )
			break
		end
	end
end

function PANEL:ClearSheets()
	self.Items = {}
	self.Navigation:Clear()
	self.Content:Clear()
end

derma.DefineControl( "bricks_server_colsheet_ranks", "", PANEL, "Panel" )
]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_config_gang.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( configPanel )
    BRICKS_SERVER.Func.FillVariableConfigs( self, "GANGS", "GANGS" )
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_gangs", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_config_gang_upgrades.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( configPanel )
    function self.RefreshPanel()
        self:Clear()

        local sortedUpgrades = {}
        for k, v in pairs( BS_ConfigCopyTable.GANGS.Upgrades or {} ) do
            local upgradeTable = v
            upgradeTable.Key = k
            upgradeTable.SortValue = 1+((not v.Tiers and 100) or 0)

            table.insert( sortedUpgrades, upgradeTable )
        end

        table.SortByMember( sortedUpgrades, "SortValue", true )

        for k, v in pairs( sortedUpgrades ) do
            local devConfigTable = BRICKS_SERVER.DEVCONFIG.GangUpgrades[v.Type or v.Key]

            local itemActions = {
                [1] = { BRICKS_SERVER.Func.L( "edit" ), function()
                    BRICKS_SERVER.Func.CreateUpgradeEditor( v, v.Key, function( upgradeTable ) 
                        BS_ConfigCopyTable.GANGS.Upgrades[v.Key] = upgradeTable
                        BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                        self.RefreshPanel()
                    end, function() end )
                end }
            }

            if( devConfigTable ) then
                if( devConfigTable.Unlimited ) then
                    table.insert( itemActions, { BRICKS_SERVER.Func.L( "remove" ), function()
                        BS_ConfigCopyTable.GANGS.Upgrades[v.Key] = nil
                        BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                        self.RefreshPanel()
                    end, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed } )
                else
                    table.insert( itemActions, { BRICKS_SERVER.Func.L( "gangAddTier" ), function()
                        if( not BS_ConfigCopyTable.GANGS.Upgrades[v.Key].Tiers ) then
                            BS_ConfigCopyTable.GANGS.Upgrades[v.Key].Tiers = {}
                        end

                        table.insert( BS_ConfigCopyTable.GANGS.Upgrades[v.Key].Tiers, {
                            Price = 1500,
                            ReqInfo = {}
                        } )

                        BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                        self.RefreshPanel()
                    end, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green } ) 
                end
            end


            local itemBackPanel = vgui.Create( "DPanel", self )
            itemBackPanel:Dock( TOP )
            itemBackPanel:DockMargin( 0, 0, 0, 5 )
            itemBackPanel:SetTall( 100 )
            itemBackPanel.Paint = function( self2, w, h )
                surface.SetAlphaMultiplier( 50/255 )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                surface.SetAlphaMultiplier( 1 )
            end

            local itemBack = vgui.Create( "DPanel", itemBackPanel )
            itemBack:Dock( TOP )
            itemBack:SetTall( 100 )
            itemBack:DockPadding( 0, 0, 25, 0 )
            local iconMat
            BRICKS_SERVER.Func.GetImage( v.Icon or "", function( mat ) iconMat = mat end )
            itemBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.RoundedBox( 5, 5, 5, h-10, h-10, BRICKS_SERVER.Func.GetTheme( 2 ) )

                if( iconMat ) then
                    surface.SetDrawColor( 255, 255, 255, 255 )
                    surface.SetMaterial( iconMat )
                    local size = 64
                    surface.DrawTexturedRect( (h-size)/2, (h-size)/2, size, size )
                end

                draw.SimpleText( v.Name, "BRICKS_SERVER_Font33", h+15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                draw.SimpleText( (v.Description or BRICKS_SERVER.Func.L( "noDescription" )), "BRICKS_SERVER_Font20", h+15, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
            end

            for key2, val2 in ipairs( itemActions ) do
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
                    if( self2:IsHovered() and not self2:IsDown() ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
                    else
                        changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
                    end
                    
                    draw.RoundedBox( 5, 0, 0, w, h, val2[3] or BRICKS_SERVER.Func.GetTheme( 2 ) )
            
                    surface.SetAlphaMultiplier( changeAlpha/255 )
                        draw.RoundedBox( 5, 0, 0, w, h, val2[4] or BRICKS_SERVER.Func.GetTheme( 3 ) )
                    surface.SetAlphaMultiplier( 1 )

                    BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, val2[4] or BRICKS_SERVER.Func.GetTheme( 3 ) )
            
                    draw.SimpleText( val2[1], "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end
                itemAction.DoClick = function()
                    val2[2]()
                end
            end

            if( devConfigTable ) then
                if( not devConfigTable.Unlimited ) then
                    local tierCount = #v.Tiers
                    local tierTall = 40

                    itemBackPanel:SetTall( 100+(tierCount*(tierTall+5))+5 )

                    for key, val in pairs( v.Tiers ) do
                        local currentText = 0
                        local currentReqInfo = v.Default or {}
                        if( val.ReqInfo ) then
                            currentReqInfo = val.ReqInfo
                        end
        
                        if( devConfigTable.Format ) then
                            currentText = devConfigTable.Format( currentReqInfo )
                        else
                            currentText = currentReqInfo[1] or 0
                        end

                        local tierBack = vgui.Create( "DPanel", itemBackPanel )
                        tierBack:Dock( TOP )
                        tierBack:DockMargin( 5, 5, 5, 0 )
                        tierBack:SetTall( tierTall )
                        local width = 75
                        tierBack.Paint = function( self2, w, h )
                            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                            draw.RoundedBoxEx( 5, 0, 0, width, h, BRICKS_SERVER.Func.GetTheme( 2 ), true, false, true, false )

                            draw.SimpleText( BRICKS_SERVER.Func.L( "gangTierX", key ), "BRICKS_SERVER_Font23", width/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

                            draw.SimpleText( currentText, "BRICKS_SERVER_Font20", width+10, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
                        end

                        surface.SetFont( "BRICKS_SERVER_Font20" )
                        local reqInfoX, reqInfoY = surface.GetTextSize( currentText )

                        local tierNoticeBack = vgui.Create( "DPanel", tierBack )
                        tierNoticeBack:SetSize( 0, 35 )
                        tierNoticeBack:SetPos( width+10+reqInfoX+10, (tierBack:GetTall()/2)-(tierNoticeBack:GetTall()/2) )
                        tierNoticeBack.Paint = function( self2, w, h ) end

                        local itemNotices = {}

                        table.insert( itemNotices, { DarkRP.formatMoney( val.Price or 0 ), BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen } )

                        if( val.Level ) then
                            table.insert( itemNotices, { BRICKS_SERVER.Func.L( "levelX", val.Level ) } )
                        end

                        if( val.Group ) then
                            local groupTable
                            for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
                                if( v[1] == val.Group ) then
                                    groupTable = v
                                end
                            end

                            if( groupTable ) then
                                table.insert( itemNotices, { (groupTable[1] or BRICKS_SERVER.Func.L( "none" )), groupTable[3] } )
                            end
                        end

                        for k, v in pairs( itemNotices ) do
                            surface.SetFont( "BRICKS_SERVER_Font20" )
                            local textX, textY = surface.GetTextSize( v[1] )
                            local boxW, boxH = textX+10, textY

                            local itemInfoNotice = vgui.Create( "DPanel", tierNoticeBack )
                            itemInfoNotice:Dock( LEFT )
                            itemInfoNotice:DockMargin( 0, 0, 5, 0 )
                            itemInfoNotice:SetWide( boxW )
                            itemInfoNotice.Paint = function( self2, w, h ) 
                                draw.RoundedBox( 5, 0, 0, w, h, (v[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )
                                draw.SimpleText( v[1], "BRICKS_SERVER_Font20", w/2, (h/2)-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                            end

                            if( tierNoticeBack:GetWide() <= 5 ) then
                                tierNoticeBack:SetSize( tierNoticeBack:GetWide()+boxW, boxH )
                            else
                                tierNoticeBack:SetSize( tierNoticeBack:GetWide()+5+boxW, boxH )
                            end
                            tierNoticeBack:SetPos( width+10+reqInfoX+10, (tierBack:GetTall()/2)-(tierNoticeBack:GetTall()/2) )
                        end

                        local tierEdit = vgui.Create( "DButton", tierBack )
                        tierEdit:Dock( RIGHT )
                        tierEdit:SetWide( tierBack:GetTall() )
                        tierEdit:SetText( "" )
                        local Alpha = 0
                        local editMat = Material( "bricks_server/edit.png" )
                        tierEdit.Paint = function( self2, w, h ) 
                            if( not self2:IsDown() and self2:IsHovered() ) then
                                Alpha = math.Clamp( Alpha+5, 0, 100 )
                            else
                                Alpha = math.Clamp( Alpha-5, 0, 100 )
                            end
                        
                            draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ), false, true, false, true )
                
                            surface.SetAlphaMultiplier( Alpha/255 )
                            draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, true, false, true )
                            surface.SetAlphaMultiplier( 1 )
                
                            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                
                            surface.SetDrawColor( 255, 255, 255, 20+(235*(Alpha/100)) )
                            surface.SetMaterial( editMat )
                            local iconSize = 24
                            surface.DrawTexturedRect( (h/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
                        end
                        tierEdit.DoClick = function()
                            BRICKS_SERVER.Func.CreateUpgradeTierEditor( val, key, v, v.Key, function( tierTable ) 
                                BS_ConfigCopyTable.GANGS.Upgrades[v.Key].Tiers[key] = tierTable
                                BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                                self.RefreshPanel()
                            end, function() end )
                        end

                        local tierRemove = vgui.Create( "DButton", tierBack )
                        tierRemove:Dock( RIGHT )
                        tierRemove:SetWide( tierBack:GetTall() )
                        tierRemove:SetText( "" )
                        local Alpha = 0
                        local deleteMat = Material( "bricks_server/delete.png" )
                        tierRemove.Paint = function( self2, w, h ) 
                            if( not self2:IsDown() and self2:IsHovered() ) then
                                Alpha = math.Clamp( Alpha+5, 0, 100 )
                            else
                                Alpha = math.Clamp( Alpha-5, 0, 100 )
                            end
                        
                            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
                            surface.DrawRect( 0, 0, w, h )
                
                            surface.SetAlphaMultiplier( Alpha/255 )
                            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                            surface.DrawRect( 0, 0, w, h )
                            surface.SetAlphaMultiplier( 1 )
                
                            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                
                            surface.SetDrawColor( 255, 255, 255, 20+(235*(Alpha/100)) )
                            surface.SetMaterial( deleteMat )
                            local iconSize = 24
                            surface.DrawTexturedRect( (h/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
                        end
                        tierRemove.DoClick = function()
                            table.remove( BS_ConfigCopyTable.GANGS.Upgrades[v.Key].Tiers, key )
                            BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                            self.RefreshPanel()
                        end
                    end
                else
                    surface.SetFont( "BRICKS_SERVER_Font33" )
                    local nameX, nameY = surface.GetTextSize( v.Name )
        
                    local noticeBack = vgui.Create( "DPanel", itemBack )
                    noticeBack:SetSize( 0, 35 )
                    noticeBack:SetPos( itemBack:GetTall()+15+nameX+10, 5+(nameY/2)-(noticeBack:GetTall()/2) )
                    noticeBack.Paint = function( self2, w, h ) end
        
                    local itemNotices = {}
        
                    table.insert( itemNotices, { DarkRP.formatMoney( v.Price or 0 ), BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen } )
        
                    if( v.Level ) then
                        table.insert( itemNotices, { BRICKS_SERVER.Func.L( "levelX", v.Level ) } )
                    end
        
                    if( v.Group ) then
                        local groupTable
                        for key, val in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
                            if( val[1] == v.Group ) then
                                groupTable = val
                            end
                        end
        
                        if( groupTable ) then
                            table.insert( itemNotices, { (groupTable[1] or BRICKS_SERVER.Func.L( "none" )), groupTable[3] } )
                        end
                    end
        
                    for k, v in pairs( itemNotices ) do
                        surface.SetFont( "BRICKS_SERVER_Font23" )
                        local textX, textY = surface.GetTextSize( v[1] )
                        local boxW, boxH = textX+10, textY
        
                        local itemInfoNotice = vgui.Create( "DPanel", noticeBack )
                        itemInfoNotice:Dock( LEFT )
                        itemInfoNotice:DockMargin( 0, 0, 5, 0 )
                        itemInfoNotice:SetWide( boxW )
                        itemInfoNotice.Paint = function( self2, w, h ) 
                            draw.RoundedBox( 5, 0, 0, w, h, (v[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )
                            draw.SimpleText( v[1], "BRICKS_SERVER_Font23", w/2, (h/2)-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                        end
        
                        if( noticeBack:GetWide() <= 5 ) then
                            noticeBack:SetSize( noticeBack:GetWide()+boxW, boxH )
                        else
                            noticeBack:SetSize( noticeBack:GetWide()+5+boxW, boxH )
                        end
                        noticeBack:SetPos( itemBack:GetTall()+15+nameX+10, 5+(nameY/2)-(noticeBack:GetTall()/2)+1 )
                    end
                end
            end
        end

        local addNewButton = vgui.Create( "DButton", self )
        addNewButton:Dock( TOP )
        addNewButton:SetText( "" )
        addNewButton:DockMargin( 0, 0, 0, 5 )
        addNewButton:SetTall( 40 )
        local changeAlpha = 0
        addNewButton.Paint = function( self2, w, h )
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
    
            draw.SimpleText( "Add Upgrade", "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        addNewButton.DoClick = function()
            local options = {}
			for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangUpgrades ) do
				if( not v.Unlimited and BS_ConfigCopyTable.GANGS.Upgrades[k] ) then continue end

				options[k] = v.Name
			end

			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "gangNewUpgradeType" ), "", options, function( value, data ) 
				if( options[data] and BRICKS_SERVER.DEVCONFIG.GangUpgrades[data] ) then
                    local newUpgrade = {
                        Name = BRICKS_SERVER.Func.L( "gangNewUpgrade" ), 
                        Description = BRICKS_SERVER.Func.L( "gangNewUpgradeDesc" ),
                        Icon = "upgrade.png",
                    }

                    local key = data
                    if( BRICKS_SERVER.DEVCONFIG.GangUpgrades[data].Unlimited ) then
                        newUpgrade.Type = data
                        newUpgrade.ReqInfo = {}
                        newUpgrade.Price = 1500

                        local currentNum = 1
                        key = data .. "_1"

                        while BS_ConfigCopyTable.GANGS.Upgrades[key] do
                            currentNum = currentNum+1

                            key = data .. "_" .. currentNum
                        end
                    else
                        newUpgrade.Default = {}
                        newUpgrade.Tiers = {}
                    end
        
                    BS_ConfigCopyTable.GANGS.Upgrades[key] = newUpgrade
                    BRICKS_SERVER.Func.ConfigChange( "GANGS" )
                    self.RefreshPanel()
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
				end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_gang_upgrades", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gang_deposit.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:SetSize( ScrW(), ScrH() )
    self:Center()
    self:MakePopup()
    self:SetTitle( "" )
    self:SetDraggable( false )
    self:ShowCloseButton( false )

    self.mainPanel = vgui.Create( "bricks_server_dframepanel", self )
    self.mainPanel:SetHeader( BRICKS_SERVER.Func.L( "gangDepositMenu" ) )
    self.mainPanel:SetSize( ScrW()*0.5, ScrH()*0.5 )
    self.mainPanel:Center()
    self.mainPanel.onCloseFunc = function()
		self:Remove()
	end

    local spacing = 5

    function self.RefreshPanel()
        if( IsValid( self.sheet ) ) then
            self.sheet:Remove()
        end

        if( IsValid( self.cover ) ) then
            self.cover:Remove()
        end

        self.sheet = vgui.Create( "bricks_server_colsheet_top", self.mainPanel )
        self.sheet:Dock( FILL )
        self.sheet.pageClickFunc = function( page )
            self.page = page
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "inventory" ) and table.Count( LocalPlayer():BRS():GetInventory() ) > 0 ) then
            local inventoryTable = LocalPlayer():BRS():GetInventory()

            local inventoryScroll = vgui.Create( "bricks_server_scrollpanel", self.sheet )
            inventoryScroll:Dock( FILL )
            inventoryScroll:DockMargin( 10, 10, 10, 10 )
            inventoryScroll.Paint = function( self, w, h ) end 
            self.sheet:AddSheet( BRICKS_SERVER.Func.L( "inventory" ), inventoryScroll, ((self.page or "") == BRICKS_SERVER.Func.L( "inventory" )) )

            local inventoryGrid = vgui.Create( "DIconLayout", inventoryScroll )
            inventoryGrid:Dock( FILL )
            inventoryGrid:SetSpaceY( spacing )
            inventoryGrid:SetSpaceX( spacing )

            self:FillItems( inventoryTable, inventoryGrid, function( key, val )
                local itemInfo = {}
                if( BRICKS_SERVER.Func.GetInvTypeCFG( ((val or {})[2] or {})[1] or "" ).GetInfo ) then
                    itemInfo = BRICKS_SERVER.Func.GetInvTypeCFG( ((val or {})[2] or {})[1] or "" ).GetInfo( val[2] )
                else
                    itemInfo = BRICKS_SERVER.DEVCONFIG.INVENTORY.DefaultEntFuncs.GetInfo( val[2] )
                end
    
                BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangDepositInventoryQuery", itemInfo[1] ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                    net.Start( "BRS.Net.GangDepositInventory" )
                        net.WriteUInt( key, 10 )
                    net.SendToServer()
                end )
            end, function( key, val ) return not inventoryTable[key] end )
        end

        local playerInventory = {}

        for k, v in pairs( LocalPlayer():GetWeapons() ) do
            if( GAMEMODE.Config.DisallowDrop[v:GetClass()] or (v:GetModel() or "") == "" ) then continue end

            table.insert( playerInventory, { 1, { "spawned_weapon", v:GetModel(), v:GetClass() } } )
        end

        if( table.Count( playerInventory ) > 0 ) then
            local playerScroll = vgui.Create( "bricks_server_scrollpanel", self.sheet )
            playerScroll:Dock( FILL )
            playerScroll:DockMargin( 10, 10, 10, 10 )
            playerScroll.Paint = function( self, w, h ) end 
            self.sheet:AddSheet( BRICKS_SERVER.Func.L( "player" ), playerScroll, ((self.page or "") == BRICKS_SERVER.Func.L( "player" )) )

            local playerGrid = vgui.Create( "DIconLayout", playerScroll )
            playerGrid:Dock( FILL )
            playerGrid:SetSpaceY( spacing )
            playerGrid:SetSpaceX( spacing )

            self:FillItems( playerInventory, playerGrid, function( key, val )
                local itemInfo = {}
                if( BRICKS_SERVER.Func.GetInvTypeCFG( ((val or {})[2] or {})[1] or "" ).GetInfo ) then
                    itemInfo = BRICKS_SERVER.Func.GetInvTypeCFG( ((val or {})[2] or {})[1] or "" ).GetInfo( val[2] )
                else
                    itemInfo = BRICKS_SERVER.DEVCONFIG.INVENTORY.DefaultEntFuncs.GetInfo( val[2] )
                end

                BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangDepositPlayerQuery", itemInfo[1] ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                    net.Start( "BRS.Net.GangDepositLoadout" )
                        net.WriteString( val[2][3] )
                    net.SendToServer()
                end )
            end, function( key, val ) return not LocalPlayer():HasWeapon( val[2][3] ) end )
        end

        if( #self.sheet.Items <= 0 ) then
            self.sheet:Remove()

            self.cover = vgui.Create( "DPanel", self.mainPanel )
            self.cover:Dock( FILL )
            self.cover.Paint = function( self2, w, h )
                draw.SimpleText( BRICKS_SERVER.Func.L( "gangNoDepositItems" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
        end
    end
    self.RefreshPanel()
end

local gradient = Material( "vgui/gradient_up" ) 
function PANEL:FillItems( items, grid, depositFunc, refreshFunc )
    local spacing = 5
    local gridWide = self.mainPanel:GetWide()-20
    local wantedSlotSize = 125
    local slotsWide = math.floor( gridWide/wantedSlotSize )
    local slotSize = (gridWide-((slotsWide-1)*spacing))/slotsWide

    for k, v in pairs( items ) do
        local slotBack = grid:Add( "DPanel" )
        slotBack:SetSize( slotSize, slotSize )
        local x, y, w, h = 0, 0, slotSize, slotSize
        local itemModel
        local changeAlpha = 0
        local itemInfo = {}
        if( BRICKS_SERVER.Func.GetInvTypeCFG( ((v or {})[2] or {})[1] or "" ).GetInfo ) then
            itemInfo = BRICKS_SERVER.Func.GetInvTypeCFG( ((v or {})[2] or {})[1] or "" ).GetInfo( v[2] )
        else
            itemInfo = BRICKS_SERVER.DEVCONFIG.INVENTORY.DefaultEntFuncs.GetInfo( v[2] )
        end
        
        local tooltipInfo = {}
        tooltipInfo[1] = { itemInfo[1], false, "BRICKS_SERVER_Font23B" }
        local rarityInfo
        if( itemInfo[3] ) then
            rarityInfo = BRICKS_SERVER.Func.GetRarityInfo( itemInfo[3] )
            tooltipInfo[2] = { itemInfo[3], function() return BRICKS_SERVER.Func.GetRarityColor( rarityInfo ) end, "BRICKS_SERVER_Font17" }
        end
        table.insert( tooltipInfo, itemInfo[2] )
        if( #itemInfo > 3 ) then
            for i = 4, #itemInfo do
                table.insert( tooltipInfo, itemInfo[i] )
            end
        end

        slotBack.Paint = function( self2, w, h )
            local toScreenX, toScreenY = self2:LocalToScreen( 0, 0 )
            if( x != toScreenX or y != toScreenY ) then
                x, y = toScreenX, toScreenY
                itemModel:SetBRSToolTip( x, y, w, h, tooltipInfo )
            end

            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            
            if( itemModel:IsDown() ) then
                changeAlpha = 0
            elseif( itemModel:IsHovered() ) then
                changeAlpha = math.Clamp( changeAlpha+10, 0, 50 )
            else
                changeAlpha = math.Clamp( changeAlpha-10, 0, 50 )
            end

            surface.SetAlphaMultiplier( changeAlpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
            surface.SetAlphaMultiplier( 1 )

            if( (v[1] or 1) > 1 ) then
                draw.SimpleText( "x" .. (v[1] or 1), "BRICKS_SERVER_Font20B", w-12, h-7, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
            end
        end
        slotBack.Think = function()
            if( refreshFunc ) then
                local refresh = refreshFunc( k, v )

                if( refresh ) then
                    self.RefreshPanel()
                end
            end
        end

        if( rarityInfo ) then
            local rarityBox = vgui.Create( "bricks_server_raritybox", slotBack )
            rarityBox:SetSize( slotBack:GetWide(), 5 )
            rarityBox:SetPos( 0, slotBack:GetTall()-rarityBox:GetTall() )
            rarityBox:SetRarityName( rarityInfo[1] )
            rarityBox:SetCornerRadius( 8 )
            rarityBox:SetRoundedBoxDimensions( false, -15, false, 20 )
        end

        itemModel = vgui.Create( "DModelPanel" , slotBack )
        itemModel:Dock( FILL )
        itemModel:SetModel( ((v or {})[2] or {})[2] or "models/error.mdl" )
        itemModel:SetFOV( 50 )
        function itemModel:LayoutEntity( Entity ) return end

        if( BRICKS_SERVER.Func.GetInvTypeCFG( ((v or {})[2] or {})[1] or "" ).ModelDisplay ) then
            BRICKS_SERVER.Func.GetInvTypeCFG( ((v or {})[2] or {})[1] or "" ).ModelDisplay( itemModel, v[2] )
        else
            BRICKS_SERVER.DEVCONFIG.INVENTORY.DefaultEntFuncs.ModelDisplay( itemModel, v[2] )
        end

        itemModel.DoClick = function()
            depositFunc( k, v )
        end
    end
end

function PANEL:Paint( w, h )
    BRICKS_SERVER.Func.DrawBlur( self, 4, 4 )
end

vgui.Register( "bricks_server_gang_deposit", PANEL, "DFrame" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangicon.lua",[=[
local PANEL = {}

DEFINE_BASECLASS( "DImage" )

function PANEL:Init()

end

function PANEL:SetIconURL( path )
    if( not BRICKS_SERVER.Func.CheckGangIconURL( path ) ) then return end

    if( not string.StartWith( path, "http" ) ) then
        self:SetMaterial( path )
        return
    end

    self.loadingImage = true
    
    BRICKS_SERVER.Func.GetImage( path, function( mat )
        if( not IsValid( self ) ) then return end

        self.loadingImage = false
        if( IsValid( self.loadingPanel ) ) then
            self.loadingPanel:Remove()
        end

        self:SetMaterial( mat )
    end )
end

function PANEL:CreateLoadingPanel( w, h )
    self.loadingPanel = vgui.Create( "bricks_server_loading_square", self )
    self.loadingPanel:SetSize( BRICKS_SERVER.Func.Repeat( math.min( w, h, BRICKS_SERVER.Func.ScreenScale( 40 ) ), 2 ) )
    self.loadingPanel:SetPos( w/2-self.loadingPanel:GetWide()/2, h/2-self.loadingPanel:GetTall()/2 )
    self.loadingPanel:BeginAnimation()
end

function PANEL:Paint( w, h )
    if( not self.loadingImage ) then 
        BaseClass.Paint( self, w, h )
        return 
    end

    if( IsValid( self.loadingPanel ) ) then return end
    self:CreateLoadingPanel( w, h )
end

vgui.Register( "bricks_server_gangicon", PANEL, "DImage" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:SetHeader( string.upper( BRICKS_SERVER.Func.L( "gangMenu" ) ) )
    self:SetSize( ScrW()*0.6, ScrH()*0.65 )
    self:Center()
    self.removeOnClose = false

    self.mainPanel = vgui.Create( "DPanel", self )
    self.mainPanel:Dock( FILL )
    self.mainPanel.Paint = function( self2, w, h ) end

    self:RefreshGang()

    hook.Add( "BRS.Hooks.RefreshGang", self, function(  self, valuesChanged, refreshGang )
        if( IsValid( self ) ) then
            if( not valuesChanged or valuesChanged["Roles"] or valuesChanged["Members"] or valuesChanged["Icon"] or valuesChanged["Owner"] ) then
                self:RefreshGang()
            end
        else
            hook.Remove( "BRS.Hooks.RefreshGang", self )
        end
    end )

    hook.Add( "BRS.Hooks.ConfigReceived", self, function( self, valuesChanged )
        if( IsValid( self ) ) then
            if( not valuesChanged or valuesChanged.GANGS ) then
                self:RefreshGang()
            end
        else
            hook.Remove( "BRS.Hooks.ConfigReceived", self )
        end
    end )
end

function PANEL:RefreshGang()
    if( IsValid( self.sheet ) ) then
        if( IsValid( self.sheet.ActiveButton ) ) then
            self.previousSheet = self.sheet.ActiveButton.label
        end
        self.sheet:Remove()
    end

    self.mainPanel:Clear()

    self.sheet = vgui.Create( "bricks_server_colsheet", self.mainPanel )
    self.sheet:Dock( FILL )
    self.sheet.Navigation:SetWide( BRICKS_SERVER.DEVCONFIG.MainNavWidth )

    local gangTable = (BRICKS_SERVER_GANGS or {})[LocalPlayer():GetGangID()]

    local height = BRICKS_SERVER.Func.ScreenScale( 55 )
    local textStartPos = BRICKS_SERVER.Func.ScreenScale( 65 )

    local levelBarH = 16
    local levelBack = vgui.Create( "DPanel", self.sheet.Navigation )
    levelBack:Dock( TOP )
    levelBack:DockMargin( 10, 10, 10, 25 )
    levelBack:SetTall( levelBarH+20 )
    levelBack.Paint = function( self2, w, h )
        draw.SimpleText( string.upper( BRICKS_SERVER.Func.L( "levelX", (gangTable or {}).Level or 0) ), "BRICKS_SERVER_Font15", 0, h-levelBarH-3, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )

        local currentXP = math.max( 0, ((gangTable or {}).Experience or 0)-BRICKS_SERVER.Func.GetGangExpToLevel( 0, ((gangTable or {}).Level or 0) ) )
        local goalXP = math.max( 0, BRICKS_SERVER.Func.GetGangExpToLevel( ((gangTable or {}).Level or 0), ((gangTable or {}).Level or 0)+1 ) )

        draw.SimpleText( string.Comma( math.floor( currentXP ) ) .. "/" .. string.Comma( math.floor( goalXP ) ) .. "XP", "BRICKS_SERVER_Font15", w, h-levelBarH-3, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )

        draw.RoundedBox( levelBarH/2, 0, h-levelBarH, w, levelBarH, BRICKS_SERVER.Func.GetTheme( 1 ) )
        draw.RoundedBox( levelBarH/2, 0, h-levelBarH, math.Clamp( w*(currentXP/goalXP), 0, w ), levelBarH, BRICKS_SERVER.Func.GetTheme( 5 ) )
    end

    if( not gangTable ) then
        local inboxButton = vgui.Create( "DButton", self.sheet.Navigation )
        inboxButton:SetSize( 36, 36 )
        inboxButton:SetPos( self.sheet.Navigation:GetWide()-10-inboxButton:GetWide(), 10 )
        inboxButton:SetText( "" )
        local Alpha = 0
        local inboxMat = Material( "bricks_server/invite.png" )
        inboxButton.Paint = function( self2, w, h )
            if( self2:IsDown() ) then
                Alpha = 0
            elseif( self2:IsHovered() ) then
                Alpha = math.Clamp( Alpha+5, 0, 75 )
            else
                Alpha = math.Clamp( Alpha-5, 0, 75 )
            end
        
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            surface.SetAlphaMultiplier( Alpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
            surface.SetAlphaMultiplier( 1 )
        
            surface.SetDrawColor( 255, 255, 255, 20+(235*(Alpha/75)) )
            surface.SetMaterial( inboxMat )
            local iconSize = 24
            surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        end

        BRICKS_SERVER.Func.GangCreateInbox( self, inboxButton, true, inboxButton:GetTall()+5, inboxButton:GetPos() )
    end

    local pages = {}
    if( gangTable ) then
        table.insert( pages, { BRICKS_SERVER.Func.L( "gangDashboard" ), "bricks_server_gangmenu_dashboard", "dashboard.png" } )
        table.insert( pages, { BRICKS_SERVER.Func.L( "gangMembers" ), "bricks_server_gangmenu_members", "gangs_24.png" } )

        if( LocalPlayer():GangHasPermission( "ViewItem" ) and BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "storage" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangStorage" ), "bricks_server_gangmenu_storage", "crate_24.png" } )
        end
        
        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "achievements" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangAchievements" ), "bricks_server_gangmenu_achievements", "gang_achievements.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangAssociations" ), "bricks_server_gangmenu_associations", "gang_relation.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "leaderboards" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangLeaderboards" ), "bricks_server_gangmenu_leaderboards", "gang_leaderboard.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangTerritories" ), "bricks_server_gangmenu_territories", "gang_territory.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "printers" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangPrinters" ), "bricks_server_gangmenu_printers", "gang_printers.png" } )
        end

        if( LocalPlayer():GangHasPermission( "EditSettings" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "settings" ), "bricks_server_gangmenu_settings", "settings_24.png" } )
        end

        if( LocalPlayer():GangHasPermission( "EditRoles" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangRanks" ), "bricks_server_gangmenu_roles", "gang_ranks.png" } )
        end
    else
        table.insert( pages, { BRICKS_SERVER.Func.L( "gangCreate" ), "bricks_server_gangmenu_create", "gang_new.png" } )
    end

    if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
        table.insert( pages, { BRICKS_SERVER.Func.L( "admin" ), "bricks_server_gangmenu_admin", "admin_24.png", BRICKS_SERVER.Func.GetTheme( 4 ), BRICKS_SERVER.Func.GetTheme( 5 ) } )
    end

    for k, v in pairs( pages ) do
        local page = vgui.Create( v[2], self.sheet )
        page:Dock( FILL )
        page.panelWide, page.panelHeight = ScrW()*0.6-BRICKS_SERVER.DEVCONFIG.MainNavWidth, ScrH()*0.65-self.headerHeight
        page.Paint = function( self, w, h ) end 

        if( page.FillPanel ) then
            self.sheet:AddSheet( v[1], page, function()
                page:FillPanel( gangTable ) 
            end, v[3], v[4], v[5] )
        else
            self.sheet:AddSheet( v[1], page, false, v[3], v[4], v[5] )
        end
    end

    if( self.previousSheet ) then
        self.sheet:SetActiveSheet( self.previousSheet )
    end
end

vgui.Register( "bricks_server_gangmenu", PANEL, "bricks_server_dframe" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_admin.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( gangTable )
    local panelTall = (ScrH()*0.65)-40

    local function CreateLoadingPopout()
        if( IsValid( self.popout ) ) then
            self.popout:Remove()
        end

        local popoutClose = vgui.Create( "DPanel", self )
        popoutClose:SetSize( self.panelWide, panelTall )
        popoutClose:SetAlpha( 0 )
        popoutClose:AlphaTo( 255, 0.2 )
        popoutClose.Paint = function( self2, w, h )
            surface.SetDrawColor( 0, 0, 0, 150 )
            surface.DrawRect( 0, 0, w, h )
            BRICKS_SERVER.Func.DrawBlur( self2, 2, 2 )
        end

        local popoutWide, popoutTall = self.panelWide*0.65, panelTall*0.25

        self.popout = vgui.Create( "DPanel", self )
        self.popout:SetSize( 0, 0 )
        self.popout:SizeTo( popoutWide, popoutTall, 0.2 )
        self.popout.Paint = function( self2, w, h )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        end
        self.popout.OnSizeChanged = function( self2 )
            self2:SetPos( (self.panelWide/2)-(self2:GetWide()/2), (panelTall/2)-(self2:GetTall()/2) )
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

        local actionButton = vgui.Create( "DButton", self.popout )
        actionButton:Dock( BOTTOM )
        actionButton:SetTall( 40 )
        actionButton:SetText( "" )
        actionButton:DockMargin( 25, 0, 25, 25 )
        local changeAlpha = 0
        actionButton.Paint = function( self2, w, h )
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
        actionButton.DoClick = self.popout.ClosePopout

        local loadingPanel = vgui.Create( "DPanel", self.popout )
        loadingPanel:Dock( FILL )
        loadingPanel:DockMargin( 25, 10, 25, 10 )
        local loadingIcon = Material( "materials/bricks_server/loading.png" )
        loadingPanel.Paint = function( self2, w, h )
            surface.SetDrawColor( 255, 255, 255, 255 )
            surface.SetMaterial( loadingIcon )
            local size = 32
            surface.DrawTexturedRectRotated( w/2, h/2, size, size, -(CurTime() % 360 * 250) )
        
            draw.SimpleText( BRICKS_SERVER.Func.L( "loading" ), "BRICKS_SERVER_Font20", w/2, h/2+(size/2)+5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
        end
    end

    local function CreateGangPopout( gangID )
        if( IsValid( self.adminPopout ) ) then
            self.adminPopout:Remove()
        end

        self.adminPopout = vgui.Create( "bricks_server_gangmenu_admin_popup", self )
        self.adminPopout:SetSize( self.panelWide, panelTall )
        self.adminPopout:FillPanel( self.panelWide, panelTall )
    end

    local topBar = vgui.Create( "DPanel", self )
    topBar:Dock( TOP )
    topBar:DockMargin( 10, 10, 10, 5 )
    topBar:SetTall( 40 )
    topBar.Paint = function( self2, w, h ) end

    local searchBarBack = vgui.Create( "DPanel", topBar )
    searchBarBack:Dock( FILL )
    local search = Material( "materials/bricks_server/search.png" )
    local Alpha = 0
    local Alpha2 = 20
    local searchBar
    local color1 = BRICKS_SERVER.Func.GetTheme( 2 )
    searchBarBack.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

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
    searchBar.OnEnter = function()
        CreateLoadingPopout()

        local canRequest, errorMsg, waitTime = BRICKS_SERVER.Func.RequestAdminGangs( searchBar:GetValue() or "" )

        if( not canRequest ) then
            timer.Create( "BRS_ADMIN_SEARCH_WAIT_" .. tostring( self ), (waitTime or 3), 1, function()
                local canRequest2, errorMsg2, waitTime2 = BRICKS_SERVER.Func.RequestAdminGangs( searchBar:GetValue() or "" )
                if( not canRequest2 ) then
                    BRICKS_SERVER.Func.Message( errorMsg, BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                end
            end )
        end
    end

    local scrollPanel = vgui.Create( "bricks_server_scrollpanel", self )
    scrollPanel:Dock( FILL )
    scrollPanel:DockMargin( 10, 0, 10, 10 )
    scrollPanel.Paint = function( self, w, h ) end 

    BRICKS_SERVER.Func.RequestAdminGangs( "" )

    function self.RefreshPanel( gangTables )
        scrollPanel:Clear()

        if( not gangTables or table.Count( gangTables or {} ) <= 0 ) then
            local text = BRICKS_SERVER.Func.L( "gangNoneFound" )
            surface.SetFont( "BRICKS_SERVER_Font25" )
            local textX, textY = surface.GetTextSize( text )
            textX, textY = textX+30, textY+20

            scrollPanel.Paint = function( self, w, h ) 
                draw.RoundedBox( 5, (w/2)-(textX/2), (h/2)-(textY/2), textX, textY, BRICKS_SERVER.Func.GetTheme( 3 ) )

                draw.SimpleText( text, "BRICKS_SERVER_Font23", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end 
        else
            scrollPanel.Paint = function( self, w, h ) end 
            
            for k, v in pairs( gangTables or {} ) do
                local text = BRICKS_SERVER.Func.L( "gangMemberCount", (v.MemberCount or 0), (v.MemberMax or 0) )
                surface.SetFont( "BRICKS_SERVER_Font23" )
                local textX, textY = surface.GetTextSize( text )
                local boxW, boxH = textX+15, textY+5
                local distance = boxW

                local itemBack = vgui.Create( "DPanel", scrollPanel )
                itemBack:Dock( TOP )
                itemBack:DockMargin( 0, 0, 0, 5 )
                itemBack:SetTall( 100 )
                local itemButton
                local clickColor = Color( BRICKS_SERVER.Func.GetTheme( 0 ).r, BRICKS_SERVER.Func.GetTheme( 0 ).g, BRICKS_SERVER.Func.GetTheme( 0 ).b, 50 )
                local alpha = 0
                itemBack.Paint = function( self2, w, h )
                    draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                    if( IsValid( itemButton ) ) then
                        if( not itemButton:IsDown() and itemButton:IsHovered() ) then
                            alpha = math.Clamp( alpha+3, 0, 50 )
                        else
                            alpha = math.Clamp( alpha-3, 0, 50 )
                        end
                
                        surface.SetAlphaMultiplier( alpha/255 )
                        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
                        surface.SetAlphaMultiplier( 1 )
            
                        BRICKS_SERVER.Func.DrawClickCircle( itemButton, w, h, clickColor )
                    end

                    draw.RoundedBox( 5, w-distance-(boxW/2), (h/2)-(boxH/2), boxW, boxH, (v[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )
                    draw.SimpleText( text, "BRICKS_SERVER_Font23", w-distance, (h/2)-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                local avatarBack = vgui.Create( "DPanel", itemBack )
                avatarBack:Dock( FILL )
                avatarBack:DockMargin( 15, 15, 15, 15 )
                local avatarBackSize = 70
                local avatarSize = (v.Icon and avatarBackSize*0.6) or 32
                avatarBack.Paint = function( self2, w, h )
                    local textStartPos = avatarBackSize+15

                    surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
                    draw.NoTexture()
                    BRICKS_SERVER.Func.DrawCircle( (h-avatarBackSize)/2+(avatarBackSize/2), h/2, avatarBackSize/2, 45 )
            
                    draw.SimpleText( (v.Name or BRICKS_SERVER.Func.L( "gangNone" )), "BRICKS_SERVER_Font23", textStartPos, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )
            
                    draw.SimpleText( BRICKS_SERVER.Func.L( "gangID", k ), "BRICKS_SERVER_Font17", textStartPos, h/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                end

                itemButton = vgui.Create( "DButton", itemBack )
                itemButton:Dock( FILL )
                itemButton:SetText( "" )
                itemButton.Paint = function( self2, w, h ) end
                itemButton.DoClick = function()
                    local canRequest, errorMsg, waitTime = BRICKS_SERVER.Func.RequestAdminGangData( k )

                    if( not canRequest ) then
                        timer.Create( "BRS_ADMIN_DATA_WAIT_" .. tostring( self ), (waitTime or 3), 1, function()
                            local canRequest2, errorMsg2, waitTime2 = BRICKS_SERVER.Func.RequestAdminGangData( k )
                            if( not canRequest2 ) then
                                BRICKS_SERVER.Func.Message( errorMsg, BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                            end
                        end )
                    end

                    CreateGangPopout( k )
                end
            end
        end

        if( IsValid( self.popout ) ) then
            self.popout.ClosePopout()
        end
    end

    hook.Add( "BRS.Hooks.RefreshGangAdmin", self, function( self, gangTables )
        if( IsValid( self ) ) then
            self.RefreshPanel( gangTables )
        else
            hook.Remove( "BRS.Hooks.RefreshGangAdmin", self )
        end
    end )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_admin", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_admin_popup.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( panelWide, panelTall )
    self.panelWide, self.panelTall = panelWide, panelTall

    local popoutClose = vgui.Create( "DButton", self )
    popoutClose:SetSize( self.panelWide, self.panelTall )
    popoutClose:SetText( "" )
    popoutClose:SetAlpha( 0 )
    popoutClose:AlphaTo( 255, 0.2 )
    popoutClose:SetCursor( "arrow" )
    popoutClose.Paint = function( self2, w, h )
        surface.SetDrawColor( 0, 0, 0, 150 )
        surface.DrawRect( 0, 0, w, h )
        BRICKS_SERVER.Func.DrawBlur( self2, 2, 2 )
    end
    local function closePopoutFunc()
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

        timer.Simple( 0.2, function()
            if( IsValid( self ) ) then
                self:Remove()
            end
        end )
    end
    popoutClose.DoClick = closePopoutFunc

    self.popout = vgui.Create( "DPanel", self )
    self.popout:SetSize( 0, 0 )
    self.popout:SizeTo( self.panelWide*0.65, self.panelTall*0.25, 0.2 )
    self.popout.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
    end
    self.popout.OnSizeChanged = function( self2 )
        self2:SetPos( (self.panelWide/2)-(self2:GetWide()/2), (self.panelTall/2)-(self2:GetTall()/2) )
    end

    self.closeButton = vgui.Create( "DButton", self.popout )
    self.closeButton:Dock( BOTTOM )
    self.closeButton:SetTall( 40 )
    self.closeButton:SetText( "" )
    self.closeButton:DockMargin( 25, 0, 25, 25 )
    local changeAlpha = 0
    self.closeButton.Paint = function( self2, w, h )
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
        
        draw.SimpleText( BRICKS_SERVER.Func.L( "close" ), "BRICKS_SERVER_Font20", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    self.closeButton.DoClick = closePopoutFunc

    self.popoutContent = vgui.Create( "DPanel", self.popout )
    self.popoutContent:Dock( FILL )
    self.popoutContent.Paint = function( self2, w, h ) end

    local loadingPanel = vgui.Create( "DPanel", self.popoutContent )
    loadingPanel:Dock( FILL )
    loadingPanel:DockMargin( 25, 10, 25, 10 )
    local loadingIcon = Material( "materials/bricks_server/loading.png" )
    loadingPanel.Paint = function( self2, w, h )
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( loadingIcon )
        local size = 32
        surface.DrawTexturedRectRotated( w/2, h/2, size, size, -(CurTime() % 360 * 250) )
    
        draw.SimpleText( BRICKS_SERVER.Func.L( "loading" ), "BRICKS_SERVER_Font20", w/2, h/2+(size/2)+5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
    end

    hook.Add( "BRS.Hooks.RefreshGangAdminData", "BricksServerHooks_BRS_RefreshGangAdminData_" .. tostring( self.popout ), function( gangID, gangTable )
        if( IsValid( self ) and IsValid( self.popout ) ) then
            self:RefreshPanel( gangID, gangTable )
        else
            hook.Remove( "BRS.Hooks.RefreshGangAdminData", "BricksServerHooks_BRS_RefreshGangAdminData_" .. tostring( self.popout ) )
        end
    end )
end

function PANEL:RefreshPanel( gangID, gangTable )
    if( not gangTable ) then 
        closePopoutFunc()
        
        BRICKS_SERVER.Func.Message( BRICKS_SERVER.Func.L( "gangFailedToLoad" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
        return 
    end

    self.gangID, self.gangTable = gangID, gangTable

    if( self.activePage and self.activePage != BRICKS_SERVER.Func.L( "main" ) ) then return end

    self.activePage = BRICKS_SERVER.Func.L( "main" )

    self.popoutContent:Clear()

    local popoutWide = self.panelWide*0.75

    local avatarBackSize = 70

    local infoPanel = vgui.Create( "DPanel", self.popoutContent )
    infoPanel:Dock( TOP )
    infoPanel:DockMargin( 25, 25, 25, 0 )
    infoPanel:SetTall( avatarBackSize )
    local avatarSize = (gangTable.Icon and avatarBackSize*0.6) or 32
    infoPanel.Paint = function( self2, w, h )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
        draw.NoTexture()
        BRICKS_SERVER.Func.DrawCircle( h/2, h/2, avatarBackSize/2, avatarBackSize/2 )

        draw.SimpleText( (gangTable.Name or BRICKS_SERVER.Func.L( "gangNone" )), "BRICKS_SERVER_Font25", h+15, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )

        draw.SimpleText( BRICKS_SERVER.Func.L( "gangID", (gangID or 0) ), "BRICKS_SERVER_Font20", h+15, h/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
    end
    
    local gridWide = popoutWide-50

    local graphs = {
        [1] = {
            Title = BRICKS_SERVER.Func.L( "gangMembers" ),
            Color = Color( 41, 128, 185 ),
            GetValue = function() return table.Count( gangTable.Members or {} ) end,
            GetMax = function() return BRICKS_SERVER.Func.GangGetUpgradeInfo( gangID, "MaxMembers", gangTable )[1] end
        },
        [2] = {
            Title = BRICKS_SERVER.Func.L( "gangBalance" ),
            Color = Color( 39, 174, 96 ),
            GetValue = function() return gangTable.Money or 0 end,
            GetMax = function() return BRICKS_SERVER.Func.GangGetUpgradeInfo( gangID, "MaxBalance", gangTable )[1] end,
            Format = function( value ) return DarkRP.formatMoney( value ) end
        },
        [4] = {
            Title = function() return BRICKS_SERVER.Func.L( "levelX", (gangTable.Level or 0) ) end,
            Color = Color( 22, 160, 133 ),
            GetValue = function() return (gangTable.Experience or 0)-BRICKS_SERVER.Func.GetGangExpToLevel( 0, (gangTable.Level or 0) ) end,
            GetMax = function() return BRICKS_SERVER.Func.GetGangExpToLevel( (gangTable.Level or 0), (gangTable.Level or 0)+1 ) end,
            Format = function( value ) return BRICKS_SERVER.Func.FormatGangEXP( value+BRICKS_SERVER.Func.GetGangExpToLevel( 0, (gangTable.Level or 0) ) ) end
        }
    }

    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "storage" ) ) then
        graphs[3] = {
            Title = BRICKS_SERVER.Func.L( "gangStorage" ),
            Color = Color( 231, 76, 60 ),
            GetValue = function() return table.Count( gangTable.Storage or {} ) end,
            GetMax = function() return BRICKS_SERVER.Func.GangGetUpgradeInfo( gangID, "StorageSlots", gangTable )[1] end
        }
    else
        graphs[3] = {
            Title = BRICKS_SERVER.Func.L( "gangStorage" ),
            Color = Color( 231, 76, 60 ),
            GetValue = function() return 0 end,
            GetMax = function() return 1 end
        }
    end

    local spacing = 25
    local graphWide = (gridWide-((#graphs-1)*spacing))/#graphs

    local graphPanel = vgui.Create( "DPanel", self.popoutContent )
    graphPanel:Dock( TOP )
    graphPanel:DockMargin( 25, 25, 25, 0 )
    graphPanel:SetTall( graphWide )
    graphPanel.Paint = function( self2, w, h ) end

    for k, v in ipairs( graphs ) do
        local graph = vgui.Create( "DPanel", graphPanel )
        graph:Dock( LEFT )
        graph:DockMargin( 0, 0, spacing, 0 )
        graph:SetWide( graphWide )
        local outerWidth = 5
        local themeColor = v.Color or BRICKS_SERVER.Func.GetTheme( 5 )
        local shadowColor = Color( 0, 0, 0 )
        local txtSpacing = 1
        graph.Paint = function( self2, w, h ) 
            BRICKS_SERVER.Func.DrawArc( w/2, h/2, w/2, outerWidth, 0, 360, BRICKS_SERVER.Func.GetTheme( 3 ) )

            local value, max = v.GetValue(), v.GetMax()
            local degree = math.Clamp( 360*(value/max), 0, 360 )

            BRICKS_SERVER.Func.DrawArc( w/2, h/2, w/2, outerWidth, 90, degree+90, themeColor )

            --BRICKS_SERVER.Func.DrawCircle( w/2, h/2, (w-outerWidth)/2, Color( themeColor.r, themeColor.g, themeColor.b, 75 ), -90, degree-90 )

            local title = v.Title
            if( isfunction( title ) ) then
                title = title()
            end

            draw.SimpleText( title, "BRICKS_SERVER_Font23", w/2-1, h/2+txtSpacing+1, shadowColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
            draw.SimpleText( title, "BRICKS_SERVER_Font23", w/2, h/2+txtSpacing, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )

            local valueTxt, maxTxt = value, max
            if( v.Format ) then
                valueTxt, maxTxt = v.Format( value ), v.Format( max )
            end

            draw.SimpleText( valueTxt .. "/" .. maxTxt, "BRICKS_SERVER_Font17", w/2-1, h/2-txtSpacing+1, shadowColor, TEXT_ALIGN_CENTER, 0 )
            draw.SimpleText( valueTxt .. "/" .. maxTxt, "BRICKS_SERVER_Font17", w/2, h/2-txtSpacing, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
        end
    end

    local spacing = 5
    local actionGrid = vgui.Create( "DIconLayout", self.popoutContent )
    actionGrid:Dock( TOP )
    actionGrid:DockMargin( 25, 25, 25, 0 )
    actionGrid:SetSpaceY( spacing )
    actionGrid:SetSpaceX( spacing )

    local wantedSlotSize = 125
    local slotsWide = math.floor( gridWide/wantedSlotSize )
    local slotSize = (gridWide-((slotsWide-1)*spacing))/slotsWide

    local function GetNextQuery( currentQuery, reqInfo, currentReqInfo, func )
        currentQuery = currentQuery+1

        if( currentQuery > #reqInfo ) then return end

        local reqInfoEntry = reqInfo[currentQuery]

        if( reqInfoEntry[2] == "string" or reqInfoEntry[2] == "integer" ) then 
            BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), reqInfoEntry[4], 0, function( text ) 
                currentReqInfo[currentQuery] = text

                if( currentQuery >= #reqInfo ) then
                    func( currentReqInfo )
                end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), (reqInfoEntry[2] == "integer") )
        elseif( reqInfoEntry[2] == "table" and reqInfoEntry[3] and BRICKS_SERVER.Func.GetList( reqInfoEntry[3] ) ) then 
            BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), reqInfoEntry[4], "", BRICKS_SERVER.Func.GetList( reqInfoEntry[3] ), function( value, data ) 
                if( BRICKS_SERVER.Func.GetList( reqInfoEntry[3] )[data] ) then
                    currentReqInfo[currentQuery] = data

                    if( currentQuery >= #reqInfo ) then
                        func( currentReqInfo )
                    end
                else
                    notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidChoice" ), 1, 3 )
                end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
        end

        GetNextQuery( currentQuery, reqInfo, currentReqInfo, func )
    end

    local actionButtons = 0
    for k, v in ipairs( BRICKS_SERVER.DEVCONFIG.GangAdminCmds ) do
        if( not v.Icon or not v.Name ) then continue end
        
        actionButtons = actionButtons+1
        local newTall = (math.ceil( actionButtons/slotsWide )*slotSize)+((math.ceil( actionButtons/slotsWide )-1)*spacing)

        if( actionGrid:GetTall() != newTall ) then
            actionGrid:SetTall( newTall )
        end


        local actionButton = actionGrid:Add( "DButton" )
        actionButton:SetSize( slotSize, slotSize )
        actionButton:SetText( "" )
        local Alpha, iconAlpha = 0, 0
        local iconMat
        BRICKS_SERVER.Func.GetImage( v.Icon or "admin.png", function( mat ) 
            iconMat = mat 
        end )
        actionButton.Paint = function( self2, w, h )
            if( self2:IsHovered() and not self2:IsDown() ) then
                Alpha = math.Clamp( Alpha+10, 0, 50 )
            else
                Alpha = math.Clamp( Alpha-10, 0, 50 )
            end

            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
            draw.RoundedBox( 5, 0, 0, w, h, Color( BRICKS_SERVER.Func.GetTheme( 3 ).r, BRICKS_SERVER.Func.GetTheme( 3 ).g, BRICKS_SERVER.Func.GetTheme( 3 ).b, Alpha ) )

            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

            if( self2:IsHovered() and not self2:IsDown() ) then
                iconAlpha = math.Clamp( iconAlpha+10, 20, 255 )
            else
                iconAlpha = math.Clamp( iconAlpha-10, 20, 255 )
            end

            if( iconMat ) then
                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, iconAlpha )
                surface.SetMaterial( iconMat )
                local iconSize = 64
                surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
            end

            draw.SimpleText( v.Name, "BRICKS_SERVER_Font15", w/2, h-5, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, iconAlpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
        end
        actionButton.DoClick = function()
            if( v.ClientFunc ) then
                v.ClientFunc( gangTable, gangID, self )
            elseif( v.ServerFunc ) then
                GetNextQuery( 0, v.ReqInfo, {}, function( reqInfo )
                    net.Start( "BRS.Net.AdminGangCMD" )
                        net.WriteUInt( k, 8 )
                        net.WriteUInt( gangID, 16 )
                        net.WriteTable( reqInfo )
                    net.SendToServer()
                end )
            end
        end
    end

    if( self.popoutContent:GetAlpha() != 255 ) then
        self.popoutContent:SetAlpha( 0 )
        self.popoutContent:AlphaTo( 255, 0.2 )
    end

    local popoutTall = self.closeButton:GetTall()+25+infoPanel:GetTall()+25+graphPanel:GetTall()+25+actionGrid:GetTall()+50
    if( self.popout:GetWide() != popoutWide or self.popout:GetTall() != popoutTall ) then
        self.popout:SizeTo( popoutWide, popoutTall, 0.2 )
    end
end

function PANEL:FillMembers()
    self.popoutContent:Clear()

    local topBar = vgui.Create( "DPanel", self.popoutContent )
    topBar:Dock( TOP )
    topBar:DockMargin( 10, 10, 10, 0 )
    topBar:SetTall( 40 )
    topBar.Paint = function( self2, w, h ) 

    end

    local backButton = vgui.Create( "DButton", topBar )
    backButton:Dock( LEFT )
    backButton:SetWide( topBar:GetTall() )
    backButton:SetText( "" )
    local Alpha = 0
    local backMat = Material( "bricks_server/back.png" )
    backButton.Paint = function( self2, w, h ) 
        if( not self2:IsDown() and self2:IsHovered() ) then
            Alpha = math.Clamp( Alpha+5, 0, 100 )
        else
            Alpha = math.Clamp( Alpha-5, 0, 100 )
        end

        surface.SetAlphaMultiplier( Alpha/255 )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
        surface.SetAlphaMultiplier( 1 )

        BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

        surface.SetDrawColor( 255, 255, 255, 20+(235*(Alpha/100)) )
        surface.SetMaterial( backMat )
        local iconSize = 24
        surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
    end
    backButton.DoClick = function()
        self.activePage = BRICKS_SERVER.Func.L( "main" )

        self:RefreshPanel( self.gangID, self.gangTable )
    end

    local searchBarBack = vgui.Create( "DPanel", topBar )
    searchBarBack:Dock( FILL )
    searchBarBack:DockMargin( 5, 0, 0, 0 )
    local search = Material( "materials/bricks_server/search.png" )
    local Alpha = 0
    local Alpha2 = 20
    local searchBar
    local color1 = BRICKS_SERVER.Func.GetTheme( 2 )
    searchBarBack.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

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

    local scrollPanel = vgui.Create( "bricks_server_scrollpanel", self.popoutContent )
    scrollPanel:Dock( FILL )
    scrollPanel:DockMargin( 10, 5, 10, 10 )

    function self.RefreshMembers()
        scrollPanel:Clear()

        local showMembers = {}
        for k, v in pairs( self.gangTable.Members ) do
            if( (searchBar:GetValue() != "" and not string.find( string.lower( v[1] ), string.lower( searchBar:GetValue() ) )) ) then
                continue
            end
            
            local memberPly = player.GetBySteamID( k )

            table.insert( showMembers, { v[2]+((not IsValid( memberPly ) and 100) or 0), IsValid( memberPly ), k, v[1], v[2] } ) -- sort value, online, steamid, name, groupid
        end

        table.SortByMember( showMembers, 1, true )

        for k, v in ipairs( showMembers ) do
            local actions = {}

            table.insert( actions, { BRICKS_SERVER.Func.L( "gangSetRank" ), function()
                local options = {}
                for k, v in pairs( self.gangTable.Roles or {} ) do
                    options[k] = v[1]
                end

                BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangRankQuery" ), (v[5] or 1), options, function( value, data ) 
                    if( (self.gangTable.Roles or {})[data] ) then
                        if( v[5] != data ) then
                            net.Start( "BRS.Net.AdminGangCMD" )
                                net.WriteUInt( 7, 8 )
                                net.WriteUInt( self.gangID, 16 )
                                net.WriteTable( { v[3], data } )
                            net.SendToServer()
                        else
                            notification.AddLegacy( BRICKS_SERVER.Func.L( "gangPlayerAlreadyRank" ), 1, 3 )
                        end
                    else
                        notification.AddLegacy( BRICKS_SERVER.Func.L( "gangInvalidRank" ), 1, 3 )
                    end
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
            end } )

            if( self.gangTable.Owner != v[3] ) then
                table.insert( actions, { BRICKS_SERVER.Func.L( "gangKick" ), function()
                    net.Start( "BRS.Net.AdminGangCMD" )
                        net.WriteUInt( 6, 8 )
                        net.WriteUInt( self.gangID, 16 )
                        net.WriteTable( { v[3] } )
                    net.SendToServer()
                end } )

                table.insert( actions, { BRICKS_SERVER.Func.L( "gangSetOwner" ), function()
                    net.Start( "BRS.Net.AdminGangCMD" )
                        net.WriteUInt( 8, 8 )
                        net.WriteUInt( self.gangID, 16 )
                        net.WriteTable( { v[3] } )
                    net.SendToServer()
                end } )
            end

            local playerBack = BRICKS_SERVER.Func.GangCreateMemberSlot( scrollPanel, (self.panelWide*0.3)-20, 75, v[3], v[4], v[5], self.gangTable, actions )
            playerBack:Dock( TOP )
            playerBack:DockMargin( 0, 0, 0, 5 )
        end
    end
    self.RefreshMembers()

    searchBar.OnChange = function()
        self.RefreshMembers()
    end
end

function PANEL:ViewMembers()
    self.activePage = BRICKS_SERVER.Func.L( "gangMembers" )

    self.popoutContent:AlphaTo( 0, 0.1, 0, function()
        self:FillMembers()
        self.popoutContent:AlphaTo( 255, 0.1 )
    end )

    local popoutWide, popoutTall = self.panelWide*0.3, self.panelTall*0.7
    self.popout:SizeTo( popoutWide, popoutTall, 0.2 )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_admin_popup", PANEL, "DPanel" )]=])

