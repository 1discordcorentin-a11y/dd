-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/ui/cl_settings.lua
local DM = DynamicMinimap
local Util = DM.Util
local Config = DM.Config
local L = DM.L
if not DM.UIStyle then include( "dynamic_minimap/client/ui/cl_style.lua" ) end
local Style = DM.UIStyle
local C = Style.Colors

DM.SettingsUI = DM.SettingsUI or {}
local SettingsUI = DM.SettingsUI

local reopen = SettingsUI.IsOpen and SettingsUI.IsOpen()
local reopenServer = reopen and SettingsUI.IsServerOpen()
if SettingsUI.Close then SettingsUI.Close() end

local WIDTH, HEIGHT = 920, 680
local SIDEBAR = 184
local ROW_H = 56
local CONTROL_W = 336

local frame = nil
local windowMode = nil

local CLIENT_PAGES = {
	{
		id = "minimap", title = "Minimap",
		items = {
			"dm_cl_language",
			"dm_cl_enabled",
			"dm_cl_hud_shape",
			"dm_cl_hud_corner",
			"dm_cl_hud_size",
			"dm_cl_hud_alpha",
			"dm_cl_hud_zoom",
			"dm_cl_hud_ring",
			"dm_cl_labels",
			"dm_cl_indoors",
			"dm_cl_clip_invert",
		},
	},
	{
		id = "marker", title = "Marker & keys",
		items = {
			"dm_cl_marker_scale",
			"dm_cl_npcs",
			"@bind",
			"dm_cl_rotate",
			"dm_cl_smooth",
		},
	},
	{
		id = "quality", title = "Quality",
		items = { "@quality", "dm_cl_map_textures", "dm_cl_material_colours" },
	},
	{
		id = "themes", title = "Themes",
		items = { "dm_cl_waypoint_sound", "@themes" },
	},
}

local SERVER_PAGES = {
	{
		id = "server", title = "Server", server = true,
		items = {
			"dm_sv_enabled",
			"dm_sv_prop_lod",
			"dm_sv_foliage",
			"dm_sv_height_shading",
			"dm_sv_face_shading",
			"dm_sv_height_invert",
			"dm_sv_water",
		},
	},
	{
		id = "server_hud", title = "Minimap placement", server = true,
		items = {
			"dm_sv_hud_lock",
			"dm_sv_hud_corner",
			"dm_sv_hud_offset_x",
			"dm_sv_hud_offset_y",
			"dm_sv_hud_size",
		},
	},
	{
		id = "server_themes", title = "Themes", server = true,
		items = {
			"dm_sv_allow_client_theme",
			"@server_themes",
		},
	},
	{
		id = "camera", title = "Camera", server = true,
		items = {
			"dm_sv_camera_height",
			"dm_sv_camera_back",
			"dm_sv_camera_fov",
			"dm_sv_ortho",
			"dm_sv_topdown_lock",
			"dm_sv_worldmap_lock",
		},
	},
	{
		id = "indoors", title = "Indoors", server = true,
		items = {
			"dm_sv_indoors",
			"dm_sv_cutaway_height",
		},
	},
	{
		id = "navigation", title = "Navigation", server = true,
		items = {
			"dm_sv_nav_enabled",
			"dm_sv_nav_roads",
			"dm_sv_player_waypoints",
		},
	},
	{
		id = "editor_access", title = "Map editor", server = true,
		items = {
			"dm_sv_editor_access",
			"@editor",
		},
	},
}

local function readValue( def )
	return Config.Get( def.name )
end

local function writeValue( def, value )
	if def.realm == "sv" then
		RunConsoleCommand( "dm_sv_set", def.name, Config.Coerce( def, value ) )
	else
		RunConsoleCommand( def.name, Config.Coerce( def, value ) )
	end
end

local function isSuperAdmin()
	local ply = LocalPlayer()
	return IsValid( ply ) and ply:IsSuperAdmin()
end

local function canWrite( def )
	if def.lockedBy and Config.Get( def.lockedBy ) then return false end
	if def.realm ~= "sv" then return true end
	return isSuperAdmin()
end

