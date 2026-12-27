-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_f7324428a6da.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/lib_bricks_framework/lua/","bricks_server/modules/default/submodules/currencies/client/cl_currency_system.lua",[=[
BRICKS_SERVER.Func.AddConfigPage( "Currencies", "bricks_server_config_currencies" )
BRICKS_SERVER.Func.AddAdminPlayerFunc( "Currency", "Set", function( ply ) 
	local options = {}
	for k, v in pairs( (BRICKS_SERVER.CONFIG.CURRENCIES or {}) ) do
		options[k] = v.Name
	end
	BRICKS_SERVER.Func.ComboRequest( "Admin", "What currency would you like to set?", 1, options, function( value, data ) 
		if( BRICKS_SERVER.CONFIG.CURRENCIES[data] ) then
			BRICKS_SERVER.Func.StringRequest( "Admin", "How much would you like their currency to?", 0, function( text ) 
				if( isnumber( tonumber( text ) ) ) then
					RunConsoleCommand( "setcurrency", ply:SteamID64(), data, text )
				else
					notification.AddLegacy( "Invalid number.", 1, 3 )
				end
			end, function() end, "OK", "Cancel", true )
		else
			notification.AddLegacy( "Invalid currency.", 1, 3 )
		end
	end, function() end, "OK", "Cancel" )
end )
BRICKS_SERVER.Func.AddAdminPlayerFunc( "Currency", "Add", function( ply ) 
	local options = {}
	for k, v in pairs( (BRICKS_SERVER.CONFIG.CURRENCIES or {}) ) do
		options[k] = v.Name
	end
	BRICKS_SERVER.Func.ComboRequest( "Admin", "What currency would you like to add?", 1, options, function( value, data ) 
		if( BRICKS_SERVER.CONFIG.CURRENCIES[data] ) then
			BRICKS_SERVER.Func.StringRequest( "Admin", "How much would you like to add?", 0, function( text ) 
				if( isnumber( tonumber( text ) ) ) then
					RunConsoleCommand( "addcurrency", ply:SteamID64(), data, text )
				else
					notification.AddLegacy( "Invalid number.", 1, 3 )
				end
			end, function() end, "OK", "Cancel", true )
		else
			notification.AddLegacy( "Invalid currency.", 1, 3 )
		end
	end, function() end, "OK", "Cancel" )
end )

BRS_CURRENCIES = BRS_CURRENCIES or {}
net.Receive( "BRS.Net.SetCurrencies", function()
	local currenciesTable = net.ReadTable()

	BRS_CURRENCIES = currenciesTable or {}

	if( IsValid( BRICKS_SERVER_F4 ) and BRICKS_SERVER_F4:IsVisible() and BRICKS_SERVER_F4.FillProfile ) then
		BRICKS_SERVER_F4.FillProfile()
	end
end )

