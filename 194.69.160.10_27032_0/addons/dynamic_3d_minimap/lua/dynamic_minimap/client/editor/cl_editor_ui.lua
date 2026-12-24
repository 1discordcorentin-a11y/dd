-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/editor/cl_editor_ui.lua
local DM = DynamicMinimap
local Util = DM.Util
local L = DM.L

local Editor = DM.Editor
local S = Editor.State

local reopen = Editor.IsOpen and Editor.IsOpen()
if Editor.DestroyUI then Editor.DestroyUI() end

local TOP_H     = 56
local RAIL_W    = 56
local PROPS_W   = 304
local HINT_H    = 32
local HEADER_H  = 36

if not DM.UIStyle then include( "dynamic_minimap/client/ui/cl_style.lua" ) end
local Style = DM.UIStyle
local C = Style.Colors
local COL_EDGE, COL_LINE = C.outline, C.outline
local COL_PANEL, COL_HEADER, COL_FIELD = C.panel, C.header, C.field
local COL_ROW, COL_TEXT, COL_DIM = C.row, C.text, C.textDim
local COL_ACCENT, COL_ACTIVE, COL_HOVER = C.accent, C.active, C.hover
local COL_ACCENT_HOVER = C.accentHover

local AXIS_TAB = 16

local AXIS = {
	{ name = "X", color = Color( 224, 96, 96 ) },
	{ name = "Y", color = Color( 116, 202, 116 ) },
	{ name = "Z", color = Color( 104, 158, 236 ) },
}

local ui = nil
local paint = { active = false, remove = false }
local marquee = { active = false, x0 = 0, y0 = 0, x1 = 0, y1 = 0, add = false }
local look = { pending = false, x = 0, y = 0, spaceWasDown = false }
local hoverRec = nil
local lastPropsKey = nil

local TOOL_NAME = {
	[DM.TOOL.MOVE]   = "MOVE",
	[DM.TOOL.ROTATE] = "ROTATE",
	[DM.TOOL.SCALE]  = "SCALE",
	[DM.TOOL.ROAD]   = "ROAD",
	[DM.TOOL.TINT]   = "TINT",
	[DM.TOOL.COLOR]  = "COLOUR",
}

local TOOL_HINTS = {
	[DM.TOOL.MOVE] = {
		{ keys = { "LMB" }, text = "drag an axis arrow" },
		{ keys = { "CTRL" }, text = "snap" },
		{ keys = { "F" }, text = "focus" },
	},
	[DM.TOOL.ROTATE] = {
		{ keys = { "LMB" }, text = "drag the ring" },
		{ keys = { "CTRL" }, text = "snap" },
	},
	[DM.TOOL.SCALE] = {
		{ keys = { "LMB" }, text = "drag the handle" },
		{ keys = { "CTRL" }, text = "snap" },
	},
	[DM.TOOL.ROAD] = {
		{ keys = { "LMB" }, text = "select / click again to drop" },
		{ keys = { "ALT", "LMB" }, text = "box select" },
		{ keys = { "RMB" }, text = "road menu" },
	},
	[DM.TOOL.TINT] = {
		{ keys = { "LMB" }, text = "select / click again to drop" },
		{ keys = { "ALT", "LMB" }, text = "box select" },
	},
	[DM.TOOL.COLOR] = {
		{ keys = { "LMB" }, text = "select / click again to drop" },
		{ keys = { "ALT", "LMB" }, text = "box select" },
	},
}

local COMMON_HINTS = {
	{ keys = { "RMB" }, text = "look / menu" },
	{ keys = { "MMB" }, text = "move camera" },
	{ keys = { "WHEEL" }, text = "zoom" },
	{ keys = { "W", "A", "S", "D" }, text = "move" },
	{ keys = { "TAB" }, text = "mode" },
	{ keys = { "ESC" }, text = "deselect" },
}

local RAIL = {
	{ caption = "tool", items = {
		{ tool = DM.TOOL.MOVE, label = "MOVE" },
		{ tool = DM.TOOL.ROTATE, label = "ROTATE" },
		{ tool = DM.TOOL.SCALE, label = "SCALE" },
	} },
	{ caption = "create", items = {
		{ action = "add", label = "ADD" },
		{ action = "duplicate", label = "DUPLICATE" },
		{ action = "delete", label = "DELETE" },
	} },
	{ caption = "display", items = {
		{ tool = DM.TOOL.TINT, label = "TINT" },
		{ tool = DM.TOOL.COLOR, label = "COLOR" },
		{ tool = DM.TOOL.ROAD, label = "ROAD" },
		{ action = "hide", label = "HIDE" },
		{ action = "isolate", label = "ISOLATE", toggle = function() return S.isolate end },
		{ action = "showall", label = "SHOW ALL" },
	} },
	{ caption = "view", items = {
		{ action = "focus", label = "FOCUS" },
		{ action = "panel", label = "PROPERTIES", toggle = function() return S.showPanel end },
		{ action = "outliner", label = "OUTLINER", toggle = function() return S.showOutliner end },
		{ action = "cutaway", label = "CUTAWAY", toggle = function() return S.cutaway end },
		{ action = "flycam", label = "FLY CAM", toggle = function() return Editor.Cam.mode == "fly" end },
		{ action = "layers", label = "LAYERS" },
	} },
}

local function theme() return DM.Themes.GetActive() end
local function accentColour() return COL_ACCENT end

local caption = Style.Caption

