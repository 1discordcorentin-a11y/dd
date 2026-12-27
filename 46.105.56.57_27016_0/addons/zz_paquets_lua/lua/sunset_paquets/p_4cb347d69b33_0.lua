-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_4cb347d69b33.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/lib_bricks_framework/lua/","bricks_server/core/client/cl_popups.lua",[=[
function BRICKS_SERVER.Func.Message( text, title, button, buttonFunc )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2, w, h ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )

		surface.SetDrawColor( 0, 0, 0, 100 )
		surface.DrawRect( 0, 0, w, h )
	end

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( text )

	local backPanel = vgui.Create( "bricks_server_dframepanel", frameBack )
	backPanel:SetHeader( title )
	backPanel:SetWide( math.max( ScrW()*0.15, textX+30 ) )
	backPanel.onCloseFunc = function()
		frameBack:Remove()
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( text, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local bottomButton = vgui.Create( "DButton", backPanel )
	bottomButton:SetText( "" )
	bottomButton:Dock( BOTTOM )
	bottomButton:DockMargin( 10, 10, 10, 10 )
	bottomButton:SetTall( 40 )
	local changeAlpha = 0
	bottomButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( button, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	bottomButton.DoClick = function()
		if( buttonFunc ) then
			buttonFunc()
		end
		
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	backPanel:SetTall( bottomButton:GetTall()+(4*10)+textArea:GetTall()+backPanel.headerHeight )
	backPanel:Center()
end

function BRICKS_SERVER.Func.Query( text, title, confirmText, cancelText, confirmFunc, cancelFunc )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2, w, h ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )

		surface.SetDrawColor( 0, 0, 0, 100 )
		surface.DrawRect( 0, 0, w, h )
	end

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( text )

	local backPanel = vgui.Create( "bricks_server_dframepanel", frameBack )
	backPanel:SetHeader( title )
	backPanel:SetWide( math.max( ScrW()*0.15, textX+30 ) )
	backPanel.onCloseFunc = function()
		frameBack:Remove()
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( text, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local buttonBack = vgui.Create( "DPanel", backPanel )
	buttonBack:Dock( BOTTOM )
	buttonBack:DockMargin( 10, 10, 10, 10 )
	buttonBack:SetTall( 40 )
	buttonBack.Paint = function() end

	local confirmButton = vgui.Create( "DButton", buttonBack )
	confirmButton:SetText( "" )
	confirmButton:Dock( LEFT )
	confirmButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	confirmButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( confirmText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	confirmButton.DoClick = function()
		if( confirmFunc ) then
			confirmFunc()
		end
		
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	local cancelButton = vgui.Create( "DButton", buttonBack )
	cancelButton:SetText( "" )
	cancelButton:Dock( RIGHT )
	cancelButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	cancelButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( cancelText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	cancelButton.DoClick = function()
		if( cancelFunc ) then
			cancelFunc()
		end

		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	backPanel:SetTall( buttonBack:GetTall()+(4*10)+textArea:GetTall()+backPanel.headerHeight )
	backPanel:Center()
end

function BRICKS_SERVER.Func.StringRequest( title, subtitle, default, func_confirm, func_cancel, confirmText, cancelText, numberOnly )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2, w, h ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )

		surface.SetDrawColor( 0, 0, 0, 100 )
		surface.DrawRect( 0, 0, w, h )
	end

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( subtitle )

	local backPanel = vgui.Create( "bricks_server_dframepanel", frameBack )
	backPanel:SetHeader( title )
	backPanel:SetWide( math.max( ScrW()*0.15, textX+30 ) )
	backPanel.onCloseFunc = function()
		frameBack:Remove()
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( subtitle, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local textEntryBack = vgui.Create( "DPanel", backPanel )
	textEntryBack:Dock( TOP )
	textEntryBack:DockMargin( 10, 10, 10, 0 )
	textEntryBack:SetTall( 40 )
    local Alpha = 0
    local textEntry
    local color1 = BRICKS_SERVER.Func.GetTheme( 1 )
    textEntryBack.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

        if( textEntry:IsEditing() ) then
            Alpha = math.Clamp( Alpha+5, 0, 100 )
        else
            Alpha = math.Clamp( Alpha-5, 0, 100 )
        end
        
        draw.RoundedBox( 5, 0, 0, w, h, Color( color1.r, color1.g, color1.b, Alpha ) )
    end

	if( numberOnly ) then
		textEntry = vgui.Create( "bricks_server_numberwang", textEntryBack )
		textEntry:Dock( FILL )
		textEntry:SetMinMax( 0, 9999999999999 )
	else
		textEntry = vgui.Create( "bricks_server_textentry", textEntryBack )
		textEntry:Dock( FILL )
	end
	textEntry:SetValue( default or "" )

	local buttonPanel = vgui.Create( "DPanel", backPanel )
	buttonPanel:Dock( BOTTOM )
	buttonPanel:DockMargin( 10, 10, 10, 10 )
	buttonPanel:SetTall( 40 )
	buttonPanel.Paint = function( self2, w, h ) end

	local leftButton = vgui.Create( "DButton", buttonPanel )
	leftButton:Dock( LEFT )
	leftButton:SetText( "" )
	leftButton:DockMargin( 0, 0, 0, 0 )
	leftButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	leftButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( confirmText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	leftButton.DoClick = function()
		func_confirm( textEntry:GetValue() )
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	local rightButton = vgui.Create( "DButton", buttonPanel )
	rightButton:Dock( RIGHT )
	rightButton:SetText( "" )
	rightButton:DockMargin( 0, 0, 0, 0 )
	rightButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	rightButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( cancelText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	rightButton.DoClick = function()
		func_cancel( textEntry:GetValue() )
		frameBack:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( frameBack ) ) then
				frameBack:Remove()
			end
		end )
	end

	backPanel:SetTall( buttonPanel:GetTall()+(4*10)+textArea:GetTall()+textEntryBack:GetTall()+backPanel.headerHeight )
	backPanel:Center()
end

function BRICKS_SERVER.Func.ComboRequest( title, subtitle, default, options, func_confirm, func_cancel, confirmText, cancelText, searchSelect )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2, w, h ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )

		surface.SetDrawColor( 0, 0, 0, 100 )
		surface.DrawRect( 0, 0, w, h )
	end

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( subtitle )

	local backPanel = vgui.Create( "bricks_server_dframepanel", frameBack )
	backPanel:SetHeader( title )
	backPanel:SetWide( math.max( ScrW()*0.15, textX+30 ) )
	backPanel.onCloseFunc = function()
		frameBack:Remove()
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( subtitle, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local comboEntry
	if( not searchSelect ) then
		comboEntry = vgui.Create( "bricks_server_combo", backPanel )
	else
		comboEntry = vgui.Create( "bricks_server_combo_search", backPanel )
	end

	if( not IsValid( comboEntry ) ) then return end

	comboEntry:Dock( TOP )
	comboEntry:DockMargin( 10, 10, 10, 0 )
	comboEntry:SetTall( 40 )
	comboEntry:SetValue( BRICKS_SERVER.Func.L( "selectOption" ) )
	for k, v in pairs( options ) do
		if( default != k and default != v ) then
			comboEntry:AddChoice( v, k, false )
		else
			comboEntry:AddChoice( v, k, true )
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
	leftButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	leftButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( confirmText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	leftButton.DoClick = function()
		local value, data = comboEntry:GetSelected()
		if( value and data ) then
			func_confirm( value, data )
			frameBack:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( frameBack ) ) then
					frameBack:Remove()
				end
			end )
		else
			notification.AddLegacy( BRICKS_SERVER.Func.L( "selectValue" ), 1, 3 )
		end
	end

	local rightButton = vgui.Create( "DButton", buttonPanel )
	rightButton:Dock( RIGHT )
	rightButton:SetText( "" )
	rightButton:DockMargin( 0, 0, 0, 0 )
	rightButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	rightButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( cancelText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	rightButton.DoClick = function()
		local value, data = comboEntry:GetSelected()
		if( value and data ) then
			func_cancel( value, data )
			frameBack:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( frameBack ) ) then
					frameBack:Remove()
				end
			end )
		else
			func_cancel( false, false )
			frameBack:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( frameBack ) ) then
					frameBack:Remove()
				end
			end )
		end
	end

	backPanel:SetTall( buttonPanel:GetTall()+(4*10)+textArea:GetTall()+comboEntry:GetTall()+backPanel.headerHeight )
	backPanel:Center()
end

function BRICKS_SERVER.Func.ColorRequest( title, subtitle, default, func_confirm, func_cancel, confirmText, cancelText )
	local frameBack = vgui.Create( "DFrame" )
	frameBack:SetSize( ScrW(), ScrH() )
	frameBack:Center()
	frameBack:SetTitle( "" )
	frameBack:ShowCloseButton( false )
	frameBack:SetDraggable( false )
	frameBack:MakePopup()
	frameBack:SetAlpha( 0 )
	frameBack:AlphaTo( 255, 0.1, 0 )
	frameBack.Paint = function( self2, w, h ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )

		surface.SetDrawColor( 0, 0, 0, 100 )
		surface.DrawRect( 0, 0, w, h )
	end

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( subtitle )

	local backPanel = vgui.Create( "bricks_server_dframepanel", frameBack )
	backPanel:SetHeader( title )
	backPanel:SetWide( math.max( ScrW()*0.17, textX+30 ) )
	backPanel.onCloseFunc = function()
		frameBack:Remove()
	end

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( subtitle, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local colorEntry = vgui.Create( "DColorMixer", backPanel )
	colorEntry:Dock( TOP )
	colorEntry:DockMargin( 10, 10, 10, 0 )
	colorEntry:SetTall( 150 )
	colorEntry:SetPalette( false )
	colorEntry:SetAlphaBar( false) 
	colorEntry:SetWangs( true )
	colorEntry:SetColor( default or Color( 255, 255, 255 ) )
	local displayColor = colorEntry:GetColor()
	colorEntry.ValueChanged = function()
		displayColor = colorEntry:GetColor()
	end

	local displayColorPanel = vgui.Create( "DPanel", backPanel )
	displayColorPanel:Dock( TOP )
	displayColorPanel:DockMargin( 10, 10, 10, 10 )
	displayColorPanel:SetTall( 20 )
	displayColorPanel.Paint = function( self2, w, h ) 
		draw.RoundedBox( 5, 0, 0, w, h, displayColor )
	end

	local buttonPanel = vgui.Create( "DPanel", backPanel )
	buttonPanel:Dock( BOTTOM )
	buttonPanel:DockMargin( 10, 0, 10, 10 )
	buttonPanel:SetTall( 40 )
	buttonPanel.Paint = function( self2, w, h ) end

	local leftButton = vgui.Create( "DButton", buttonPanel )
	leftButton:Dock( LEFT )
	leftButton:SetText( "" )
	leftButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( confirmText )
	textX = textX+20
	leftButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	leftButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( confirmText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	leftButton.DoClick = function()
		local value = colorEntry:GetColor()
		if( value ) then
			func_confirm( value )
			frameBack:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( frameBack ) ) then
					frameBack:Remove()
				end
			end )
		else
			notification.AddLegacy( BRICKS_SERVER.Func.L( "selectColor" ), 1, 3 )
		end
	end

	local rightButton = vgui.Create( "DButton", buttonPanel )
	rightButton:Dock( RIGHT )
	rightButton:SetText( "" )
	rightButton:DockMargin( 0, 0, 0, 0 )
	surface.SetFont( "BRICKS_SERVER_Font25" )
	local textX, textY = surface.GetTextSize( cancelText )
	textX = textX+20
	rightButton:SetWide( math.max( (ScrW()/2560)*150, textX ) )
	local changeAlpha = 0
	rightButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( cancelText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	rightButton.DoClick = function()
		local value = colorEntry:GetColor()
		if( value ) then
			func_cancel( value )
			frameBack:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( frameBack ) ) then
					frameBack:Remove()
				end
			end )
		else
			func_cancel( false )
			frameBack:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( frameBack ) ) then
					frameBack:Remove()
				end
			end )
		end
	end

	backPanel:SetTall( buttonPanel:GetTall()+(4*10)+textArea:GetTall()+colorEntry:GetTall()+displayColorPanel:GetTall()+10+backPanel.headerHeight )
	backPanel:Center()
end

function BRICKS_SERVER.Func.PassiveQuery( text, title, time, confirmFunc, cancelFunc )
	local backPanel = vgui.Create( "bricks_server_dframepanel" )
	backPanel:DisableClose()
	backPanel:SetHeader( title )
	backPanel:SetWide( ScrW()*0.1 )

	local textArea = vgui.Create( "DPanel", backPanel )
	textArea:Dock( TOP )
	textArea:DockMargin( 10, 10, 10, 0 )
	textArea:SetTall( 30 )
	textArea.Paint = function( self2, w, h ) 
		draw.SimpleText( text, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local buttonBack = vgui.Create( "DPanel", backPanel )
	buttonBack:Dock( BOTTOM )
	buttonBack:DockMargin( 10, 10, 10, 10 )
	buttonBack:SetTall( 40 )
	buttonBack.Paint = function() end

	local confirmButton = vgui.Create( "DButton", buttonBack )
	confirmButton:SetText( "" )
	confirmButton:Dock( LEFT )
	confirmButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	local tickMat = Material( "materials/bricks_server/tick_nofill.png" )
	confirmButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
		surface.SetMaterial( tickMat )
		local size = 24
		surface.DrawTexturedRect( (w/2)-(size/2), (h/2)-(size/2), size, size )
	end
	confirmButton.DoClick = function()
		if( confirmFunc ) then
			confirmFunc()
		end
		
		backPanel:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( backPanel ) ) then
				backPanel:Remove()
			end
		end )
	end

	local cancelButton = vgui.Create( "DButton", buttonBack )
	cancelButton:SetText( "" )
	cancelButton:Dock( RIGHT )
	cancelButton:SetWide( (backPanel:GetWide()-30)/2 )
	local changeAlpha = 0
	local denyMat = Material( "materials/bricks_server/close.png" )
	cancelButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
		surface.SetMaterial( denyMat )
		local size = 24
		surface.DrawTexturedRect( (w/2)-(size/2), (h/2)-(size/2), size, size )
	end
	cancelButton.DoClick = function()
		if( cancelFunc ) then
			cancelFunc()
		end

		backPanel:AlphaTo( 0, 0.1, 0, function()
			if( IsValid( backPanel ) ) then
				backPanel:Remove()
			end
		end )
	end

	backPanel:SetTall( buttonBack:GetTall()+(4*10)+textArea:GetTall()+backPanel.headerHeight )
	backPanel:SetPos( 20, 20 )

	timer.Simple( (time or 5), function()
		if( IsValid( backPanel ) ) then
			if( cancelFunc ) then
				cancelFunc()
			end
			
			backPanel:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( backPanel ) ) then
					backPanel:Remove()
				end
			end )
		end
	end )
