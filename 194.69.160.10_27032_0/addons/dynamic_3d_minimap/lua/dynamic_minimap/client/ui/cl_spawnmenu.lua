-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/ui/cl_spawnmenu.lua
local DM = DynamicMinimap
local L = DM.L
if not DM.UIStyle then include( "dynamic_minimap/client/ui/cl_style.lua" ) end
local Style = DM.UIStyle
local C = Style.Colors

DM.SpawnmenuUI = DM.SpawnmenuUI or {}
local SpawnmenuUI = DM.SpawnmenuUI

local function skinHost( panel )
	local canvas = panel:GetParent()
	local host = IsValid( canvas ) and canvas:GetParent()
	if not IsValid( host ) or not host.GetCanvas or host:GetCanvas() ~= canvas then return end
	if host.dmMinimapBackground then
		host.dmMinimapBackground.panel = panel
		return
	end

	local state = { panel = panel, paint = host.Paint }
	host.dmMinimapBackground = state
	host.Paint = function( self, w, h )
		if IsValid( state.panel ) and state.panel:IsVisible() then
			surface.SetDrawColor( C.panel )
			surface.DrawRect( 0, 0, w, h )
			return
		end
		if state.paint then return state.paint( self, w, h ) end
	end
end

local function actionButton( parent, label, description, callback )
	label, description = L( label ), L( description )
	local button = vgui.Create( "DButton", parent )
	button:Dock( TOP )
	button:DockMargin( 0, 0, 0, 8 )
	button:SetTall( 56 )
	button:SetText( "" )
	button:SetTooltip( label .. "\n" .. description )
	button.DoClick = callback
	button.PerformLayout = function( self, w )
		local room = math.max( 32, w - 24 )
		if self.dmTextWidth == room then return end
		self.dmTextWidth = room
		self.dmTitle = Style.FitText( self, label, "DM_EditorHeading", room )
		surface.SetFont( "DM_EditorSmall" )
		local lines, line = {}, ""
		for word in string.gmatch( description, "%S+" ) do
			local nextLine = line == "" and word or line .. " " .. word
			if line ~= "" and surface.GetTextSize( nextLine ) > room then
				lines[#lines + 1], line = line, word
			else
				line = nextLine
			end
		end
		if line ~= "" then lines[#lines + 1] = line end
		self.dmLines = lines
		self:SetTall( 40 + #lines * 16 )
	end
	button.Paint = function( self, w, h )
		draw.RoundedBox( 3, 0, 0, w, h, self:IsHovered() and C.hover or C.row )
		draw.SimpleText( self.dmTitle or label, "DM_EditorHeading", 12, 10,
			C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		for i, line in ipairs( self.dmLines or {} ) do
			draw.SimpleText( line, "DM_EditorSmall", 12, 30 + ( i - 1 ) * 16,
				C.textDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
		end
	end
	return button
end

local function buildPanel( panel )
	SpawnmenuUI.panel = panel
	panel:ClearControls()
	panel:SetName( "Dynamic 3D Minimap" )
	panel:SetHeaderHeight( 40 )
	panel.Paint = function( _, w, h )
		surface.SetDrawColor( C.panel )
		surface.DrawRect( 0, 0, w, h )
	end
	panel.Header:SetText( "" )
	panel.Header.Paint = function( self, w, h )
		surface.SetDrawColor( C.header )
		surface.DrawRect( 0, 0, w, h )
		draw.SimpleText( Style.FitText( self, "Dynamic 3D Minimap", "DM_EditorHeading", w - 42 ),
			"DM_EditorHeading", 12, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		local x, y = w - 18, h * 0.5
		surface.SetDrawColor( C.textDim )
		if panel:GetExpanded() then
			surface.DrawLine( x - 3, y - 1, x, y + 2 )
			surface.DrawLine( x, y + 2, x + 3, y - 1 )
		else
			surface.DrawLine( x - 1, y - 3, x + 2, y )
			surface.DrawLine( x + 2, y, x - 1, y + 3 )
		end
	end
	panel.dmMinimapBaseLayout = panel.dmMinimapBaseLayout or panel.PerformLayout
	panel.PerformLayout = function( self, w, h )
		skinHost( self )
		self:dmMinimapBaseLayout( w, h )
	end

	local body = vgui.Create( "DSizeToContents", panel )
	body:SetSizeX( false )
	panel:AddItem( body )
	body:GetParent():DockPadding( 12, 12, 12, 12 )

	actionButton( body, "Settings", "HUD, marker, keys and quality.", function()
		DM.SettingsUI.Open()
	end )
	if IsValid( LocalPlayer() ) and LocalPlayer():IsSuperAdmin() then
		actionButton( body, "Server settings", "Rendering, camera and navigation.", function()
			DM.SettingsUI.OpenServer()
		end )
	end
	actionButton( body, "Fullscreen map", "Also bound to your map key.", function()
		DM.Fullscreen.Open()
	end )
	actionButton( body, "Map editor", "Roads, zones and render zones.", function()
		DM.Editor.RequestOpen()
	end )

	local rebuild = Style.Button( vgui.Create( "DButton", body ), "Rebuild the map" )
	rebuild:Dock( TOP )
	rebuild:DockMargin( 0, 4, 0, 0 )
	rebuild:SetTall( 34 )
	rebuild.DoClick = function() RunConsoleCommand( "dm_rebake" ) end
	panel:InvalidateLayout( true )
end

hook.Add( "PopulateToolMenu", "dm_populate_toolmenu", function()
	spawnmenu.AddToolMenuOption( "Utilities", "Minimap", "dm_minimap_main",
		L( "Minimap" ), "", "", buildPanel )
end )

local existing = SpawnmenuUI.panel
if not IsValid( existing ) and vgui.GetControlTable( "ControlPanel" ) and controlpanel and controlpanel.Get then
	existing = controlpanel.Get( "dm_minimap_main" )
end
if IsValid( existing ) and existing:GetInitialized() then buildPanel( existing ) end