function BRICKS_SERVER.Func.CreateCurrencyEditor( currencyKey, oldCurrencyTable, onSave, onCancel )
	BS_CURRENCY_EDITOR = vgui.Create( "DFrame" )
	BS_CURRENCY_EDITOR:SetSize( ScrW(), ScrH() )
	BS_CURRENCY_EDITOR:Center()
	BS_CURRENCY_EDITOR:SetTitle( "" )
	BS_CURRENCY_EDITOR:ShowCloseButton( false )
	BS_CURRENCY_EDITOR:SetDraggable( false )
	BS_CURRENCY_EDITOR:MakePopup()
	BS_CURRENCY_EDITOR:SetAlpha( 0 )
	BS_CURRENCY_EDITOR:AlphaTo( 255, 0.1, 0 )
	BS_CURRENCY_EDITOR.Paint = function( self2 ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )
	end

	local backPanel = vgui.Create( "DPanel", BS_CURRENCY_EDITOR )
	backPanel.Paint = function( self2, w, h ) 
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
		draw.RoundedBox( 5, 1, 1, w-2, h-2, BRICKS_SERVER.Func.GetTheme( 2 ) )
	end

	local currencyTable = table.Copy( oldCurrencyTable )

	local textArea

	local actions = {
		[1] = { "Name", Material( "materials/bricks_server/name.png" ), function()
			BRICKS_SERVER.Func.StringRequest( "Admin", "What should the new name be?", currencyTable.Name, function( text ) 
				currencyTable.Name = text
			end, function() end, "OK", "Cancel", false )
		end, "Name" },
		[2] = { "Prefix", Material( "materials/bricks_server/currency.png" ), function()
			BRICKS_SERVER.Func.StringRequest( "Admin", "What should the prefix be?", currencyTable.Prefix or "", function( text ) 
				if( currencyTable.Prefix and text == "" ) then
					currencyTable.Prefix = nil
					return
				end

				currencyTable.Prefix = text
			end, function() end, "OK", "Cancel", false )
		end, "Prefix" },
		[3] = { "Suffix", Material( "materials/bricks_server/currency.png" ), function()
			BRICKS_SERVER.Func.StringRequest( "Admin", "What should the suffix be?", currencyTable.Suffix or "", function( text ) 
				if( currencyTable.Suffix and text == "" ) then
					currencyTable.Suffix = nil
					return
				end

				currencyTable.Suffix = text
			end, function() end, "OK", "Cancel", false )
		end, "Suffix" }
	}

	function backPanel.FillOptions()
		backPanel:Clear()

		textArea = vgui.Create( "DPanel", backPanel )
		textArea:Dock( TOP )
		textArea:DockMargin( 10, 10, 10, 0 )
		textArea:SetTall( 30 )
		textArea.Paint = function( self2, w, h ) 
			draw.SimpleText( "Currency Editor", "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		for k, v in ipairs( actions ) do
			local actionButton = vgui.Create( "DButton", backPanel )
			actionButton:SetText( "" )
			actionButton:Dock( TOP )
			actionButton:DockMargin( 10, 10, 10, 0 )
			actionButton:SetTall( 40 )
			local changeAlpha = 0
			actionButton.Paint = function( self2, w, h )
				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
				end
				
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
		
				surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
				surface.SetAlphaMultiplier( 1 )

				if( v[2] ) then
					surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
					surface.SetMaterial( v[2] )
					local iconSize = 24
					surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
				end

				if( v[4] and currencyTable[v[4]] and not v[5] ) then
					draw.SimpleText( v[1] .. " - " .. string.sub( currencyTable[v[4]], 1, 20 ), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				elseif( v[5] and isfunction( v[5] ) ) then
					draw.SimpleText( v[1] .. " - " .. v[5](), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( v[1], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			actionButton.DoClick = function()
				if( v[3] ) then
					v[3]()
				end
			end
		end

		local buttonPanel = vgui.Create( "DPanel", backPanel )
		buttonPanel:Dock( BOTTOM )
		buttonPanel:DockMargin( 10, 10, 10, 10 )
		buttonPanel:SetTall( 40 )
		buttonPanel.Paint = function( self2, w, h ) end

		local leftButton = vgui.Create( "DButton", buttonPanel )
		leftButton:Dock( LEFT )
		leftButton:SetText( "" )
		leftButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		leftButton.Paint = function( self2, w, h )
			if( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )

			surface.SetAlphaMultiplier( changeAlpha/255 )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen )
			surface.SetAlphaMultiplier( 1 )

			draw.SimpleText( "Save", "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		leftButton.DoClick = function()
			onSave( currencyTable )

			BS_CURRENCY_EDITOR:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BS_CURRENCY_EDITOR ) ) then
					BS_CURRENCY_EDITOR:Remove()
				end
			end )
		end

		local rightButton = vgui.Create( "DButton", buttonPanel )
		rightButton:Dock( RIGHT )
		rightButton:SetText( "" )
		rightButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		rightButton.Paint = function( self2, w, h )
			if( self2:IsHovered() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )

			surface.SetAlphaMultiplier( changeAlpha/255 )
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed )
			surface.SetAlphaMultiplier( 1 )

			draw.SimpleText( "Cancel", "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		rightButton.DoClick = function()
			onCancel()

			BS_CURRENCY_EDITOR:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BS_CURRENCY_EDITOR ) ) then
					BS_CURRENCY_EDITOR:Remove()
				end
			end )
		end

		backPanel:SetSize( (2*10)+(2*150)+80, buttonPanel:GetTall()+(4*10)+textArea:GetTall()+(#actions*50) )
		backPanel:Center()

		leftButton:SetWide( (backPanel:GetWide()-30)/2 )
		rightButton:SetWide( (backPanel:GetWide()-30)/2 )
	end
	backPanel.FillOptions()
end

hook.Add( "BRS.Hooks.ConfigReceived", "BRS.Hooks.ConfigReceived.Currencies", function( configUnCompressed )
    if( configUnCompressed.CURRENCIES and BRICKS_SERVER.LoadCurrencies ) then
        BRICKS_SERVER.LoadCurrencies()
    end
end )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/modules/default/submodules/currencies/shared/sh_currency_system.lua",[=[
local playerMeta = FindMetaTable("Player")

function playerMeta:GetCurrencies()
    if( CLIENT and self == LocalPlayer() ) then
        return BRS_CURRENCIES
    else
        return self.BRS_CURRENCIES or {}
    end
end

function playerMeta:GetCurrency( currency )
	if( not BRICKS_SERVER.CONFIG.CURRENCIES[currency] ) then return 0 end

    return self:GetCurrencies()[currency] or 0
end

concommand.Add( "addcurrency", function( ply, cmd, args )
    if( CLIENT ) then
		if( not BRICKS_SERVER.Func.HasAdminAccess( ply ) ) then 
			print( "BRICKS SERVER ERROR: NO ACCESS" )
			return 
		end

		if( args[1] and args[2] and args[3] and isstring( args[1] ) and isnumber( tonumber( args[2] ) ) and isnumber( tonumber( args[3] ) ) ) then
			net.Start( "BRS.Net.Admin_AddCurrency" )
				net.WriteString( args[1] )
				net.WriteUInt( tonumber( args[2] ), 8 )
				net.WriteInt( tonumber( args[3] ), 32 )
			net.SendToServer()
		end
    elseif( SERVER ) then
        local steamid64 = args[1]
        local currencyType = tonumber( args[2] or 0 )
        local amount = tonumber( args[3] or 0 )
        if( (not IsValid( ply ) or BRICKS_SERVER.Func.HasAdminAccess( ply )) and steamid64 and currencyType and amount ) then
            if( not BRICKS_SERVER.CONFIG.CURRENCIES[currencyType] ) then return end
        
            local victim = player.GetBySteamID64( steamid64 )
        
            if( not IsValid( victim ) ) then return end
        
            victim:AddCurrency( currencyType, amount )

            if( IsValid( ply ) ) then
				BRICKS_SERVER.Func.SendNotification( ply, 1, 5, "Gave " .. victim:Nick() .. " " .. string.Comma( amount ) .. " " .. (BRICKS_SERVER.CONFIG.CURRENCIES[currencyType].Name or "ERROR") )
            end

			BRICKS_SERVER.Func.SendNotification( victim, 1, 5, "An admin has gave you " .. string.Comma( amount ) .. " " .. (BRICKS_SERVER.CONFIG.CURRENCIES[currencyType].Name or "ERROR") )
        end
	end
end )

concommand.Add( "setcurrency", function( ply, cmd, args )
    if( CLIENT ) then
		if( not BRICKS_SERVER.Func.HasAdminAccess( ply ) ) then 
			print( "BRICKS SERVER ERROR: NO ACCESS" )
			return 
		end

		if( args[1] and args[2] and args[3] and isstring( args[1] ) and isnumber( tonumber( args[2] ) ) and isnumber( tonumber( args[3] ) ) ) then
			net.Start( "BRS.Net.Admin_SetCurrency" )
				net.WriteString( args[1] )
				net.WriteUInt( tonumber( args[2] ), 8 )
				net.WriteInt( tonumber( args[3] ), 32 )
			net.SendToServer()
		end
    elseif( SERVER ) then
        local steamid64 = args[1]
        local currencyType = tonumber( args[2] or 0 )
        local amount = tonumber( args[3] or 0 )
        if( (not IsValid( ply ) or BRICKS_SERVER.Func.HasAdminAccess( ply )) and steamid64 and currencyType and amount ) then
            if( not BRICKS_SERVER.CONFIG.CURRENCIES[currencyType] ) then return end
        
            local victim = player.GetBySteamID64( steamid64 )
        
            if( not IsValid( victim ) ) then return end
        
            victim:SetCurrency( currencyType, amount )

            if( IsValid( ply ) ) then
				BRICKS_SERVER.Func.SendNotification( ply, 1, 5, "Set " .. victim:Nick() .. "'s " .. (BRICKS_SERVER.CONFIG.CURRENCIES[currencyType].Name or "ERROR") .. " to " .. string.Comma( amount ) )
            end

			BRICKS_SERVER.Func.SendNotification( victim, 1, 5, "An admin has set your " .. (BRICKS_SERVER.CONFIG.CURRENCIES[currencyType].Name or "ERROR") .. " to " .. string.Comma( amount ) )
        end
	end
end )

function BRICKS_SERVER.LoadCurrencies()
	BRICKS_SERVER.DEVCONFIG.Currencies = BRICKS_SERVER.DEVCONFIG.Currencies or {}

	for k, v in pairs( BRICKS_SERVER.CONFIG.CURRENCIES or {} ) do
		BRICKS_SERVER.DEVCONFIG.Currencies["custom_" .. k] = {
			Title = v.Name,
			getFunction = function( ply )
				return ply:GetCurrency( k )
			end,
			addFunction = function( ply, amount )
				ply:AddCurrency( k, amount )
			end,
			formatFunction = function( amount )
				if( v.Prefix ) then
					return v.Prefix .. string.Comma( amount or 0 )
				elseif( v.Suffix ) then
					return string.Comma( amount or 0 ) .. " " .. v.Suffix
				else
					return string.Comma( amount or 0 )
				end
			end
		}
	end
end
BRICKS_SERVER.LoadCurrencies()]=])
A("addons/lib_bricks_framework/lua/","bricks_server/modules/default/submodules/currencies/vgui/bricks_server_config_currencies.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel()
    local itemActions = {
        [1] = { "Edit", function( k, v )
            BRICKS_SERVER.Func.CreateCurrencyEditor( k, v, function( currencyTable ) 
                BS_ConfigCopyTable.CURRENCIES[k] = currencyTable
                BRICKS_SERVER.Func.ConfigChange( "CURRENCIES" )
                self.RefreshPanel()
            end, function() end )
        end },
        [2] = { "Remove", function( k, v )
            BS_ConfigCopyTable.CURRENCIES[k] = nil
            BRICKS_SERVER.Func.ConfigChange( "CURRENCIES" )
            self.RefreshPanel()
        end, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed },
    }
    
    BS_ConfigCopyTable.CURRENCIES = BS_ConfigCopyTable.CURRENCIES or {}
    function self.RefreshPanel()
        self:Clear()

        self.slots = nil
        if( self.grid and IsValid( self.grid ) ) then
            self.grid:Remove()
        end

        for k, v in pairs( BS_ConfigCopyTable.CURRENCIES or {} ) do
            local itemBack = vgui.Create( "DPanel", self )
            itemBack:Dock( TOP )
            itemBack:DockMargin( 0, 0, 0, 5 )
            itemBack:SetTall( 100 )
            itemBack:DockPadding( 0, 0, 25, 0 )
            local example = "Example: NOT CREATED"
            if( BRICKS_SERVER.DEVCONFIG.Currencies["custom_" .. k] ) then
                example = "Example: " .. BRICKS_SERVER.DEVCONFIG.Currencies["custom_" .. k].formatFunction( 1000 )
            end
            itemBack.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
                draw.RoundedBox( 5, 5, 5, h-10, h-10, BRICKS_SERVER.Func.GetTheme( 2 ) )

                draw.SimpleText( v.Name, "BRICKS_SERVER_Font33", h+15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                draw.SimpleText( example, "BRICKS_SERVER_Font20", h+15, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                draw.SimpleText( "Key: custom_" .. k, "BRICKS_SERVER_Font20", h+15, 52, BRICKS_SERVER.Func.GetTheme( 5 ), 0, 0 )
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

        local addNewCurrency = vgui.Create( "DButton", self )
        addNewCurrency:Dock( TOP )
        addNewCurrency:SetText( "" )
        addNewCurrency:SetTall( 40 )
        local changeAlpha = 0
        addNewCurrency.Paint = function( self2, w, h )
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
    
            draw.SimpleText( "Add Currency", "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        addNewCurrency.DoClick = function()
            BS_ConfigCopyTable.CURRENCIES = BS_ConfigCopyTable.CURRENCIES or {}
            local newCurrency = {
                Name = "New Currency",
                Suffix = "New Currency"
            }
            table.insert( BS_ConfigCopyTable.CURRENCIES, newCurrency )
            BRICKS_SERVER.Func.ConfigChange( "CURRENCIES" )
            self.RefreshPanel()
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config_currencies", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_admin.lua",[=[
local PANEL = {}

function PANEL:Init()
    if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
        self.panelWide = ScrW()*0.6-BRICKS_SERVER.DEVCONFIG.MainNavWidth
        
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

        local slotsWide = 3
        self.spacing = 10
        local gridWide = self.panelWide-50-10-self.spacing
        self.slotWide, self.slotTall = (gridWide-((slotsWide-1)*self.spacing))/slotsWide, 75
    
        self.slotPanels = {}
        for i = 1, slotsWide do
            self.slotPanels[i] = vgui.Create( "DPanel", self.scrollPanel )
            self.slotPanels[i]:SetPos( ((i-1)*(self.slotWide+self.spacing)), 0 )
            self.slotPanels[i]:SetSize( self.slotWide, 0 )
            self.slotPanels[i].slotCount = 0
            self.slotPanels[i].Paint = function() end
        end

        self.loadedPlayers = {}
        
        self:Refresh()
    end
end

function PANEL:Refresh()
    for k, v in ipairs( self.slotPanels ) do
        v:Clear()
        v:SetTall( 0 )
        v.slotCount = 0
    end

    local actionCategories = {}
    for k, v in pairs( BRICKS_SERVER.AdminPlayerFunctions or {} ) do
        if( not actionCategories[v[2]] ) then
            actionCategories[v[2]] = {}
        end

        table.insert( actionCategories[v[2]], v )
    end

    self.loadedPlayers = {}
    for k, v in ipairs( player.GetAll() ) do
        self.loadedPlayers[v] = true

        if( self.searchBar:GetValue() != "" and not string.find( string.lower( v:Nick() ), string.lower( self.searchBar:GetValue() ), 1, true ) and not string.find( string.lower( v:SteamID64() or "" ), string.lower( self.searchBar:GetValue() ), 1, true ) ) then
            continue
        end

        local slotParent
        for k, v in ipairs( self.slotPanels ) do
            local nextPanel = k == #self.slotPanels and self.slotPanels[1] or self.slotPanels[k+1]
            if( v.slotCount != 0 and v.slotCount > nextPanel.slotCount ) then continue end

            slotParent = v
            v.slotCount = v.slotCount+1
            v.targetHeight = v:GetTall()+self.slotTall+(v.slotCount == 1 and 0 or self.spacing)
            v:SetTall( v.targetHeight )
            break
        end

        local playerBack = vgui.Create( "DPanel", slotParent )
        playerBack:Dock( TOP )
        playerBack:DockMargin( 0, 0, 0, self.spacing )
        playerBack:SetTall( self.slotTall )
        playerBack.Paint = function( self2, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        end

        local name = v:Nick()
        local steamID = v:SteamID()

        local group = BRICKS_SERVER.Func.GetGroup( v )
        local rankName = group and group[1] or BRICKS_SERVER.Func.GetAdminGroup( v )

        surface.SetFont( "BRICKS_SERVER_Font23" )
        local nameX, nameY = surface.GetTextSize( name )

        surface.SetFont( "BRICKS_SERVER_Font18" )
        local textX, textY = surface.GetTextSize( rankName )
        local boxW, boxH = textX+10, textY+3

        local playerInfo = vgui.Create( "DPanel", playerBack )
        playerInfo:Dock( TOP )
        playerInfo:SetTall( self.slotTall )
        local alpha = 0
        playerInfo.Paint = function( self2, w, h )
            if( not IsValid( self2.button ) ) then return end

            -- BUTTON PAINT --
            local expanded = playerBack:GetTall() > self.slotTall

            if( expanded ) then
                alpha = math.Clamp( alpha+5, 0, 75 )
            elseif( not self2.button:IsDown() and self2.button:IsHovered() ) then
                alpha = math.Clamp( alpha+5, 0, 100 )
            else
                alpha = math.Clamp( alpha-5, 0, 100 )
            end

            draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), true, true, not expanded, not expanded )

            surface.SetAlphaMultiplier( alpha/255 )
            draw.RoundedBoxEx( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ), true, true, not expanded, not expanded )
            surface.SetAlphaMultiplier( 1 )

            -- INFO --
            draw.SimpleText( name, "BRICKS_SERVER_Font23", h+5, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )
            draw.SimpleText( steamID != "NULL" and steamID or "BOT", "BRICKS_SERVER_Font17", h+5, h/2-2, BRICKS_SERVER.Func.GetTheme( 6, 75 ), 0, 0 )

            draw.RoundedBox( 8, h+5+nameX+5, (h/2+2)-boxH-3, boxW, boxH, ((group or {})[3] or BRICKS_SERVER.Func.GetTheme( 5 )) )
            draw.SimpleText( rankName, "BRICKS_SERVER_Font18", h+5+nameX+5+(boxW/2), (h/2+2-3)-(boxH/2), BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end

        local playerAvatar = vgui.Create( "bricks_server_rounded_avatar", playerInfo )
        local size = playerInfo:GetTall()-10
        playerAvatar:SetSize( size, size )
        playerAvatar:SetPos( 5, 5 )
        playerAvatar.rounded = 8
        playerAvatar:SetPlayer( v, 128 )

        playerInfo.button = vgui.Create( "DButton", playerInfo )
        playerInfo.button:Dock( FILL )
        playerInfo.button:SetText( "" )
        playerInfo.button.textureRotation = -90
        playerInfo.button.Paint = function( self2, w, h ) end
        playerInfo.button.DoClick = function()
            playerBack.Expanded = not playerBack.Expanded

            if( playerBack.Expanded ) then
                slotParent.targetHeight = slotParent.targetHeight+playerBack.expandedExtraH
                playerBack:SizeTo( self.slotWide, self.slotTall+playerBack.expandedExtraH, 0.2 )
            else
                slotParent.targetHeight = slotParent.targetHeight-playerBack.expandedExtraH
                playerBack:SizeTo( self.slotWide, self.slotTall, 0.2 )
            end

            slotParent:SizeTo( self.slotWide, slotParent.targetHeight, 0.2 )
        end

        local actionPanelW, actionPanelH = self.slotWide-20, 40
        local function setChildrenWidths( parent )
            if( not parent ) then return end

            local totalChildrenW = 0
            local children = parent:GetChildren()
            for k, v in ipairs( children ) do
                totalChildrenW = totalChildrenW+v:GetWide()
            end

            for k, v in ipairs( children ) do
                v:SetWide( (v:GetWide()/totalChildrenW)*(actionPanelW-(#children-1)*5) )
            end
        end

        local actionPanels = {}
        for key, val in pairs( actionCategories ) do
            for key2, val2 in pairs( val ) do
                surface.SetFont( "BRICKS_SERVER_Font21" )
                local textX, textY = surface.GetTextSize( key .. " " .. val2[1] )
                textX = textX+30

                if( not actionPanels[#actionPanels] or actionPanels[#actionPanels].totalButtonW+textX > actionPanelW ) then
                    if( actionPanels[#actionPanels] ) then
                        setChildrenWidths( actionPanels[#actionPanels] )
                    end

                    actionPanels[#actionPanels+1] = vgui.Create( "DPanel", playerBack )
                    actionPanels[#actionPanels]:Dock( TOP )
                    actionPanels[#actionPanels]:DockMargin( 10, #actionPanels == 1 and 10 or 0, 10, 5 )
                    actionPanels[#actionPanels]:SetTall( actionPanelH )
                    actionPanels[#actionPanels].totalButtonW = 0
                    actionPanels[#actionPanels].Paint = function() end
                end

                actionPanels[#actionPanels].totalButtonW = actionPanels[#actionPanels].totalButtonW+textX+(actionPanels[#actionPanels].totalButtonW != 0 and 5 or 0)

                local playerAction = vgui.Create( "DButton", actionPanels[#actionPanels] )
                playerAction:Dock( LEFT )
                playerAction:SetText( "" )
                playerAction:DockMargin( 0, 0, 5, 0 )
                playerAction:SetWide( textX )
                local alpha = 0
                playerAction.Paint = function( self2, w, h )
                    if( self2:IsHovered() ) then
                        alpha = math.Clamp( alpha+10, 0, 75 )
                    else
                        alpha = math.Clamp( alpha-10, 0, 75 )
                    end
                    
                    draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 150 ) )
                    draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2, alpha ) )

                    BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 2, 200 ), 8 )
            
                    draw.SimpleText( key .. " " .. val2[1], "BRICKS_SERVER_Font21", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6, 75+((alpha/75)*180) ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end
                playerAction.DoClick = function()
                    if( not IsValid( v ) ) then return end -- parti depuis la derniere mise a jour
                    val2[3]( v )
                end
            end
        end
        setChildrenWidths( actionPanels[#actionPanels] )

        playerBack.expandedExtraH = 20+(#actionPanels*actionPanelH)+((#actionPanels-1)*5)
    end
end

function PANEL:Think()
    if( not self.loadedPlayers ) then return end

    -- SUNSET PERF 22/12/2026 : verifie 2 fois par seconde, et au plus une reconstruction toutes les 5 s
    -- (toutes les fiches etaient recreees a chaque arrivee ou depart)
    local now = RealTime()
    if( now < (self.nextPlayersCheck or 0) ) then return end
    self.nextPlayersCheck = now+0.5

    local changed = false
    for k, v in pairs( self.loadedPlayers ) do
        if( not IsValid( k ) ) then 
            changed = true
            break 
        end
    end

    if( not changed ) then
        for k, v in player.Iterator() do
            if( not self.loadedPlayers[v] ) then 
                changed = true
                break 
            end
        end
    end

    if( changed ) then
        self.nextPlayersCheck = now+5
        self:Refresh()
    end
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_admin", PANEL, "DPanel" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_admin_profile.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:SetSize( ScrW(), ScrH() )
    self:Center()
    self:MakePopup()
    self:SetTitle( "" )
    self:SetDraggable( false )
    self:ShowCloseButton( false )

    self.mainPanel = vgui.Create( "DPanel", self )
    self.mainPanel:SetSize( (ScrW()*0.6)-BRICKS_SERVER.DEVCONFIG.MainNavWidth, ScrH()*0.65-50 )
    self.mainPanel:Center()
    self.mainPanel.headerHeight = 40
    self.mainPanel:DockPadding( 0, self.mainPanel.headerHeight, 0, 0 )
    self.mainPanel.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        draw.RoundedBoxEx( 5, 0, 0, w, self.mainPanel.headerHeight, BRICKS_SERVER.Func.GetTheme( 0 ), true, true, false, false )
    
        local requestedPly = player.GetBySteamID64( self.requestedID64 or "" )
        if( requestedPly and IsValid( requestedPly ) ) then 
            draw.SimpleText( BRICKS_SERVER.Func.L( "profileView" ) .. " - " .. requestedPly:Nick(), "BRICKS_SERVER_Font30", 10, (self.mainPanel.headerHeight or 40)/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
        else
            draw.SimpleText( BRICKS_SERVER.Func.L( "profileView" ), "BRICKS_SERVER_Font30", 10, (self.mainPanel.headerHeight or 40)/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
        end
    end

    local closeButton = vgui.Create( "DButton", self.mainPanel )
	local size = 24
	closeButton:SetSize( size, size )
	closeButton:SetPos( self.mainPanel:GetWide()-size-((self.mainPanel.headerHeight-size)/2), (self.mainPanel.headerHeight/2)-(size/2) )
	closeButton:SetText( "" )
    local CloseMat = Material( "materials/bricks_server/close.png" )
    local textColor = BRICKS_SERVER.Func.GetTheme( 6 )
	closeButton.Paint = function( self2, w, h )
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
    closeButton.DoClick = function()
        self:Remove()
    end

    self.contentsPanel = vgui.Create( "DPanel", self.mainPanel )
    self.contentsPanel:Dock( FILL )
    self.contentsPanel:DockMargin( 10, 10, 10, 10 )
    self.contentsPanel.Paint = function( self, w, h ) end 

    local loadingPanel = vgui.Create( "DPanel", self.contentsPanel )
    loadingPanel:Dock( FILL )
    local loadingIcon = Material( "materials/bricks_server/loading.png" )
    loadingPanel.Paint = function( self, w, h ) 
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( loadingIcon )
        local size = 32
        surface.DrawTexturedRectRotated( w/2, h/2, size, size, -(CurTime() % 360 * 250) )

        draw.SimpleText( BRICKS_SERVER.Func.L( "loading" ), "BRICKS_SERVER_Font20", w/2, h/2+(size/2)+5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
    end 
end

function PANEL:RefreshProfile( requestedID64, profileTable )
    self.requestedID64 = requestedID64

    self.contentsPanel:Clear()

    local requestedPly = player.GetBySteamID64( requestedID64 or "" )
    if( not requestedPly or not IsValid( requestedPly ) ) then return end

    local profileSheet = vgui.Create( "bricks_server_colsheet_top", self.contentsPanel )
    profileSheet:Dock( FILL )
    profileSheet:DockMargin( 0, 0, 0, 0 )
    profileSheet.rounded = true
    profileSheet.pageClickFunc = function( page )
        self.page = page
    end

    local refreshButton = vgui.Create( "DButton", profileSheet.navigationBack )
    refreshButton:Dock( RIGHT )
    refreshButton:SetWide( profileSheet.navigationBack:GetTall() )
    refreshButton:SetText( "" )
    local changeAlpha = 0
    local refreshMat = Material( "materials/bricks_server/refresh.png" )
    refreshButton.Paint = function( self2, w, h ) 
        if( self2:IsDown() ) then
            changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
        elseif( self2:IsHovered() ) then
            changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
        else
            changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
        end
        
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
        surface.DrawRect( 0, 0, w, h )

        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

        surface.SetAlphaMultiplier( changeAlpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 4 ) )
        surface.SetAlphaMultiplier( 1 )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
        surface.SetMaterial( refreshMat )
        local iconSize = 24
        surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
    end
    refreshButton.DoClick = function()
        net.Start( "BRS.Net.ProfileAdminRequest" )
            net.WriteString( requestedID64 )
        net.SendToServer()
    end

    local refreshCover = vgui.Create( "DPanel", profileSheet.navigationBack )
    refreshCover:Dock( RIGHT )
    refreshCover:SetWide( profileSheet.navigationBack:GetTall() )
    refreshCover.Paint = function( self2, w, h ) 
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
        surface.DrawRect( 0, 0, w, h )

        draw.RoundedBoxEx( 5, 0, 0, w-5, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, true, false, true )
    end

    local profileMain = vgui.Create( "DPanel", profileSheet )
    profileMain:Dock( FILL )
    profileMain.Paint = function( self, w, h ) end 
    profileSheet:AddSheet( BRICKS_SERVER.Func.L( "statistics" ), profileMain )

    local profileModelBack = vgui.Create( "DPanel", profileMain )
    profileModelBack:Dock( LEFT )
    profileModelBack:DockMargin( 0, 0, 5, 0 )
    profileModelBack:SetWide( (self.mainPanel:GetWide()-20-5)/2 )
    local plyName = requestedPly:Nick() or BRICKS_SERVER.Func.L( "nil" )
    surface.SetFont( "BRICKS_SERVER_Font25" )
    local textX, textY = surface.GetTextSize( plyName )
    local donationRank
    for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
        if( BRICKS_SERVER.Func.IsInGroup( requestedPly, v[1] ) ) then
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
            draw.RoundedBox( 5, (w/2)-(totalW/2)+textX+5, h-(h/10)-(donationTextY/2)+1.5, donationTextX, donationTextY, (BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank][3] or BRICKS_SERVER.Func.GetTheme( 5 )) )
            draw.SimpleText( BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank][1], "BRICKS_SERVER_Font20", (w/2)-(totalW/2)+textX+5+(donationTextX/2), h-(h/10), BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
    end

    local profileModelBack = vgui.Create( "DModelPanel", profileModelBack )
    profileModelBack:Dock( FILL )
    profileModelBack:DockMargin( 10, 10, 10, 10 )
    profileModelBack:SetModel( requestedPly:GetModel() or "" )
    function profileModelBack:LayoutEntity( Entity ) return end

    local dataToShow = {
        [1] = { BRICKS_SERVER.Func.L( "name" ), requestedPly:Nick() },
        [2] = { BRICKS_SERVER.Func.L( "steamID64" ), requestedID64 },
        [3] = { BRICKS_SERVER.Func.L( "donationRank" ), (BRICKS_SERVER.CONFIG.GENERAL.Groups[donationRank] or {})[1] or BRICKS_SERVER.Func.L( "none" ) },
        [4] = { BRICKS_SERVER.Func.L( "staffRank" ), BRICKS_SERVER.Func.GetAdminGroup( requestedPly ) }
    }

    if( DarkRP ) then
        table.insert( dataToShow, { BRICKS_SERVER.Func.L( "currentJob" ), requestedPly:getDarkRPVar( "job" ) or BRICKS_SERVER.Func.L( "none" ) } )
        table.insert( dataToShow, { BRICKS_SERVER.Func.L( "wallet" ), DarkRP.formatMoney( requestedPly:getDarkRPVar( "money" ) or 0 ) } )
    end

    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "levelling" ) ) then
        table.insert( dataToShow, { BRICKS_SERVER.Func.L( "level" ), profileTable.level or 0 } )
        table.insert( dataToShow, { BRICKS_SERVER.Func.L( "experience" ), string.Comma( math.Round( profileTable.experience or 0 ) ) } )
    end

    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "default", "currencies" ) ) then
        for k, v in pairs( BRICKS_SERVER.CONFIG.CURRENCIES or {} ) do
            if( not BRICKS_SERVER.DEVCONFIG.Currencies["custom_" .. k] ) then continue end

            local currencyTable = BRICKS_SERVER.DEVCONFIG.Currencies["custom_" .. k]

            table.insert( dataToShow, { v.Name, currencyTable.formatFunction( (profileTable.currencies or {})[k] or 0 ) } )
        end
    end
    
    local profileInfoBack = vgui.Create( "DPanel", profileMain )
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

    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "logging" ) ) then    
        local profileLogs = vgui.Create( "bricks_server_scrollpanel", profileSheet )
        profileLogs:Dock( FILL )
        profileLogs.Paint = function( self, w, h ) end 
        profileSheet:AddSheet( BRICKS_SERVER.Func.L( "playerLogs" ), profileLogs, ((self.page or "") == BRICKS_SERVER.Func.L( "playerLogs" ) ) )

        function self.FillLogs()
            profileLogs:Clear()

            local logsRequest = vgui.Create( "DButton", profileLogs )
            logsRequest:Dock( TOP )
            logsRequest:DockMargin( 0, 0, 0, 5 )
            logsRequest:SetTall( 65 )
            logsRequest:DockPadding( 0, 0, 30, 0 )
            logsRequest:SetText( "" )
            local changeAlpha = 0
            logsRequest.Paint = function( self2, w, h ) 
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                draw.SimpleText( BRICKS_SERVER.Func.L( "deleteLogs" ), "BRICKS_SERVER_Font33", 15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                draw.SimpleText( BRICKS_SERVER.Func.L( "xLogs", (#(profileTable.logs or {}) or 0) ), "BRICKS_SERVER_Font20", 18, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )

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
            logsRequest.DoClick = function()
                net.Start( "BRS.Net.DeleteLogsAdmin" )
                    net.WriteString( requestedID64 )
                net.SendToServer()
            end

            local sortedLogs = table.Copy( profileTable.logs or {} )
            table.sort( sortedLogs, function(a, b) return a[1] > b[1] end )

            for k, v in pairs( sortedLogs or {} ) do
                if( not BRICKS_SERVER.DEVCONFIG.LogTypes[v[2] or ""] ) then continue end

                local entryBack = vgui.Create( "DPanel", profileLogs )
                entryBack:Dock( TOP )
                entryBack:DockMargin( 0, 0, 0, 5 )
                entryBack:SetTall( 65 )
                entryBack:DockPadding( 0, 0, 30, 0 )
                local dateTime = os.date( "%H:%M:%S - %d/%m/%Y" , v[1] )
                local text = ""
                if( BRICKS_SERVER.DEVCONFIG.LogTypes[v[2] or ""].FormatInfo ) then
                    text = BRICKS_SERVER.DEVCONFIG.LogTypes[v[2] or ""].FormatInfo( v[3] )
                end
                entryBack.Paint = function( self2, w, h )
                    draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                    draw.SimpleText( dateTime, "BRICKS_SERVER_Font33", 15, 5, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                    draw.SimpleText( text, "BRICKS_SERVER_Font20", 18, 32, BRICKS_SERVER.Func.GetTheme( 6 ), 0, 0 )
                end
            end
        end
        self.FillLogs()
    end
end

function PANEL:Paint( w, h )
    BRICKS_SERVER.Func.DrawBlur( self, 4, 4 )
end

vgui.Register( "bricks_server_admin_profile", PANEL, "DFrame" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_circle_avatar.lua",[=[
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

function PANEL:Paint( w, h )
	render.ClearStencil()
	render.SetStencilEnable( true )

	render.SetStencilWriteMask( 1 )
	render.SetStencilTestMask( 1 )

	render.SetStencilFailOperation( STENCILOPERATION_REPLACE )
	render.SetStencilPassOperation( STENCILOPERATION_ZERO )
	render.SetStencilZFailOperation( STENCILOPERATION_ZERO )
	render.SetStencilCompareFunction( STENCILCOMPARISONFUNCTION_NEVER )
	render.SetStencilReferenceValue( 1 )

	draw.NoTexture()
	surface.SetDrawColor( Color( 0, 0, 0, 255 ) )
    BRICKS_SERVER.Func.DrawCircle( w/2, h/2, h/2, w/2 )

	render.SetStencilFailOperation( STENCILOPERATION_ZERO )
	render.SetStencilPassOperation( STENCILOPERATION_REPLACE )
	render.SetStencilZFailOperation( STENCILOPERATION_ZERO )
	render.SetStencilCompareFunction( STENCILCOMPARISONFUNCTION_EQUAL )
	render.SetStencilReferenceValue( 1 )

	self.avatar:PaintManual()

	render.SetStencilEnable( false )
	render.ClearStencil()
end
 
vgui.Register( "bricks_server_circle_avatar", PANEL )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_clickentry.lua",[=[
local PANEL = {}

function PANEL:Init()

	self:SetTall( 40 )
	self:Clear()
	self:SetText( "" )

end

function PANEL:CreateStringEntry()
	if( IsValid( self.valueEntry ) ) then return end

	self.looseFocusCooldown = CurTime()+0.1

	self.valueEntry = vgui.Create( "bricks_server_textentry", self )
	self.valueEntry:Dock( FILL )
	self.valueEntry:SetKeyboardInputEnabled( true )
	self.valueEntry:RequestFocus()
	self.valueEntry.OnChange = function()
		self:SetValue( self.valueEntry:GetValue() )
	end
	self.valueEntry.OnEnter = function()
		if( self.OnEnter ) then
			self.OnEnter( self.valueEntry:GetValue() )
		end
	end
end

function PANEL:CreateNumberEntry()
	if( IsValid( self.valueEntry ) ) then return end

	self.looseFocusCooldown = CurTime()+0.1

	self.valueEntry = vgui.Create( "DNumberWang", self )
	self.valueEntry:Dock( FILL )
	self.valueEntry:SetKeyboardInputEnabled( true )
	self.valueEntry:RequestFocus()
	self.valueEntry.OnChange = function()
		self:SetValue( self.valueEntry:GetValue() )
	end
	self.valueEntry.OnEnter = function()
		if( self.OnEnter ) then
			self.OnEnter( self.valueEntry:GetValue() )
		end
	end
end

function PANEL:SetDataType( dataType )
	if( dataType == "string"  or dataType == "integer" or dataType == "color" ) then
		self.dataType = dataType
	else
		self.dataType = "string"
	end
end

function PANEL:GetDataType()
	return self.dataType or "string"
end

function PANEL:SetValue( value )
	if( self:GetDataType() == "string" ) then
		self.value = tostring( value )
	elseif( self:GetDataType() == "integer" ) then
		self.value = tonumber( value )
	else
		self.value = value
	end

	if( self.OnChange ) then
		self.OnChange( value )
	end
end

function PANEL:GetValue()
	if( self:GetDataType() == "string" ) then
		return tostring( self.value or "none" )
	elseif( self:GetDataType() == "integer" ) then
		return tonumber( self.value or 0 )
	else
		return self.value
	end
end

function PANEL:SetTitle( strValue )
	self.title = strValue
end

function PANEL:GetTitle()
	return self.title or ""
end

function PANEL:DoClick()
	if( self:GetDataType() == "string" ) then
		self:CreateStringEntry()
	elseif( self:GetDataType() == "integer" ) then
		self:CreateNumberEntry()
	elseif( self:GetDataType() == "color" ) then
		BRICKS_SERVER.Func.ColorRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newColorQuery" ), self:GetValue(), function( color ) 
			self:SetValue( color or Color( 255, 255, 255 ) )
		end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
	end
end

function PANEL:Think()
	if( IsValid( self.valueEntry ) and not self.valueEntry:HasFocus() and CurTime() >= self.looseFocusCooldown ) then
		self.valueEntry:Remove()
	end
end

local Alpha = 0
local color1 = BRICKS_SERVER.Func.GetTheme( 2 )
function PANEL:Paint( w, h )
	if( IsValid( self.valueEntry ) ) then
		Alpha = math.Clamp( Alpha+5, 0, 100 )
	else
		Alpha = math.Clamp( Alpha-5, 0, 100 )
	end

	draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
	draw.RoundedBox( 5, 0, 0, w, h, Color( color1.r, color1.g, color1.b, Alpha ) )

	if( not IsValid( self.valueEntry ) ) then
		if( self:GetDataType() != "color" ) then
			draw.SimpleText( self:GetTitle() .. ": " .. tostring( self:GetValue() ), "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255, 20 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			draw.SimpleText( self:GetTitle(), "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255, 20 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
	else

	end
end

derma.DefineControl( "bricks_server_clickentry", "", PANEL, "DButton" )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_colsheet.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "ActiveButton", "ActiveButton" )

function PANEL:Init()
	self.Navigation = vgui.Create( "bricks_server_scrollpanel", self )
	self.Navigation:Dock( LEFT )
	self.Navigation:SetWidth( BRICKS_SERVER.DEVCONFIG.MainNavWidth )
	self.Navigation:DockMargin( 0, 0, 0, 0 )
	self.Navigation.Paint = function( self2, w, h )
		draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, false, true, false )
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )

	self.Items = {}
end

function PANEL:AddLinebreak()
	local lineBreak = vgui.Create( "DPanel", self.Navigation )
	lineBreak:Dock( TOP )
	lineBreak:DockMargin( 0, 0, 0, 10 )
	lineBreak:SetTall( 5 )
	lineBreak.Paint = function( self2, w, h )
		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
		surface.DrawRect( 0, 0, w, h )
	end
end

function PANEL:AddSheet( label, panel, onLoad, icon, color1, color2 )
	if ( !IsValid( panel ) ) then return end

	local Sheet = {}
	Sheet.Button = vgui.Create( "DButton", self.Navigation )
	Sheet.Button.Target = panel
	Sheet.Button:Dock( TOP )
	Sheet.Button:DockMargin( 7, 0, 7, 10 )
	Sheet.Button:SetText( "" )
	Sheet.Button:SetTall( BRICKS_SERVER.Func.ScreenScale( 40 ) )
	Sheet.Button:SetColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( string.upper( label ) )
	local iconMat
	BRICKS_SERVER.Func.GetImage( icon or "", function( mat ) iconMat = mat end )
	local iconSize = BRICKS_SERVER.Func.ScreenScale( 24 )
	local boxH, boxHMin = 0, 20
	Sheet.Button.Paint = function( self2, w, h )
		if( self2:IsHovered() or self2.m_bSelected ) then
			boxH = math.Clamp( boxH+3, boxHMin, h )
		else
			boxH = math.Clamp( boxH-3, boxHMin, h )
		end

		local textColor = Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 )

		if( self2.m_bSelected ) then
			textColor = BRICKS_SERVER.Func.GetTheme( 6 )
		end

		if( boxH > boxHMin ) then
			if( not color1 or not color2 ) then
				draw.RoundedBox( 8, 0, (h/2)-(boxH/2), w, boxH, self2:GetColor() )
			else
				BRICKS_SERVER.Func.DrawGradientRoundedBox( 8, 0, (h/2)-(boxH/2), w, boxH, 0, color1, color2 )
			end
		end

		if( iconMat ) then
			surface.SetDrawColor( textColor )
			surface.SetMaterial( iconMat )
			surface.DrawTexturedRect( 12, (h/2)-(iconSize/2), iconSize, iconSize )
		end

		draw.SimpleText( string.upper( label ), "BRICKS_SERVER_Font23", 12+iconSize+12, h/2-1, textColor, 0, TEXT_ALIGN_CENTER )

		if( Sheet.notifications and Sheet.notifications > 0 ) then
			local nX, nY, nW, nH = h+textX+5, (h/2)-(20/2), 20, 20
			draw.RoundedBox( 5, nX, nY, nW, nH, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
			draw.SimpleText( Sheet.notifications, "BRICKS_SERVER_Font20", nX+(nW/2), nY+(nH/2), BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
	end
	Sheet.Button.DoClick = function()
		self:SetActiveButton( Sheet.Button )
	end

	Sheet.Button.label = label

	Sheet.Panel = panel
	Sheet.Panel:SetParent( self.Content )
	Sheet.Panel:SetAlpha( 0 )
	Sheet.Panel:SetVisible( false )

	if( onLoad ) then
		Sheet.Button.loaded = false

		if( istable( onLoad ) ) then
			Sheet.Button.onLoad = onLoad[1]
			Sheet.Button.onEntered = onLoad[2]
		else
			Sheet.Button.onLoad = onLoad
		end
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

	if( self.OnSheetChange ) then
		self.OnSheetChange( active )
	end
	
	if ( self.ActiveButton && self.ActiveButton.Target ) then
		local targetPanel = self.ActiveButton.Target
		targetPanel:SetVisible( false )
		targetPanel:SetAlpha( 0 )
		self.ActiveButton:SetSelected( false )
		self.ActiveButton:SetToggle( false )
		self.ActiveButton:ColorTo( BRICKS_SERVER.Func.GetTheme( 2 ), 0.2 )
	end

	self.ActiveButton = active
	active.Target:SetVisible( true )
	active.Target:AlphaTo( 255, 0.2, 0, function() end )
	active:SetSelected( true )
	active:SetToggle( true )
	active:ColorTo( BRICKS_SERVER.Func.GetTheme( 5 ), 0.2 )

	if( active.onLoad and not active.loaded ) then
		active.onLoad()
		active.loaded = true
	elseif( active.onLoad and active.onEntered ) then
		active.onEntered()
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

derma.DefineControl( "bricks_server_colsheet", "", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_colsheet_icon.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "ActiveButton", "ActiveButton" )

function PANEL:Init()

	self.Navigation = vgui.Create( "bricks_server_scrollpanel", self )
	self.Navigation:Dock( LEFT )
	self.Navigation:SetWidth( 65 )
	self.Navigation:DockMargin( 0, 0, 0, 0 )
	self.Navigation.Paint = function( self2, w, h )
		draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, false, true, false )
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )

	self.Items = {}

end

function PANEL:UseButtonOnlyStyle()
	self.ButtonOnly = true
end

function PANEL:AddSheet( panel, onLoad, icon, dontShow )

	if ( !IsValid( panel ) ) then return end

	local Sheet = {}
	Sheet.Button = vgui.Create( "DButton", self.Navigation )
	Sheet.Button.Target = panel
	Sheet.Button:Dock( TOP )
	Sheet.Button:SetText( "" )
	Sheet.Button:SetTall( (not dontShow and 65) or 0 )
	local changeAlpha = 0
	local iconMat
	BRICKS_SERVER.Func.GetImage( icon or "", function( mat ) iconMat = mat end )
	Sheet.Button.Paint = function( self2, w, h )
		if( self2:IsHovered() or self2.m_bSelected ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.DrawRect( 0, 0, 5, h )
		surface.SetAlphaMultiplier( 1 )

		if( iconMat ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 75 ) )
			surface.SetMaterial( iconMat )
			local iconSize = 32
			surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
		end
	end

	Sheet.Button.DoClick = function()
		if( not Sheet.Button.m_bSelected ) then
			changeAlpha = 0
		end

		self:SetActiveButton( Sheet.Button )
	end

	Sheet.Panel = panel
	Sheet.Panel:SetParent( self.Content )
	Sheet.Panel:SetAlpha( 0 )
	Sheet.Panel:SetVisible( false )

	if( onLoad ) then
		Sheet.Button.onLoad = onLoad
	end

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
		targetPanel:SetAlpha( 0 )
		self.ActiveButton:SetSelected( false )
		self.ActiveButton:SetToggle( false )
	end

	self.ActiveButton = active
	active.Target:SetVisible( true )
	active.Target:AlphaTo( 255, 0.2, 0, function() end )
	active:SetSelected( true )
	active:SetToggle( true )

	if( active.onLoad and not active.loaded ) then
		active.onLoad()
		active.loaded = true
	end

	self.Content:InvalidateLayout()
end

derma.DefineControl( "bricks_server_colsheet_icon", "", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_colsheet_left.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "ActiveButton", "ActiveButton" )

function PANEL:Init()
	self.Navigation = vgui.Create( "bricks_server_scrollpanel", self )
	self.Navigation:Dock( LEFT )
	self.Navigation:SetWidth( 200 )
	self.Navigation.Paint = function( self2, w, h )
		if( not self.dontRoundBack ) then
			draw.RoundedBox( 5, 0, 0, w, h,  BRICKS_SERVER.Func.GetTheme( 2, 200 ) )
		else
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2, 200 ) )
			surface.DrawRect( 0, 0, w, h )
		end
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )

	self.Items = {}
	self.Categories = {}
end

function PANEL:CreateSearchBar()
	self.searchBack = vgui.Create( "DPanel", self.Navigation )
	self.searchBack:Dock( TOP )
	self.searchBack:SetTall( 30 )
	local search = Material( "materials/bricks_server/search_16.png" )
	local alpha = 0
	self.searchBack.Paint = function( self2, w, h )
		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, 100 ) )
		surface.DrawRect( 0, 0, w, h )

		if( self.searchBar:IsEditing() ) then
			alpha = math.Clamp( alpha+5, 0, 100 )
		else
			alpha = math.Clamp( alpha-5, 0, 100 )
		end
		
		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, alpha ) )
		surface.DrawRect( 0, 0, w, h )
	
		surface.SetDrawColor( 255, 255, 255, 20+((alpha/100)*255) )
		surface.SetMaterial( search )
		local size = 16
		surface.DrawTexturedRect( w-size-(h-size)/2, (h-size)/2, size, size )
	end

	self.searchBar = vgui.Create( "bricks_server_search", self.searchBack )
	self.searchBar:Dock( FILL )
	self.searchBar:SetFont( "BRICKS_SERVER_Font20" )
	self.searchBar.OnChange = function()
		self:RefreshSheetButtons()
	end
end

function PANEL:UseButtonOnlyStyle()
	self.ButtonOnly = true
end

function PANEL:AddSheet( label, panel, color, onLoad, categoryName, categoryColor )
	if ( !IsValid( panel ) ) then return end

	if( table.Count( self.Categories ) <= 0 ) then
		self.Categories["Default"] = vgui.Create( "bricks_server_navcategorycollapse", self.Navigation )
		self.Categories["Default"]:Dock( TOP )
		self.Categories["Default"]:SetLabel( "Default" )
		self.Categories["Default"]:SetBackColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
	end

	categoryName = categoryName or "Default"
	categoryColor = categoryColor or BRICKS_SERVER.Func.GetTheme( 5 )

	if( not self.Categories[categoryName] ) then
		self.Categories[categoryName] = vgui.Create( "bricks_server_navcategorycollapse", self.Navigation )
		self.Categories[categoryName]:Dock( TOP )
		self.Categories[categoryName]:SetLabel( categoryName )
		self.Categories[categoryName]:SetBackColor( categoryColor )
	end

	self.Categories[categoryName].Count = (self.Categories[categoryName].Count or 0)+1

	local Sheet = {}
	Sheet.Button = vgui.Create( "DButton", self.Categories[categoryName] )
	Sheet.Button.Target = panel
	Sheet.Button:Dock( TOP )
	Sheet.Button:DockMargin( 5, ((self.Categories[categoryName].Count == 1 and 5) or 0), 5, 0 )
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

		draw.SimpleText( label, "BRICKS_SERVER_Font20", 10, h/2, (backColor or BRICKS_SERVER.Func.GetTheme( 5 )), 0, TEXT_ALIGN_CENTER )
	end

	Sheet.Button.DoClick = function()
		if( not Sheet.Button.m_bSelected ) then
			changeAlpha = 0
		end

		self:SetActiveButton( Sheet.Button )

		if( self.OnSheetChange ) then
			self.OnSheetChange( label )
		end
	end

	Sheet.Button.label = label

	Sheet.Panel = panel
	Sheet.Panel:SetParent( self.Content )
	Sheet.Panel:SetVisible( false )

	if( onLoad ) then
		Sheet.Button.loaded = false
		Sheet.Button.onLoad = onLoad
	end

	if ( self.ButtonOnly ) then
		Sheet.Button:SizeToContents()
	end

	table.insert( self.Items, Sheet )

	if ( !IsValid( self.ActiveButton ) ) then
		self:SetActiveButton( Sheet.Button )
	end
	
	return Sheet
end

function PANEL:FinishAddingSheets()
	for k, v in pairs( BRICKS_SERVER.DLCMODULES ) do
		if( self.Categories[v.Name] ) then continue end
		
		self.Categories[v.Name] = vgui.Create( "bricks_server_navcategorycollapse", self.Navigation )
		self.Categories[v.Name]:Dock( TOP )
		self.Categories[v.Name]:SetLabel( v.Name )
		self.Categories[v.Name]:SetBackColor( v.Color )
		self.Categories[v.Name]:SetExpanded( false )

		local hasDLC = false
		for key, val in pairs( v.Modules ) do
			if( BRICKS_SERVER.Modules[val] ) then
				hasDLC = true
				break
			end
		end

		if( not hasDLC ) then
			self.Categories[v.Name].Header.DoClick = function()
				gui.OpenURL( v.Link )
			end
		end
	end

	if( self.OnNavCollapse ) then
		for k, v in pairs( self.Categories ) do
			v.OnNavCollapse = self.OnNavCollapse
		end
	end
end

function PANEL:RefreshSheetButtons()
	if( not IsValid( self.searchBar ) ) then return end

	for k, v in pairs( self.Items ) do
		if( self.searchBar:GetValue() != "" and not string.find( string.lower( v.Button.label ), string.lower( self.searchBar:GetValue() ), 1, true ) ) then
			v.Button:SetTall( 0 )
		else
			v.Button:SetTall( 30 )
		end
	end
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

	if( active.onLoad and not active.loaded ) then
		active.onLoad()
		active.loaded = true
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

derma.DefineControl( "bricks_server_colsheet_left", "", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_colsheet_old.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "ActiveButton", "ActiveButton" )

function PANEL:Init()
	self.Navigation = vgui.Create( "bricks_server_scrollpanel", self )
	self.Navigation:Dock( LEFT )
	self.Navigation:SetWidth( 200 )
	self.Navigation:DockMargin( 0, 0, 0, 0 )
	self.Navigation.Paint = function( self2, w, h )
		draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, false, true, false )
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )

	self.Items = {}
	self.CategoryButtons = {}
end

function PANEL:AddLinebreak()
	local lineBreak = vgui.Create( "DPanel", self.Navigation )
	lineBreak:Dock( TOP )
	lineBreak:DockMargin( 5, 10, 5, 10 )
	lineBreak:DockMargin( 5, 10, 5, 10 )
	lineBreak:SetTall( 5 )
	lineBreak.Paint = function( self2, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
	end
end

function PANEL:AddSheet( label, panel, onLoad, icon, dontShow )
	if ( !IsValid( panel ) ) then return end

	local Sheet = {}
	Sheet.Button = vgui.Create( "DButton", self.Navigation )
	Sheet.Button.Target = panel
	Sheet.Button:Dock( TOP )
	Sheet.Button:SetText( "" )
	Sheet.Button:SetTall( (not dontShow and 65) or 0 )
	local changeAlpha = 0
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( label )
	local iconMat
	BRICKS_SERVER.Func.GetImage( icon or "", function( mat ) iconMat = mat end )
	Sheet.Button.Paint = function( self2, w, h )
		if( self2:IsHovered() or self2.m_bSelected ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		if( self2.m_bSelected ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
			surface.DrawRect( 0, 0, w, h )
		elseif( self2:IsHovered() ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
			surface.DrawRect( 0, 0, 5, h )
		end
		surface.SetAlphaMultiplier( 1 )

		if( iconMat ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
			surface.SetMaterial( iconMat )
			local iconSize = 32
			surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
		end

		draw.SimpleText( label, "BRICKS_SERVER_Font25", h, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )

		if( Sheet.notifications and Sheet.notifications > 0 ) then
			local nX, nY, nW, nH = h+textX+5, (h/2)-(20/2), 20, 20
			draw.RoundedBox( 5, nX, nY, nW, nH, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
			draw.SimpleText( Sheet.notifications, "BRICKS_SERVER_Font20", nX+(nW/2), nY+(nH/2), BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
	end

	Sheet.Button.DoClick = function()
		if( not Sheet.Button.m_bSelected ) then
			changeAlpha = 0
		end

		self:SetActiveButton( Sheet.Button )
	end

	Sheet.Button.label = label

	Sheet.Panel = panel
	Sheet.Panel:SetParent( self.Content )
	Sheet.Panel:SetAlpha( 0 )
	Sheet.Panel:SetVisible( false )

	if( onLoad ) then
		Sheet.Button.loaded = false
		Sheet.Button.onLoad = onLoad
	end

	table.insert( self.Items, Sheet )

	if ( !IsValid( self.ActiveButton ) ) then
		self:SetActiveButton( Sheet.Button )
	end
	
	return Sheet
end

function PANEL:AddCategory( label, icon )
	local categoryButton = vgui.Create( "DButton", self.Navigation )
	categoryButton:Dock( TOP )
	categoryButton:SetText( "" )
	local tall = 65
	categoryButton:SetTall( tall )
	categoryButton:DockPadding( 0, tall, 0, 0 )
	local changeAlpha = 0
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( label )
	local iconMat
	BRICKS_SERVER.Func.GetImage( icon or "", function( mat ) iconMat = mat end )
	categoryButton.Paint = function( self2, w, h )
		if( self2:IsHovered() or self2.m_bSelected ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		if( self2.m_bSelected ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
			surface.DrawRect( 0, 0, w, tall )
		elseif( self2:IsHovered() ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
			surface.DrawRect( 0, 0, 5, tall )
		end
		surface.SetAlphaMultiplier( 1 )

		if( iconMat ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
			surface.SetMaterial( iconMat )
			local iconSize = 32
			surface.DrawTexturedRect( (tall-iconSize)/2, (tall/2)-(iconSize/2), iconSize, iconSize )
		end

		draw.SimpleText( label, "BRICKS_SERVER_Font25", tall, tall/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
	end
	categoryButton.DoClick = function()
		if( not categoryButton.m_bSelected ) then
			changeAlpha = 0
		end

		for k, v in pairs( self.Items ) do
			if( v.parentCategory and v.parentCategory == categoryButton ) then
				self:SetActiveButton( v.Button )
				break
			end
		end
	end
	categoryButton.fullHeight = tall

	table.insert( self.CategoryButtons, categoryButton )
	
	return categoryButton
end

function PANEL:AddSubSheet( parentCategory, label, panel, onLoad )

	if( not IsValid( parentCategory ) or not IsValid( panel ) ) then return end

	local Sheet = {}
	Sheet.Button = vgui.Create( "DButton", parentCategory )
	Sheet.Button.Target = panel
	Sheet.Button:Dock( TOP )
	Sheet.Button:SetText( "" )
	Sheet.Button:SetTall( 30 )
	local changeAlpha = 0
	Sheet.Button.Paint = function( self2, w, h )
		if( self2:IsHovered() or self2.m_bSelected ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 50 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 50 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 4 ) )
		surface.DrawRect( 0, 0, w, h )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( label, "BRICKS_SERVER_Font17", 15, h/2, BRICKS_SERVER.Func.GetTheme( 5 ), 0, TEXT_ALIGN_CENTER )
	end

	Sheet.Button.DoClick = function()
		if( not Sheet.Button.m_bSelected ) then
			changeAlpha = 0
		end

		self:SetActiveButton( Sheet.Button )
	end

	Sheet.Button.label = label

	Sheet.Panel = panel
	Sheet.Panel:SetParent( self.Content )
	Sheet.Panel:SetAlpha( 0 )
	Sheet.Panel:SetVisible( false )

	if( onLoad ) then
		Sheet.Button.loaded = false
		Sheet.Button.onLoad = onLoad
	end

	Sheet.parentCategory = parentCategory
	Sheet.Button.parentCategory = parentCategory
	parentCategory.fullHeight = parentCategory.fullHeight+Sheet.Button:GetTall()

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

	if( self.OnSheetChange ) then
		self.OnSheetChange( active )
	end

	for k, v in pairs( self.CategoryButtons ) do
		if( v.m_bSelected and (not active.parentCategory or active.parentCategory != v) ) then
			v.m_bSelected = false
			v:SizeTo( self.Navigation:GetWide(), 65, 0.2 )
			break
		elseif( not v.m_bSelected and active.parentCategory and active.parentCategory == v ) then
			v.m_bSelected = true
			v:SizeTo( self.Navigation:GetWide(), v.fullHeight, 0.2 )
			break
		end
	end
	
	if ( self.ActiveButton && self.ActiveButton.Target ) then
		local targetPanel = self.ActiveButton.Target
		targetPanel:SetVisible( false )
		targetPanel:SetAlpha( 0 )
		self.ActiveButton:SetSelected( false )
		self.ActiveButton:SetToggle( false )
	end

	self.ActiveButton = active
	active.Target:SetVisible( true )
	active.Target:AlphaTo( 255, 0.2, 0, function() end )
	active:SetSelected( true )
	active:SetToggle( true )

	if( active.onLoad and not active.loaded ) then
		active.onLoad()
		active.loaded = true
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

derma.DefineControl( "bricks_server_colsheet_old", "", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_colsheet_top.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "ActiveButton", "ActiveButton" )

function PANEL:Init()
	self.navigationBack = vgui.Create( "DPanel", self )
	self.navigationBack:Dock( TOP )
	self.navigationBack:SetTall( 50 )
	self.navigationBack:DockMargin( 0, 0, 0, 5 )
	local NavWidth = (ScrW()*0.6)-BRICKS_SERVER.DEVCONFIG.MainNavWidth-20
	self.navigationBack.Paint = function( self2, w, h )
		if( self.rounded ) then
			draw.RoundedBox( 5, 0, 0, w, h, (self.navColor or BRICKS_SERVER.Func.GetTheme( 3 )) )
		else
			surface.SetDrawColor( self.navColor or BRICKS_SERVER.Func.GetTheme( 3 ) )
			surface.DrawRect( 0, 0, w, h )
		end
	end

	local moveDist = 100
	
	self.Navigation = vgui.Create( "DPanel", self.navigationBack )
	self.Navigation:SetPos( 0, 0 )
	self.Navigation:SetSize( 0, self.navigationBack:GetTall() )
	self.Navigation.Paint = function( self2, w, h ) end

	function self.Navigation.UpdateWide()
		self.Navigation:SetWide( math.Clamp( self.buttonsWide, 0, NavWidth-25+(self.Navigation.leftMargin or 0) ) )
		if( self.buttonsWide > NavWidth+10 ) then
			if( not IsValid( self.Navigation.rightButton ) ) then
				self.Navigation.rightButton = vgui.Create( "DButton", self.navigationBack )
				self.Navigation.rightButton:SetSize( 25, self.navigationBack:GetTall() )
				self.Navigation.rightButton:SetPos( NavWidth-self.Navigation.rightButton:GetWide(), 0 )
				self.Navigation.rightButton:SetText( "" )
				local changeAlpha = 0
				self.Navigation.rightButton.Paint = function( self2, w, h )
					draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), false, true, false, true )

					if( self2:IsHovered() or self2.m_bSelected ) then
						changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
					else
						changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
					end
			
					surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ), false, true, false, true )
					surface.SetAlphaMultiplier( 1 )
			
					draw.SimpleText( ">", "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
				self.Navigation.rightButton.DoClick = function()
					if( (NavWidth-50)+(self.Navigation.leftMargin or 0) >= self.buttonsWide ) then return end
					self.Navigation.leftMargin = math.Clamp( (self.Navigation.leftMargin or 0)+moveDist, 0, self.buttonsWide-(NavWidth-25) )
					self.Navigation:SetPos( -self.Navigation.leftMargin, 0 )
					self.Navigation.UpdateWide()
				end
			end

			if( (self.Navigation.leftMargin or 0) > 0 and not IsValid( self.Navigation.leftButton ) ) then
				self.Navigation.leftButton = vgui.Create( "DButton", self.navigationBack )
				self.Navigation.leftButton:SetSize( 25, self.navigationBack:GetTall() )
				self.Navigation.leftButton:SetPos( 0, 0 )
				self.Navigation.leftButton:SetText( "" )
				local changeAlpha = 0
				self.Navigation.leftButton.Paint = function( self2, w, h )
					draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ), true, false, true, false )

					if( self2:IsHovered() or self2.m_bSelected ) then
						changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
					else
						changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
					end
			
					surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ), true, false, true, false )
					surface.SetAlphaMultiplier( 1 )
			
					draw.SimpleText( "<", "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
				self.Navigation.leftButton.DoClick = function()
					self.Navigation.leftMargin = math.Clamp( (self.Navigation.leftMargin or 0)-moveDist, 0, self.buttonsWide-(NavWidth-25) )
					self.Navigation:SetPos( -self.Navigation.leftMargin, 0 )
					self.Navigation.UpdateWide()
				end
			elseif( (self.Navigation.leftMargin or 0) <= 0 and IsValid( self.Navigation.leftButton ) ) then
				self.Navigation.leftButton:Remove()
			end
		end
	end

	self.Content = vgui.Create( "Panel", self )
	self.Content:Dock( FILL )

	self.Items = {}
end

function PANEL:UseButtonOnlyStyle()
	self.ButtonOnly = true
end

function PANEL:AddSheet( label, panel, makeActive, onLoad )

	if ( !IsValid( panel ) ) then return end

	local Sheet = {}
	Sheet.Button = vgui.Create( "DButton", self.Navigation )
	Sheet.Button.Target = panel
	Sheet.Button:Dock( LEFT )
	Sheet.Button:DockMargin( 0, 0, 0, 0 )
	Sheet.Button:SetText( "" )
	Sheet.Button.label = label
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( label )
	Sheet.Button:SetWide( textX+30 )
	self.buttonsWide = (self.buttonsWide or 0)+(textX+30)
	self.Navigation.UpdateWide()
	local changeAlpha = 0
	local ButX, ButY = false, false
	local first = false
	if( #self.Items <= 0 ) then
		first = true
	end
	Sheet.Button.Paint = function( self2, w, h )
		if( not ButX or not ButY ) then
			ButX, ButY = self2:LocalToScreen( 0, 0 )
		end

		if( self2:IsHovered() or self2.m_bSelected ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		if( not first or not self.rounded ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
			surface.DrawRect( 0, h-2, w, 2 )
		else
			BRICKS_SERVER.Func.DrawPartialRoundedBoxEx( 5, 0, h-2, w, 2, BRICKS_SERVER.Func.GetTheme( 5 ), w, 10, 0, h-10, false, false, true, false )
		end
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( label, "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	Sheet.Button.DoClick = function()
		self:SetActiveButton( Sheet.Button )
	end

	if( onLoad ) then
		Sheet.Button.onLoad = onLoad() 
	end

	Sheet.Button.label = label

	Sheet.Panel = panel
	Sheet.Panel:SetParent( self.Content )
	Sheet.Panel:SetVisible( false )

	if ( self.ButtonOnly ) then
		Sheet.Button:SizeToContents()
	end

	table.insert( self.Items, Sheet )

	if ( !IsValid( self.ActiveButton ) ) then
		self:SetActiveButton( Sheet.Button, true )
	elseif( makeActive ) then
		self:SetActiveButton( Sheet.Button )
	end
	
	return Sheet
end

function PANEL:AddButton( label, func )
	local sheetButton = vgui.Create( "DButton", self.Navigation )
	sheetButton:Dock( LEFT )
	sheetButton:DockMargin( 0, 0, 0, 0 )
	sheetButton:SetText( "" )
	sheetButton.label = label
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( label )
	sheetButton:SetWide( textX+30 )
	self.buttonsWide = (self.buttonsWide or 0)+(textX+30)
	self.Navigation.UpdateWide()
	local changeAlpha = 0
	local ButX, ButY = false, false
	local first = false
	if( #self.Items <= 0 ) then
		first = true
	end
	sheetButton.Paint = function( self2, w, h )
		if( not ButX or not ButY ) then
			ButX, ButY = self2:LocalToScreen( 0, 0 )
		end

		if( self2:IsHovered() or self2.m_bSelected ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end

		surface.SetAlphaMultiplier( changeAlpha/255 )
		if( not first or not self.rounded ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
			surface.DrawRect( 0, h-2, w, 2 )
		else
			draw.RoundedBoxEx( 5, 0, h-20, w, 20, BRICKS_SERVER.Func.GetTheme( 5 ), false, false, true, false )
		end
		surface.SetAlphaMultiplier( 1 )

		if( first ) then
			surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
			surface.DrawRect( 0, h-20, w, 18 )
		end

		draw.SimpleText( label, "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	sheetButton.DoClick = func
	
	return sheetButton
end

function PANEL:Think()
	for k, v in pairs( self.Items ) do
		if( v.Think ) then
			v.Think()
		end
	end
end

function PANEL:SetActiveButton( active, first )

	if ( self.ActiveButton == active ) then return end

	if ( self.ActiveButton && self.ActiveButton.Target ) then
		self.ActiveButton.Target:SetVisible( false )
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

	if( not first and self.pageClickFunc ) then
		self.pageClickFunc( active.label )
	end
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
	self.buttonsWide = 0
	self.Items = {}
	self.Navigation:Clear()
	self.Content:Clear()
end

derma.DefineControl( "bricks_server_colsheet_top", "", PANEL, "Panel" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_combo.lua",[=[

local PANEL = {}

Derma_Install_Convar_Functions( PANEL )

AccessorFunc( PANEL, "m_bDoSort", "SortItems", FORCE_BOOL )

function PANEL:Init()
	self:SetTall( 40 )
	self:Clear()

	self:SetIsMenu( true )
	self:SetSortItems( true )
	self:SetText( "" )
end

function PANEL:SetBackColor( color )
    self.backColor = color
end

function PANEL:SetHighlightColor( color )
    self.highlightColor = color
end

function PANEL:Clear()

	self.Choices = {}
	self.Data = {}
	self.ChoiceIcons = {}
	self.selected = nil

	if ( self.Menu ) then
		self.Menu:Remove()
		self.Menu = nil
	end

end

function PANEL:GetOptionText( id )

	return self.Choices[ id ]

end

function PANEL:GetOptionData( id )

	return self.Data[ id ]

end

function PANEL:GetOptionTextByData( data )

	for id, dat in pairs( self.Data ) do
		if ( dat == data ) then
			return self:GetOptionText( id )
		end
	end

	-- Try interpreting it as a number
	for id, dat in pairs( self.Data ) do
		if ( dat == tonumber( data ) ) then
			return self:GetOptionText( id )
		end
	end

	-- In case we fail
	return data

end

function PANEL:PerformLayout()

end

function PANEL:ChooseOption( value, index )

	if ( self.Menu ) then
		self.Menu:Remove()
		self.Menu = nil
	end

	self.text = value

	-- This should really be the here, but it is too late now and convar changes are handled differently by different child elements
	--self:ConVarChanged( self.Data[ index ] )

	self.selected = index
	self:OnSelect( index, value, self.Data[ index ] )

end

function PANEL:ChooseOptionID( index )

	local value = self:GetOptionText( index )
	self:ChooseOption( value, index )

end

function PANEL:GetSelectedID()

	return self.selected

end

function PANEL:GetSelected()

	if ( !self.selected ) then return end

	return self:GetOptionText( self.selected ), self:GetOptionData( self.selected )

end

function PANEL:OnSelect( index, value, data )

	-- For override

end

function PANEL:AddChoice( value, data, select, icon )

	local i = table.insert( self.Choices, value )

	if ( data ) then
		self.Data[ i ] = data
	end
	
	if ( icon ) then
		self.ChoiceIcons[ i ] = icon
	end

	if ( select ) then

		self:ChooseOption( value, i )

	end

	return i

end

function PANEL:IsMenuOpen()

	return IsValid( self.Menu ) && self.Menu:IsVisible()

end

function PANEL:OpenMenu( pControlOpener )

	if ( pControlOpener && pControlOpener == self.TextEntry ) then
		return
	end

	-- Don't do anything if there aren't any options..
	if ( #self.Choices == 0 ) then return end

	-- If the menu still exists and hasn't been deleted
	-- then just close it and don't open a new one.
	if ( IsValid( self.Menu ) ) then
		self.Menu:Remove()
		self.Menu = nil
	end

	self.Menu = vgui.Create( "bricks_server_dmenu" )

	if ( self:GetSortItems() ) then
		local sorted = {}
		for k, v in pairs( self.Choices ) do
			local val = tostring( v ) --tonumber( v ) || v -- This would make nicer number sorting, but SortedPairsByMemberValue doesn't seem to like number-string mixing
			if ( string.len( val ) > 1 && !tonumber( val ) && val:StartWith( "#" ) ) then val = language.GetPhrase( val:sub( 2 ) ) end
			table.insert( sorted, { id = k, data = v, label = val } )
		end
		for k, v in SortedPairsByMemberValue( sorted, "label" ) do
			local option = self.Menu:AddOption( v.data, function() self:ChooseOption( v.data, v.id ) end )
			if ( self.ChoiceIcons[ v.id ] ) then
				option:SetIcon( self.ChoiceIcons[ v.id ] )
			end
		end
	else
		for k, v in pairs( self.Choices ) do
			local option = self.Menu:AddOption( v, function() self:ChooseOption( v, k ) end )
			if ( self.ChoiceIcons[ k ] ) then
				option:SetIcon( self.ChoiceIcons[ k ] )
			end
		end
	end

	local x, y = self:LocalToScreen( 0, self:GetTall() )

	self.Menu:SetMaxHeight( ScrH()*0.2 )
	self.Menu.dontRoundTop = true
	self.Menu:SetMinimumWidth( self:GetWide() )
	self.Menu:Open( x, y, false, self )

end

function PANEL:CloseMenu()

	if ( IsValid( self.Menu ) ) then
		self.Menu:Remove()
	end

end

-- This really should use a convar change hook
function PANEL:CheckConVarChanges()

	if ( !self.m_strConVar ) then return end

	local strValue = GetConVarString( self.m_strConVar )
	if ( self.m_strConVarValue == strValue ) then return end

	self.m_strConVarValue = strValue

	self:SetValue( self:GetOptionTextByData( self.m_strConVarValue ) )

end

function PANEL:Think()

	self:CheckConVarChanges()

end

function PANEL:SetValue( strValue )

	self.text = strValue

end

function PANEL:DoClick()

	if ( self:IsMenuOpen() ) then
		return self:CloseMenu()
	end

	self:OpenMenu()

end

function PANEL:SetRoundedBoxDimensions( roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH )
	self.roundedBoxX, self.roundedBoxY, self.roundedBoxW, self.roundedBoxH = roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH
end

local alpha = 0
function PANEL:Paint( w, h )
	if( self:IsMenuOpen() or self:IsHovered() ) then
		alpha = math.Clamp( alpha+10, 0, 100 )
	else
		alpha = math.Clamp( alpha-10, 0, 100 )
	end

	local roundBottom = not (self:IsMenuOpen() and (self.optionCount or 1) > 0)

	draw.RoundedBoxEx( (self.cornerRadius or 5), (self.roundedBoxX or 0), (self.roundedBoxY or 0), (self.roundedBoxW or w), (self.roundedBoxH or h), (self.backColor or BRICKS_SERVER.Func.GetTheme( 3 )), true, true, roundBottom, roundBottom )

	surface.SetAlphaMultiplier( alpha/255 )
	draw.RoundedBoxEx( (self.cornerRadius or 5), (self.roundedBoxX or 0), (self.roundedBoxY or 0), (self.roundedBoxW or w), (self.roundedBoxH or h), (self.highlightColor or BRICKS_SERVER.Func.GetTheme( 2 )), true, true, roundBottom, roundBottom )
	surface.SetAlphaMultiplier( 1 )

	draw.SimpleText( (self.text or BRICKS_SERVER.Func.L( "none" )), "BRICKS_SERVER_Font20", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6, 20+(not self:IsMenuOpen() and 235*(alpha/100) or 0) ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

derma.DefineControl( "bricks_server_combo", "", PANEL, "DButton" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_combo_search.lua",[=[

local PANEL = {}

Derma_Install_Convar_Functions( PANEL )

AccessorFunc( PANEL, "m_bDoSort", "SortItems", FORCE_BOOL )

function PANEL:Init()

	self:SetTall( 40 )
	self:Clear()

	self:SetIsMenu( true )
	self:SetSortItems( true )
	self:SetText( "" )

end

function PANEL:Clear()

	self.Choices = {}
	self.Data = {}
	self.ChoiceIcons = {}
	self.selected = nil

	if ( self.Menu ) then
		self.Menu:Remove()
		self.Menu = nil
	end

end

function PANEL:GetOptionText( id )

	return self.Choices[ id ]

end

function PANEL:GetOptionData( id )

	return self.Data[ id ]

end

function PANEL:GetOptionTextByData( data )

	for id, dat in pairs( self.Data ) do
		if ( dat == data ) then
			return self:GetOptionText( id )
		end
	end

	-- Try interpreting it as a number
	for id, dat in pairs( self.Data ) do
		if ( dat == tonumber( data ) ) then
			return self:GetOptionText( id )
		end
	end

	-- In case we fail
	return data

end

function PANEL:PerformLayout()

end

function PANEL:ChooseOption( value, index )

	if ( self.Menu ) then
		self.Menu:Remove()
		self.Menu = nil
	end

	self.text = value

	-- This should really be the here, but it is too late now and convar changes are handled differently by different child elements
	--self:ConVarChanged( self.Data[ index ] )

	self.selected = index
	self:OnSelect( index, value, self.Data[ index ] )

end

function PANEL:ChooseOptionID( index )

	local value = self:GetOptionText( index )
	self:ChooseOption( value, index )

end

function PANEL:GetSelectedID()

	return self.selected

end

function PANEL:GetSelected()

	if ( !self.selected ) then return end

	return self:GetOptionText( self.selected ), self:GetOptionData( self.selected )

end

function PANEL:OnSelect( index, value, data )

	-- For override

end

function PANEL:AddChoice( value, data, select, icon )

	local i = table.insert( self.Choices, value )

	if ( data ) then
		self.Data[ i ] = data
	end
	
	if ( icon ) then
		self.ChoiceIcons[ i ] = icon
	end

	if ( select ) then

		self:ChooseOption( value, i )

	end

	return i

end

function PANEL:IsMenuOpen()

	return IsValid( self.Menu ) && self.Menu:IsVisible()

end

function PANEL:OpenMenu( pControlOpener )

	if ( pControlOpener && pControlOpener == self.TextEntry ) then
		return
	end

	-- Don't do anything if there aren't any options..
	if ( #self.Choices == 0 ) then return end

	-- If the menu still exists and hasn't been deleted
	-- then just close it and don't open a new one.
	if ( IsValid( self.Menu ) ) then
		self.Menu:Remove()
		self.Menu = nil
	end

	self.Menu = vgui.Create( "bricks_server_dmenu" )

	if ( self:GetSortItems() ) then
		local sorted = {}
		for k, v in pairs( self.Choices ) do
			if( IsValid( self.textEntry ) and not string.find( string.lower( v ), string.lower( self.textEntry:GetValue() ), 1, true ) ) then continue end

			local val = tostring( v ) --tonumber( v ) || v -- This would make nicer number sorting, but SortedPairsByMemberValue doesn't seem to like number-string mixing
			if ( string.len( val ) > 1 && !tonumber( val ) && val:StartWith( "#" ) ) then val = language.GetPhrase( val:sub( 2 ) ) end
			table.insert( sorted, { id = k, data = v, label = val } )
		end
		for k, v in SortedPairsByMemberValue( sorted, "label" ) do
			if( IsValid( self.textEntry ) and not string.find( string.lower( v.data ), string.lower( self.textEntry:GetValue() ), 1, true ) ) then continue end

			local option = self.Menu:AddOption( v.data, function() self:ChooseOption( v.data, v.id ) end )
			if ( self.ChoiceIcons[ v.id ] ) then
				option:SetIcon( self.ChoiceIcons[ v.id ] )
			end
		end
	else
		for k, v in pairs( self.Choices ) do
			if( IsValid( self.textEntry ) and not string.find( string.lower( v ), string.lower( self.textEntry:GetValue() ), 1, true ) ) then continue end

			local option = self.Menu:AddOption( v, function() self:ChooseOption( v, k ) end )
			if ( self.ChoiceIcons[ k ] ) then
				option:SetIcon( self.ChoiceIcons[ k ] )
			end
		end
	end

	local x, y = self:LocalToScreen( 0, self:GetTall() )

	self.Menu:SetMaxHeight( ScrH()*0.2 )
	self.Menu.dontRoundTop = true
	self.Menu:SetMinimumWidth( self:GetWide() )
	self.Menu:Open( x, y, false, self )

end

function PANEL:CloseMenu()

	if ( IsValid( self.Menu ) ) then
		self.Menu:Remove()
	end

end

-- This really should use a convar change hook
function PANEL:CheckConVarChanges()

	if ( !self.m_strConVar ) then return end

	local strValue = GetConVarString( self.m_strConVar )
	if ( self.m_strConVarValue == strValue ) then return end

	self.m_strConVarValue = strValue

	self:SetValue( self:GetOptionTextByData( self.m_strConVarValue ) )

end

function PANEL:Think()

	self:CheckConVarChanges()

	if( not self:IsMenuOpen() and IsValid( self.textEntry ) ) then
		self.textEntry:Remove()
	elseif( self:IsMenuOpen() ) then
		self:CreateTextEntry()
	end
end

function PANEL:CreateTextEntry()
	if( IsValid( self.textEntry ) ) then return end

	self.textEntry = vgui.Create( "bricks_server_search", self )
	self.textEntry:Dock( FILL )
	self.textEntry:RequestFocus()
	self.textEntry.OnChange = function()
		self:OpenMenu()
	end
	self.textEntry.OnMousePressed = function()
		self.textEntry:OnGetFocus()
		self:OpenMenu()
	end
end

function PANEL:SetValue( strValue )

	self.text = strValue

end

function PANEL:DoClick()

	if ( self:IsMenuOpen() ) then
		return self:CloseMenu()
	end

	self:OpenMenu()

end

function PANEL:SetRoundedBoxDimensions( roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH )
	self.roundedBoxX, self.roundedBoxY, self.roundedBoxW, self.roundedBoxH = roundedBoxX, roundedBoxY, roundedBoxW, roundedBoxH
end

local alpha = 0
function PANEL:Paint( w, h )
	if( self:IsMenuOpen() or self:IsHovered() ) then
		alpha = math.Clamp( alpha+10, 0, 100 )
	else
		alpha = math.Clamp( alpha-10, 0, 100 )
	end

	local roundBottom = not (self:IsMenuOpen() and (self.optionCount or 1) > 0)

	draw.RoundedBoxEx( (self.cornerRadius or 5), (self.roundedBoxX or 0), (self.roundedBoxY or 0), (self.roundedBoxW or w), (self.roundedBoxH or h), (self.backColor or BRICKS_SERVER.Func.GetTheme( 3 )), true, true, roundBottom, roundBottom )

	surface.SetAlphaMultiplier( alpha/255 )
	draw.RoundedBoxEx( (self.cornerRadius or 5), (self.roundedBoxX or 0), (self.roundedBoxY or 0), (self.roundedBoxW or w), (self.roundedBoxH or h), (self.highlightColor or BRICKS_SERVER.Func.GetTheme( 2 )), true, true, roundBottom, roundBottom )
	surface.SetAlphaMultiplier( 1 )

	draw.SimpleText( (self.text or BRICKS_SERVER.Func.L( "none" )), "BRICKS_SERVER_Font20", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6, 20+(not self:IsMenuOpen() and 235*(alpha/100) or 0) ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

derma.DefineControl( "bricks_server_combo_search", "", PANEL, "DButton" )
]=])
A("addons/lib_bricks_framework/lua/","bricks_server/vgui/bricks_server_config.lua",[=[
local PANEL = {}

function PANEL:Init()
    hook.Add( "BRS.Hooks.ConfigReceived", self, function()
        if( IsValid( self ) and self.loadedPreviously ) then
            self:FillPanel()
        else
            hook.Remove( "BRS.Hooks.ConfigReceived", self )
        end
    end )
end

function PANEL:FillPanel()
    self.loadedPreviously = true
    self:Clear()

    self.colSheet = vgui.Create( "bricks_server_colsheet_left", self )
    self.colSheet:Dock( FILL )
    self.colSheet.OnNavCollapse = function( name, collapsed )
        BRICKS_SERVER.Func.SetClientCookie( name, "bool", collapsed )
    end
    self.colSheet.OnSheetChange = function( name )
        BRICKS_SERVER.Func.SetClientCookie( "configpage", "string", name )
    end

    self.colSheet:CreateSearchBar()

    BS_ConfigCopyTable = table.Copy( BRICKS_SERVER.CONFIG )
    BS_ConfigsChanged = {}

    local sortedConfig = table.Copy( BRICKS_SERVER.ConfigPages )

    table.SortByMember( sortedConfig, 1, true )

    for k, v in pairs( sortedConfig ) do
        if( v[4] and not v[4]() ) then continue end

        local addonTable = BRICKS_SERVER.DLCMODULES[v[3] or ""] or {}

        local adminConfigPage = vgui.Create( v[2], self.colSheet )
        if( not IsValid( adminConfigPage ) ) then continue end
        adminConfigPage:Dock( FILL )
        adminConfigPage:DockMargin( (adminConfigPage.margin or 10), (adminConfigPage.margin or 10), (adminConfigPage.margin or 10), (adminConfigPage.margin or 10) )
        if( adminConfigPage.FillPanel ) then
            self.colSheet:AddSheet( v[1], adminConfigPage, false, function() 
                adminConfigPage:FillPanel()
            end, addonTable.Name, addonTable.Color )

            -- le panneau sert d'identifiant : le hook part avec lui (avant : garde jusqu'a la deconnexion)
            hook.Add( "BRS.Hooks.RefreshConfig", adminConfigPage, function()
                if( IsValid( adminConfigPage ) and adminConfigPage.RefreshPanel ) then
                    adminConfigPage.RefreshPanel()
                end
            end )
        else
            self.colSheet:AddSheet( v[1], adminConfigPage, false, false, addonTable.Name, addonTable.Color )
        end
    end

    self.colSheet:FinishAddingSheets()

    for k, v in pairs( self.colSheet.Categories ) do
        if( BRICKS_SERVER.Func.GetClientCookie( v:GetLabel(), "bool" ) ) then
            v:SetExpanded( false )
        end
    end

    self.colSheet:SetActiveSheet( BRICKS_SERVER.Func.GetClientCookie( "configpage", "string" ) )
end

function PANEL:Paint( w, h )
    
end

vgui.Register( "bricks_server_config", PANEL, "bricks_server_colsheet_left" )]=])