end

function BRICKS_SERVER.Func.CreatePopoutQuery( text, parent, panelWide, panelTall, confirmText, cancelText, confirmFunc, cancelFunc, disableBackgroundButton )
	if( IsValid( parent.brs_popout ) ) then
		parent.brs_popout:Remove()
	end

	local popoutClose = vgui.Create( "DButton", parent )
	popoutClose:SetSize( panelWide, panelTall )
	popoutClose:SetAlpha( 0 )
	popoutClose:AlphaTo( 255, 0.2 )
	popoutClose:SetText( "" )
	popoutClose:SetCursor( "arrow" )
	popoutClose.Paint = function( self2, w, h )
		surface.SetDrawColor( 0, 0, 0, 150 )
		surface.DrawRect( 0, 0, w, h )
		BRICKS_SERVER.Func.DrawBlur( self2, 2, 2 )
	end

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( text )

	local popoutWide, popoutTall = math.max( ScrW()*0.15, textX+40 ), 40+(4*10)+30+20

	parent.brs_popout = vgui.Create( "DPanel", parent )
	parent.brs_popout:SetSize( 0, 0 )
	parent.brs_popout:SizeTo( popoutWide, popoutTall, 0.2 )
	parent.brs_popout.Paint = function( self2, w, h )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		draw.SimpleText( text, "BRICKS_SERVER_Font20", w/2, h/3, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	parent.brs_popout.OnSizeChanged = function( self2 )
		self2:SetPos( (panelWide/2)-(self2:GetWide()/2), (panelTall/2)-(self2:GetTall()/2) )
	end
	parent.brs_popout.ClosePopout = function()
		if( IsValid( parent.brs_popout ) ) then
			parent.brs_popout:SizeTo( 0, 0, 0.2, 0, -1, function()
				if( IsValid( parent.brs_popout ) ) then
					parent.brs_popout:Remove()
				end
			end )
		end

		popoutClose:AlphaTo( 0, 0.2, 0, function()
			if( IsValid( popoutClose ) ) then
				popoutClose:Remove()
			end
		end )
	end

	popoutClose.DoClick = function()
		if( disableBackgroundButton ) then return end
		
		if( cancelFunc ) then
			cancelFunc()
		end

		parent.brs_popout.ClosePopout()
	end

	local buttonBack = vgui.Create( "DPanel", parent.brs_popout )
	buttonBack:Dock( BOTTOM )
	buttonBack:DockMargin( 10, 10, 10, 10 )
	buttonBack:SetTall( 40 )
	buttonBack.Paint = function() end

	local confirmButton = vgui.Create( "DButton", buttonBack )
	confirmButton:SetText( "" )
	confirmButton:Dock( LEFT )
	confirmButton:SetWide( (popoutWide-30)/2 )
	local changeAlpha = 0
	confirmButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( confirmText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	confirmButton.DoClick = function()
		if( confirmFunc ) then
			confirmFunc()
		end
		
		parent.brs_popout.ClosePopout()
	end

	local cancelButton = vgui.Create( "DButton", buttonBack )
	cancelButton:SetText( "" )
	cancelButton:Dock( RIGHT )
	cancelButton:SetWide( (popoutWide-30)/2 )
	local changeAlpha = 0
	cancelButton.Paint = function( self2, w, h )
		if( self2:IsHovered() ) then
			changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
		else
			changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
		end
		
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

		surface.SetAlphaMultiplier( changeAlpha/255 )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
		surface.SetAlphaMultiplier( 1 )

		draw.SimpleText( cancelText, "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	cancelButton.DoClick = function()
		if( cancelFunc ) then
			cancelFunc()
		end

		parent.brs_popout.ClosePopout()
	end
end

function BRICKS_SERVER.Func.CreateTopNotification( text, time, accentColor )
	if( IsValid( BRS_TOPNOTIFICATION ) ) then
		BRS_TOPNOTIFICATION:Remove()
	end

	if( timer.Exists( "brs_topnotification_remove" ) ) then
		timer.Remove( "brs_topnotification_remove" )
	end

	surface.PlaySound( "ui/buttonclick.wav" )

	surface.SetFont( "BRICKS_SERVER_Font20" )
	local textX, textY = surface.GetTextSize( text )

	local popoutWide, popoutTall = math.max( ScrW()*0.15, textX+40 ), 40

	BRS_TOPNOTIFICATION = vgui.Create( "DPanel" )
	BRS_TOPNOTIFICATION:SetSize( 0, popoutTall )
	BRS_TOPNOTIFICATION:SizeTo( popoutWide, popoutTall, 0.2 )
	BRS_TOPNOTIFICATION.Paint = function( self2, w, h )
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

		BRICKS_SERVER.Func.DrawPartialRoundedBox( 5, 0, 0, 5, h, (accentColor or BRICKS_SERVER.Func.GetTheme( 5 )), 10, h )
		BRICKS_SERVER.Func.DrawPartialRoundedBox( 5, w-5, 0, 5, h, (accentColor or BRICKS_SERVER.Func.GetTheme( 5 )), 10, h, w-10 )

		draw.SimpleText( text, "BRICKS_SERVER_Font20", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	BRS_TOPNOTIFICATION.OnSizeChanged = function( self2 )
		self2:SetPos( (ScrW()/2)-(self2:GetWide()/2), 100 )
	end
	BRS_TOPNOTIFICATION.ClosePopout = function()
		if( IsValid( BRS_TOPNOTIFICATION ) ) then
			BRS_TOPNOTIFICATION:SizeTo( 0, popoutTall, 0.2, 0, -1, function()
				if( IsValid( BRS_TOPNOTIFICATION ) ) then
					BRS_TOPNOTIFICATION:Remove()
				end
			end )
		end
	end

	timer.Create( "brs_topnotification_remove", (time or 3), 1, function()
		if( IsValid( BRS_TOPNOTIFICATION ) ) then
			BRS_TOPNOTIFICATION.ClosePopout()
		end
	end )
end

function BRICKS_SERVER.Func.CreatePopoutPanel( parent, panelWide, panelTall, popoutWide, popoutTall )
	if( IsValid( parent.brs_popout ) ) then
		parent.brs_popout:Remove()
	end

	local popoutClose = vgui.Create( "DButton", parent )
	popoutClose:SetSize( panelWide, panelTall )
	popoutClose:SetAlpha( 0 )
	popoutClose:AlphaTo( 255, 0.2 )
	popoutClose:SetText( "" )
	popoutClose:SetCursor( "arrow" )
	popoutClose.Paint = function( self2, w, h )
		surface.SetDrawColor( 0, 0, 0, 150 )
		surface.DrawRect( 0, 0, w, h )
		BRICKS_SERVER.Func.DrawBlur( self2, 2, 2 )
	end

	parent.brs_popout = vgui.Create( "DPanel", parent )
	parent.brs_popout:SetSize( 0, 0 )
	parent.brs_popout:SizeTo( popoutWide, popoutTall, 0.2 )
	parent.brs_popout.SetColor = function( self2, color )
		self2.backColor = color
	end
	parent.brs_popout.Paint = function( self2, w, h )
		draw.RoundedBox( 5, 0, 0, w, h, (self2.backColor or BRICKS_SERVER.Func.GetTheme( 2 )) )
	end
	parent.brs_popout.OnSizeChanged = function( self2 )
		self2:SetPos( (panelWide/2)-(self2:GetWide()/2), (panelTall/2)-(self2:GetTall()/2) )
	end
	parent.brs_popout.ClosePopout = function()
		if( IsValid( parent.brs_popout ) ) then
			parent.brs_popout:SizeTo( 0, 0, 0.2, 0, -1, function()
				if( IsValid( parent.brs_popout ) ) then
					parent.brs_popout:Remove()
				end
			end )
		end

		popoutClose:AlphaTo( 0, 0.2, 0, function()
			if( IsValid( popoutClose ) ) then
				popoutClose:Remove()
			end
		end )
	end

	popoutClose.DoClick = function()
		parent.brs_popout.ClosePopout()
	end

	return parent.brs_popout
end

function BRICKS_SERVER.Func.CreatePopoutConfigPanel( parent, panelWide, panelTall, popoutWide, popoutTall, confirmFunc, cancelFunc )
	local popoutPanel = BRICKS_SERVER.Func.CreatePopoutPanel( parent, panelWide, panelTall, popoutWide, popoutTall )

	local buttonBack = vgui.Create( "DPanel", popoutPanel )
	buttonBack:Dock( BOTTOM )
	buttonBack:DockMargin( 10, 10, 10, 10 )
	buttonBack:SetTall( 40 )
	buttonBack.Paint = function() end

	local saveButton = vgui.Create( "DButton", buttonBack )
	saveButton:SetText( "" )
	saveButton:Dock( LEFT )
	saveButton:SetWide( (popoutWide-30)/2 )
	local changeAlpha = 0
	saveButton.Paint = function( self2, w, h )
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
	saveButton.DoClick = function()
		if( confirmFunc ) then
			confirmFunc()
		end
		
		popoutPanel.ClosePopout()
	end

	local cancelButton = vgui.Create( "DButton", buttonBack )
	cancelButton:SetText( "" )
	cancelButton:Dock( RIGHT )
	cancelButton:SetWide( (popoutWide-30)/2 )
	local changeAlpha = 0
	cancelButton.Paint = function( self2, w, h )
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
	cancelButton.DoClick = function()
		if( cancelFunc ) then
			cancelFunc()
		end

		popoutPanel.ClosePopout()
	end

	return popoutPanel
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/shared/sh_functions.lua",[=[
AddCSLuaFile( "sh_cami.lua" )
include( "sh_cami.lua" )

function BRICKS_SERVER.Func.GetAdminGroup( ply )
	if( serverguard ) then
		return serverguard.player:GetRank( ply )
	else
		return ply:GetNWString( "usergroup", "" )
	end

	return ""
end

function BRICKS_SERVER.Func.HasAdminAccess( ply )
	if( not IsValid( ply ) ) then return false end

	if( ply:IsSuperAdmin() ) then return true end
	
	if( BRICKS_SERVER.CONFIG.GENERAL.AdminPermissions ) then
		if( xAdmin ) then
			for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.AdminPermissions ) do
				if( ply:IsUserGroup( k ) ) then
					return true
				end
			end
		else
			return tobool( BRICKS_SERVER.CONFIG.GENERAL.AdminPermissions[BRICKS_SERVER.Func.GetAdminGroup( ply )] )
		end
	end

	return false
end

function BRICKS_SERVER.Func.GetAdminSystemRanks()
	local ranks = {}
	for k, v in pairs( CAMI:GetUsergroups() ) do
		ranks[k] = v.Name
	end

	return ranks
end

function BRICKS_SERVER.Func.IsInGroup( ply, group )
	local groupTable = {}
	for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
		if( group == v[1] ) then
			groupTable = v
			break
		end
	end

	if( groupTable ) then
		if( (groupTable[2] or {})[BRICKS_SERVER.Func.GetAdminGroup( ply )] ) then
			return true
		end

		if( xAdmin ) then
			for k, v in pairs( (groupTable[2] or {}) ) do
				if( ply:IsUserGroup( k ) ) then
					return true
				end
			end
		end

		if( sam and ply.GetSecondaryUserGroup and groupTable[ply:GetSecondaryUserGroup()] ) then
			return true
		end
	else
		return true
	end

	return false
end

function BRICKS_SERVER.Func.GetGroup( ply )
	for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
		if( BRICKS_SERVER.Func.IsInGroup( ply, v[1] ) ) then return v, k end
	end

	for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
		if( v[4] ) then return v, k end
	end

	return false
end

function BRICKS_SERVER.Func.FormatTime( time, miliSeconds, dontShowHours )
	local timeTable = string.FormattedTime( time )

	if( time >= 86400 ) then
		return math.floor( time/86400 ) .. " days, " .. string.format( "%02i:%02i:%02i", timeTable.h-(math.floor( time/86400 )*24), timeTable.m, timeTable.s )
	else
		if( not miliSeconds ) then
			return dontShowHours and string.format( "%02i:%02i", timeTable.m, timeTable.s ) or string.format( "%02i:%02i:%02i", timeTable.h, timeTable.m, timeTable.s )
		else
			return string.format( "%02i:%02i:%02i", timeTable.h, timeTable.m, timeTable.s, timeTable.ms )
		end
	end
end

function BRICKS_SERVER.Func.FormatWordTime( time )
	local timeText = (time != 1 and BRICKS_SERVER.Func.L( "seconds", time )) or BRICKS_SERVER.Func.L( "second", time )

	if( time >= 60 ) then
		if( time < 3600 ) then
			local minutes = math.floor( time/60 )
			timeText = (minutes != 1 and BRICKS_SERVER.Func.L( "minutes", minutes )) or BRICKS_SERVER.Func.L( "minute", minutes )
		else
			if( time < 86400 ) then
				local hours = math.floor( time/3600 )
				timeText = (hours != 1 and BRICKS_SERVER.Func.L( "hours", hours )) or BRICKS_SERVER.Func.L( "hour", hours )
			else
				local days = math.floor( time/86400 )
				timeText = (days != 1 and BRICKS_SERVER.Func.L( "days", days )) or BRICKS_SERVER.Func.L( "day", days )
			end
		end
	end

	return timeText
end

function BRICKS_SERVER.Func.FormatTimeInPlace( time )
	local currentDate = os.date( "*t" )
	local dateTable = os.date( "*t", time )
	
	if( dateTable.day == currentDate.day ) then
		return os.date( "%H:%M", time )
	else
		return os.date( "%d/%m/%Y", time )
	end
end

function BRICKS_SERVER.Func.GetList( listReq )
	if( listReq == "boosters" ) then
		local boosters = {}
		for k, v in pairs( BS_ConfigCopyTable.BOOSTERS ) do
			boosters[k] = v.Title
		end

		return boosters
	elseif( listReq == "vehicles" ) then
		local vehicles = {}
		for k, v in pairs( list.Get( "Vehicles" ) ) do
			vehicles[k] = v.Name or BRICKS_SERVER.Func.L( "error" )
		end

		return vehicles
	elseif( listReq == "weapons" ) then
		local weapons = {}
		for k, v in pairs( list.Get( "Weapon" ) ) do
			weapons[k] = ((v.PrintName or "") != "" and v.PrintName) or k
		end

		return weapons
	elseif( listReq == "entities" ) then
		local entities = {}
		for k, v in pairs( list.Get( "SpawnableEntities" ) ) do
			entities[k] = ((v.PrintName or "") != "" and v.PrintName) or k
		end

		return entities
	elseif( listReq == "resources" ) then
		local resources = {}
		for k, v in pairs( BS_ConfigCopyTable.CRAFTING.Resources ) do
			resources[k] = k
		end

		return resources
	elseif( listReq == "currencies" ) then
		local currencies = {}
		for k, v in pairs( BRICKS_SERVER.DEVCONFIG.Currencies ) do
			currencies[k] = v.Title
		end

		return currencies
	elseif( listReq == "ammo" ) then
		local ammo = {}

		local currentID = 1
		while true do
			local ammoType = game.GetAmmoData( currentID )

			if( ammoType and istable( ammoType ) ) then
				ammo[ammoType.name] = ammoType.name
				currentID = currentID+1
			else
				break
			end
		end

		return ammo
	elseif( listReq == "easySkins" ) then
		local skins = {}
		for k, v in pairs( SH_EASYSKINS.GetSkins() ) do
			skins[v.id] = v.dispName
		end

		return skins
	else
		return {}
	end
end

function BRICKS_SERVER.Func.GetWeaponName( weaponClass )
	if( weapons.GetStored( weaponClass ) and weapons.GetStored( weaponClass ).PrintName ) then
		return weapons.GetStored( weaponClass ).PrintName
	end
end

function BRICKS_SERVER.Func.GetWeaponModel( weaponClass )
	if( weapons.GetStored( weaponClass ) and weapons.GetStored( weaponClass ).WorldModel ) then
		return weapons.GetStored( weaponClass ).WorldModel
	elseif( BRICKS_SERVER.DEVCONFIG.WeaponModels[weaponClass] ) then
		return BRICKS_SERVER.DEVCONFIG.WeaponModels[weaponClass]
	end
end

function BRICKS_SERVER.Func.GetRarityInfo( rarityName )
	for k, v in pairs( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Rarities or {} ) do
		if( (v[1] or "") == rarityName ) then
			return v, k
		end
	end

	return (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Rarities[1], 1
end

function BRICKS_SERVER.Func.GetRarityColor( rarityInfo )
	if( not rarityInfo or not rarityInfo[2] ) then return BRICKS_SERVER.Func.GetTheme( 5 ) end

	local rarityType = rarityInfo[2]
	if( rarityType == "SolidColor" ) then
		return rarityInfo[3]
	elseif( rarityType == "Gradient" ) then
		return rarityInfo[3][1]
	elseif( rarityType == "Fade" ) then
		return rarityInfo[3][1]
	elseif( rarityType == "Rainbow" ) then
		return HSVToColor( CurTime()*360, 1, 1 )
	end
end

function BRICKS_SERVER.Func.GetRarityItems()
	local possibleItems = {}
	for k, v in pairs( list.Get( "Weapon" ) ) do
		local weaponModel = BRICKS_SERVER.Func.GetWeaponModel( k )
		if( weaponModel ) then
			possibleItems[k] = { (v.PrintName or BRICKS_SERVER.Func.L( "nil" )), weaponModel }
		else
			possibleItems[k] = { (v.PrintName or BRICKS_SERVER.Func.L( "nil" )) }
		end
	end

	if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "crafting" ) ) then
		for k, v in pairs( BRICKS_SERVER.CONFIG.CRAFTING.Resources ) do
			possibleItems[k] = { k, v[1], v[2] }
		end
	end

	for k, v in pairs( BRICKS_SERVER.CONFIG.INVENTORY.Whitelist or {} ) do
		if( k == "spawned_weapon" or k == "spawned_shipment" or string.StartWith( k, "bricks_server_resource" ) ) then continue end

		if( list.Get( "SpawnableEntities" )[k] ) then
			possibleItems[k] = { list.Get( "SpawnableEntities" )[k].PrintName or k }
		else
			possibleItems[k] = { k }
		end
	end

	return possibleItems
end

function BRICKS_SERVER.Func.GetInvTypeCFG( class )
	if( BRICKS_SERVER.DEVCONFIG.INVENTORY.EntTypes[class] ) then
		return BRICKS_SERVER.DEVCONFIG.INVENTORY.EntTypes[class]
	else
		for k, v in pairs( BRICKS_SERVER.DEVCONFIG.INVENTORY.EntTypes ) do
			if( string.EndsWith( k, "*" ) ) then
				local starter = string.Replace( k, "*", "" )
				if( string.StartWith( class, starter ) ) then
					return BRICKS_SERVER.DEVCONFIG.INVENTORY.EntTypes[k]
				end
			end
		end
		return BRICKS_SERVER.DEVCONFIG.INVENTORY.DefaultEntFuncs
	end
end

function BRICKS_SERVER.Func.GetEntTypeField( class, field )
	local entTypeCfg = BRICKS_SERVER.Func.GetInvTypeCFG( class )

	if( entTypeCfg[field] ) then
		return entTypeCfg[field]
	else
		return BRICKS_SERVER.DEVCONFIG.INVENTORY.DefaultEntFuncs[field] or false
	end
end

function BRICKS_SERVER.Func.GetTranslatedString( lang, string, func )
    lang  = lang  or "en"
    string = string or ""

    if lang == "en" or string == "" then
        func( string )
	end
	
	local urlFetch = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=" .. lang .. "&dt=t&q=" .. string.Replace( string, " ", "-" )

    http.Fetch( urlFetch, function( bodyString, bodyLen, headers, successCode )
		local jsonTable = util.JSONToTable( bodyString )

		if( jsonTable and jsonTable[1] and jsonTable[1][1] and jsonTable[1][1][1] ) then
			func( jsonTable[1][1][1] )
		else
			func( false, "INVALID TABLE" )
		end
	end, function( errorMsg )
		func( false, errorMsg )
	end )
end

function BRICKS_SERVER.Func.UTCTime()
	return os.time()
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/shared/sh_itemtypes.lua",[=[
BRICKS_SERVER.DEVCONFIG.INVENTORY = BRICKS_SERVER.DEVCONFIG.INVENTORY or {}
BRICKS_SERVER.DEVCONFIG.INVENTORY.EntTypes = BRICKS_SERVER.DEVCONFIG.INVENTORY.EntTypes or {}

local itemMeta = {
	Register = function( self )
        BRICKS_SERVER.DEVCONFIG.INVENTORY.EntTypes[self.Class] = self
	end
}

itemMeta.__index = itemMeta

function BRICKS_SERVER.Func.CreateItemType( class )
	local item = {
		Class = class
	}
	
	setmetatable( item, itemMeta )
	
	return item
end

for k, v in pairs( file.Find( "bricks_server/itemtypes/*.lua", "LUA" ) ) do
    AddCSLuaFile( "bricks_server/itemtypes/" .. v )
    include( "bricks_server/itemtypes/" .. v )
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/shared/sh_modules.lua",[=[
BRICKS_SERVER.DLCMODULES = {}
function BRICKS_SERVER.Func.AddDLCModule( id, table )
    BRICKS_SERVER.DLCMODULES[id] = table
end

BRICKS_SERVER.Func.AddDLCModule( "essentials", {
    ScriptID = 7244,
    Name = "Brick's Essentials", 
    Color = Color( 64, 126, 187 ),
    Icon = "materials/bricks_server/essentials.png", 
    Link ="https://www.gmodstore.com/market/view/bricks-essentials", 
    Description = "An all-in-one system that includes: F4 menu, Inventory, Crafting, HUD, Levelling, Printers, Marketplace, Zones, Bosses, Boosters and more!" ,
    Modules = { "essentials" }
} )

BRICKS_SERVER.Func.AddDLCModule( "gangs", {
    ScriptID = 7319,
    Name = "Brick's Gangs", 
    Color = Color( 255, 57, 57 ),
    Icon = "materials/bricks_server/gangs.png", 
    Link ="https://www.gmodstore.com/market/view/brick-s-gangs-territories-associations-achievements-more", 
    Description = "A gang system that includes Upgrades, Territories, Storage, Ranks, Achievements, Leaderboards and more!" ,
    Modules = { "gangs" }
} )

BRICKS_SERVER.Func.AddDLCModule( "unboxing", {
    ScriptID = 7476,
    Name = "Brick's Unboxing", 
    Color = Color( 26, 188, 156 ),
    Icon = "materials/bricks_server/unboxing.png", 
    Link = "https://www.gmodstore.com/market/view/brick-s-unboxing",
    Description = "An unboxing system that includes Crates, Keys, Trading, Marketplace, Shop and more!" ,
    Modules = { "unboxing" }
} )

BRICKS_SERVER.Func.AddDLCModule( "coinflip", {
    Name = "Brick's Coinflip", 
    Color = Color( 46, 204, 113 ),
    Icon = "materials/bricks_server/coinflip_64.png", 
    Link = "https://www.gmodstore.com/market/view/brick-s-coinflip-flip-items-and-money",
    Description = "A coinflip script that allows players to gamble their money and items!" ,
    Modules = { "coinflip" }
} )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/core/shared/sh_player.lua",[=[
BRICKS_SERVER.PLAYERMETA = {}
BRICKS_SERVER.PLAYERMETA.__index = BRICKS_SERVER.PLAYERMETA

local playerMeta = FindMetaTable( "Player" )

function playerMeta:BRS()
	if( SERVER ) then
		if( not self ) then return false end

		if( not self.BRS_PLAYERMETA ) then
			self.BRS_PLAYERMETA = {
				Player = self
			}

			setmetatable( self.BRS_PLAYERMETA, BRICKS_SERVER.PLAYERMETA )
		end

		return self.BRS_PLAYERMETA
	else
		return BRICKS_SERVER.LOCALPLYMETA
	end
end

-- GENERAL FUNCTIONS --
function BRICKS_SERVER.PLAYERMETA:GetUserID()
	return self.UserID or 0
end]=])
A("addons/lib_bricks_framework/lua/","bricks_server/itemtypes/spawned_shipment.lua",[=[
local ITEM = BRICKS_SERVER.Func.CreateItemType( "spawned_shipment" )

ITEM.GetItemData = function( ent )
    local itemData = { "spawned_weapon", ent:GetModel(), CustomShipments[ent:Getcontents()].entity }

    if( CustomShipments[ent:Getcontents()] and CustomShipments[ent:Getcontents()].model ) then
        itemData[2] = CustomShipments[ent:Getcontents()].model or ent:GetModel()
    end
    
    return itemData, (ent:Getcount() or 1)
end

ITEM.OnSpawn = function( ply, pos, itemData, itemAmount )
    local ent = ents.Create( "spawned_weapon" )
    if( not IsValid( ent ) ) then return end
    ent:SetPos( pos )
    ent:SetWeaponClass( itemData[3] )
    ent:Setamount( itemAmount or 1 )
    ent:SetModel( itemData[2] )
    ent:Spawn()
end

ITEM.GetInfo = function( itemData )
    return { (itemData[4] or "Unknown"), (itemData[5] or BRICKS_SERVER.Func.L( "someDescription" )), (BRICKS_SERVER.CONFIG.INVENTORY.ItemRarities or {})[itemData[3] or ""] }
end

ITEM:Register()]=])
A("addons/lib_bricks_framework/lua/","bricks_server/itemtypes/spawned_weapon.lua",[=[
local ITEM = BRICKS_SERVER.Func.CreateItemType( "spawned_weapon" )

ITEM.GetItemData = function( ent )
    local itemData = { "spawned_weapon", ent:GetModel(), (ent.GetWeaponClass and ent:GetWeaponClass()) or "nil" }
    
    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "swepupgrader" ) ) then
        itemData[4] = ent:GetNW2Int( "BRS_Upgrades", 0 )
    end

    if( ent:GetNW2Bool( "BRS_IsPermanent" ) ) then
        itemData[5] = true
    end

    return itemData, (ent.Getamount and ent:Getamount()) or 1
end

ITEM.CanDropMultiple = true

ITEM.OnSpawn = function( ply, pos, itemData, itemAmount )
    local ent = ents.Create( "spawned_weapon" )
    if( not IsValid( ent ) ) then return end
    ent:SetPos( pos )
    ent:SetWeaponClass( itemData[3] )
    ent:Setamount( itemAmount or 1 )
    ent:SetModel( itemData[2] or "" )
    ent:Spawn()
    
    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "swepupgrader" ) and isnumber( itemData[4] or 0 ) and (itemData[4] or 0) > 0 ) then
        ent:SetNW2Int( "BRS_Upgrades", (itemData[4] or 0) )
        function ent:StartTouch( touchEnt ) 
            BRICKS_SERVER.Func.MergeWeapons( self, touchEnt )
        end
    end

    if( itemData[5] ) then
        ent:SetNW2Bool( "BRS_IsPermanent", true )
    end