local function helpFor( def )
	if def.lockedBy and Config.Get( def.lockedBy ) then
		return "The server controls this setting."
	end

	return def.help
end

local function wrapText( text, font, maxWidth, maxLines )
	surface.SetFont( font )

	local lines, line = {}, ""

	for word in string.gmatch( text, "%S+" ) do
		local candidate = line == "" and word or ( line .. " " .. word )

		if line == "" or surface.GetTextSize( candidate ) <= maxWidth then
			line = candidate
		else
			lines[#lines + 1] = line
			line = word

			if #lines >= maxLines then
				line = ""
				break
			end
		end
	end

	if line ~= "" then lines[#lines + 1] = line end

	return lines
end

local function makeRow( parent, label, help, controlWidth )
	label, help = L( label ), L( help )
	local row = vgui.Create( "DPanel", parent )
	row:Dock( TOP )
	row:DockMargin( 0, 0, 0, 8 )
	row:SetTall( ROW_H )
	row.controlWidth = controlWidth or 0
	row.help = help
	row:SetTooltip( help )

	row.PerformLayout = function( self, w )
		local stacked = w - CONTROL_W < 260
		local available = stacked and w or w - CONTROL_W - 24
		self.titles = wrapText( label, "DM_Editor", available - ( self.locked and 20 or 0 ), 3 )
		self.lines = self.help ~= "" and wrapText( self.help, "DM_EditorSmall", available, 5 ) or {}
		local textH = #self.titles * 18 + ( #self.lines > 0 and 6 + #self.lines * 16 or 0 )
		local control = self.control
		local controlH = IsValid( control ) and control:GetTall() or 0
		if IsValid( control ) then
			local cw = math.min( self.controlWidth, w )
			control:SetWide( cw )
			if control.dmArrange then controlH = control:dmArrange( cw ) end
			control:SetPos( stacked and 0 or w - cw, stacked and textH + 12 or math.max( 4, ( textH - controlH ) * 0.5 ) )
		end
		if self.locked then
			surface.SetFont( "DM_Editor" )
			self.lockX = surface.GetTextSize( self.titles[#self.titles] or "" ) + 8
		end
		local tall = math.max( ROW_H, stacked and textH + 12 + controlH or math.max( textH, controlH ) + 8 )
		if self:GetTall() ~= tall then self:SetTall( tall ) end
	end
	row.Paint = function( self )
		for i, line in ipairs( self.titles or { label } ) do
			draw.SimpleText( line, "DM_Editor", 0, ( i - 1 ) * 18,
				self.locked and C.textDim or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		end
		if self.locked and self.lockX then
			local x, y = self.lockX, ( #self.titles - 1 ) * 18 + 4
			surface.SetDrawColor( C.textDim )
			surface.DrawOutlinedRect( x, y + 4, 8, 6, 1 )
			surface.DrawLine( x + 2, y + 4, x + 2, y + 1 )
			surface.DrawLine( x + 2, y + 1, x + 6, y + 1 )
			surface.DrawLine( x + 6, y + 1, x + 6, y + 4 )
		end
		local y = #( self.titles or { label } ) * 18 + 6
		for i, line in ipairs( self.lines or {} ) do
			draw.SimpleText( line, "DM_EditorSmall", 0, y + ( i - 1 ) * 16, C.textDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		end
	end
	return row
end

local function bindSetting( row, def )

	row.Think = function( self )
		local locked = not canWrite( def )
		if self.locked == locked then return end
		self.locked = locked
		self.help = L( helpFor( def ) )
		self:SetTooltip( self.help )
		self.control:SetEnabled( not locked )
		if locked then self.control.pushAt = nil end
		for _, child in ipairs( self.control:GetChildren() ) do child:SetEnabled( not locked ) end
		self:InvalidateLayout()
	end
	row:Think()
	return row
end

local function capsule( panel, key, x, y, w, h, colour )

	local shape = panel[key]
	if not shape or shape.w ~= w or shape.h ~= h then
		shape = { w = w, h = h, vertices = {} }
		local radius = h * 0.5
		for side = 0, 1 do
			for i = 0, 16 do
				local angle = math.rad( -90 + side * 180 + i * 180 / 16 )
				shape.vertices[#shape.vertices + 1] = {
					dx = ( side == 0 and w - radius or radius ) + math.cos( angle ) * radius,
					dy = radius + math.sin( angle ) * radius,
				}
			end
		end
		panel[key] = shape
	end
	for _, vertex in ipairs( shape.vertices ) do vertex.x, vertex.y = x + vertex.dx, y + vertex.dy end
	draw.NoTexture()
	surface.SetDrawColor( colour )
	surface.DrawPoly( shape.vertices )
end

local function addToggle( parent, def )
	local row = makeRow( parent, def.label, helpFor( def ), 40 )
	local enabled = canWrite( def )

	local switch = vgui.Create( "DButton", row )
	switch:SetSize( 40, 22 )
	switch:SetText( "" )
	switch:SetEnabled( enabled )
	row.control = switch

	switch.value = readValue( def ) and 1 or 0
	switch.anim = switch.value

	switch.DoClick = function( self )
		if not canWrite( def ) then return end
		writeValue( def, self.value == 1 and 0 or 1 )
		surface.PlaySound( "ui/buttonclick.wav" )
	end

	switch.Think = function( self )
		local live = readValue( def ) and 1 or 0
		self.value = live
		self.anim = Util.Approach( self.anim, live, 18, FrameTime() )
	end

	switch.Paint = function( self, w, h )
		local available = self:IsEnabled()
		local track = available and self.anim > 0.5 and C.accent or C.hover
		capsule( self, "dmTrack", 0, 0, w, h, track )
		local knobX = 3 + self.anim * ( w - h )
		capsule( self, "dmKnob", knobX, 3, h - 6, h - 6, available and C.text or C.textDim )
	end

	return bindSetting( row, def )
end

local function addSlider( parent, def )
	local row = makeRow( parent, def.label, helpFor( def ), CONTROL_W )
	local enabled = canWrite( def )

	local slider = vgui.Create( "DNumSlider", row )
	slider:SetSize( CONTROL_W, 30 )
	slider:SetText( "" )
	row.control = slider
	slider:SetMin( def.min or 0 )
	slider:SetMax( def.max or 100 )
	slider:SetDecimals( def.type == "float" and 2 or 0 )
	slider:SetValue( readValue( def ) )
	slider:SetEnabled( enabled )

	slider.Label:SetVisible( false )
	slider.PerformLayout = function( self ) self.Label:SetWide( 0 ) end
	slider.TextArea:SetWide( 64 )
	slider.TextArea:SetFont( "DM_Editor" )
	slider.TextArea:SetTextInset( 10, 0 )
	slider.TextArea.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, C.field )
		self:DrawTextEntryText( self:IsEnabled() and C.text or C.textDim, C.active, C.text )
	end
	slider.Slider:DockMargin( 0, 0, 12, 0 )
	slider.Slider.Knob:SetSize( 12, 12 )
	slider.Slider.Knob.Paint = function( self, w, h )
		capsule( self, "dmKnob", 0, 0, w, h, self:IsEnabled() and C.accent or C.textDim )
	end
	slider.Slider.Paint = function( self, w, h )
		draw.RoundedBox( 1, 6, h * 0.5 - 1, w - 12, 2, C.outline )
		draw.RoundedBox( 1, 6, h * 0.5 - 1, ( w - 12 ) * ( self:GetSlideX() or 0 ), 2,
			self:IsEnabled() and C.accent or C.textDim )
	end

	slider.OnValueChanged = function( self, value )
		if not canWrite( def ) or self.syncing then return end
		self.pending = value
		self.pushAt = RealTime() + 0.2
	end

	slider.Think = function( self )
		if self.pushAt and RealTime() >= self.pushAt then
			self.pushAt = nil
			if canWrite( def ) then writeValue( def, self.pending ) end
		elseif not self.pushAt and not self:IsEditing() then
			local live = readValue( def )
			if math.abs( ( self:GetValue() or 0 ) - live ) > 0.001 then
				self.syncing = true
				self:SetValue( live )
				self.syncing = nil
			end
		end
	end

	slider.OnRemove = function( self )
		if self.pushAt and canWrite( def ) then writeValue( def, self.pending ) end
	end
	return bindSetting( row, def )
end

local function addSegmented( parent, def )
	local keys = {}
	if def.choiceOrder then
		for _, value in ipairs( def.choiceOrder ) do keys[#keys + 1] = value end
	else
		for value in pairs( def.choices ) do keys[#keys + 1] = value end
		table.sort( keys )
	end

	local enabled = canWrite( def )
	local buttonW = 76
	surface.SetFont( "DM_Editor" )
	for _, value in ipairs( keys ) do buttonW = math.max( buttonW, surface.GetTextSize( L( def.choices[value] ) ) + 24 ) end
	local holderW = CONTROL_W
	local row = makeRow( parent, def.label, helpFor( def ), holderW )
	local holder = vgui.Create( "DPanel", row )
	holder:SetSize( holderW, 30 )
	holder.Paint = function() end
	row.control = holder
	local buttons = {}
	holder.dmArrange = function( self, w )
		local columns = math.max( 1, math.min( #keys, math.floor( ( w + 4 ) / ( buttonW + 4 ) ) ) )

		columns = math.ceil( #keys / math.ceil( #keys / columns ) )
		local width = ( w - ( columns - 1 ) * 4 ) / columns
		for i, button in ipairs( buttons ) do
			button:SetPos( ( ( i - 1 ) % columns ) * ( width + 4 ), math.floor( ( i - 1 ) / columns ) * 34 )
			button:SetSize( width, 30 )
		end
		local h = math.ceil( #keys / columns ) * 34 - 4
		if self:GetTall() ~= h then self:SetTall( h ) end
		return h
	end
	for _, value in ipairs( keys ) do
		local button = vgui.Create( "DButton", holder )
		buttons[#buttons + 1] = button
		button:SetEnabled( enabled )
		Style.Button( button, def.choices[value], function() return readValue( def ) == value end )
		button.DoClick = function()
			if not canWrite( def ) then return end
			writeValue( def, value )
			local previewed = def.name == "dm_cl_waypoint_sound" and DM.Navigation
				and DM.Navigation.PlayArrivalSound and DM.Navigation.PlayArrivalSound( value )
			if not previewed then surface.PlaySound( "ui/buttonclick.wav" ) end
			if def.name == "dm_cl_language" then
				timer.Simple( 0, function()
					if not SettingsUI.IsOpen() then return end
					SettingsUI.Close()
					SettingsUI.Open()
				end )
			end
		end
	end

	return bindSetting( row, def )
end

local function addBinder( parent )
	local def = Config.Defs["dm_cl_map_key"]
	local row = makeRow( parent, "Fullscreen map key", "Choose a key other than M. Escape cancels.", 164 )

	local button = vgui.Create( "DButton", row )
	button:SetSize( 150, 28 )
	button:SetText( "" )
	row.control = button

	button.listening = false

	button.DoClick = function( self )
		self.listening = true
		self:RequestFocus()
		surface.PlaySound( "ui/buttonclickrelease.wav" )
	end

	button.OnKeyCodePressed = function( self, key )
		if not self.listening then return end
		if key == KEY_M then return end
		self.listening = false

		if key == KEY_ESCAPE then return end

		RunConsoleCommand( def.name, tostring( key ) )
	end

	button.Think = function( self )
		if not self.listening then return end

		for _, code in ipairs( { MOUSE_MIDDLE, MOUSE_4, MOUSE_5 } ) do
			if input.IsMouseDown( code ) then
				self.listening = false
				RunConsoleCommand( def.name, tostring( code ) )
				return
			end
		end
	end

	button.Paint = function( self, w, h )
		local ui = C
		local col = self.listening and ui.accent or C.row

		draw.RoundedBox( 3, 0, 0, w, h, self:IsHovered() and not self.listening and C.hover or col )

		local key = Config.GetMapKey()
		local keyName = key > KEY_NONE and input.GetKeyName( key ) or nil
		local name = self.listening and L( "press a key..." ) or ( keyName and string.upper( keyName ) or "—" )

		draw.SimpleText( name, "DM_EditorSmall", w * 0.5, h * 0.5,
			self.listening and Color( 18, 20, 24 ) or ui.text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	return row
end

local function addAction( parent, label, help, text, onClick )
	local row = makeRow( parent, label, help, 184 )

	local button = vgui.Create( "DButton", row )
	button:SetSize( 170, 28 )
	button:SetText( L( text ) )
	button:SetFont( "DM_EditorSmall" )
	button.DoClick = onClick
	row.control = button

	Style.Button( button, text )

	return row
end

local function addThemes( parent, serverOnly )
	local allowClient = Config.Get( "dm_sv_allow_client_theme" )

	if not serverOnly then
		local note = vgui.Create( "DLabel", parent )
		note:Dock( TOP )
		note:DockMargin( 2, 0, 0, 10 )
		note:SetTall( 18 )
	note:SetWrap( true )
	note:SetAutoStretchVertical( true )
		note:SetFont( "DM_EditorSmall" )
		note:SetTextColor( C.textDim )
		note:SetText( L( allowClient and "Your choice only affects your screen."
			or "The server has locked theme selection." ) )
	end

	local function card( id, isServerRow )
		local isDefault = not isServerRow and id == nil
		local data = isDefault and DM.Themes.Get( DM.Themes.GetServerThemeId() )
			or ( id and DM.Themes.Get( id ) )

		local row = vgui.Create( "DButton", parent )
		row:Dock( TOP )
		row:DockMargin( 0, 0, 0, 6 )
		row:SetTall( 52 )
		row:SetText( "" )

		row.DoClick = function()
			if isServerRow then
				if not isSuperAdmin() then return end
				RunConsoleCommand( "dm_sv_set", "dm_sv_theme", id )
			else
				if not allowClient then return end
				RunConsoleCommand( "dm_cl_theme", id or "default" )
			end
			surface.PlaySound( "ui/buttonclick.wav" )
		end

		row.Paint = function( self, w, h )
			local personal = tostring( Config.Get( "dm_cl_theme" ) or "default" )
			local followsServer = not allowClient or personal == "" or personal == "default"
			local selected = isServerRow and ( DM.Themes.GetServerThemeId() == id )
				or ( isDefault and followsServer )
				or ( allowClient and not isServerRow and not isDefault and personal == id )

			local paintData = isDefault and DM.Themes.Get( DM.Themes.GetServerThemeId() ) or data
			draw.RoundedBox( 3, 0, 0, w, h, selected and C.active or ( self:IsHovered() and C.hover or C.row ) )
			local swatches = paintData and DM.Themes.GetSwatches( paintData ) or {}
			for i, col in ipairs( swatches ) do
				if col then
					draw.RoundedBox( 2, w - i * 23 - 14, ( h - 22 ) * 0.5, 19, 22, Color( col.r, col.g, col.b ) )
				end
			end
			local title = isDefault and ( L( "Server default" ) .. ": " .. L( paintData.name ) )
				or ( paintData and L( paintData.name ) or L( "Server default" ) )
			self:SetTooltip( title )
			draw.SimpleText( Style.FitText( self, title, "DM_Editor", w - #swatches * 23 - 56 ),
				"DM_Editor", 16, h * 0.5, selected and C.accent or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end

		return row
	end

	if serverOnly then
		local header = vgui.Create( "DLabel", parent )
		header:Dock( TOP )
		header:DockMargin( 2, 0, 0, 6 )
		header:SetTall( 20 )
		header:SetFont( "DM_EditorHeading" )
		header:SetTextColor( C.accent )
		header:SetText( L( "Server theme" ) )

		for _, id in ipairs( DM.Themes.Order ) do card( id, true ) end
		return
	end

	card( nil, false )
	for _, id in ipairs( DM.Themes.Order ) do card( id, false ) end
end

local function addQualityPresets( parent )
	local note = vgui.Create( "DLabel", parent )
	note:Dock( TOP )
	note:DockMargin( 2, 0, 0, 10 )
	note:SetTall( 18 )
	note:SetWrap( true )
	note:SetAutoStretchVertical( true )
	note:SetFont( "DM_EditorSmall" )
	note:SetTextColor( C.textDim )
	note:SetText( L( "Higher levels look sharper and take longer to generate." ) )

	for level = 0, 3 do
		local preset = Config.QualityPresets[level]

		local card = vgui.Create( "DButton", parent )
		card:Dock( TOP )
		card:DockMargin( 0, 0, 0, 6 )
		card:SetTall( 58 )
		card:SetText( "" )

		card.DoClick = function()
			Config.ApplyQualityPreset( level )
			surface.PlaySound( "ui/buttonclick.wav" )
		end

		card.PerformLayout = function( self, w )
			self.lines = wrapText( L( preset.description ), "DM_EditorSmall", w - 32, 3 )
			local tall = 38 + #self.lines * 16
			if self:GetTall() ~= tall then self:SetTall( tall ) end
		end
		card.Paint = function( self, w, h )
			local active = Config.GetQualityPreset() == level
			draw.RoundedBox( 3, 0, 0, w, h, active and C.active or ( self:IsHovered() and C.hover or C.row ) )
			draw.SimpleText( L( preset.name ), "DM_EditorHeading", 16, 12,
				active and C.accent or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			for i, line in ipairs( self.lines or {} ) do
				draw.SimpleText( line, "DM_EditorSmall", 16, 18 + i * 16, C.textDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
			end
		end
	end

	local rebuild = vgui.Create( "DButton", parent )
	rebuild:Dock( TOP )
	rebuild:DockMargin( 0, 10, 0, 0 )
	rebuild:SetTall( 32 )
	rebuild:SetText( L( "REGENERATE THE MAP" ) )
	rebuild:SetFont( "DM_EditorSmall" )
	rebuild.DoClick = function() RunConsoleCommand( "dm_rebake" ) end
	Style.Button( rebuild, "REGENERATE THE MAP" )
end

local function buildItem( parent, key )
	if key == "@quality" then
		addQualityPresets( parent )
		return
	end

	if key == "@bind" then
		addBinder( parent )
		return
	end

	if key == "@themes" then
		addThemes( parent, false )
		return
	end

	if key == "@server_themes" then
		addThemes( parent, true )
		return
	end

	if key == "@rebake" then
		addAction( parent, "Rebuild the map", "Re-reads the BSP and rebuilds the cached geometry.",
			"REBAKE", function() RunConsoleCommand( "dm_rebake" ) end )
		return
	end

	if key == "@editor" then
		addAction( parent, "Map editor", "Tag roads, create overlay zones and render zones.",
			"OPEN EDITOR", function()
				SettingsUI.Close()
				DM.Editor.RequestOpen()
			end )
		return
	end

	local def = Config.Defs[key]
	if not def then return end

	if def.type == "bool" then
		addToggle( parent, def )
	elseif def.choices then
		addSegmented( parent, def )
	elseif def.type == "int" or def.type == "float" then
		addSlider( parent, def )
	end
end

local function buildPage( container, page )
	container:Clear()

	local scroll = vgui.Create( "DScrollPanel", container )
	scroll:Dock( FILL )
	scroll:DockMargin( 28, 24, 22, 20 )
	Style.Scroll( scroll )

	scroll:GetCanvas():DockPadding( 0, 0, 20, 12 )

	local title = vgui.Create( "DLabel", scroll )
	title:Dock( TOP )
	title:DockMargin( 0, 0, 0, 20 )
	title:SetTall( 20 )
	title:SetFont( "DM_EditorHeading" )
	title:SetTextColor( C.text )
	title:SetText( L( page.title ) )

	for _, key in ipairs( page.items ) do
		buildItem( scroll, key )
	end
end

function SettingsUI.IsOpen() return IsValid( frame ) end
function SettingsUI.IsServerOpen() return IsValid( frame ) and windowMode == "server" end

function SettingsUI.Close()
	if IsValid( frame ) then frame:Remove() end
	frame = nil
	windowMode = nil
end

local function openWindow( pages, serverMode )
	local mode = serverMode and "server" or "client"

	if IsValid( frame ) then
		if windowMode == mode then
			frame:MakePopup()
			return
		end

		SettingsUI.Close()
	end

	windowMode = mode

	frame = vgui.Create( "DFrame" )
	frame:SetSize( math.min( WIDTH, ScrW() - 80 ), math.min( HEIGHT, ScrH() - 80 ) )
	frame:Center()
	frame:SetTitle( "" )
	frame:ShowCloseButton( false )
	frame:SetSizable( false )
	frame:MakePopup()

	frame.Paint = function( _, w, h )
		surface.SetDrawColor( C.panel )
		surface.DrawRect( 0, 0, w, h )
		surface.SetDrawColor( C.field )
		surface.DrawRect( 0, 56, SIDEBAR, h - 56 )
		surface.SetDrawColor( C.header )
		surface.DrawRect( 0, 0, w, 56 )
		surface.SetDrawColor( C.outline )
		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		surface.DrawRect( 0, 55, w, 1 )
		draw.SimpleText( Style.Caption( serverMode and "Server settings" or "Settings" ),
			"DM_EditorHeading", 20, 20, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( "Dynamic 3D Minimap", "DM_EditorSmall", 20, 39,
			C.textDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( "v" .. DM.VERSION, "DM_EditorSmall", w - 64, 28,
			C.textDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
	end

	local close = Style.CloseButton( vgui.Create( "DButton", frame ) )
	close:SetSize( 32, 32 )
	close:SetPos( frame:GetWide() - 44, 12 )
	close.DoClick = function() SettingsUI.Close() end

	local content = vgui.Create( "DPanel", frame )
	content:SetPos( SIDEBAR, 56 )
	content:SetSize( frame:GetWide() - SIDEBAR, frame:GetTall() - 56 )
	content.Paint = function() end

	local sidebar = vgui.Create( "DScrollPanel", frame )
	sidebar:SetPos( 0, 72 )
	sidebar:SetSize( SIDEBAR, frame:GetTall() - 88 )

	Style.Scroll( sidebar )
	local active = nil

	for _, page in ipairs( pages ) do
		local button = vgui.Create( "DButton", sidebar )
		button:Dock( TOP )
		button:DockMargin( 12, 0, 12, 4 )
		button:SetTall( 34 )
		button:SetText( "" )

		button.DoClick = function()
			active = page.id
			buildPage( content, page )
		end

		button:SetTooltip( L( page.title ) )
		button.Paint = function( self, w, h )
			local selected = active == page.id
			if selected or self:IsHovered() then
				draw.RoundedBox( 3, 0, 0, w, h, selected and C.active or C.row )
			end
			draw.SimpleText( Style.FitText( self, L( page.title ), "DM_Editor", w - 24 ),
				"DM_Editor", 12, h * 0.5, selected and C.accent or C.textDim,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end

		if not active then
			active = page.id
			buildPage( content, page )
		end
	end

	frame.OnKeyCodePressed = function( _, key )
		if key == KEY_ESCAPE then SettingsUI.Close() end
	end
end

function SettingsUI.Open()
	openWindow( CLIENT_PAGES, false )
end

function SettingsUI.OpenServer()
	if not isSuperAdmin() then return end
	openWindow( SERVER_PAGES, true )
end

function SettingsUI.Toggle()
	if SettingsUI.IsOpen() and windowMode == "client" then SettingsUI.Close() else SettingsUI.Open() end
end

function SettingsUI.ToggleServer()
	if SettingsUI.IsServerOpen() then SettingsUI.Close() else SettingsUI.OpenServer() end
end

concommand.Add( "dm_settings", function()
	SettingsUI.Toggle()
end, nil, "Opens the Dynamic 3D Minimap settings window." )

concommand.Add( "dm_server_settings", function()
	SettingsUI.ToggleServer()
end, nil, "Opens the Dynamic 3D Minimap server settings window." )

if reopen then
	if reopenServer then SettingsUI.OpenServer() else SettingsUI.Open() end
end