local function panelChrome( panel, w, h )
	surface.SetDrawColor( COL_PANEL )
	surface.DrawRect( 0, 0, w, h )
	if panel.dmTitle then
		surface.SetDrawColor( COL_HEADER )
		surface.DrawRect( 0, 0, w, HEADER_H )
		draw.SimpleText( caption( panel.dmTitle ), "DM_EditorHeading", 16, HEADER_H * 0.5,
			COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		surface.SetDrawColor( COL_LINE )
		surface.DrawRect( 0, HEADER_H - 1, w, 1 )
	end
	surface.SetDrawColor( COL_EDGE )
	surface.DrawOutlinedRect( 0, 0, w, h, 1 )
end

local function makePanel( parent, title, wide )
	local panel = vgui.Create( "DPanel", parent )
	panel.dmTitle = title
	panel.Paint = panelChrome
	if wide then panel:SetWide( wide ) end
	return panel
end

local skinScroll = Style.Scroll
local fitText = Style.FitText

local function flatButton( parent, text, onClick, isActive, tall, literal )
	text = literal and text or caption( text )
	local button = vgui.Create( "DButton", parent )
	button:SetText( "" )
	button:SetTall( tall or 30 )
	button:SetTooltip( text )
	button.DoClick = function()
		surface.PlaySound( "ui/buttonclick.wav" )
		onClick()
	end
	button.Paint = function( self, w, h )
		local active = isActive and isActive()
		local bg = active and COL_ACTIVE or ( self:IsHovered() and COL_HOVER or COL_ROW )
		draw.RoundedBox( 3, 0, 0, w, h, bg )
		if active then
			surface.SetDrawColor( COL_ACCENT )
			surface.DrawRect( 0, 7, 2, h - 14 )
		end
		draw.SimpleText( fitText( self, text, "DM_EditorSmall", w - 20 ), "DM_EditorSmall", literal and 10 or w * 0.5, h * 0.5,
			active and COL_ACCENT or COL_TEXT, literal and TEXT_ALIGN_LEFT or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	return button
end

local function confirmDialog( title, message, actions )
	if not ui or not IsValid( ui.frame ) or IsValid( ui.dialog ) then return end

	local overlay = vgui.Create( "DPanel", ui.frame )
	overlay:Dock( FILL )
	overlay:SetSize( ui.frame:GetWide(), ui.frame:GetTall() )
	overlay:SetZPos( 100 )
	overlay:SetMouseInputEnabled( true )
	overlay.Paint = function( _, w, h )
		surface.SetDrawColor( 0, 0, 0, 145 )
		surface.DrawRect( 0, 0, w, h )
	end
	ui.dialog = overlay
	overlay.OnRemove = function()
		if ui and ui.dialog == overlay then ui.dialog = nil end
	end

	local dialog = vgui.Create( "DFrame", overlay )
	dialog:SetTitle( "" )
	dialog:ShowCloseButton( false )
	dialog:SetDraggable( false )
	dialog:SetSizable( false )
	dialog.dmTitle = title
	dialog.Paint = panelChrome

	local function dismiss()
		if IsValid( overlay ) then overlay:Remove() end
	end
	dialog.OnKeyCodePressed = function( _, key )
		if key == KEY_ESCAPE then dismiss() end
	end

	local body = vgui.Create( "DLabel", dialog )
	local bodyText = L( message )
	body:SetText( bodyText )
	body:SetFont( "DM_Editor" )
	body:SetTextColor( COL_TEXT )
	body:SetWrap( true )
	body:SetPos( 20, HEADER_H + 16 )

	local buttons, totalWidth = {}, 0
	for _, action in ipairs( actions ) do
		local label = L( action.label )
		local button = flatButton( dialog, label, function()
			dismiss()
			if action.run then action.run() end
		end, nil, 32, true )
		surface.SetFont( action.primary and "DM_EditorHeading" or "DM_EditorSmall" )
		button:SetWide( math.max( 80, surface.GetTextSize( label ) + 28 ) )
		button.dmDialogWidth = button:GetWide()
		if action.primary then
			button.Paint = function( self, w, h )
				draw.RoundedBox( 3, 0, 0, w, h, self:IsHovered() and COL_ACCENT_HOVER or COL_ACCENT )
				draw.SimpleText( fitText( self, label, "DM_EditorHeading", w - 20 ), "DM_EditorHeading",
					w * 0.5, h * 0.5, COL_FIELD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
		else
			button.Paint = function( self, w, h )
				draw.RoundedBox( 3, 0, 0, w, h, self:IsHovered() and COL_HOVER or COL_ROW )
				draw.SimpleText( fitText( self, label, "DM_EditorSmall", w - 20 ), "DM_EditorSmall",
					w * 0.5, h * 0.5, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
		end
		buttons[#buttons + 1] = button
		totalWidth = totalWidth + button:GetWide() + ( #buttons > 1 and 8 or 0 )
	end

	overlay.PerformLayout = function( _, w, h )
		surface.SetFont( "DM_EditorHeading" )
		local titleWidth = surface.GetTextSize( caption( title ) )
		local width = math.min( math.max( 340, totalWidth + 40, titleWidth + 40 ), w - 32 )
		local stacked = totalWidth > width - 40
		surface.SetFont( "DM_Editor" )
		local bodyHeight = surface.GetTextSize( bodyText ) <= width - 40 and 20 or 40
		local buttonsY = HEADER_H + 16 + bodyHeight + 20
		local height = buttonsY + ( stacked and #buttons * 40 - 8 or 32 ) + 20
		dialog:SetSize( width, height )
		dialog:SetPos( math.floor( ( w - width ) * 0.5 ), math.floor( ( h - height ) * 0.5 ) )
		body:SetSize( width - 40, bodyHeight )
		local x = width - 20 - totalWidth
		for i, button in ipairs( buttons ) do
			if stacked then
				button:SetWide( width - 40 )
				button:SetPos( 20, buttonsY + ( i - 1 ) * 40 )
			else
				button:SetWide( button.dmDialogWidth )
				button:SetPos( x, buttonsY )
				x = x + button:GetWide() + 8
			end
		end
	end
	overlay:PerformLayout( overlay:GetWide(), overlay:GetTall() )
	dialog:MakePopup()
	dialog:DoModal()
end

local buildProps

local function trackTyping( entry )
	local getFocus, loseFocus, remove = entry.OnGetFocus, entry.OnLoseFocus, entry.OnRemove

	entry.OnGetFocus = function( self )
		if getFocus then getFocus( self ) end
		if ui then ui.typing = true end
	end

	entry.OnLoseFocus = function( self )
		if loseFocus then loseFocus( self ) end
		if ui then ui.typing = false end
	end

	entry.OnRemove = function( self )
		if remove then remove( self ) end
		if ui then ui.typing = false end
	end
end

local skinMenuOption = Style.MenuOption
local skinMenu = Style.Menu

local function newMenu()
	return skinMenu( DermaMenu() )
end

local function menuOption( menu, text, onClick )
	return skinMenuOption( menu:AddOption( L( text ), onClick ) )
end

local function menuSubMenu( menu, text )
	local submenu, option = menu:AddSubMenu( L( text ) )

	skinMenuOption( option )
	skinMenu( submenu )

	return submenu
end

local function menuSpacer( menu )
	local spacer = menu:AddSpacer()

	spacer.Paint = function( _, w, h )
		surface.SetDrawColor( COL_LINE )
		surface.DrawRect( 6, math.floor( h * 0.5 ), w - 12, 1 )
	end

	return spacer
end

local function addSection( parent, text )
	local title = caption( text )
	local header = vgui.Create( "DPanel", parent )
	header:Dock( TOP )
	header:DockMargin( 0, 22, 0, 8 )
	header:SetTall( 18 )
	header.Paint = function( _, w, h )
		draw.SimpleText( title, "DM_EditorHeading", 0, h * 0.5, COL_DIM,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	return header
end

local function addText( parent, text, dim )
	local label = vgui.Create( "DLabel", parent )
	label:SetText( L( text ) )
	label:SetFont( "DM_Editor" )
	label:SetTextColor( dim and COL_DIM or COL_TEXT )
	label:SetWrap( true )
	label:SetAutoStretchVertical( true )
	label:Dock( TOP )
	label:DockMargin( 2, 3, 2, 1 )
	return label
end

local function addRowButton( parent, text, onClick, isActive )
	local button = flatButton( parent, text, onClick, isActive, 30 )
	button:Dock( TOP )
	button:DockMargin( 0, 4, 0, 0 )
	return button
end

local function addInfoRow( parent, label, getter )
	local row = vgui.Create( "DPanel", parent )
	row:Dock( TOP )
	row:DockMargin( 0, 3, 0, 0 )
	row:SetTall( 20 )

	local caption = caption( label )

	row.Paint = function( _, w, h )
		draw.SimpleText( caption, "DM_Editor", 2, h * 0.5, COL_DIM,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( tostring( getter() ), "DM_Editor", w - 2, h * 0.5, COL_TEXT,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
	end

	return row
end

local function numberField( parent, getter, setter, decimals )
	local entry = vgui.Create( "DTextEntry", parent )
	local format = "%." .. ( decimals or 0 ) .. "f"

	entry:SetFont( "DM_Editor" )
	entry:SetNumeric( true )
	entry:SetPaintBackground( false )
	entry:SetTextColor( COL_TEXT )
	entry:SetTextInset( 6, 0 )
	entry:SetText( string.format( format, getter() ) )

	local function commit( self )
		local value = tonumber( self:GetValue() )
		if value and value ~= tonumber( string.format( format, getter() ) ) then setter( value ) end

		self:SetText( string.format( format, getter() ) )
	end

	entry.OnEnter = function( self )
		commit( self )
		self:KillFocus()
	end

	entry.OnLoseFocus = function( self )
		commit( self )
	end

	trackTyping( entry )

	entry.Think = function( self )
		if self:HasFocus() then return end

		local text = string.format( format, getter() )
		if self:GetValue() ~= text then self:SetText( text ) end
	end

	entry.Paint = function( self, w, h )
		local accent = accentColour()

		draw.RoundedBox( 4, 0, 0, w, h, COL_FIELD )

		if self:HasFocus() then
			surface.SetDrawColor( accent.r, accent.g, accent.b, 200 )
		else
			surface.SetDrawColor( 255, 255, 255, 18 )
		end

		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		self:DrawTextEntryText( COL_TEXT, Color( accent.r, accent.g, accent.b, 120 ), COL_TEXT )
	end

	return entry
end

local function addVectorRow( parent, title, getter, setter, decimals, labels )
	addSection( parent, title )

	local row = vgui.Create( "DPanel", parent )
	row:Dock( TOP )
	row:DockMargin( 0, 2, 0, 0 )
	row:SetTall( 24 )
	row.Paint = function() end

	local cells = {}

	for index = 1, 3 do
		local axis = AXIS[index]
		local caption = labels and labels[index] or axis.name

		local cell = vgui.Create( "DPanel", row )
		cell.Paint = function( _, w, h )
			draw.RoundedBox( 4, 0, 0, AXIS_TAB, h,
				Color( axis.color.r, axis.color.g, axis.color.b, 60 ) )

			draw.SimpleText( caption, "DM_EditorSmall", AXIS_TAB * 0.5, h * 0.5, axis.color,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		local field = numberField( cell, function()
			local value = getter()
			return index == 1 and value.x or index == 2 and value.y or value.z
		end, function( value )
			local current = getter()
			local out = Vector( current.x, current.y, current.z )

			if index == 1 then
				out.x = value
			elseif index == 2 then
				out.y = value
			else
				out.z = value
			end

			setter( out )
		end, decimals )

		cell.PerformLayout = function( _, w, h )
			field:SetPos( AXIS_TAB + 2, 0 )
			field:SetSize( math.max( w - AXIS_TAB - 2, 12 ), h )
		end

		cells[index] = cell
	end

	row.PerformLayout = function( _, w, h )
		local width = ( w - 8 ) / 3

		for index = 1, 3 do
			cells[index]:SetPos( ( index - 1 ) * ( width + 4 ), 0 )
			cells[index]:SetSize( width, h )
		end
	end

	return row
end

local function addNumberRow( parent, label, getter, setter, decimals )
	local row = vgui.Create( "DPanel", parent )
	row:Dock( TOP )
	row:DockMargin( 0, 4, 0, 0 )
	row:SetTall( 24 )

	local caption = caption( label )

	row.Paint = function( _, w, h )
		draw.SimpleText( caption, "DM_Editor", 2, h * 0.5, COL_DIM,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	local field = numberField( row, getter, setter, decimals )

	row.PerformLayout = function( _, w, h )
		field:SetPos( w - 104, 0 )
		field:SetSize( 104, h )
	end

	return row
end

local function addCheckRow( parent, label, getter, setter )
	local row = vgui.Create( "DButton", parent )
	row:Dock( TOP )
	row:DockMargin( 0, 4, 0, 0 )
	row:SetTall( 24 )
	row:SetText( "" )

	local caption = caption( label )

	row.DoClick = function()
		surface.PlaySound( "ui/buttonclick.wav" )
		setter( not getter() )
	end

	row.Paint = function( self, w, h )
		local accent = accentColour()
		local checked = getter()
		local box = h - 8

		if self:IsHovered() then
			draw.RoundedBox( 4, 0, 0, w, h, Color( 255, 255, 255, 10 ) )
		end

		draw.RoundedBox( 3, 2, 4, box, box, checked
			and Color( accent.r, accent.g, accent.b, 235 ) or COL_FIELD )

		surface.SetDrawColor( 255, 255, 255, checked and 60 or 26 )
		surface.DrawOutlinedRect( 2, 4, box, box, 1 )

		if checked then
			surface.SetDrawColor( 20, 22, 28, 255 )
			surface.DrawLine( 6, 4 + box * 0.5, 9, 4 + box * 0.7 )
			surface.DrawLine( 9, 4 + box * 0.7, box - 1, 4 + box * 0.3 )
		end

		draw.SimpleText( caption, "DM_Editor", box + 12, h * 0.5,
			checked and COL_TEXT or COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	return row
end

local function closeColourPicker()
	if ui and IsValid( ui.picker ) then ui.picker:Close() end
	if ui then ui.picker = nil end
end

local function openColourPicker( anchor, getter, setter, withAlpha )
	closeColourPicker()
	local source = getter()
	local original = Color( source.r, source.g, source.b, withAlpha and ( source.a or 255 ) or 255 )
	local current = Color( original.r, original.g, original.b, original.a )
	local syncing = false
	local picker = vgui.Create( "DFrame", ui and ui.frame )
	picker:SetSize( 320, 434 )
	picker:SetTitle( "" )
	picker:ShowCloseButton( false )
	picker:SetDraggable( false )
	picker:SetSizable( false )
	picker:DockPadding( 0, 0, 0, 0 )
	picker.dmTitle = "colour"
	picker.Paint = panelChrome
	local x, y = anchor:LocalToScreen( 0, 0 )
	picker:SetPos(
		math.Clamp( x - picker:GetWide() - 12, 8, ScrW() - picker:GetWide() - 8 ),
		math.Clamp( y - HEADER_H - 16, 8, ScrH() - picker:GetTall() - 8 )
	)

	local mixer = vgui.Create( "DColorMixer", picker )
	mixer:SetPos( 16, 52 )
	mixer:SetSize( 288, 152 )
	mixer:SetPalette( false )
	mixer:SetWangs( false )
	mixer:SetAlphaBar( false )
	mixer.RGB:SetWide( 18 )
	mixer.RGB:DockMargin( 8, 0, 0, 0 )
	mixer:SetColor( Color( current.r, current.g, current.b, 255 ) )
	mixer.HSV.Knob:SetSize( 9, 9 )
	mixer.HSV.Knob.Paint = function( _, w, h )
		draw.RoundedBox( 4, 0, 0, w, h, COL_FIELD )
		draw.RoundedBox( 3, 1, 1, w - 2, h - 2, COL_TEXT )
		draw.RoundedBox( 2, 3, 3, w - 6, h - 6, Color( current.r, current.g, current.b ) )
	end

	local function publish( colour, updateMixer )
		local function byte( value ) return math.Clamp( math.floor( value + 0.5 ), 0, 255 ) end
		local nextColour = Color( byte( colour.r ), byte( colour.g ), byte( colour.b ),
			withAlpha and byte( colour.a or current.a ) or 255 )
		if nextColour.r == current.r and nextColour.g == current.g and nextColour.b == current.b
			and nextColour.a == current.a then return end
		current = nextColour
		if updateMixer then
			syncing = true

			mixer:SetColor( Color( current.r, current.g, current.b, 255 ) )
			syncing = false
		end
		setter( Color( current.r, current.g, current.b, current.a ) )
	end
	mixer.ValueChanged = function( _, colour )
		if not syncing then publish( Color( colour.r, colour.g, colour.b, current.a ), false ) end
	end

	local function hexValue( colour ) return string.format( "#%02X%02X%02X", colour.r, colour.g, colour.b ) end
	local function preview( posX, getColour, reset )
		local swatch = vgui.Create( reset and "DButton" or "DPanel", picker )
		swatch:SetPos( posX, 216 )
		swatch:SetSize( 32, 32 )
		if reset then
			swatch:SetText( "" )
			swatch:SetTooltip( caption( "Reset" ) .. " · " .. hexValue( original ) )
			swatch.DoClick = function() publish( original, true ) end
		end
		swatch.Paint = function( _, w, h )
			for cx = 0, 3 do
				for cy = 0, 3 do
					surface.SetDrawColor( ( cx + cy ) % 2 == 0 and COL_DIM or COL_FIELD )
					surface.DrawRect( cx * 8, cy * 8, 8, 8 )
				end
			end
			surface.SetDrawColor( getColour() )
			surface.DrawRect( 0, 0, w, h )
			surface.SetDrawColor( COL_LINE )
			surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		end
	end
	preview( 16, function() return original end, true )
	preview( 50, function() return current end )

	local hex = vgui.Create( "DTextEntry", picker )
	hex:SetPos( 94, 216 )
	hex:SetSize( 210, 32 )
	hex:SetFont( "DM_Editor" )
	hex:SetTextInset( 10, 0 )
	hex:SetTextColor( COL_TEXT )
	hex:SetPaintBackground( false )
	hex:SetText( hexValue( current ) )
	hex:SetTooltip( "HEX · #RRGGBB" )
	hex:SetMaximumCharCount( 7 )
	local function commitHex( self )
		local value = string.Trim( self:GetValue() ):gsub( "^#", "" )
		if #value == 6 and value:match( "^%x+$" ) then
			publish( Color( tonumber( value:sub( 1, 2 ), 16 ), tonumber( value:sub( 3, 4 ), 16 ),
				tonumber( value:sub( 5, 6 ), 16 ), current.a ), true )
		end
		self:SetText( hexValue( current ) )
	end
	hex.OnEnter = function( self ) commitHex( self ); self:KillFocus() end
	hex.OnLoseFocus = commitHex
	hex.Think = function( self )
		if not self:HasFocus() and self:GetValue() ~= hexValue( current ) then self:SetText( hexValue( current ) ) end
	end
	hex.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, COL_FIELD )
		surface.SetDrawColor( self:HasFocus() and COL_ACCENT or COL_LINE )
		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		self:DrawTextEntryText( COL_TEXT, COL_ACTIVE, COL_TEXT )
	end
	trackTyping( hex )

	local channels = withAlpha and { "r", "g", "b", "a" } or { "r", "g", "b" }
	local fieldWidth = ( 288 - ( #channels - 1 ) * 8 ) / #channels
	for index, channel in ipairs( channels ) do
		local label = vgui.Create( "DLabel", picker )
		label:SetText( string.upper( channel ) )
		label:SetFont( "DM_EditorSmall" )
		label:SetTextColor( COL_DIM )
		label:SetPos( 16 + ( index - 1 ) * ( fieldWidth + 8 ), 258 )
		label:SetSize( fieldWidth, 16 )
		local field = numberField( picker, function() return current[channel] end, function( value )
			local colour = Color( current.r, current.g, current.b, current.a )
			colour[channel] = value
			publish( colour, true )
		end )
		field:SetPos( 16 + ( index - 1 ) * ( fieldWidth + 8 ), 278 )
		field:SetSize( fieldWidth, 28 )
		field:SetTooltip( string.upper( channel ) .. " · 0–255" )
	end

	local presets = {
		Color( 240, 240, 236 ), Color( 177, 183, 191 ), Color( 104, 111, 120 ), Color( 43, 48, 56 ),
		Color( 198, 150, 104 ), Color( 145, 111, 89 ), Color( 95, 133, 91 ), Color( 49, 86, 66 ),
		Color( 224, 105, 105 ), Color( 226, 155, 95 ), Color( 222, 198, 112 ), Color( 154, 190, 130 ),
		Color( 106, 184, 176 ), Color( 113, 156, 255 ), Color( 157, 135, 214 ), Color( 202, 143, 175 ),
	}
	for index, colour in ipairs( presets ) do
		local swatch = vgui.Create( "DButton", picker )
		swatch:SetText( "" )
		swatch:SetPos( 16 + ( ( index - 1 ) % 8 ) * 37, 318 + math.floor( ( index - 1 ) / 8 ) * 28 )
		swatch:SetSize( 29, 22 )
		swatch:SetTooltip( hexValue( colour ) )
		swatch.Paint = function( self, w, h )
			draw.RoundedBox( 2, 0, 0, w, h, colour )
			if self:IsHovered() then
				surface.SetDrawColor( COL_TEXT )
				surface.DrawOutlinedRect( 0, 0, w, h, 1 )
			end
		end
		swatch.DoClick = function() publish( Color( colour.r, colour.g, colour.b, current.a ), true ) end
	end
	local done = flatButton( picker, "DONE", function() picker:Close() end, nil, 32 )
	done:SetPos( 16, 386 )
	done:SetWide( 288 )
	done.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, self:IsHovered() and COL_ACCENT_HOVER or COL_ACCENT )
		draw.SimpleText( caption( "DONE" ), "DM_EditorHeading", w * 0.5, h * 0.5, COL_FIELD,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	picker.OnKeyCodePressed = function( self, key ) if key == KEY_ESCAPE then self:Close() end end
	picker.OnClose = function()
		if ui then ui.typing = false; ui.picker = nil end
	end
	if ui then ui.picker = picker end
	picker:MakePopup()
	picker:DoModal()
	return picker
end

local function addColourRow( parent, label, getter, setter, withAlpha )
	local row = vgui.Create( "DPanel", parent )
	row:Dock( TOP )
	row:DockMargin( 0, 4, 0, 0 )
	row:SetTall( 26 )

	local caption = caption( label )

	row.Paint = function( _, w, h )
		draw.SimpleText( caption, "DM_Editor", 2, h * 0.5, COL_DIM,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	local swatch = vgui.Create( "DButton", row )
	swatch:SetText( "" )

	swatch.DoClick = function( self )
		surface.PlaySound( "ui/buttonclickrelease.wav" )
		openColourPicker( self, getter, setter, withAlpha )
	end

	swatch.Paint = function( self, w, h )
		local col = getter()

		draw.RoundedBox( 4, 0, 0, w, h, Color( 12, 13, 16 ) )

		if withAlpha then
			surface.SetDrawColor( 186, 190, 196 )
			surface.DrawRect( 2, 2, ( w - 4 ) * 0.5, h - 4 )
			surface.SetDrawColor( 54, 58, 64 )
			surface.DrawRect( 2 + ( w - 4 ) * 0.5, 2, ( w - 4 ) * 0.5, h - 4 )
		end

		surface.SetDrawColor( col.r, col.g, col.b, withAlpha and ( col.a or 255 ) or 255 )
		surface.DrawRect( 2, 2, w - 4, h - 4 )

		surface.SetDrawColor( 255, 255, 255, self:IsHovered() and 90 or 34 )
		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
	end

	row.PerformLayout = function( _, w, h )
		swatch:SetPos( w - 104, 2 )
		swatch:SetSize( 104, h - 4 )
	end

	return row
end

local function addNameEntry( parent, getter, setter, placeholder )
	local entry = vgui.Create( "DTextEntry", parent )
	entry:Dock( TOP )
	entry:SetTall( 26 )
	entry:SetFont( "DM_Editor" )
	entry:SetPaintBackground( false )
	entry:SetTextColor( COL_TEXT )
	entry:SetTextInset( 8, 0 )
	entry:SetText( tostring( getter() or "" ) )
	entry:SetEditable( true )
	entry:SetKeyboardInputEnabled( true )
	entry:SetAllowNonAsciiCharacters( true )
	entry:SetUpdateOnType( true )
	entry:SetMaximumCharCount( 64 )
	entry:SetPlaceholderText( placeholder or L( "no name" ) )

	local lastCommitted = entry:GetValue()

	entry.OnChange = function( self )
		setter( self:GetValue() )
	end

	local function commit( self )
		local value = string.Trim( self:GetValue() )
		local changed = value ~= lastCommitted

		if self:GetValue() ~= value then
			self:SetText( value )
			self:SetCaretPos( utf8.len( value ) or #value )
		end

		if changed then
			setter( value )
			lastCommitted = value
			Editor.RebuildOutliner()
		end
	end

	entry.OnEnter = function( self )
		commit( self )
		self:KillFocus()
	end

	entry.OnLoseFocus = function( self )
		commit( self )
	end

	entry.Paint = function( self, w, h )
		local accent = accentColour()

		draw.RoundedBox( 4, 0, 0, w, h, COL_FIELD )

		if self:HasFocus() then
			surface.SetDrawColor( accent.r, accent.g, accent.b, 200 )
		else
			surface.SetDrawColor( 255, 255, 255, 18 )
		end

		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		self:DrawTextEntryText( COL_TEXT, Color( accent.r, accent.g, accent.b, 120 ), COL_TEXT )
	end

	trackTyping( entry )

	if ui then ui.nameEntry = entry end

	return entry
end

local faceColour = Color( 200, 200, 205 )

local function zoneCenter( zone )
	return ( zone.mins + zone.maxs ) * 0.5
end

local function zoneSize( zone )
	return zone.maxs - zone.mins
end

local function moveZone( zone, kind, center )
	local offset = center - zoneCenter( zone )

	Editor.PushUndo()
	Editor.SetZoneBounds( zone, zone.mins + offset, zone.maxs + offset )
	Editor.NotifyObjectChanged( kind, zone )
end

local function resizeZone( zone, kind, size )
	local center = zoneCenter( zone )
	local half = Vector(
		math.max( size.x, 8 ) * 0.5,
		math.max( size.y, 8 ) * 0.5,
		math.max( size.z, 8 ) * 0.5
	)

	Editor.PushUndo()
	Editor.SetZoneBounds( zone, center - half, center + half )
	Editor.NotifyObjectChanged( kind, zone )
end

local function addBoundsFields( parent, zone, kind )
	addVectorRow( parent, "position", function() return zoneCenter( zone ) end, function( value )
		moveZone( zone, kind, value )
	end )

	addVectorRow( parent, "size", function() return zoneSize( zone ) end, function( value )
		resizeZone( zone, kind, value )
	end, 0, { "W", "D", "H" } )
end

local function buildFaceProps( parent )
	local function edit( action )
		action()
		Editor.RefreshDirty()
		buildProps()
	end
	local function pairedActions( first, second )
		local row = vgui.Create( "DPanel", parent )
		row:Dock( TOP )
		row:DockMargin( 0, 4, 0, 0 )
		row:SetTall( 30 )
		row.Paint = function() end
		local a = flatButton( row, first.label, first.run )
		local b = flatButton( row, second.label, second.run )
		a:SetTooltip( L( first.tip or first.label ) )
		b:SetTooltip( L( second.tip or second.label ) )
		row.PerformLayout = function( _, w, h )
			local half = math.floor( ( w - 8 ) * 0.5 )
			a:SetPos( 0, 0 ); a:SetSize( half, h )
			b:SetPos( half + 8, 0 ); b:SetSize( w - half - 8, h )
		end
	end
	local function quietAction( label, action )
		local button = addRowButton( parent, label, action )
		button:SetTall( 28 )
		button.Paint = function( self, w, h )
			if self:IsHovered() then draw.RoundedBox( 3, 0, 0, w, h, COL_ROW ) end
			draw.SimpleText( fitText( self, caption( label ), "DM_EditorSmall", w - 16 ),
				"DM_EditorSmall", 8, h * 0.5, self:IsHovered() and COL_TEXT or COL_DIM,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
	end

	local roadsHeader = addSection( parent, "roads" )
	roadsHeader:DockMargin( 0, 8, 0, 4 )
	pairedActions(
		{ label = "Road", tip = "MARK AS ROAD", run = function() edit( function() Editor.SetSelectionRoad( true ) end ) end },
		{ label = "Not road", tip = "MARK AS NOT ROAD", run = function() edit( function() Editor.SetSelectionRoad( false ) end ) end }
	)
	quietAction( "Grow selection", function()
		if not S.lastFace then return end
		for _, rec in ipairs( DM.EditorPick.GrowSelection( S.lastFace, 600 ) ) do Editor.SelectFace( rec, true ) end
		buildProps()
	end )

	addSection( parent, "colour" )
	local colourRow = vgui.Create( "DPanel", parent )
	colourRow:Dock( TOP )
	colourRow:DockMargin( 0, 4, 0, 4 )
	colourRow:SetTall( 36 )
	colourRow.Paint = function() end
	local colour = vgui.Create( "DButton", colourRow )
	colour:SetText( "" )
	colour:SetTooltip( L( "Paint colour" ) )
	colour.DoClick = function( self )
		openColourPicker( self, function() return faceColour end, function( col )
			faceColour = Color( col.r, col.g, col.b, 255 )
		end )
	end
	colour.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, COL_FIELD )
		draw.RoundedBox( 2, 8, 8, 20, h - 16, faceColour )
		draw.SimpleText( string.format( "#%02X%02X%02X", faceColour.r, faceColour.g, faceColour.b ),
			"DM_EditorSmall", 38, h * 0.5, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		surface.SetDrawColor( self:IsHovered() and COL_DIM or COL_LINE )
		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		surface.SetDrawColor( COL_DIM )
		surface.DrawLine( w - 18, h * 0.5 - 2, w - 14, h * 0.5 + 2 )
		surface.DrawLine( w - 14, h * 0.5 + 2, w - 10, h * 0.5 - 2 )
	end
	local apply = flatButton( colourRow, "Apply", function() edit( function() Editor.SetSelectionColor( faceColour ) end ) end )
	apply:SetTooltip( L( "APPLY COLOUR" ) )
	apply.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, self:IsHovered() and COL_ACCENT_HOVER or COL_ACCENT )
		draw.SimpleText( caption( "Apply" ), "DM_EditorHeading", w * 0.5, h * 0.5, COL_FIELD,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	colourRow.PerformLayout = function( _, w, h )
		colour:SetPos( 0, 0 ); colour:SetSize( w - 96, h )
		apply:SetPos( w - 88, 0 ); apply:SetSize( 88, h )
	end
	pairedActions(
		{ label = "BRIGHTER", run = function() edit( function() Editor.TintSelection( 0.1 ) end ) end },
		{ label = "DARKER", run = function() edit( function() Editor.TintSelection( -0.1 ) end ) end }
	)

	addSection( parent, "visibility" )
	local hide = addRowButton( parent, "HIDE FROM MINIMAP", function() edit( Editor.HideSelection ) end )
	hide.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, self:IsHovered() and COL_ROW or COL_FIELD )
		surface.SetDrawColor( COL_LINE )
		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		draw.SimpleText( caption( "HIDE FROM MINIMAP" ), "DM_EditorSmall", w * 0.5, h * 0.5, COL_TEXT,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	quietAction( "Reset surface edits", function() edit( Editor.ClearSelectionMarks ) end )
end

local function buildZoneProps( parent, zone )
	addSection( parent, "overlay zone name" )

	addNameEntry( parent, function() return zone.name end, function( value )
		zone.name = value
		S.dirty = true
	end, L( "Overlay zone" ) )

	addCheckRow( parent, "Show the name on the map", function() return zone.label end,
		function( value )
			zone.label = value
			S.dirty = true
		end )

	addCheckRow( parent, "Interior (forces the cutaway)", function() return zone.indoor end,
		function( value )
			zone.indoor = value
			S.dirty = true
		end )

	addSection( parent, "appearance" )
	addColourRow( parent, "Fill colour", function() return zone.color end, function( col )
		zone.color = col
		S.dirty = true
	end, true )

	addBoundsFields( parent, zone, DM.OBJ.ZONE )

	addSection( parent, "actions" )
	addRowButton( parent, "DELETE", function()
		Editor.DeleteSelection()
		buildProps()
	end )
end

local function buildRenderZoneProps( parent, zone )
	addSection( parent, "render zone name" )

	addNameEntry( parent, function() return zone.name end, function( value )
		zone.name = value
		S.dirty = true
	end, L( "Render zone" ) )

	addSection( parent, "strict render" )
	addRowButton( parent, zone.strict and "STRICT RENDER: ON" or "STRICT RENDER: OFF", function()
		zone.strict = not zone.strict
		Editor.NotifyObjectChanged( DM.OBJ.RENDERZONE )
		buildProps()
	end, function() return zone.strict end )

	addText( parent, zone.strict
		and "On: only this area is rendered. Its geometry is drawn on its own while "
			.. "you are inside the zone, and stays hidden while you are outside."
		or "Off: this area stays hidden on the map until you walk into it. Use it "
			.. "for admin and event areas players should not see from outside.", true )

	addBoundsFields( parent, zone, DM.OBJ.RENDERZONE )

	addSection( parent, "actions" )
	addRowButton( parent, "FIT TO THE WHOLE MAP", function()
		Editor.PushUndo()
		local mins, maxs = NikNaks.CurrentMap:GetBrushBounds()
		Editor.SetZoneBounds( zone, Util.CopyVector( mins ), Util.CopyVector( maxs ) )
		Editor.NotifyObjectChanged( DM.OBJ.RENDERZONE )
	end )
	addRowButton( parent, "DELETE", function()
		Editor.DeleteSelection()
		buildProps()
	end )
end

local function buildPoiProps( parent, poi )
	addSection( parent, "waypoint name" )

	addNameEntry( parent, function() return poi.name end, function( value )
		poi.name = value
		S.dirty = true
	end, L( "Waypoint" ) )

	addSection( parent, "appearance" )
	addColourRow( parent, "Marker colour", function() return poi.color end, function( col )
		poi.color = col
		S.dirty = true
	end )

	addVectorRow( parent, "position", function() return poi.pos end, function( value )
		Editor.PushUndo()
		poi.pos = value
		S.dirty = true
	end )

	addSection( parent, "actions" )
	addRowButton( parent, "MOVE TO MY POSITION", function()
		local ply = LocalPlayer()
		if not IsValid( ply ) then return end

		Editor.PushUndo()
		poi.pos = ply:GetPos() + Vector( 0, 0, 8 )
		S.dirty = true
	end )
	addRowButton( parent, "DELETE", function()
		Editor.DeleteSelection()
		buildProps()
	end )
end

local function buildPropProps( parent, prop )
	addSection( parent, "static prop" )
	addText( parent, prop.model )
	addInfoRow( parent, "instance", function() return "#" .. prop.index end )
	addInfoRow( parent, "radius", function() return string.format( "%.0f", prop.radius or 0 ) end )

	if prop.tree then addInfoRow( parent, "kind", function() return L( "foliage" ) end ) end

	addVectorRow( parent, "position", function() return prop.pos end, function( value )
		Editor.PushUndo()

		local span = ( prop.maxs - prop.mins ) * 0.5
		prop.pos = value
		prop.mins = value - span
		prop.maxs = value + span

		Editor.StorePropTransform( prop )
	end )

	addSection( parent, "transform" )

	addNumberRow( parent, "Yaw", function() return prop.ang.y end, function( value )
		Editor.PushUndo()
		prop.ang = Angle( prop.ang.p, math.NormalizeAngle( value ), prop.ang.r )
		Editor.StorePropTransform( prop )
	end )

	addNumberRow( parent, "Scale", function() return prop.scale end, function( value )
		Editor.PushUndo()

		local factor = Util.Clamp( value, 0.05, 20 ) / math.max( prop.scale, 0.001 )
		local span = ( prop.maxs - prop.mins ) * 0.5 * factor

		prop.scale = Util.Clamp( value, 0.05, 20 )
		prop.mins = prop.pos - span
		prop.maxs = prop.pos + span

		Editor.StorePropTransform( prop )
	end, 2 )

	addText( parent, "The baked map picks the change up on save.", true )

	addRowButton( parent, "DROP ONTO THE GROUND", function()
		local ground = DM.Bake.GetSurfaceZ( prop.pos.x, prop.pos.y )
		if not ground then return end

		Editor.PushUndo()

		local span = ( prop.maxs - prop.mins ) * 0.5
		prop.pos = Vector( prop.pos.x, prop.pos.y, ground )
		prop.mins = prop.pos - span
		prop.maxs = prop.pos + span

		Editor.StorePropTransform( prop )
	end )

	addRowButton( parent, "RESET TRANSFORM", function()
		Editor.ResetPropTransform( prop )
		buildProps()
	end )

	addSection( parent, "actions" )
	addRowButton( parent, "HIDE FROM MINIMAP", function()
		Editor.HideProp( prop )
		buildProps()
	end )
end

local function buildRoadTools( parent )
	addSection( parent, "road tool" )
	addText( parent, "Select surfaces, then apply road markings in Properties or the right-click menu.", true )

	addRowButton( parent, "AUTO-DETECT BY MATERIAL", function()
		local count = Editor.AutoDetectRoads()
		notification.AddLegacy( L( "Tagged %d road faces", count ), NOTIFY_GENERIC, 4 )
	end )

	addRowButton( parent, "CLEAR EVERY ROAD TAG", function()
		Editor.ClearAllRoads()
	end )
end

function buildProps()
	if not ui or not IsValid( ui.props ) then return end

	ui.props:Clear()
	ui.nameEntry = nil

	local scroll = skinScroll( vgui.Create( "DScrollPanel", ui.props ) )
	scroll:Dock( FILL )
	scroll:DockMargin( 16, HEADER_H, 10, 16 )
	ui.propsScroll = scroll

	local selection = Editor.GetSelection()

	if selection then
		if selection.kind == DM.OBJ.ZONE then
			buildZoneProps( scroll, selection.obj )
		elseif selection.kind == DM.OBJ.RENDERZONE then
			buildRenderZoneProps( scroll, selection.obj )
		elseif selection.kind == DM.OBJ.PROP then
			buildPropProps( scroll, selection.obj )
		else
			buildPoiProps( scroll, selection.obj )
		end

		return
	end

	if S.faceCount > 0 then
		buildFaceProps( scroll )
		return
	end

	if S.tool == DM.TOOL.ROAD then
		buildRoadTools( scroll )
		return
	end

	addSection( scroll, "nothing selected" )
	addText( scroll, "Pick a zone, a waypoint, a prop or a surface to edit its properties.", true )
end

Editor.RebuildProperties = buildProps

local function focusName()
	if not ui then return end

	S.showPanel = true
	if IsValid( ui.props ) then ui.props:SetVisible( true ) end

	buildProps()

	if IsValid( ui.nameEntry ) then
		ui.nameEntry:RequestFocus()
		ui.nameEntry:SelectAllText()
	end
end

local function addObject( kind, pos, shape )
	local object = Editor.AddObject( kind, pos, shape )
	S.mode = DM.EDITOR_MODE.OBJECT

	if not object then
		buildProps()
		return
	end

	Editor.RebuildOutliner()
	focusName()
end

local function addOverlayShapeMenu( menu, caption, pos )
	local shapeMenu = menuSubMenu( menu, caption )

	menuOption( shapeMenu, "Box", function() addObject( DM.OBJ.ZONE, pos, "box" ) end )
	menuOption( shapeMenu, "Circle", function() addObject( DM.OBJ.ZONE, pos, "circle" ) end )
	menuOption( shapeMenu, "Polygon", function() addObject( DM.OBJ.ZONE, pos, "polygon" ) end )
end

local function openAddMenu()
	local menu = newMenu()

	menuOption( menu, "Box zone", function() addObject( DM.OBJ.ZONE, nil, "volume" ) end )
	addOverlayShapeMenu( menu, "Overlay zone" )
	menuOption( menu, "Render zone", function() addObject( DM.OBJ.RENDERZONE ) end )
	menuOption( menu, "Waypoint", function() addObject( DM.OBJ.POI ) end )

	menu:Open()
end

local function roadTargets()
	if S.faceCount > 0 then return true end
	if not hoverRec then return false end

	local grown = DM.EditorPick.GrowSelection( hoverRec, 600 )
	for _, rec in ipairs( grown ) do Editor.SelectFace( rec, true ) end

	S.mode = DM.EDITOR_MODE.FACE
	return S.faceCount > 0
end

local function openViewportMenu()
	if S.tool ~= DM.TOOL.ROAD and S.faceCount == 0 and not hoverRec then return end

	local menu = newMenu()

	menuOption( menu, "Mark as road", function()
		if roadTargets() then Editor.SetSelectionRoad( true ) end
		buildProps()
	end )

	menuOption( menu, "Mark as not road", function()
		if roadTargets() then Editor.SetSelectionRoad( false ) end
		buildProps()
	end )

	menuSpacer( menu )

	menuOption( menu, "Clear mark", function()
		if roadTargets() then Editor.ClearSelectionMarks() end
		buildProps()
	end )

	menu:Open()
end

local function openLayerMenu()
	local menu = newMenu()

	for _, layer in ipairs( DM.LAYER_ORDER ) do
		local option = menuOption( menu, DM.LAYER_NAME[layer], function()
			S.layers[layer] = not S.layers[layer]
		end )

		option:SetIcon( S.layers[layer] and "icon16/tick.png" or "icon16/cross.png" )
	end

	menuSpacer( menu )
	menuOption( menu, "Show everything", function()
		for _, layer in ipairs( DM.LAYER_ORDER ) do S.layers[layer] = true end
	end )

	menu:Open()
end

local function runAction( action )
	if action == "add" then
		openAddMenu()
	elseif action == "duplicate" then
		Editor.DuplicateSelection()
		Editor.RebuildOutliner()
		focusName()
	elseif action == "delete" then
		Editor.DeleteSelection()
		buildProps()
		Editor.RebuildOutliner()
	elseif action == "hide" then
		Editor.HideSelection()
		buildProps()
	elseif action == "showall" then
		Editor.ShowAll()
		buildProps()
	elseif action == "focus" then
		Editor.FocusSelection()
	elseif action == "panel" then
		S.showPanel = not S.showPanel
		if ui and IsValid( ui.props ) then ui.props:SetVisible( S.showPanel ) end
	elseif action == "outliner" then
		S.showOutliner = not S.showOutliner

		if ui and IsValid( ui.outliner ) then
			ui.outliner:SetVisible( S.showOutliner )
			if S.showOutliner then Editor.RebuildOutliner() end
		end
	elseif action == "cutaway" then
		S.cutaway = not S.cutaway
	elseif action == "isolate" then
		S.isolate = not S.isolate
	elseif action == "flycam" then
		Editor.Cam.mode = Editor.Cam.mode == "fly" and "orbit" or "fly"
	elseif action == "layers" then
		openLayerMenu()
	end
end

local function selectTool( tool )
	if Editor.IsDrawingPolygon() then Editor.CancelPolygonZone() end
	S.tool = tool

	if tool == DM.TOOL.MOVE or tool == DM.TOOL.ROTATE or tool == DM.TOOL.SCALE then
		S.mode = DM.EDITOR_MODE.OBJECT
	else
		S.mode = DM.EDITOR_MODE.FACE
	end

	buildProps()
end

function Editor.RebuildOutliner()
	if not ui or not IsValid( ui.outliner ) then return end

	ui.outliner:Clear()

	local scroll = skinScroll( vgui.Create( "DScrollPanel", ui.outliner ) )
	scroll:Dock( FILL )
	scroll:DockMargin( 16, HEADER_H, 10, 12 )
	ui.outlinerScroll = scroll

	local doc = S.doc
	if not doc then return end

	local function group( caption, list, kind )
		if #list == 0 then return end

		addSection( scroll, caption )

		for _, obj in ipairs( list ) do
			local row = flatButton( scroll, DM.MapData.DisplayName( obj ), function()
				Editor.ToggleObject( kind, obj )

				if Editor.GetSelection() then
					S.mode = DM.EDITOR_MODE.OBJECT
					Editor.FocusSelection()
				end

				buildProps()
			end, function()
				local selection = Editor.GetSelection()
				return selection and selection.obj == obj
			end, 30, true )

			row:Dock( TOP )
			row:DockMargin( 0, 2, 0, 0 )
		end
	end

	if #doc.zones + #doc.renderZones + #doc.pois == 0 then
		addSection( scroll, "create" )
		addRowButton( scroll, "ADD", openAddMenu )
	end

	group( "overlay zones", doc.zones, DM.OBJ.ZONE )
	group( "render zones", doc.renderZones, DM.OBJ.RENDERZONE )
	group( "waypoints", doc.pois, DM.OBJ.POI )
end

local function applySelection( view, mx, my )
	local px, py = mx - view.x, my - view.y
	local rec = DM.EditorPick.PickFace( view, px, py )
	if not rec then return end

	Editor.SelectFace( rec, not paint.remove )
end

local HINT_UI = { text = COL_TEXT, textDim = COL_DIM }

local function drawHintBar( panel, w, h )
	panelChrome( panel, w, h )
	local drawingPolygon = Editor.IsDrawingPolygon()
	local toolName = caption( drawingPolygon and "Polygon" or ( TOOL_NAME[S.tool] or "EDIT" ) )
	surface.SetFont( "DM_EditorSmall" )
	local labelW = surface.GetTextSize( toolName )
	draw.SimpleText( toolName, "DM_EditorSmall", 16, h * 0.5, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	surface.SetDrawColor( COL_LINE )
	surface.DrawRect( 32 + labelW, 9, 1, h - 18 )
	local cx, cy = 48 + labelW, h * 0.5
	if drawingPolygon then
		local draft = Editor.GetPolygonDraft()
		local instruction = L( "Polygon: %d points. Click the first point to close; Escape cancels.",
			#( draft and draft.points or {} ) )
		draw.SimpleText( instruction, "DM_EditorSmall", cx, cy, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		return
	end
	for _, hint in ipairs( TOOL_HINTS[S.tool] or {} ) do
		if cx + DM.Keycaps.GroupWidth( hint ) > w - 16 then return end
		cx = DM.Keycaps.DrawGroup( cx, cy, hint, HINT_UI ) + 18
	end
	for _, hint in ipairs( COMMON_HINTS ) do
		if cx + DM.Keycaps.GroupWidth( hint ) > w - 16 then return end
		cx = DM.Keycaps.DrawGroup( cx, cy, hint, HINT_UI ) + 18
	end
end

local function createViewport( parent )
	local viewport = vgui.Create( "DPanel", parent )

	viewport:SetMouseInputEnabled( true )
	viewport:SetCursor( "crosshair" )

	viewport.Paint = function( self, w, h )
		local x, y = self:LocalToScreen( 0, 0 )
		local t = theme()

		surface.SetDrawColor( t.background.r, t.background.g, t.background.b, 255 )
		surface.DrawRect( 0, 0, w, h )

		if not DM.Bake.IsReady() then
			draw.SimpleText( L( DM.Bake.IsBusy() and "GENERATING MAP" or "NO BAKED GEOMETRY" ),
				"DM_Title", w * 0.5, h * 0.5, t.ui.textDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			return
		end

		local view = Editor.BuildView( x, y, w, h )

		DM.Renderer.DrawScene( view, {
			clipZ       = S.cutaway and Editor.GetCutawayZ() or nil,
			props       = S.layers[DM.LAYER.PROPS],
			navigation  = false,
			zoneVolumes = false,
			marker      = false,
			npcs        = false,
			layers      = S.layers,
			extra       = Editor.DrawExtra,
		} )

		if marquee.active then
			local mx0, my0 = math.min( marquee.x0, marquee.x1 ), math.min( marquee.y0, marquee.y1 )
			local mw, mh = math.abs( marquee.x1 - marquee.x0 ), math.abs( marquee.y1 - marquee.y0 )

			surface.SetDrawColor( t.ui.selection.r, t.ui.selection.g, t.ui.selection.b, 40 )
			surface.DrawRect( mx0 - x, my0 - y, mw, mh )
			surface.SetDrawColor( t.ui.selection.r, t.ui.selection.g, t.ui.selection.b, 220 )
			surface.DrawOutlinedRect( mx0 - x, my0 - y, mw, mh, 1 )
		end
	end

	viewport.Think = function( self )
		local view = Editor.GetView()
		if not view then return end

		local mx, my = gui.MousePos()
		local hovered = self:IsHovered() and not ( ui and ui.typing )

		if look.pending then
			if not input.IsMouseDown( MOUSE_RIGHT ) then
				look.pending = false
			elseif math.abs( mx - look.x ) + math.abs( my - look.y ) > 4 then
				look.pending = false
				Editor.BeginLook( mx, my )
			end
		end

		local spaceDown = hovered and input.IsKeyDown( KEY_SPACE )

		if spaceDown and not look.spaceWasDown and not paint.active and not marquee.active then
			Editor.BeginPan( mx, my, "space" )
		end

		look.spaceWasDown = spaceDown

		Editor.UpdateCamera( hovered, mx, my )

		local px, py = mx - view.x, my - view.y

		if Editor.IsDrawingPolygon() then
			hoverRec = nil
			local pos = hovered and Editor.GetPlacementWorldPos( mx, my ) or nil
			Editor.UpdatePolygonPreview( pos,
				hovered and Editor.IsPolygonCloseTarget( view, px, py ) )
		elseif S.mode == DM.EDITOR_MODE.OBJECT then
			DM.Gizmo.Update( view, px, py )
			hoverRec = nil
		elseif hovered and not paint.active then
			hoverRec = DM.EditorPick.PickFace( view, px, py )
		end

		if paint.active then
			if not input.IsMouseDown( MOUSE_LEFT ) then
				paint.active = false
				buildProps()
			else
				applySelection( view, mx, my )
			end
		end

		if marquee.active then
			marquee.x1, marquee.y1 = mx, my

			if not input.IsMouseDown( MOUSE_LEFT ) then
				marquee.active = false

				if not marquee.add then Editor.ClearFaceSelection() end

				local found = DM.EditorPick.MarqueeFaces( view,
					math.min( marquee.x0, marquee.x1 ) - view.x,
					math.min( marquee.y0, marquee.y1 ) - view.y,
					math.max( marquee.x0, marquee.x1 ) - view.x,
					math.max( marquee.y0, marquee.y1 ) - view.y )

				for _, rec in ipairs( found ) do Editor.SelectFace( rec, true ) end

				buildProps()
			end
		end
	end

	viewport.OnMousePressed = function( self, code )
		local view = Editor.GetView()
		if not view then return end

		local mx, my = gui.MousePos()
		local px, py = mx - view.x, my - view.y

		if code == MOUSE_RIGHT then
			look.pending = true
			look.x, look.y = mx, my
			return
		end

		if code == MOUSE_MIDDLE then
			self:MouseCapture( true )
			Editor.BeginPan( mx, my, "mouse" )
			return
		end

		if code ~= MOUSE_LEFT then return end

		if Editor.IsDrawingPolygon() then
			local finished = Editor.PlacePolygonPoint( view, px, py,
				Editor.GetPlacementWorldPos( mx, my ) )

			if finished then
				Editor.RebuildOutliner()
				focusName()
			end
			return
		end

		local shift = input.IsKeyDown( KEY_LSHIFT )
		local alt = input.IsKeyDown( KEY_LALT )

		if S.mode == DM.EDITOR_MODE.OBJECT then
			if DM.Gizmo.OnMousePressed( view, px, py ) then return end

			local kind, obj = DM.EditorPick.PickObject( view, px, py )
			Editor.ToggleObject( kind, obj )
			buildProps()
			return
		end

		if alt then
			marquee.active = true
			marquee.add = shift
			marquee.x0, marquee.y0 = mx, my
			marquee.x1, marquee.y1 = mx, my
			return
		end

		local first = DM.EditorPick.PickFace( view, px, py )

		paint.active = true
		paint.remove = first ~= nil and Editor.IsFaceSelected( first.id )

		applySelection( view, mx, my )
	end

	viewport.OnMouseReleased = function( self, code )
		if code == MOUSE_RIGHT and look.pending then
			look.pending = false
			if Editor.IsDrawingPolygon() then return end
			local mx, my = gui.MousePos()
			openViewportMenu()
			return
		end

		if code == MOUSE_MIDDLE then
			self:MouseCapture( false )
			Editor.EndPan()
			return
		end

		DM.Gizmo.OnMouseReleased()
		paint.active = false
	end

	viewport.OnMouseWheeled = function( _, delta )
		local mx, my = gui.MousePos()
		Editor.Zoom( delta, mx, my )
		return true
	end

	viewport.OnMouseDoublePressed = function( _, code )
		if code ~= MOUSE_LEFT then return end
		if Editor.IsDrawingPolygon() then return end

		local mx, my = gui.MousePos()
		Editor.Cam.focus = Editor.GetCursorWorldPos( mx, my )
		Editor.Cam.mode = "orbit"
	end

	return viewport
end

local ICONS = {
	MOVE = { {10,1,10,19}, {1,10,19,10}, {7,4,10,1,13,4}, {7,16,10,19,13,16}, {4,7,1,10,4,13}, {16,7,19,10,16,13} },
	ROTATE = { {17,13,16,15,14,17,11,18,8,18,5,16,3,13,2,10,3,7,5,4,8,2,11,2,14,3,16,5,17,8}, {12,8,17,8,17,3} },
	SCALE = { {3,3,3,17,17,17}, {8,12,18,2}, {11,2,18,2,18,9} },
	ADD = { {10,3,10,17}, {3,10,17,10} },
	DUPLICATE = { {7,7,18,7,18,18,7,18,7,7}, {13,4,13,2,2,2,2,13,4,13} },
	DELETE = { {3,5,17,5}, {7,5,7,2,13,2,13,5}, {5,5,6,18,14,18,15,5}, {8,8,8,15}, {12,8,12,15} },
	TINT = { {10,2,3,13,4,17,8,19,12,19,16,17,17,13,10,2}, {10,7,10,16} },
	COLOR = { {3,9,9,3,16,10,9,17,7,18,5,17,1,13,1,11,3,9}, {3,11,14,11}, {6,7,3,4,3,2,5,2,8,5}, {17,12,15,16,15,17,17,19,19,17,19,16,17,12} },
	ROAD = { {5,2,2,18}, {15,2,18,18}, {10,2,10,5}, {10,8,10,11}, {10,14,10,18} },
	HIDE = { {1,10,5,5,10,3,15,5,19,10,15,15,10,17,5,15,1,10}, {2,2,18,18} },
	ISOLATE = { {2,7,2,2,7,2}, {13,2,18,2,18,7}, {18,13,18,18,13,18}, {7,18,2,18,2,13}, {7,7,13,7,13,13,7,13,7,7} },
	['SHOW ALL'] = { {1,10,5,5,10,3,15,5,19,10,15,15,10,17,5,15,1,10}, {7,10,10,7,13,10,10,13,7,10} },
	FOCUS = { {2,7,2,2,7,2}, {13,2,18,2,18,7}, {18,13,18,18,13,18}, {7,18,2,18,2,13}, {10,6,10,14}, {6,10,14,10} },
	PROPERTIES = { {2,5,18,5}, {2,15,18,15}, {6,2,6,8}, {14,12,14,18} },
	OUTLINER = { {2,2,2,16,6,16}, {2,6,6,6}, {9,4,18,4,18,8,9,8,9,4}, {9,14,18,14,18,18,9,18,9,14} },
	CUTAWAY = { {2,5,10,1,18,5,10,9,2,5}, {2,10,10,14,18,10,18,15,10,19,2,15,2,10}, {10,14,10,19} },
	['FLY CAM'] = { {2,6,13,6,13,16,2,16,2,6}, {13,9,19,6,19,16,13,13} },
	LAYERS = { {1,6,10,1,19,6,10,11,1,6}, {1,10,10,15,19,10}, {1,14,10,19,19,14} },
	EXIT = { {4,4,16,16}, {16,4,4,16} },
}

local function drawIcon( name, x, y, color )
	surface.SetDrawColor( color )
	for _, path in ipairs( ICONS[name] or ICONS.LAYERS ) do
		for i = 1, #path - 2, 2 do
			surface.DrawLine( x + path[i], y + path[i + 1], x + path[i + 2], y + path[i + 3] )
		end
	end
end

local function createTopBar( parent )
	local bar = makePanel( parent )
	bar:SetTall( TOP_H )
	bar.Paint = function( self, w, h )
		panelChrome( self, w, h )
		if not self.dmModesX then return end
		surface.SetDrawColor( COL_LINE )
		surface.DrawRect( self.dmModesX - 17, 14, 1, h - 28 )
		draw.RoundedBox( 4, self.dmModesX - 3, 10, self.dmModesW + 6, 36, COL_FIELD )
	end
	local identity = vgui.Create( "DPanel", bar )
	identity:SetPos( 16, 0 )
	identity.Paint = function( _, w, h )
		drawIcon( "LAYERS", 0, 18, COL_ACCENT )
		draw.SimpleText( caption( "MINIMAP EDITOR" ), "DM_EditorHeading", 32, 20,
			COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		local dirty = S.dirty
		draw.SimpleText( ( dirty and "•  " or "" ) .. game.GetMap(), "DM_EditorSmall", 32, 38,
			dirty and COL_ACCENT or COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	identity:SetTooltip( game.GetMap() )

	local modes = {}
	local function addMode( label, mode )
		local button = flatButton( bar, label, function()
			if Editor.IsDrawingPolygon() then Editor.CancelPolygonZone() end
			S.mode = mode
			if mode == DM.EDITOR_MODE.OBJECT then Editor.ClearFaceSelection()
			else Editor.SelectObject( nil, nil ) end
			buildProps()
		end, function() return S.mode == mode end, 32 )
		surface.SetFont( "DM_EditorSmall" )
		button:SetWide( math.max( 88, surface.GetTextSize( caption( label ) ) + 28 ) )
		button:SetTooltip( caption( label ) .. " · Tab" )
		button.Paint = function( self, w, h )
			local active = S.mode == mode
			if active or self:IsHovered() then
				draw.RoundedBox( 3, 0, 0, w, h, active and COL_ACTIVE or COL_ROW )
			end
			draw.SimpleText( caption( label ), "DM_EditorSmall", w * 0.5, h * 0.5,
				active and COL_TEXT or COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		modes[#modes + 1] = button
	end
	addMode( "OBJECT", DM.EDITOR_MODE.OBJECT )
	addMode( "FACE", DM.EDITOR_MODE.FACE )

	local counter = vgui.Create( "DPanel", bar )
	counter.Paint = function( self, w, h )
		local selection = Editor.GetSelection()
		local text
		if selection then
			text = L( DM.OBJ_NAME[selection.kind] ) .. ": " ..
				( selection.obj.model or DM.MapData.DisplayName( selection.obj ) )
		elseif S.faceCount > 0 then text = L( "%d selected", S.faceCount )
		else text = caption( "nothing selected" ) end
		draw.SimpleText( fitText( self, text, "DM_EditorSmall", w ), "DM_EditorSmall", 0, h * 0.5,
			COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	bar.actions = {}
	local function addAction( label, onClick )
		local button = flatButton( bar, label, onClick, nil, 32 )
		surface.SetFont( "DM_EditorSmall" )
		button:SetWide( math.max( 80, surface.GetTextSize( caption( label ) ) + 28 ) )
		bar.actions[#bar.actions + 1] = button
		return button
	end
	addAction( "RESET", function()
		confirmDialog( "Reset the editor", "Discard every unsaved change?", {
			{ label = "Cancel" },
			{ label = "Reset", primary = true, run = function()
				Editor.Reset()
				buildProps()
				Editor.RebuildOutliner()
			end },
		} )
	end )
	local save = addAction( "SAVE", function() if not S.saving then Editor.Save() end end )
	save:SetTooltip( caption( "SAVE" ) .. " · Ctrl+S" )
	save.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, S.saving and COL_ACTIVE or
			( self:IsHovered() and COL_ACCENT_HOVER or COL_ACCENT ) )
		draw.SimpleText( S.saving and "…" or caption( "SAVE" ), "DM_EditorHeading", w * 0.5, h * 0.5,
			S.saving and COL_TEXT or COL_FIELD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	local close = addAction( "EXIT", function() Editor.Close() end )
	close:SetWide( 32 )
	close.Paint = function( self, w, h )
		if self:IsHovered() then draw.RoundedBox( 3, 0, 0, w, h, COL_HOVER ) end
		drawIcon( "EXIT", ( w - 20 ) * 0.5, ( h - 20 ) * 0.5, COL_DIM )
	end

	bar.PerformLayout = function( self, w )
		local rx = w - 12
		for i = #self.actions, 1, -1 do
			local button = self.actions[i]
			rx = rx - button:GetWide()
			button:SetPos( rx, 12 )
			rx = rx - 8
		end
		local modesW = modes[1]:GetWide() + modes[2]:GetWide() + 2
		local x = math.min( 232, math.max( 56, rx - modesW - 16 ) )
		self.dmModesX, self.dmModesW = x, modesW
		identity:SetSize( math.max( 0, x - 32 ), TOP_H )
		for _, button in ipairs( modes ) do
			button:SetPos( x, 12 )
			x = x + button:GetWide() + 2
		end
		counter:SetPos( x + 24, 12 )
		counter:SetSize( math.max( 0, rx - x - 40 ), 32 )
		counter:SetVisible( rx - x > 140 )
	end
	return bar
end

local function createRail( parent )
	local rail = makePanel( parent, nil, RAIL_W )
	local list = skinScroll( vgui.Create( "DScrollPanel", rail ) )
	list:Dock( FILL )
	list:DockMargin( 6, 8, 5, 8 )
	local shortcuts = { DUPLICATE = "Ctrl+D", DELETE = "Del", FOCUS = "F", ISOLATE = "X", CUTAWAY = "C" }
	for index, group in ipairs( RAIL ) do
		if index > 1 then
			local divider = vgui.Create( "DPanel", list )
			divider:Dock( TOP )
			divider:SetTall( 11 )
			divider.Paint = function( _, w )
				surface.SetDrawColor( COL_LINE )
				surface.DrawRect( 8, 5, w - 16, 1 )
			end
		end
		for _, entry in ipairs( group.items ) do
			local active = entry.toggle or ( entry.tool and function() return S.tool == entry.tool end )
			local button = flatButton( list, entry.label, function()
				if entry.tool then selectTool( entry.tool ) else runAction( entry.action ) end
			end, active, 30 )
			button:Dock( TOP )
			button:DockMargin( 0, 1, 0, 1 )
			button:SetTooltip( caption( entry.label ) .. ( shortcuts[entry.label] and " · " .. shortcuts[entry.label] or "" ) )
			button.Paint = function( self, w, h )
				local selected = active and active()
				if selected or self:IsHovered() then
					draw.RoundedBox( 3, 0, 0, w, h, selected and COL_ACTIVE or COL_HOVER )
				end
				drawIcon( entry.label, math.floor( ( w - 20 ) * 0.5 ), ( h - 20 ) * 0.5,
					selected and COL_ACCENT or ( self:IsHovered() and COL_TEXT or COL_DIM ) )
			end
		end
	end
	return rail
end

local function createProps( parent )
	local props = makePanel( parent, "properties", PROPS_W )
	props:SetVisible( S.showPanel )

	return props
end

local function createOutliner( parent )
	local outliner = makePanel( parent, "outliner", PROPS_W )
	outliner:SetVisible( S.showOutliner )

	return outliner
end

local function createHintBar( parent )
	local bar = vgui.Create( "DPanel", parent )
	bar:SetTall( HINT_H )
	bar.Paint = drawHintBar
	return bar
end

local layoutKey = nil

local function layout( force )
	if not ui then return end
	local w, h = ScrW(), ScrH()
	local key = string.format( "%d:%d:%s:%s", w, h, tostring( S.showOutliner ), tostring( S.showPanel ) )
	if not force and key == layoutKey then return end
	layoutKey = key
	ui.frame:SetPos( 0, 0 )
	ui.frame:SetSize( w, h )
	ui.top:SetPos( 0, 0 )
	ui.top:SetSize( w, TOP_H )
	local available = math.max( 1, h - TOP_H - HINT_H )
	local sideW = ( S.showPanel or S.showOutliner ) and math.min( PROPS_W, math.floor( w * 0.3 ) ) or 0
	ui.rail:SetPos( 0, TOP_H )
	ui.rail:SetSize( RAIL_W, available )
	ui.viewport:SetPos( RAIL_W, TOP_H )
	ui.viewport:SetSize( math.max( 1, w - RAIL_W - sideW ), available )
	ui.props:SetVisible( S.showPanel )
	ui.outliner:SetVisible( S.showOutliner )
	local outlinerH = S.showOutliner and ( S.showPanel and math.floor( available * 0.35 ) or available ) or 0
	ui.outliner:SetPos( w - sideW, TOP_H )
	ui.outliner:SetSize( sideW, outlinerH )
	ui.props:SetPos( w - sideW, TOP_H + outlinerH )
	ui.props:SetSize( sideW, available - outlinerH )
	ui.hint:SetPos( 0, h - HINT_H )
	ui.hint:SetSize( w, HINT_H )
end

function Editor.CreateUI()
	Editor.DestroyUI()

	local frame = vgui.Create( "EditablePanel" )
	frame:SetSize( ScrW(), ScrH() )
	frame:SetPos( 0, 0 )
	frame:MakePopup()
	frame:SetKeyboardInputEnabled( true )
	frame.Paint = function() end

	local viewport = createViewport( frame )
	local top = createTopBar( frame )
	local rail = createRail( frame )
	local props = createProps( frame )
	local outliner = createOutliner( frame )
	local hint = createHintBar( frame )

	frame.OnKeyCodePressed = function( _, key )
		if ui and ( ui.typing or IsValid( ui.dialog ) or IsValid( ui.picker ) ) then return end

		if key == KEY_ESCAPE then
			if Editor.IsDrawingPolygon() then
				Editor.CancelPolygonZone()
				buildProps()
				return
			end

			if Editor.GetSelection() or S.faceCount > 0 then
				Editor.SelectObject( nil, nil )
				Editor.ClearFaceSelection()
				buildProps()
			else
				Editor.Close()
			end
			return
		end

		local ctrl = input.IsKeyDown( KEY_LCONTROL )
		local alt = input.IsKeyDown( KEY_LALT )

		if ctrl and key == KEY_Z then
			Editor.Undo()
			buildProps()
		elseif ctrl and key == KEY_Y then
			Editor.Redo()
			buildProps()
		elseif ctrl and key == KEY_S then
			Editor.Save()
		elseif ctrl and key == KEY_D then
			Editor.DuplicateSelection()
			buildProps()
			Editor.RebuildOutliner()
		elseif key == KEY_DELETE then
			Editor.DeleteSelection()
			buildProps()
			Editor.RebuildOutliner()
		elseif key == KEY_F then
			if alt then Editor.ResetCamera() else Editor.FocusSelection() end
		elseif key == KEY_TAB then
			S.mode = S.mode == DM.EDITOR_MODE.OBJECT and DM.EDITOR_MODE.FACE or DM.EDITOR_MODE.OBJECT
			buildProps()
		elseif key == KEY_X then
			S.isolate = not S.isolate
		elseif key == KEY_C then
			S.cutaway = not S.cutaway
		end
	end

	ui = {
		frame = frame,
		top = top,
		hint = hint,
		rail = rail,
		props = props,
		outliner = outliner,
		viewport = viewport,
	}

	layout( true )

	buildProps()
	Editor.RebuildOutliner()
end

function Editor.DestroyUI()
	closeColourPicker()

	if ui and IsValid( ui.frame ) then ui.frame:Remove() end
	ui = nil
	layoutKey = nil
	lastPropsKey = nil
	hoverRec = nil
	paint.active = false
	marquee.active = false
	gui.EnableScreenClicker( false )
end

function Editor.ConfirmExit()
	confirmDialog( "Close the minimap editor", "You have unsaved changes.", {
		{ label = "Cancel" },
		{ label = "Discard and exit", run = function() Editor.Close( true ) end },
		{ label = "Save and exit", primary = true, run = function() Editor.Save( true ) end },
	} )
end

hook.Add( "Think", "dm_editor_props_sync", function()
	if not Editor.IsOpen() or not ui then return end

	layout()

	local selection = Editor.GetSelection()
	local key = selection and tostring( selection.obj )
		or ( S.faceCount > 0 and "faces" or "tool:" .. S.tool )

	if key ~= lastPropsKey then
		lastPropsKey = key
		buildProps()
	end
end )

if reopen then Editor.CreateUI() end