end

ITEM.OnUse = function( ply, itemData )
    if( not itemData[3] ) then return false end

    ply:Give( itemData[3], true )

    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "swepupgrader" ) and isnumber( itemData[4] or 0 ) and (itemData[4] or 0) > 0 ) then
        timer.Simple( 0.2, function()
            local newWeaponEnt = ply:GetWeapon( itemData[3] )

            if( IsValid( newWeaponEnt ) ) then
                newWeaponEnt:BRS_SetWeaponTier( (itemData[4] or 0), ply )
            end
        end )
    end
end

ITEM.CanUse = function( ply, itemData )
    if( itemData[5] ) then return false end

    return true
end

ITEM.Equip = function( ply, itemData )
    ply:Give( itemData[3], true )
end

ITEM.CanEquip = function( ply, itemData )
    if( not itemData[5] ) then return false end
    
    for k, v in pairs( ply:BRS():GetInventory() ) do
        if( v[3] and v[2] and v[2][3] == itemData[3] ) then return false end
    end

    return true
end

ITEM.UnEquip = function( ply, itemData )
    ply:StripWeapon( itemData[3] )
end

ITEM.CanUnEquip = function( ply, itemData )
    if( not itemData[5] ) then return false end

    return true
end

ITEM.ModelDisplay = function( Panel, itemData )
    if( not Panel.Entity or not IsValid( Panel.Entity ) ) then return end

    local mn, mx = Panel.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    Panel:SetFOV( 50 )
    Panel:SetCamPos( Vector( size, size, size ) )
    Panel:SetLookAt( (mn + mx) * 0.5 )
end

ITEM.GetInfo = function( itemData )
    local itemName = "Unknown"
    if( (list.Get( "Weapon" ) or {})[(itemData[3] or "")] and (list.Get( "Weapon" ) or {})[(itemData[3] or "")].PrintName ) then
        itemName = (list.Get( "Weapon" ) or {})[(itemData[3] or "")].PrintName
    end

    local itemDescription = BRICKS_SERVER.Func.L( "shootyStick" )
    if( BRICKS_SERVER.ESSENTIALS and BRICKS_SERVER.ESSENTIALS.LUACFG.ItemDescriptions and BRICKS_SERVER.ESSENTIALS.LUACFG.ItemDescriptions[(itemData[3] or "")] ) then
        itemDescription = BRICKS_SERVER.ESSENTIALS.LUACFG.ItemDescriptions[(itemData[3] or "")]
    end

    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "swepupgrader" ) and isnumber( itemData[4] or 0 ) and (itemData[4] or 0) > 0 ) then
        return { itemName .. " " .. BRICKS_SERVER.Func.L( "tierX", (itemData[4] or 0) ), itemDescription, (BRICKS_SERVER.CONFIG.INVENTORY.ItemRarities or {})[itemData[3] or ""], (itemData[5] and BRICKS_SERVER.Func.L( "permanent" )) }
    else
        return { itemName, itemDescription, (BRICKS_SERVER.CONFIG.INVENTORY.ItemRarities or {})[itemData[3] or ""], (itemData[5] and BRICKS_SERVER.Func.L( "permanent" )) }
    end
end

ITEM.GetItemKey = function( itemData )
    return itemData[3] or ""
end

ITEM.GetPotentialItems = function()
    local potentialItems = {}
    for k, v in pairs( BRICKS_SERVER.Func.GetList( "weapons" ) ) do
        local weaponModel = BRICKS_SERVER.Func.GetWeaponModel( k ) or ""
        if( GAMEMODE.Config.DisallowDrop[k] or weaponModel == "" ) then continue end

        potentialItems[k] = {
            Name = v,
            Model = weaponModel,
            ItemKey = k
        }
    end

    return potentialItems
end

ITEM.CanCombine = function( itemData1, itemData2 )
    if( itemData1[5] or itemData2[5] ) then return false end

    if( itemData1[1] == itemData2[1] and itemData1[3] and itemData2[3] and itemData1[3] == itemData2[3] ) then
        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "essentials", "swepupgrader" ) ) then
            if( (itemData1[4] or 0) == (itemData2[4] or 0) ) then
                return true
            end
        else
            return true
        end
    end

    return false
end

ITEM:Register()]=])
A("addons/lib_bricks_framework/lua/","bricks_server/languages/bricks_server/english.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "english", {
    ["search"] = "Search",
    ["invalidPlayerProfile"] = "Invalid player profile requested!",
    ["unbound"] = "UNBOUND",
    ["themes"] = "Themes",
    ["groups"] = "Groups",
    ["general"] = "General",
    ["itemWhitelisting"] = "Item Whitelisting",
    ["rarities"] = "Rarities",
    ["languages"] = "Languages",
    ["disabled"] = "Disabled",
    ["enabled"] = "Enabled",
    ["purchase"] = "Purchase",
    ["profile"] = "Profile",
    ["view"] = "View",
    ["admin"] = "Admin",
    ["noToolPermission"] = "You don't have permission to use this tool.",
    ["settings"] = "Settings",
    ["players"] = "Players",
    ["modules"] = "Modules",

    ["userGroupEditor"] = "User Group Editor",
    ["addNewGroup"] = "Add new group",
    ["newUserGroup"] = "What should new user group be?",
    ["groupName"] = "GroupName",

    ["custom"] = "Custom",
    ["addNew"] = "Add new",
    ["material"] = "Material",
    ["directImage"] = "Enter a direct image URL below.",
    ["default"] = "Default",
    ["selectMaterial"] = "You must select a material!",

    ["errorNoText"] = "ERROR: NO TEXT",
    ["selectOption"] = "Select option",
    ["selectValue"] = "Please select a value.",
    ["selectColor"] = "Please choose a color.",
    ["configSaved"] = "Config saved!",
    ["cmdNoPermission"] = "You don't have permission to use this command.",
    ["entityPosUpdated"] = "Entity positions updated.",
    ["noEntitiesSpawned"] = "No saved Entities were spawned.",
    ["xEntitiesSpawned"] = "%d saved Entities were spawned.",
    ["error"] = "ERROR",

    ["seconds"] = "%d seconds",
    ["second"] = "%d second",
    ["minutes"] = "%d minutes",
    ["minute"] = "%d minute",
    ["hours"] = "%d hours",
    ["hour"] = "%d hour",
    ["days"] = "%d days",
    ["day"] = "%d day",

    ["noRarity"] = "No rarity",

    ["config"] = "Config",
    ["edit"] = "Edit",
    ["editColor"] = "Edit Color",
    ["editName"] = "Edit Name",
    ["remove"] = "Remove",
    ["name"] = "Name",
    ["description"] = "Description",
    ["model"] = "Model",
    ["icon"] = "Icon",
    ["type"] = "Type",
    ["price"] = "Price",
    ["group"] = "Group",
    ["category"] = "Category",
    ["color"] = "Color",
    ["invalidType"] = "Invalid type.",
    ["invalidOption"] = "Invalid option.",
    ["invalidChoice"] = "Invalid choice.",
    ["invalidGroup"] = "Invalid group.",
    ["invalidPlayer"] = "Invalid player.",
    ["true"] = "TRUE",
    ["false"] = "FALSE",
    ["noDescription"] = "No description",
    ["other"] = "Other",
    ["completed"] = "Completed",
    ["close"] = "Close",
    ["main"] = "Main",
    
    ["valueQuery"] = "What should the %s be?",
    ["dataValueQuery"] = "What data should this be?",
    ["newNameQuery"] = "What should the new name be?",
    ["newDescriptionQuery"] = "What should the new description be?",
    ["newModelQuery"] = "What should the new model be?",
    ["newIconQuery"] = "What should the new icon be?",
    ["newColorQuery"] = "What should the new color be?",
    ["npcTypeQuery"] = "What type should this NPC be?",
    ["newTypeQuery"] = "What should the new type be",
    ["groupRequirementQuery"] = "What should the group requirement be?",
    ["levelRequirementQuery"] = "What should the level requirement be?",
    ["newPriceQuery"] = "What should the new price be?",
    ["newCategoryQuery"] = "What should the new category be?",
    ["npcType"] = "NPC Type",

    ["npcEditor"] = "NPC Editor",
    ["addNPC"] = "Add NPC",
    ["newNPC"] = "New NPC",

    ["ok"] = "OK",
    ["cancel"] = "Cancel",
    ["save"] = "Save",
    ["confirm"] = "Confirm",
    ["nil"] = "NIL",
    ["none"] = "None",
    ["selected"] = "Selected",
    ["unselected"] = "Unselected",
    ["add"] = "Add",

    ["shootyStick"] = "A shooty stick!",
    ["permanent"] = "Permanent",
    ["tierX"] = "(Tier %d)",
    ["someDescription"] = "Some description.",
    ["invalidNPC"] = "BRICKS SERVER ERROR: Invalid NPC",

    ["disconnected"] = "Disconnected",
    ["profileView"] = "Profile View",
    ["loading"] = "Loading",
    ["statistics"] = "Statistics",
    ["steamID64"] = "SteamID64",
    ["donationRank"] = "Donation Rank",
    ["staffRank"] = "Staff Rank",
    ["currentJob"] = "Current Job",
    ["wallet"] = "Wallet",
    ["level"] = "Level",
    ["levelX"] = "Level %d",
    ["experience"] = "Experience",
    ["exp"] = "EXP",
    ["money"] = "Money",
    ["playerLogs"] = "Player Logs",
    ["deleteLogs"] = "Delete logs",
    ["xLogs"] = "%d logs",
    ["xAdminGroups"] = "%d Admin Groups",
    ["editUserGroups"] = "Edit User Groups",
    ["newGroupColor"] = "What should the new group color be?",
    ["newGroupName"] = "What should new group name be?",
    ["groupAlreadyExists"] = "That group already exists!",
    ["whitelist"] = "Whitelist",
    ["unWhitelist"] = "UnWhitelist",
    ["addCustom"] = "Add custom",
    ["entClassWhitelist"] = "What entity class would you like to whitelist?",
    ["entClassAlreadyOnList"] = "This entity class is already on the list!",
    ["changesServerRestart"] = "Some changes will not take effect until the server is restarted!",
    ["comingSoon"] = "Coming Soon!",
    ["features"] = "FEATURES",
    ["addNewRarity"] = "Add new rarity",
    ["newRarity"] = "New Rarity",
    ["needToAddRarity"] = "You need to add a rarity type first!",
    ["whatRarityItem"] = "What rarity should this item be?",
    ["invalidRarity"] = "Invalid rarity.",
    ["rarityAlreadyExists"] = "A rarity with this name already exists!",
    ["themeColorX"] = "Theme - Color %d",
    ["themeTextColor"] = "Theme - Text Color",
    ["presetAccents"] = "Preset accents",
    ["presetBackgrounds"] = "Preset backgrounds",
    ["resetToBaseThemes"] = "Reset to base themes",
    ["resetToCurrentThemes"] = "Reset to current themes",
    ["toggle"] = "Toggle",
    ["menu"] = "Menu",
    ["emptyValue"] = "EMPTY VALUE",
    ["newValueQuery"] = "What should the new value be?",
    ["pressKey"] = "PRESS A KEY",

    ["entityPlacer"] = "Entity Placer",
    ["invalidEntityType"] = "Invalid Entity type, choose a valid one from the tool menu.",
    ["entityPlaced"] = "Entity succesfully placed.",
    ["entityRemoved"] = "Entity succesfully removed.",
    ["canOnlyUseToolEntity"] = "You can only use this tool to remove/create an entity.",
    ["entityType"] = "Entity Type",
    ["entityPlacerDescription"] = "Places and removes entities from Brick's Server and saves their positions. LeftClick - place. RightClick - remove.",
    ["entityPlacerDescriptionSmall"] = "Places and removes entities",
    ["entityPlacerInstructions"] = "LeftClick - place, RightClick - remove.",

    ["npcPlacer"] = "NPC Placer",
    ["npcPlaced"] = "NPC succesfully placed.",
    ["invalidNPCType"] = "Invalid NPC type, choose a valid one from the tool menu.",
    ["npcRemoved"] = "NPC succesfully removed.",
    ["errorNotNPC"] = "You can only use this tool to remove/create an NPC.",
    ["npcPlacerDescription"] = "Places and removes NPCs from Brick's Server, LeftClick - place, RightClick - remove.",
    ["npcPlacerDescriptionSmall"] = "Places and removes NPCs from Brick's Server.",

    ["inventory"] = "Inventory",
    ["player"] = "Player",
    ["drop"] = "Drop",
    ["use"] = "Use",
    ["dropAll"] = "Drop all",
    ["delete"] = "Delete",
    ["create"] = "Create",
    ["createNew"] = "CREATE NEW",
    ["createNewLanguage"] = "Create a new language.",

    ["itemRarities"] = "Item Rarities",
} )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/languages/bricks_server/french.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "french", {
    ["search"] = "Rechercher",
    ["invalidPlayerProfile"] = "Profil de joueur invalide",
    ["unbound"] = "NON ASSIGNER",
    ["themes"] = "Thèmes",
    ["groups"] = "Groupes",
    ["general"] = "General",
    ["itemWhitelisting"] = "Whitelist d'items",
    ["rarities"] = "Rareté",
    ["languages"] = "Langues",
    ["disabled"] = "Désactivé",
    ["enabled"] = "Activé",
    ["purchase"] = "Acheter",
    ["profile"] = "Profil",
    ["view"] = "Inspecter",
    ["admin"] = "Admin",
    ["noToolPermission"] = "Vous n'avez pas la permission d'utiliser cet outil.",
    ["settings"] = "ParamÈtres",
    ["players"] = "Joueurs",
    ["modules"] = "Modules",

    ["userGroupEditor"] = "Éditeur de groupes",
    ["addNewGroup"] = "Ajouter un groupe",
    ["newUserGroup"] = "Quel devrait être le nouveau groupe?",
    ["groupName"] = "GroupName",

    ["custom"] = "Custom",
    ["addNew"] = "Ajouter un nouveau",
    ["material"] = "Material",
    ["directImage"] = "Entrez une URL d'image directe ci-dessous.",
    ["default"] = "Default",
    ["selectMaterial"] = "Vous devez choisir un material",

    ["errorNoText"] = "ERREUR: AUCUN TEXT",
    ["selectOption"] = "Sélectionnez une option",
    ["selectValue"] = "Veuillez sélectionner une valeur.",
    ["selectColor"] = "Veuillez choisir une couleur.",
    ["configSaved"] = "Config sauvegardé!",
    ["cmdNoPermission"] = "Vous n'avez pas la permission d'utiliser cette commande.",
    ["entityPosUpdated"] = "Positions des entités mise à jour!",
    ["noEntitiesSpawned"] = "Aucune entité sauvée n'a été spawn.",
    ["xEntitiesSpawned"] = "%d entités sauvées ont été spawn.",
    ["error"] = "ERREUR",

    ["seconds"] = "%d secondes",
    ["second"] = "%d seconde",
    ["minutes"] = "%d minutes",
    ["minute"] = "%d minute",
    ["hours"] = "%d heures",
    ["hour"] = "%d heure",

    ["noRarity"] = "Aucune rareté",

    ["config"] = "Config",
    ["edit"] = "Modifier",
    ["editColor"] = "Changer la couleur",
    ["editName"] = "Changer le nom",
    ["remove"] = "Supprimer",
    ["name"] = "Nom",
    ["description"] = "Description",
    ["model"] = "Model",
    ["icon"] = "Icon",
    ["type"] = "Type",
    ["price"] = "Prix",
    ["group"] = "Group",
    ["category"] = "Categorie",
    ["color"] = "Couleur",
    ["invalidType"] = "Type invalide.",
    ["invalidOption"] = "Option invalide .",
    ["invalidChoice"] = "Choix invalide.",
    ["invalidGroup"] = "Group invalide.",
    ["invalidPlayer"] = "Joueur invalide.",
    ["true"] = "TRUE",
    ["false"] = "FALSE",
    ["noDescription"] = "Aucune description",
    ["other"] = "Autres",
    ["completed"] = "Achevé",
    ["close"] = "Fermer",
    ["main"] = "Main",
    
    ["valueQuery"] = "Que devrait être le %s ?",
    ["dataValueQuery"] = "Qu'est ce que cela devrait être ?",
    ["newNameQuery"] = "Quel devrait être le nouveau nom ?",
    ["newDescriptionQuery"] = "Quelle devrait être la nouvelle description ?",
    ["newModelQuery"] = "Quel devrait être le nouveau modèle ?",
    ["newIconQuery"] = "Que devrait être la nouvelle icône ?",
    ["newColorQuery"] = "Quelle devrait être la nouvelle couleur?",
    ["npcTypeQuery"] = "Quel doit être le type de ce NPC ?",
    ["newTypeQuery"] = "Que devrait être le nouveau type",
    ["groupRequirementQuery"] = "Quelle devrait être les conditions de groupe ?",
    ["levelRequirementQuery"] = "Quelle devrait être les conditions de level ?",
    ["newPriceQuery"] = "Quel devrait être le nouveau prix ?",
    ["newCategoryQuery"] = "Quelle devrait être la nouvelle catégorie ?",

    ["npcEditor"] = "Editeur de NPC",
    ["addNPC"] = "Ajouter un NPC",
    ["newNPC"] = "Nouveau NPC",

    ["ok"] = "OK",
    ["cancel"] = "Annuler",
    ["save"] = "Sauvegarder",
    ["confirm"] = "Confirmer",
    ["nil"] = "NIL",
    ["none"] = "Aucun",
    ["selected"] = "Sélectionné",
    ["unselected"] = "Désélectionnée",
    ["add"] = "Ajouter",

    ["shootyStick"] = "Un bâton qui tire!",
    ["permanent"] = "Permanent",
    ["tierX"] = "(Tier %d)",
    ["someDescription"] = "Une description.",
    ["invalidNPC"] = "ERREUR : NPC invalide",

    ["disconnected"] = "Déconnecté",
    ["profileView"] = "Profil",
    ["loading"] = "Chargement",
    ["statistics"] = "Statistiques",
    ["steamID64"] = "SteamID64",
    ["donationRank"] = "Donation Rank",
    ["staffRank"] = "Staff Rank",
    ["currentJob"] = "Emploi actuel",
    ["wallet"] = "Portefeuille",
    ["level"] = "Niveau",
    ["levelX"] = "Niveau %d",
    ["experience"] = "Experience",
    ["exp"] = "EXP",
    ["money"] = "Argent",
    ["playerLogs"] = "Player Logs",
    ["deleteLogs"] = "Delete logs",
    ["xLogs"] = "%d logs",
    ["xAdminGroups"] = "%d Admin Groups",
    ["noUserGroups"] = "No user groups",
    ["userGroups"] = "User groups: %s",
    ["editUserGroups"] = "Modifier les  user groups",
    ["newGroupColor"] = "Quelle devrait être la nouvelle couleur du groupe?",
    ["newGroupName"] = "Quel devrait être le nouveau nom du groupe?",
    ["groupAlreadyExists"] = "Ce groupe existe déjà !",
    ["whitelist"] = "Whitelist",
    ["unWhitelist"] = "UnWhitelist",
    ["addCustom"] = "Add custom",
    ["entClassWhitelist"] = "Quelle classe d'entité souhaitez-vous mettre sur la whitelist ?",
    ["entClassAlreadyOnList"] = "Cette classe d'entités figure déjà sur la liste!",
    ["changesServerRestart"] = "Certains changements ne prendront pas effet tant que le serveur ne sera pas redémarré !",
    ["comingSoon"] = "Coming Soon!",
    ["features"] = "FEATURES",
    ["addNewRarity"] = "Ajouter une nouvelle rareté",
    ["newRarity"] = "Nouvelle rareté",
    ["needToAddRarity"] = "Vous devez d'abord ajouter un type de rareté !",
    ["whatRarityItem"] = "Quelle devrait être la rareté de cet objet ?",
    ["invalidRarity"] = "Rareté invalide.",
    ["rarityAlreadyExists"] = "Une rareté avec ce nom existe déjà!",
    ["themeColorX"] = "Theme - Color %d",
    ["themeTextColor"] = "Theme - Text Color",
    ["presetAccents"] = "Accents prédéfinis",
    ["presetBackgrounds"] = "Arrière-plan prédéfini",
    ["resetToBaseThemes"] = "Rétablir le thème de bases",
    ["resetToCurrentThemes"] = "Rétablir le thèmes actuels",
    ["toggle"] = "Activer",
    ["menu"] = "Menu",
    ["emptyValue"] = "EMPTY VALUE",
    ["newValueQuery"] = "Quelle devrait être la nouvelle valeur ?",
    ["pressKey"] = "APPUYEZ SUR UNE TOUCHE",

    ["entityPlacer"] = "Entity Placer",
    ["invalidEntityType"] = "Type d'entité invalide, choisissez un type d'entité valide dans le menu d'outils.",
    ["entityPlaced"] = "Entité placée avec succès.",
    ["entityRemoved"] = "Entité retirée avec succès.",
    ["canOnlyUseToolEntity"] = "Vous ne pouvez utiliser cet outil que pour supprimer/créer une entité.",
    ["entityType"] = "Type d'entité",
    ["entityPlacerDescription"] = "Place et retire des entités du serveur et enregistre leurs positions. Clic gauche - placer. Clic droit - supprimer.",
    ["entityPlacerDescriptionSmall"] = "Placement et déplacement d'entités",
    ["entityPlacerInstructions"] = "Clic gauche - placer, Clic droit - supprimer.",

    ["npcPlacer"] = "NPC Placer",
    ["npcPlaced"] = "NPC placé avec succès.",
    ["invalidNPCType"] = "Type de NPC invalide, choisissez un NPC valide dans le menu d'outils.",
    ["npcRemoved"] = "Le NPC a été supprimé avec succès.",
    ["errorNotNPC"] = "Vous ne pouvez utiliser cet outil que pour supprimer/créer un NPC.",
    ["npcPlacerDescription"] = "Place et retire les NPCs du serveur , Clic gauche - placer, Clic droit - retirer.",
    ["npcPlacerDescriptionSmall"] = "Placer et retirer des NPCs.",

    ["inventory"] = "Inventaire",
    ["player"] = "Joueur",
    ["drop"] = "Lâcher",
    ["use"] = "Utiliser",
    ["dropAll"] = "Tout lâcher",
    ["delete"] = "Supprimer",
} )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/languages/bricks_server/german.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "german", {
    ["search"] = "Suchen",
    ["invalidPlayerProfile"] = "Ungültiges Spielerprofil aufgerufen",
    ["unbound"] = "UNBOUND",
    ["themes"] = "Themes",
    ["groups"] = "Gruppen",
    ["general"] = "Generell",
    ["itemWhitelisting"] = "Item Whitelisting",
    ["rarities"] = "Besonderheiten",
    ["languages"] = "Sprachen",
    ["disabled"] = "Deaktiviert",
    ["enabled"] = "Aktiviert",
    ["purchase"] = "Kauf",
    ["profile"] = "Profil",
    ["view"] = "Ansehen",
    ["admin"] = "Admin",
    ["noToolPermission"] = "Du hast nicht die nötigen Rechte, um dieses Tool zu nutzen.",
    ["settings"] = "Einstellungen",
    ["players"] = "Spieler",
    ["modules"] = "Module",

    ["userGroupEditor"] = "Spielergruppen Bearbeitung",
    ["addNewGroup"] = "Neue Gruppe hinzufügen",
    ["newUserGroup"] = "Was soll die neue Benutzergruppe sein?",
    ["groupName"] = "Gruppenname",

    ["custom"] = "Benutzerdefiniert",
    ["addNew"] = "Neue hinzufügen",
    ["material"] = "Material",
    ["directImage"] = "Gebe einen direkten Link zum Bild an",
    ["default"] = "Standard",
    ["selectMaterial"] = "Du musst ein Material angeben",

    ["errorNoText"] = "ERROR: KEIN TEXT",
    ["selectOption"] = "Wähle eine Option",
    ["selectValue"] = "Bitte wähle einen Wert.",
    ["selectColor"] = "Bitte wähle eine Farbe.",
    ["configSaved"] = "Config gespeichert!",
    ["cmdNoPermission"] = "Du hast nicht die nötigen Rechte, um diesen Command zu benutzen.",
    ["entityPosUpdated"] = "Entitypositionen aktualisiert.",
    ["noEntitiesSpawned"] = "Es wurden keine Entities gespawnt.",
    ["xEntitiesSpawned"] = "%d gespeicherten Entities wurden gespeichert.",
    ["error"] = "ERROR",

    ["seconds"] = "%d Sekunden",
    ["second"] = "%d Sekunde",
    ["minutes"] = "%d Minuten",
    ["minute"] = "%d Minute",
    ["hours"] = "%d Stunden",
    ["hour"] = "%d Stunde",

    ["noRarity"] = "Keine Besonderheit",

    ["config"] = "Config",
    ["edit"] = "Bearbeiten",
    ["editColor"] = "Bearbeite Farbe",
    ["editName"] = "Bearbeite Name",
    ["remove"] = "Entfernen",
    ["name"] = "Name",
    ["description"] = "Beschreibung",
    ["model"] = "Model",
    ["icon"] = "Icon",
    ["type"] = "Typ",
    ["price"] = "Preis",
    ["group"] = "Gruppe",
    ["category"] = "Kategorie",
    ["color"] = "Farbe",
    ["invalidType"] = "Ungültiger Typ",
    ["invalidOption"] = "Ungültige Option.",
    ["invalidChoice"] = "Ungültige Auswahl.",
    ["invalidGroup"] = "Ungültige Gruppe.",
    ["invalidPlayer"] = "Ungültiger Spieler.",
    ["true"] = "WAHR",
    ["false"] = "FALSCH",
    ["noDescription"] = "Keine Beschreibung",
    ["other"] = "Anderes",
    ["completed"] = "Fertig",
    ["close"] = "Schließen",
    ["main"] = "Haupt",
    
    ["valueQuery"] = "Was soll %s sein?",
    ["dataValueQuery"] = "Welche Dateien sollen das sein?",
    ["newNameQuery"] = "Was soll der neue Name sein?",
    ["newDescriptionQuery"] = "Was soll die neue Beschreibung sein?",
    ["newModelQuery"] = "Was soll das neue Model sein?",
    ["newIconQuery"] = "Was soll das neue Bild sein?",
    ["newColorQuery"] = "Was soll die neue Farbe sein?",
    ["npcTypeQuery"] = "Welche Art soll der NPC sein?",
    ["newTypeQuery"] = "Was soll die neue Art sen?",
    ["groupRequirementQuery"] = "Was soll die Gruppenanforderung sein?",
    ["levelRequirementQuery"] = "Was soll die Levelanforderung sein?",
    ["newPriceQuery"] = "Was soll der neue Preis sein?",
    ["newCategoryQuery"] = "Was soll die neue Kategorie sein?",

    ["npcEditor"] = "NPC Bearbeiter",
    ["addNPC"] = "Füge NPC hinzu",
    ["newNPC"] = "Neuer NPC",

    ["ok"] = "OK",
    ["cancel"] = "Aufheben",
    ["save"] = "Speichern",
    ["confirm"] = "Bestätigen",
    ["nil"] = "NIL",
    ["none"] = "Nichts",
    ["selected"] = "Ausgewählt",
    ["unselected"] = "Nicht ausgewählt",
    ["add"] = "Hinzufügen",

    ["shootyStick"] = "Ein schießender Stock!",
    ["permanent"] = "Permanent",
    ["tierX"] = "(Stufe %d)",
    ["someDescription"] = "Mögliche Beschreibung",
    ["invalidNPC"] = "BRICKS SERVER ERROR: Ungültiger NPC",

    ["disconnected"] = "Disconnected",
    ["profileView"] = "Profilansicht",
    ["loading"] = "Laden",
    ["statistics"] = "Statistiken",
    ["steamID64"] = "SteamID64",
    ["donationRank"] = "Untersützer-Rang",
    ["staffRank"] = "Teamrang",
    ["currentJob"] = "Aktueller Job",
    ["wallet"] = "Brieftasche",
    ["level"] = "Level",
    ["levelX"] = "Level %d",
    ["experience"] = "Erfahrung",
    ["exp"] = "EXP",
    ["money"] = "Geld",
    ["playerLogs"] = "Spielerlogs",
    ["deleteLogs"] = "Lösche Logs",
    ["xLogs"] = "%d Logs",
    ["xAdminGroups"] = "%d Admingruppen",
    ["noUserGroups"] = "Keine Spielergruppen",
    ["userGroups"] = "Spielergruppen: %s",
    ["editUserGroups"] = "Bearbeite Spielergruppen",
    ["newGroupColor"] = "Was soll die neue Gruppenfarbe sein?",
    ["newGroupName"] = "Was soll der neue Gruppenname sein?",
    ["groupAlreadyExists"] = "Diese Gruppe existiert bereits!",
    ["whitelist"] = "Whitelist",
    ["unWhitelist"] = "UnWhitelist",
    ["addCustom"] = "Füge etwas eigenes hinzu",
    ["entClassWhitelist"] = "Welche Entitie-Klasse möchtest du zur Whitelist hinzufügen?",
    ["entClassAlreadyOnList"] = "Diese Entitie-Klasse ist bereits auf der Whitelist.",
    ["changesServerRestart"] = "Einige Änderungen werden erst nach einem Serverneustart verfügbar sein!",
    ["comingSoon"] = "Kommt bald!",
    ["features"] = "FEATURES",
    ["addNewRarity"] = "Füge eine neue Besonderheit hinzu",
    ["newRarity"] = "Neue Besonderheit",
    ["needToAddRarity"] = "Du musst zuerst eine Besonderheits-Art hinzufügen",
    ["whatRarityItem"] = "Welche Besonderheit soll dieses Item haben?",
    ["invalidRarity"] = "Ungültige Besonderheitsgruppe.",
    ["rarityAlreadyExists"] = "Es existiert bereits eine Besonderheit mit diesem Namen!",
    ["themeColorX"] = "Theme - Farbe %d",
    ["themeTextColor"] = "Theme - Textfarbe",
    ["presetAccents"] = "Preset accents",
    ["presetBackgrounds"] = "Hintergründe zurücksetzen",
    ["resetToBaseThemes"] = "Standardtheme zurücksetzen",
    ["resetToCurrentThemes"] = "Auf aktuelle Themes zurücksetzen",
    ["toggle"] = "Umschalten",
    ["menu"] = "Menü",
    ["emptyValue"] = "LEERER WERT",
    ["newValueQuery"] = "Was soll der neue Wert sein?",
    ["pressKey"] = "DRÜCKE EINE TASTE",

    ["entityPlacer"] = "Entitie-Platzierer",
    ["invalidEntityType"] = "Ungültige Entitie-Art ausgewählt, wähle eine gültige aus dem Toolmenü",
    ["entityPlaced"] = "Entitie erfolgreich platziert.",
    ["entityRemoved"] = "Entitie erfolgreich entfernt.",
    ["canOnlyUseToolEntity"] = "Du kannst dieses Tool nur zum Entfernen/Erstellen von Entites nutzen.",
    ["entityType"] = "Entity-Art",
    ["entityPlacerDescription"] = "Platziert und entfernt Entites von Bricks Servers und speichert deren Positionen. Linksklick: Platzieren | Rechtsklick: Entfernen.",
    ["entityPlacerDescriptionSmall"] = "Platziert und entfernt Entities",
    ["entityPlacerInstructions"] = "Linksklick - Platzieren, Rechtsklick - Entfernen.",

    ["npcPlacer"] = "NPC-Platzierer",
    ["npcPlaced"] = "NPC erfolgreich platziert.",
    ["invalidNPCType"] = "Ungültige NPC-Art ausgewählt, wähle eine gültige aus dem Toolmenü.",
    ["npcRemoved"] = "NPC erfolgreich entfernt.",
    ["errorNotNPC"] = "Du kannst diese Tool nur zum Platzieren/Entfernen von NPCs verwenden..",
    ["npcPlacerDescription"] = "Platziert und entfernt NPCs von Bricks Servers und speichert deren Positionen. Linksklick: Platzieren | Rechtsklick: Entfernen.",
    ["npcPlacerDescriptionSmall"] = "Platziert und Entfernt NPCs von Bricks Servers.",

    ["inventory"] = "Inventar",
    ["player"] = "Spieler",
    ["drop"] = "Fallen lassen",
    ["use"] = "Benutzen",
    ["dropAll"] = "Alles fallen lassen",
    ["delete"] = "Löschen",
} )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/languages/bricks_server/polish.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "polish", {
    ["search"] = "Szukaj",
    ["invalidPlayerProfile"] = "Niewłaściwy profil gracza!",
    ["unbound"] = "ROZWIĄZANY",
    ["themes"] = "Motywy",
    ["groups"] = "Grupy",
    ["general"] = "Główne",
    ["itemWhitelisting"] = "Itemy białej listy",
    ["rarities"] = "Rarytasy",
    ["languages"] = "Języki",
    ["disabled"] = "Wyłączono",
    ["enabled"] = "Włączono",
    ["purchase"] = "Zakup",
    ["profile"] = "Profil",
    ["view"] = "Widok",
    ["admin"] = "Admin",
    ["noToolPermission"] = "Nie masz pozwolenia aby używać tego narzędzia.",
    ["settings"] = "Ustawienia",
    ["players"] = "Gracze",
    ["modules"] = "Moduły",
 
    ["userGroupEditor"] = "Edytor grup użytkowników",
    ["addNewGroup"] = "Dodaj nową grupe",
    ["newUserGroup"] = "Jaka powinna być nowa grupa?",
    ["groupName"] = "Nazwa grupy",
 
    ["custom"] = "Niestandardowe",
    ["addNew"] = "Dodaj nowe",
    ["material"] = "Materiał",
    ["directImage"] = "Wpisz URL obrazka .",
    ["default"] = "Podstawowe",
    ["selectMaterial"] = "Musisz wybrać materiał!",
 
    ["errorNoText"] = "BŁĄD: BRAK TEXTU",
    ["selectOption"] = "Wybierz opcje",
    ["selectValue"] = "Prosze wybierz wartość.",
    ["selectColor"] = "Prosze wybierz kolor.",
    ["configSaved"] = "Konfiguracja zapisana!",
    ["cmdNoPermission"] = "Nie masz uprawnień na urzycie tej komendy.",
    ["entityPosUpdated"] = "Zuaktualizowano pozycje jednostki.",
    ["noEntitiesSpawned"] = "Nie pojawiły się żadne zapisane jednostki.",
    ["xEntitiesSpawned"] = "%d zapisanych jednostek zespawnowało się.",
    ["error"] = "ERROR",
 
    ["seconds"] = "%d sekund",
    ["second"] = "%d sekunda",
    ["minutes"] = "%d minut",
    ["minute"] = "%d minuta",
    ["hours"] = "%d godzin",
    ["hour"] = "%d godzina",
 
    ["noRarity"] = "No rarity",
 
    ["config"] = "Konfiguracja",
    ["edit"] = "Edytuj",
    ["editColor"] = "Edytuj kolor",
    ["editName"] = "Edytuj nazwe",
    ["remove"] = "Usuń",
    ["name"] = "Nazwa",
    ["description"] = "Opis",
    ["model"] = "Model",
    ["icon"] = "Ikona",
    ["type"] = "Rodzaj",
    ["price"] = "Cena",
    ["group"] = "Grupa",
    ["category"] = "Kategorja",
    ["color"] = "Kolor",
    ["invalidType"] = "Nieprawidłowy rodzaj.",
    ["invalidOption"] = "Nieprawodłowa opcja.",
    ["invalidChoice"] = "Nieprawidłowy wybór.",
    ["invalidGroup"] = "Nieprawidłowa grupa.",
    ["invalidPlayer"] = "Nieprawidłowy gracz.",
    ["true"] = "PRAWDA",
    ["false"] = "FAŁSZ",
    ["noDescription"] = "Brak opisu",
    ["other"] = "inne",
    ["completed"] = "Ukończone",
    ["close"] = "Zamknij",
    ["main"] = "Menu",
 
    ["valueQuery"] = "Jak powinno wyglądać %s to?",
    ["dataValueQuery"] = "Jakim plikiem powinno to być?",
    ["newNameQuery"] = "Jakie powinno być nowe imie?",
    ["newDescriptionQuery"] = "Jaki powinien być nowy opis?",
    ["newModelQuery"] = "Jaki powinien być nowy model?",
    ["newIconQuery"] = "Jaka powinna być nowa ikona?",
    ["newColorQuery"] = "Jaki powiien być nowy kolor?",
    ["npcTypeQuery"] = "Jakiego rodzaju powinien być ten NPC?",
    ["newTypeQuery"] = "Jaki powinien być nowy rodzaj",
    ["groupRequirementQuery"] = "Jakie powinny być wymagania grupy?",
    ["levelRequirementQuery"] = "Jaki powinien być wymagany lvl?",
    ["newPriceQuery"] = "Jaka powinna być nowa cena?",
    ["newCategoryQuery"] = "Jaka powinna być now akategoria?",
 
    ["npcEditor"] = "Edytor NPC",
    ["addNPC"] = "Dodaj NPC",
    ["newNPC"] = "Nowy NPC",
 
    ["ok"] = "OK",
    ["cancel"] = "Anuluj",
    ["save"] = "Zapisz",
    ["confirm"] = "Potwierdz",
    ["nil"] = "NIL",
    ["none"] = "Żaden",
    ["selected"] = "Wybrany",
    ["unselected"] = "Nie zaznaczone",
    ["add"] = "Dodaj",
 
    ["shootyStick"] = "A shooty stick!",
    ["permanent"] = "Na stałe",
    ["tierX"] = "(Tier %d)",
    ["someDescription"] = "Opis.",
    ["invalidNPC"] = "BŁAD BRICK SERVER: Nieprawidłowy NPC",
 
    ["disconnected"] = "Rozłączono",
    ["profileView"] = "Widok profilu",
    ["loading"] = "Wczytywanie",
    ["statistics"] = "Statystyki",
    ["steamID64"] = "SteamID64",
    ["donationRank"] = "Rnga darczyńcy",
    ["staffRank"] = "Ranga personelu",
    ["currentJob"] = "Obecna praca",
    ["wallet"] = "Portfel",
    ["level"] = "Poziom",
    ["levelX"] = "Poziom %d",
    ["experience"] = "Doświadczenie",
    ["exp"] = "EXP",
    ["money"] = "Pieniądze",
    ["playerLogs"] = "Dziennik gracza",
    ["deleteLogs"] = "Usuń dziennik",
    ["xLogs"] = "%d logs",
    ["xAdminGroups"] = "%d Grup adminów",
    ["noUserGroups"] = "No Grup użytkownikó",
    ["userGroups"] = "Grupy użytkowników: %s",
    ["editUserGroups"] = "Edytuj grupy użytkowników",
    ["newGroupColor"] = "Jaki powinien być nowy kolor grupy?",
    ["newGroupName"] = "Jaka powinna być nowa nazwa grupy?",
    ["groupAlreadyExists"] = "Ta grupa już istnieje!",
    ["whitelist"] = "Biała lista",
    ["unWhitelist"] = "Usuń z białej listy",
    ["addCustom"] = "Dodaj niestandardową",
    ["entClassWhitelist"] = "Jaką klase jednostek chciałbyś wprowadzić na białą liste?",
    ["entClassAlreadyOnList"] = "Ta klasa jednostek jest już na liscie!",
    ["changesServerRestart"] = "Niektóre zmiany nie będą działały do póki nie zresetujesz serwera!",
    ["comingSoon"] = "Zaraz będzie!",
    ["features"] = "CECHY",
    ["addNewRarity"] = "Dodaj nową rzadkość",
    ["newRarity"] = "Nowa rzadkosć",
    ["needToAddRarity"] = "Musisz pierw dodać rzadkość przedmiotu!",
    ["whatRarityItem"] = "Jaką rzadkość powinien mieć ten przedmiot?",
    ["invalidRarity"] = "Niepoprawna rzadkośc.",
    ["rarityAlreadyExists"] = "Rzadkość z tym imieniem już egzystuje!",
    ["themeColorX"] = "Motyw - Kolor %d",
    ["themeTextColor"] = "Motyw - Kolor textu",
    ["presetAccents"] = "Gotowe akcenty",
    ["presetBackgrounds"] = "Gotowe tła",
    ["resetToBaseThemes"] = "Zresetuj bazowy motyw",
    ["resetToCurrentThemes"] = "Zresetuj bazowe motywy",
    ["toggle"] = "Przełącznik",
    ["menu"] = "Menu",
    ["emptyValue"] = "PUSTA WARTOSC",
    ["newValueQuery"] = "Jaka powinna być nowa wartość?",
    ["pressKey"] = "Wciśnij klawisz",
 
    ["entityPlacer"] = "Umieszczacz jednostek",
    ["invalidEntityType"] = "Nieprawidłowy rodzaj jednostki, wybierz odpowiednią z menu narzędzi.",
    ["entityPlaced"] = "Jednostka pomyśłnie umieszczona.",
    ["entityRemoved"] = "Jednostka pomyślnie usunieta.",
    ["canOnlyUseToolEntity"] = "Możesz używać tego narzędzia tylko do przesuwania/tworzenia jednostek.",
    ["entityType"] = "Rodzaj jednostki",
    ["entityPlacerDescription"] = "Umieszczaj i usuwaj jednostki z serwerów Brick i zapisuj ich pozycje. Lewyprzycisk - umieść. Prawyprzycisk - usuń.",
    ["entityPlacerDescriptionSmall"] = "Umieszczaj i usuwaj jednostki",
    ["entityPlacerInstructions"] = "Lewyprzycisk - umieść, Prawyprzycisk - usuń.",
 
    ["npcPlacer"] = "Umiezczacz NPC",
    ["npcPlaced"] = "NPC ustawiony.",
    ["invalidNPCType"] = "Nieprawidłowy rodzaj NPC, wybierz włąściwy z menu narzędzi.",
    ["npcRemoved"] = "NPC usunięty.",
    ["errorNotNPC"] = "Możesz używać tego narzędzia tylko do usuwania/tworzenia NPC.",
    ["npcPlacerDescription"] = "Umieszczaj i usuwaj NPC z serweró Brick, Lewyprzycisk - umieśc, Prawyprzycisk - usuń.",
    ["npcPlacerDescriptionSmall"] = "Umieszczaj i usuwaj NPC z serweró Brick's.",
 
    ["inventory"] = "Ekwipunek",
    ["player"] = "Gracz",
    ["drop"] = "Wyrzuć",
    ["use"] = "Użyj",
    ["dropAll"] = "Wyrzuć wszystko",
    ["delete"] = "Usuń",
} )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/languages/bricks_server/russian.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "russian", {
    ["search"] = "Поиск",
    ["invalidPlayerProfile"] = "Запрошен неверный профиль игрока!",
    ["unbound"] = "НЕ ПРИВЯЗАН",
    ["themes"] = "Темы",
    ["groups"] = "Группы",
    ["general"] = "Основное",
    ["itemWhitelisting"] = "Белый список предметов",
    ["rarities"] = "Раритеты",
    ["languages"] = "Языки",
    ["disabled"] = "Отключено",
    ["enabled"] = "Включено",
    ["purchase"] = "Купить",
    ["profile"] = "Профиль",
    ["view"] = "Посмотреть",
    ["admin"] = "АДМИН",
    ["noToolPermission"] = "Нет прав.",
    ["settings"] = "Настройки",
    ["players"] = "Игроки",
    ["modules"] = "Модули",

    ["userGroupEditor"] = "Редактор групп пользователей",
    ["addNewGroup"] = "Добавить новую группу",
    ["newUserGroup"] = "Какой должна быть новая группа пользователей?",
    ["groupName"] = "Название",

    ["custom"] = "Свое",
    ["addNew"] = "Добавить новую",
    ["material"] = "Материал",
    ["directImage"] = "Введите URL прямого изображения ниже.",
    ["default"] = "Стандарт",
    ["selectMaterial"] = "Вы должны выбрать материал!",

    ["errorNoText"] = "ОШИБКА: НЕТ ТЕКСТА",
    ["selectOption"] = "Выберите опцию",
    ["selectValue"] = "Выберите значение.",
    ["selectColor"] = "Выберите цвет.",
    ["configSaved"] = "Конфиг сохранен!",
    ["cmdNoPermission"] = "Нет прав.",
    ["entityPosUpdated"] = "Позиция entity сохранена.",
    ["noEntitiesSpawned"] = "Нет сохраненных entities.",
    ["xEntitiesSpawned"] = "%d сохранил entities где был заспавнен.",
    ["error"] = "ERROR",

    ["seconds"] = "%d секунд",
    ["second"] = "%d секунда",
    ["minutes"] = "%d минуты",
    ["minute"] = "%d минута",
    ["hours"] = "%d часы",
    ["hour"] = "%d час",

    ["noRarity"] = "Нет редкости",

    ["config"] = "Настройки [Конфиг]",
    ["edit"] = "Изменить",
    ["editColor"] = "Изменить цвет",
    ["editName"] = "Изменить название",
    ["remove"] = "Удалить",
    ["name"] = "Название",
    ["description"] = "Описание",
    ["model"] = "Модель",
    ["icon"] = "Значек",
    ["type"] = "Тип",
    ["price"] = "Стоимость",
    ["group"] = "Группа",
    ["category"] = "Категория",
    ["color"] = "Цвет",
    ["invalidType"] = "Неверный тип.",
    ["invalidOption"] = "Неверная опция.",
    ["invalidChoice"] = "Неверный выбор.",
    ["invalidGroup"] = "Неверная группа.",
    ["invalidPlayer"] = "Неверный игрок.",
    ["true"] = "ВКЛ",
    ["false"] = "ВЫКЛ",
    ["noDescription"] = "Нет описания",
    ["other"] = "Остальное",
    ["completed"] = "Выполнено",
    ["close"] = "Закрыть",
    ["main"] = "Меню",
    
    ["valueQuery"] = "Что следует %s?",
    ["dataValueQuery"] = "Какие данные должны это?",
    ["newNameQuery"] = "Что следует новому имени?",
    ["newDescriptionQuery"] = "Что следует новому описанию?",
    ["newModelQuery"] = "Что следует новой моделе?",
    ["newIconQuery"] = "Что следует новой иконке?",
    ["newColorQuery"] = "Что следует новому цвету?",
    ["npcTypeQuery"] = "Какой тип этого NPC?",
    ["newTypeQuery"] = "Что следует типу",
    ["groupRequirementQuery"] = "Что следует требованиям группы?",
    ["levelRequirementQuery"] = "Что следует уровню группы?",
    ["newPriceQuery"] = "Что следует новой стоимости?",
    ["newCategoryQuery"] = "Что следует новой категории?",

    ["npcEditor"] = "Настройка NPC [Editor]",
    ["addNPC"] = "Добавить NPC",
    ["newNPC"] = "Новый NPC",

    ["ok"] = "OK",
    ["cancel"] = "Отмена",
    ["save"] = "Сохранить",
    ["confirm"] = "Подтвердить",
    ["nil"] = "NIL",
    ["none"] = "Ничего",
    ["selected"] = "Выбрано",
    ["unselected"] = "Не выбрано",
    ["add"] = "Добавить",

    ["shootyStick"] = "Стрелка!",
    ["permanent"] = "Вечная",
    ["tierX"] = "(Уровень %d)",
    ["someDescription"] = "Некоторое описание.",
    ["invalidNPC"] = "BRICKS SERVER ERROR: Неверный NPC",

    ["disconnected"] = "Отключился",
    ["profileView"] = "Просмотр профиля",
    ["loading"] = "Загрузка",
    ["statistics"] = "Статистика",
    ["steamID64"] = "SteamID64",
    ["donationRank"] = "Рейтинг пожертвований",
    ["staffRank"] = "Рейтинг персонала",
    ["currentJob"] = "Текущее место работы",
    ["wallet"] = "Бумажник",
    ["level"] = "Уровень",
    ["levelX"] = "Уровень %d",
    ["experience"] = "ОПЫТ",
    ["exp"] = "EXP",
    ["money"] = "Деньги",
    ["playerLogs"] = "Логи игрока",
    ["deleteLogs"] = "Удалить логи",
    ["xLogs"] = "%d логи",
    ["xAdminGroups"] = "%d Админ группы",
    ["noUserGroups"] = "Нет групп пользователей",
    ["userGroups"] = "Группы пользователей: %s",
    ["editUserGroups"] = "Изменить группы пользователей",
    ["newGroupColor"] = "Что следует новому цвету группу?",
    ["newGroupName"] = "Какое название новой группы?",
    ["groupAlreadyExists"] = "Эта группа уже существует!",
    ["whitelist"] = "Белый список",
    ["unWhitelist"] = "Искл. из белого списка",
    ["addCustom"] = "Добавить свое",
    ["entClassWhitelist"] = "Какой класс сущностей вы бы хотели добавить в белый список?",
    ["entClassAlreadyOnList"] = "Этот класс сущностей уже есть в списке!",
    ["changesServerRestart"] = "Некоторые изменения не вступят в силу, пока сервер не будет перезагружен!",
    ["comingSoon"] = "Скоро!",
    ["features"] = "ФУНКЦИИ",
    ["addNewRarity"] = "Добавить новый раритет",
    ["newRarity"] = "Новый раритет",
    ["needToAddRarity"] = "Вы должны сначала добавить тип редкости!",
    ["whatRarityItem"] = "Какой редкости стоит этот предмет?",
    ["invalidRarity"] = "Неверная редкость.",
    ["rarityAlreadyExists"] = "Редкость с таким названием уже существует!",
    ["themeColorX"] = "Тема - Цвет %d",
    ["themeTextColor"] = "Тема - Цвет текста",
    ["presetAccents"] = "Предустановленные акценты",
    ["presetBackgrounds"] = "Предустановленные фоны",
    ["resetToBaseThemes"] = "Сбросить тему к стандарту",
    ["resetToCurrentThemes"] = "Сброс к текущим темам",
    ["toggle"] = "Включить",
    ["menu"] = "Меню",
    ["emptyValue"] = "Пустое значение",
    ["newValueQuery"] = "Что следует пустому значению?",
    ["pressKey"] = "НАЖМИТЕ НА A",

    ["entityPlacer"] = "Спавн нового Entity",
    ["invalidEntityType"] = "Неверный тип объекта, выберите правильный из меню инструментов.",
    ["entityPlaced"] = "Объект успешно размещен.",
    ["entityRemoved"] = "Сущность успешно удалена.",
    ["canOnlyUseToolEntity"] = "Вы можете использовать этот инструмент только для удаления или создания объекта.",
    ["entityType"] = "Entity Тип",
    ["entityPlacerDescription"] = "Размещает и удаляет объекты с сервера Bricks и сохраняет их позиции. Левый щелчок - место. Правый клик - удалить.",
    ["entityPlacerDescriptionSmall"] = "Размещает и удаляет объекты",
    ["entityPlacerInstructions"] = "Левый клик - разместить, правый клик - удалить.",

    ["npcPlacer"] = "Установка NPC",
    ["npcPlaced"] = "NPC успешно размещен.",
    ["invalidNPCType"] = "Неверный тип NPC, выберите правильный из меню инструментов.",
    ["npcRemoved"] = "NPC успешно удален.",
    ["errorNotNPC"] = "Вы можете использовать этот инструмент только для удаления или создания NPC.",
    ["npcPlacerDescription"] = "Размещает и удаляет NPC с сервера Bricks. Щелкните левой кнопкой мыши - поместите, щелкните правой кнопкой мыши - удалите.",
    ["npcPlacerDescriptionSmall"] = "Размещает и удаляет NPC с сервера Brick.",

    ["inventory"] = "Инвентарь",
    ["player"] = "Игрок",
    ["drop"] = "Выбросить",
    ["use"] = "Использовать",
    ["dropAll"] = "Выбросить все",
    ["delete"] = "Удалить",
} )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/languages/bricks_server/turkish.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "turkish", {
    ["search"] = "Ara",
    ["invalidPlayerProfile"] = "Geçersiz oyuncu profili aratıldı!",
    ["unbound"] = "SERBEST",
    ["themes"] = "TEMALAR",
    ["groups"] = "GrUPLAR",
    ["general"] = "Genel",
    ["itemWhitelisting"] = "Eşya Beyaz Listeleme",
    ["rarities"] = "Enderlikler",
    ["languages"] = "Diller",
    ["disabled"] = "Deaktif",
    ["enabled"] = "Aktif",
    ["purchase"] = "Satın Al",
    ["profile"] = "Profil",
    ["view"] = "Görüntüle",
    ["admin"] = "Admin",
    ["noToolPermission"] = "Bu aleti kullanmaya yetkiniz yok.",
    ["settings"] = "Ayarlar",
    ["players"] = "Oyuncular",
    ["modules"] = "Modüller",

    ["userGroupEditor"] = "Kullanıcı Grup Düzenleyicisi",
    ["addNewGroup"] = "Yeni grup ekle",
    ["newUserGroup"] = "Yeni kullanıcı grubu ne olsun?",
    ["groupName"] = "GrupAdı",

    ["custom"] = "Özel",
    ["addNew"] = "Yeni ekle",
    ["material"] = "Materyal",
    ["directImage"] = "Aşağıya resim URL'si yerleştirin.",
    ["default"] = "Varsayılan",
    ["selectMaterial"] = "Bir materyal seçmen lazım!",

    ["errorNoText"] = "HATA: METİN YOK",
    ["selectOption"] = "Bir ayar seçin",
    ["selectValue"] = "Bir değer seçin.",
    ["selectColor"] = "Bir renk seçin.",
    ["configSaved"] = "Konfig kaydedildi!",
    ["cmdNoPermission"] = "Bu komutu kullanmaya iznin yok.",
    ["entityPosUpdated"] = "Varlık pozisyonları kaydedildi.",
    ["noEntitiesSpawned"] = "Kaydedilmiş hiçbir varlık çıkartılmadı.",
    ["xEntitiesSpawned"] = "%d çıkartılan varlıkları kaydetti.",
    ["error"] = "Hata",

    ["seconds"] = "%d saniye",
    ["second"] = "%d saniye",
    ["minutes"] = "%d dakika",
    ["minute"] = "%d dakika",
    ["hours"] = "%d saat",
    ["hour"] = "%d saat",

    ["noRarity"] = "Nadir değil",

    ["config"] = "Konfig",
    ["edit"] = "Düzenle",
    ["editColor"] = "Rengi Düzenle",
    ["editName"] = "İsim Düzenle",
    ["remove"] = "Kaldır",
    ["name"] = "İsim",
    ["description"] = "Açıklama",
    ["model"] = "Model",
    ["icon"] = "İkon",
    ["type"] = "Tür",
    ["price"] = "Ücret",
    ["group"] = "Grup",
    ["category"] = "Kategori",
    ["color"] = "Renk",
    ["invalidType"] = "Geçersiz tür.",
    ["invalidOption"] = "Geçersiz ayar.",
    ["invalidChoice"] = "Geçersiz seçenek.",
    ["invalidGroup"] = "Geçersiz grup.",
    ["invalidPlayer"] = "Geçersiz oyuncu.",
    ["true"] = "DOĞRU",
    ["false"] = "YANLIŞ",
    ["noDescription"] = "Açıklama bulunmamakta",
    ["other"] = "Diğer",
    ["completed"] = "Tamamlandı",
    ["close"] = "Kapat",
    ["main"] = "Ana Sayfa",
    
    ["valueQuery"] = "%s ne olmalı?",
    ["dataValueQuery"] = "Bu hangi veri olmalı?",
    ["newNameQuery"] = "Yeni isim ne olsun?",
    ["newDescriptionQuery"] = "Yeni açıklama ne olsun?",
    ["newModelQuery"] = "Yeni model ne olsun?",
    ["newIconQuery"] = "Yeni ikon ne olsun?",
    ["newColorQuery"] = "Yeni renk ne olsun?",
    ["npcTypeQuery"] = "Bu NPC ne tür olsn?",
    ["newTypeQuery"] = "Yeni tür ne olsun",
    ["groupRequirementQuery"] = "Grup gereksinimleri ne olsun?",
    ["levelRequirementQuery"] = "Seviye gereksinimleri ne olsun?",
    ["newPriceQuery"] = "Yeni ücreti ne olsun?",
    ["newCategoryQuery"] = "Yeni kategori ne olsun?",
    ["npcType"] = "NPC Türü",

    ["npcEditor"] = "NPC Düzenleyicisi",
    ["addNPC"] = "NPC Ekle",
    ["newNPC"] = "Yeni NPC",

    ["ok"] = "TAMAM",
    ["cancel"] = "İptal",
    ["save"] = "Kaydet",
    ["confirm"] = "Onayla",
    ["nil"] = "NIL",
    ["none"] = "Yok",
    ["selected"] = "Seçilmiş",
    ["unselected"] = "Seçilmemiş",
    ["add"] = "Ekle",

    ["shootyStick"] = "Bir sopa!",
    ["permanent"] = "Kalıcı",
    ["tierX"] = "(Aşama %d)",
    ["someDescription"] = "Açıklama.",
    ["invalidNPC"] = "BRICKS SUNUCU HATASI: Geçersiz NPC",

    ["disconnected"] = "Bağlantı Kesildi",
    ["profileView"] = "Profili Görüntüle",
    ["loading"] = "Yükleniyor",
    ["statistics"] = "İstatistikler",
    ["steamID64"] = "SteamID64",
    ["donationRank"] = "Bağışçı Rütbesi",
    ["staffRank"] = "Yetkili Rütbesi",
    ["currentJob"] = "Şu anki Meslek",
    ["wallet"] = "Cüzdan",
    ["level"] = "Seviye",
    ["levelX"] = "Seviye %d",
    ["experience"] = "Tecrübe",
    ["exp"] = "TP",
    ["money"] = "Para",
    ["playerLogs"] = "Oyuncu Kayıtları",
    ["deleteLogs"] = "Kayıtları sil",
    ["xLogs"] = "%d'nın kayıtları",
    ["xAdminGroups"] = "%d Admin Grupları",
    ["noUserGroups"] = "Hiçbir kullanıcı grubu bulunamadı",
    ["userGroups"] = "Kullanıcı Grubu: %s",
    ["editUserGroups"] = "Kullanıcı Kruplarını Düzenle",
    ["newGroupColor"] = "Yeni grup rengi ne olsun?",
    ["newGroupName"] = "Yeni grup ismi ne olsun?",
    ["groupAlreadyExists"] = "Bu grup zaten bulunmakta!",
    ["whitelist"] = "Beyaz Liste",
    ["unWhitelist"] = "Beyaz Listeden Çıkar",
    ["addCustom"] = "Özel Ekle",
    ["entClassWhitelist"] = "Hangi varlık sınıfını beyaz listeye almak istiyorsun?",
    ["entClassAlreadyOnList"] = "Bu valrık sınıfı zaten beyaz listede!",
    ["changesServerRestart"] = "Sunucu tekrardan başlatılıncaya kadar değişimler uygulanmayacak!",
    ["comingSoon"] = "Çok Yakında!",
    ["features"] = "OZELLIKLER",
    ["addNewRarity"] = "Yeni bir enderlik ekle",
    ["newRarity"] = "Yeni Enderlik",
    ["needToAddRarity"] = "İlk başta enderlik türü eklemen lazım!",
    ["whatRarityItem"] = "Bu eşya hangi enderlikte olsun?",
    ["invalidRarity"] = "Geçersiz Enderlik.",
    ["rarityAlreadyExists"] = "Bu isime sahip bir enderlik bulunmakta!",
    ["themeColorX"] = "Tema - Renk %d",
    ["themeTextColor"] = "Tema - Yazı Rengi",
    ["presetAccents"] = "Önceden Ayarlanmış Aksanlar",
    ["presetBackgrounds"] = "Önceden Ayarlanmış Arka Planlar",
    ["resetToBaseThemes"] = "Ana temaları sıfırla",
    ["resetToCurrentThemes"] = "Şimdiki temaları sıfırla",
    ["toggle"] = "Toggle",
    ["menu"] = "Menü",
    ["emptyValue"] = "BOŞ DEĞER",
    ["newValueQuery"] = "Yeni değer ne olsun?",
    ["pressKey"] = "BİR TUŞA BAS",

    ["entityPlacer"] = "Varlık Yerleştiricisi",
    ["invalidEntityType"] = "Geçersiz varlık türü, aletler menüsünden geçerli bir tür seç.",
    ["entityPlaced"] = "Varlık başarıyla yerleştirildi.",
    ["entityRemoved"] = "Varlık başarıyla kaldırıldı.",
    ["canOnlyUseToolEntity"] = "Bu alet sadece bir varlığı kaldırıp/oluşturmak için kullanabilirsin.",
    ["entityType"] = "Varlık Türü",
    ["entityPlacerDescription"] = "Sunucuya varlık yerleştirip kaldırmanı sağlar. Sol Tık - yerleştir. Sağ Tık - kaldır.",
    ["entityPlacerDescriptionSmall"] = "Varlıkları yerleştirip kaldırır",
    ["entityPlacerInstructions"] = "Sol Tık - yerleştir, Sağ Tık - kaldır.",

    ["npcPlacer"] = "NPC Yerleştiricisi",
    ["npcPlaced"] = "NPC başarıyla yerleştirildi.",
    ["invalidNPCType"] = "Geçersiz NPC türü, aletler menüsünden geçerli bir alet seçin.",
    ["npcRemoved"] = "NPC kaldırıldı.",
    ["errorNotNPC"] = "Bu aleti sadece NPC kaldırıp/oluşturmanı sağlar.",
    ["npcPlacerDescription"] = "PSunucudan NPC kaldırıp yerleştirmeni sağlar, Sol Tık - yerleştir, Sağ Tık - kaldır.",
    ["npcPlacerDescriptionSmall"] = "Sunucudan NPC kaldırıp eklemeni sağlar.",

    ["inventory"] = "Envanter",
    ["player"] = "Oyuncu",
    ["drop"] = "Bırak",
    ["use"] = "Kullan",
    ["dropAll"] = "Hepsini Bırak",
    ["delete"] = "Kaldır",
} )]=])
A("addons/lib_bricks_framework/lua/","bricks_server/languages/bricks_server/ukrainian.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "ukrainian", {
    ["search"] = "Знайти",
    ["invalidPlayerProfile"] = "Запрошен неверний профиль игрока!",
    ["unbound"] = "НЕ ЗВЯЗАН",
    ["themes"] = "Теми",
    ["groups"] = "Группи",
    ["general"] = "Основне",
    ["itemWhitelisting"] = "Белий список предметов",
    ["rarities"] = "Раритети",
    ["languages"] = "Мови",
    ["disabled"] = "Вiдключено",
    ["enabled"] = "Вмикнуто",
    ["purchase"] = "Купити",
    ["profile"] = "Профиль",
    ["view"] = "Переглянуты",
    ["admin"] = "AДМIН",
    ["noToolPermission"] = "Нема прав.",
    ["settings"] = "Налаштуваня",
    ["players"] = "Iгроки",
    ["modules"] = "Модулi",

    ["userGroupEditor"] = "Редактор групп iгроков",
    ["addNewGroup"] = "Добавить новую группу",
    ["newUserGroup"] = "Какой должна бить новая группа iгроков?",
    ["groupName"] = "Название",

    ["custom"] = "Свое",
    ["addNew"] = "Добавить новую",
    ["material"] = "Материал",
    ["directImage"] = "Введите URL прямого iзображения ниже.",
    ["default"] = "Стандарт",
    ["selectMaterial"] = "Ви должни вибрать материал!",

    ["errorNoText"] = "ПОМИЛКА: НЕМА ТЕКСТА",
    ["selectOption"] = "Виберите опцiю",
    ["selectValue"] = "Виберите значенiе.",
    ["selectColor"] = "Виберите цвет.",
    ["configSaved"] = "Конфиг сохраненено!",
    ["cmdNoPermission"] = "Нема прав.",
    ["entityPosUpdated"] = "Позицiя entity сохранена.",
    ["noEntitiesSpawned"] = "Нет сохраненних entities.",
    ["xEntitiesSpawned"] = "%d сохранил entities где бил заспавнен.",
    ["error"] = "ERROR",

    ["seconds"] = "%d секунд",
    ["second"] = "%d секунда",
    ["minutes"] = "%d хвилин",
    ["minute"] = "%d хвилини",
    ["hours"] = "%d години",
    ["hour"] = "%d година",

    ["noRarity"] = "Нема редкости",

    ["config"] = "Налаштуваня [Конфиг]",
    ["edit"] = "iзменить",
    ["editColor"] = "iзменить цвет",
    ["editName"] = "iзменить название",
    ["remove"] = "Видалити",
    ["name"] = "Название",
    ["description"] = "Описание",
    ["model"] = "Модель",
    ["icon"] = "Значек",
    ["type"] = "Тiп",
    ["price"] = "Стоимость",
    ["group"] = "Группа",
    ["category"] = "Категорiя",
    ["color"] = "Цвет",
    ["invalidType"] = "Неверний тип.",
    ["invalidOption"] = "Неверна опция.",
    ["invalidChoice"] = "Неверний вибор.",
    ["invalidGroup"] = "Неверная группа.",
    ["invalidPlayer"] = "Неверний игрок.",
    ["true"] = "ВКЛ",
    ["false"] = "ВиКЛ",
    ["noDescription"] = "Нет описания",
    ["other"] = "Остальное",
    ["completed"] = "Виполнено",
    ["close"] = "Закрити",
    ["main"] = "Меню",
    
    ["valueQuery"] = "Що следует %s?",
    ["dataValueQuery"] = "Какие данние должни это?",
    ["newNameQuery"] = "Що следует новому имени?",
    ["newDescriptionQuery"] = "Що следует новому описанию?",
    ["newModelQuery"] = "Що следует новой моделе?",
    ["newIconQuery"] = "Що следует новой иконке?",
    ["newColorQuery"] = "Що следует новому цвету?",
    ["npcTypeQuery"] = "Какой тип этого NPC?",
    ["newTypeQuery"] = "Що следует типу",
    ["groupRequirementQuery"] = "Що следует требованиям группи?",
    ["levelRequirementQuery"] = "Що следует уровню группи?",
    ["newPriceQuery"] = "Що следует новой стоимости?",
    ["newCategoryQuery"] = "Що следует новой категории?",

    ["npcEditor"] = "Настройка NPC [Editor]",
    ["addNPC"] = "Добавить NPC",
    ["newNPC"] = "Новий NPC",

    ["ok"] = "OK",
    ["cancel"] = "Отмена",
    ["save"] = "Сохранить",
    ["confirm"] = "Подтвердить",
    ["nil"] = "NIL",
    ["none"] = "Ничего",
    ["selected"] = "Вибрано",
    ["unselected"] = "Не вибрано",
    ["add"] = "Добавить",

    ["shootyStick"] = "Стрелка!",
    ["permanent"] = "Вечная",
    ["tierX"] = "(Уровень %d)",
    ["someDescription"] = "Некоторое описание.",
    ["invalidNPC"] = "BRICKS SERVER ERROR: Неверний NPC",

    ["disconnected"] = "Отключился",
    ["profileView"] = "Просмотр профиля",
    ["loading"] = "Загрузка",
    ["statistics"] = "Статистика",
    ["steamID64"] = "SteamID64",
    ["donationRank"] = "Рейтинг пожертвований",
    ["staffRank"] = "Рейтинг персонала",
    ["currentJob"] = "Текущее место работи",
    ["wallet"] = "Бумажник",
    ["level"] = "Уровень",
    ["levelX"] = "Уровень %d",
    ["experience"] = "ОПиТ",
    ["exp"] = "EXP",
    ["money"] = "Деньги",
    ["playerLogs"] = "Логи игрока",
    ["deleteLogs"] = "Видалити логи",
    ["xLogs"] = "%d логи",
    ["xAdminGroups"] = "%d Админ группи",
    ["noUserGroups"] = "Нет групп iгроков",
    ["userGroups"] = "Группи iгроков: %s",
    ["editUserGroups"] = "iзменить группи iгроков",
    ["newGroupColor"] = "Що следует новому цвету группу?",
    ["newGroupName"] = "Какое название новой группи?",
    ["groupAlreadyExists"] = "Эта группа уже существует!",
    ["whitelist"] = "Белий список",
    ["unWhitelist"] = "Искл. iз белого списка",
    ["addCustom"] = "Добавить свое",
    ["entClassWhitelist"] = "Какой класс сущностей ви би хотели добавить в белий список?",
    ["entClassAlreadyOnList"] = "Этот класс сущностей уже есть в списке!",
    ["changesServerRestart"] = "Некоторие iзменения не вступят в силу, пока сервер не будет перезагружен!",
    ["comingSoon"] = "Скоро!",
    ["features"] = "ФУНКЦИИ",
    ["addNewRarity"] = "Добавить новий раритет",
    ["newRarity"] = "Новий раритет",
    ["needToAddRarity"] = "Ви должни сначала добавить тип редкости!",
    ["whatRarityItem"] = "Какой редкости стоит этот предмет?",
    ["invalidRarity"] = "Неверная редкость.",
    ["rarityAlreadyExists"] = "Редкость с таким названием уже существует!",
    ["themeColorX"] = "Тема - Цвет %d",
    ["themeTextColor"] = "Тема - Цвет текста",
    ["presetAccents"] = "Предустановленние акценти",
    ["presetBackgrounds"] = "Предустановленние фони",
    ["resetToBaseThemes"] = "Сбросить тему к стандарту",
    ["resetToCurrentThemes"] = "Сброс к текущим темам",
    ["toggle"] = "Включить",
    ["menu"] = "Меню",
    ["emptyValue"] = "Пустое значение",
    ["newValueQuery"] = "Що следует пустому значению?",
    ["pressKey"] = "НАЖМИТЕ НА A",

    ["entityPlacer"] = "Спавн нового Entity",
    ["invalidEntityType"] = "Неверний тип объекта, виберите правильний iз меню инструментов.",
    ["entityPlaced"] = "Объект успешно размещен.",
    ["entityRemoved"] = "Сущность успешно удалена.",
    ["canOnlyUseToolEntity"] = "Ви можете Iспользовати этот инструмент только для удаления или создания объекта.",
    ["entityType"] = "Entity Тип",
    ["entityPlacerDescription"] = "Размещает и удаляет объекти с сервера Bricks и сохраняет их позиции. Левий щелчок - место. Правий клик - Видалити.",
    ["entityPlacerDescriptionSmall"] = "Размещает и удаляет объекти",
    ["entityPlacerInstructions"] = "Левий клик - разместить, правий клик - Видалити.",

    ["npcPlacer"] = "Установка NPC",
    ["npcPlaced"] = "NPC успешно размещен.",
    ["invalidNPCType"] = "Неверний тип NPC, виберите правильний iз меню инструментов.",
    ["npcRemoved"] = "NPC успешно удален.",
    ["errorNotNPC"] = "Ви можете Iспользовати этот инструмент только для удаления или создания NPC.",
    ["npcPlacerDescription"] = "Размещает и удаляет NPC с сервера Bricks. Щелкните левой кнопкой миши - поместите, щелкните правой кнопкой миши - удалите.",
    ["npcPlacerDescriptionSmall"] = "Размещает и удаляет NPC с сервера Brick.",

    ["inventory"] = "Iнвентар",
    ["player"] = "Iгрок",
    ["drop"] = "Вибросити",
    ["use"] = "Iспользовати",
    ["dropAll"] = "Вибросити все",
    ["delete"] = "Видалити",
} )]=])

