-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_fullscreen.lua
local DM = DynamicMinimap
local Util = DM.Util
if not DM.UIStyle then include( "dynamic_minimap/client/ui/cl_style.lua" ) end
local Style = DM.UIStyle
local C = Style.Colors
local TOP_H = 56

DM.Fullscreen = DM.Fullscreen or {}
local Fullscreen = DM.Fullscreen
if Fullscreen.IsOpen and Fullscreen.IsOpen() then Fullscreen.Close() end

local frame = nil
local hoveredPoi = nil

local rig = {
	focus    = nil,
	yaw      = 0,
	pitch    = 55,
	distance = 4000,
	ortho    = nil,
	topDown  = nil,
}

local drag = { active = false, mode = nil, x = 0, y = 0 }

local KEY_HINTS = {
	{ keys = { "LMB" },      text = "orbit" },
	{ keys = { "RMB" },      text = "drag: pan / click: menu" },
	{ keys = { "WHEEL" },    text = "zoom" },
	{ keys = { "W", "A", "S", "D" }, text = "move" },
	{ keys = { "F" },        text = "focus me" },
	{ keys = { "R" },        text = "whole map" },
	{ keys = { "T" },        text = "top-down" },
	{ keys = { "O" },        text = "ortho" },
	{ keys = { "ESC" },      text = "close" },
}

local function mapBounds()
	return DM.Bake.GetBounds()
end

function Fullscreen.FrameMap()
	local mins, maxs = mapBounds()

	rig.focus = ( mins + maxs ) * 0.5
	rig.pitch = 62

	local extent = math.max( maxs.x - mins.x, maxs.y - mins.y )
	rig.distance = Util.Clamp( extent * 0.85, 800, 60000 )
end

function Fullscreen.FocusPlayer()
	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	rig.focus = ply:GetPos() + Vector( 0, 0, 16 )
	rig.yaw = ply:EyeAngles().yaw
	rig.pitch = 78
	rig.distance = Util.Clamp( rig.distance, 1200, 4500 )
end

local function useOrtho()
	if rig.ortho ~= nil then return rig.ortho end
	return DM.Config.Get( "dm_sv_ortho" )
end

local function useTopDown()
	if rig.topDown ~= nil then return rig.topDown end
	return DM.Config.Get( "dm_sv_topdown_lock" ) or DM.Config.Get( "dm_sv_worldmap_lock" )
end

local function buildView( x, y, w, h )
	if not rig.focus then Fullscreen.FrameMap() end

	local mins, maxs = mapBounds()
	local margin = 6000

	rig.focus.x = Util.Clamp( rig.focus.x, mins.x - margin, maxs.x + margin )
	rig.focus.y = Util.Clamp( rig.focus.y, mins.y - margin, maxs.y + margin )
	rig.focus.z = Util.Clamp( rig.focus.z, mins.z - margin, maxs.z + margin )

	local view = DM.Camera.BuildOrbitView{
		focus    = rig.focus,
		yaw      = rig.yaw,
		pitch    = useTopDown() and 89.9 or rig.pitch,
		distance = rig.distance,
		fov      = DM.Config.Get( "dm_sv_camera_fov" ),
		ortho    = useOrtho(),
		w        = w,
		h        = h,
	}

	view.x, view.y = x, y
	return view
end

local function worldUnderCursor( view, px, py )
	return DM.Marker.CursorGround( view, px, py, true )
end

local function poiUnderCursor( view, px, py, radius )
	local doc = DM.MapData.Get()
	local best, bestDist = nil, radius * radius

	for _, poi in ipairs( doc.pois ) do
		local sx, sy, visible = Util.Project( view.projector, poi.pos )
		if visible then
			local dx, dy = ( view.x + sx ) - px, ( view.y + sy ) - py
			local distSq = dx * dx + dy * dy
			if distSq < bestDist then
				best, bestDist = poi, distSq
			end
		end
	end

	return best
end

local function drawPoiMarkers( view )
	local doc = DM.MapData.Get()
	local ui = DM.Themes.GetActive().ui

	for _, poi in ipairs( doc.pois ) do
		local sx, sy, visible, depth = Util.Project( view.projector, poi.pos )

		if visible then
			local px, py = view.x + sx, view.y + sy
			local hovered = hoveredPoi == poi
			local scale = hovered and 1.35 or 1
			local col = poi.color

			surface.SetDrawColor( col.r, col.g, col.b, 120 )
			surface.DrawLine( px, py, px, py - 16 * scale )

			DM.HUD.DrawDot( px, py, 4.5 * scale, col, true )

			local label = poi.name
			if hovered then
				label = label .. "  -  " .. Util.FormatDistance( depth )
			end

			draw.SimpleTextOutlined( label, hovered and "DM_Label" or "DM_Small",
				px, py - 20 * scale, ui.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, Color( 0, 0, 0, 220 ) )
		end
	end
end

local function drawWaypoints( view )
	local ui = DM.Themes.GetActive().ui

	for _, mark in pairs( DM.Waypoints.GetAll() ) do
		local sx, sy, visible = Util.Project( view.projector, mark.pos )
		if visible then
			local px, py = view.x + sx, view.y + sy
			DM.HUD.DrawDot( px, py, 4, Color( mark.r, mark.g, mark.b, 255 ), true )
			draw.SimpleTextOutlined( mark.name, "DM_Tiny", px, py + 8,
				ui.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color( 0, 0, 0, 210 ) )
		end
	end
end

local function drawScaleBar( view, x, y, w, h )
	local ui = C

	local pixels = 160
	local worldPerPixel

	if view.ortho then
		worldPerPixel = ( view.ortho * 2 ) / h
	else
		local dist = view.origin:Distance( view.target )
		worldPerPixel = ( 2 * dist * math.tan( math.rad( view.fov ) * 0.5 ) ) / w
	end

	local units = pixels * worldPerPixel

	local bx, by = x + 30, y + h - 24
	surface.SetDrawColor( ui.text.r, ui.text.g, ui.text.b, 200 )
	surface.DrawRect( bx, by, pixels, 2 )
	surface.DrawRect( bx, by - 5, 2, 12 )
	surface.DrawRect( bx + pixels - 2, by - 5, 2, 12 )

	draw.SimpleText( Util.FormatDistance( units ), "DM_EditorSmall", bx + pixels * 0.5, by - 8,
		ui.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
end

local frozenAngles = nil

function Fullscreen.IsOpen()
	return IsValid( frame )
end

function Fullscreen.Close()
	if IsValid( frame ) then frame:Remove() end
	frame = nil
	frozenAngles = nil
	gui.EnableScreenClicker( false )
end

hook.Add( "StartCommand", "dm_fullscreen_freeze", function( ply, cmd )
	if not frozenAngles then return end
	if ply ~= LocalPlayer() then return end

	cmd:ClearMovement()
	cmd:ClearButtons()
	cmd:SetViewAngles( frozenAngles )
end )

function Fullscreen.Open()
	if IsValid( frame ) then return end
	if not DM.Config.Get( "dm_sv_enabled" ) then return end

	local ply = LocalPlayer()
	frozenAngles = IsValid( ply ) and ply:EyeAngles() or Angle( 0, 0, 0 )

	Fullscreen.FocusPlayer()

	frame = vgui.Create( "DFrame" )
	frame:SetSize( ScrW(), ScrH() )
	frame:SetPos( 0, 0 )
	frame:SetTitle( "" )
	frame:ShowCloseButton( false )
	frame:SetDraggable( false )
	frame:MakePopup()
	frame:SetKeyboardInputEnabled( false )

	frame.Paint = function( self, w, h )
		local theme = DM.Themes.GetActive()
		local ui = theme.ui
		local bg = theme.background

		surface.SetDrawColor( bg.r, bg.g, bg.b, 255 )
		surface.DrawRect( 0, 0, w, h )

		if DM.Bake.IsBusy() or not DM.Bake.IsReady() then
			if DM.Bake.IsBusy() then
				local size = math.min( w, h ) * 0.3
				DM.Loading.Draw( w * 0.5 - size * 0.5, h * 0.5 - size * 0.5, size, false )
			else
				draw.SimpleText( DM.L( "NO MAP DATA" ), "DM_Big",
					w * 0.5, h * 0.5, ui.textDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end

			return
		end

		local barH = DM.Keycaps.BarHeight( KEY_HINTS, w )
		local view = buildView( 0, TOP_H, w, h - TOP_H - barH )
		self.dmView = view

		DM.Renderer.DrawScene( view, {
			clipZ       = DM.Indoor.GetViewClipZ( view ),
			zoneFilter  = DM.RenderZones.Filter,
			props       = true,
			navigation  = true,
			zoneVolumes = true,
			zoneLabels  = DM.Config.Get( "dm_cl_labels" ) and {
				maxDistance = 60000,
				minPixels   = 14,
				maxPixels   = 96,
			} or nil,
			pathWidth   = 26,
		} )

		drawWaypoints( view )
		drawPoiMarkers( view )
		drawScaleBar( view, view.x, view.y, view.w, view.h )
		if DM.Navigation.HasDestination() then
			local info = DM.L( "route %s  (%s)", Util.FormatDistance( DM.Navigation.GetRemaining() ),
				DM.L( DM.Navigation.GetSourceName() ) )
			surface.SetFont( "DM_EditorSmall" )
			local width = math.min( surface.GetTextSize( info ) + 24, w - 32 )
			draw.RoundedBox( 3, w - width - 16, TOP_H + 16, width, 30, C.panel )
			draw.SimpleText( Style.FitText( self, info, "DM_EditorSmall", width - 24 ), "DM_EditorSmall",
				w - 28, TOP_H + 31, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		end
	end

	local header = vgui.Create( "DPanel", frame )
	header:SetPos( 0, 0 )
	header:SetSize( frame:GetWide(), TOP_H )
	header.Paint = function( self, w, h )
		surface.SetDrawColor( C.panel )
		surface.DrawRect( 0, 0, w, h )
		surface.SetDrawColor( C.outline )
		surface.DrawRect( 0, h - 1, w, 1 )
		draw.SimpleText( Style.Caption( "Fullscreen map" ), "DM_EditorHeading", 20, 20,
			C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( Style.FitText( self, game.GetMap(), "DM_EditorSmall", 200 ), "DM_EditorSmall",
			20, 39, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	local actions = {
		{ "focus me", "F", Fullscreen.FocusPlayer },
		{ "whole map", "R", Fullscreen.FrameMap },
		{ "top-down", "T", function() rig.topDown = not useTopDown() end, useTopDown },
		{ "ortho", "O", function() rig.ortho = not useOrtho() end, useOrtho },
	}
	local buttons, total = {}, 0
	surface.SetFont( "DM_Editor" )
	for _, action in ipairs( actions ) do
		local button = Style.Button( vgui.Create( "DButton", header ), action[1], action[4] )
		button.dmWidth = math.max( 84, surface.GetTextSize( Style.Caption( action[1] ) ) + 28 )
		button:SetTooltip( Style.Caption( action[1] ) .. "  ·  " .. action[2] )
		button.DoClick = action[3]
		buttons[#buttons + 1] = button
		total = total + button.dmWidth + 6
	end
	local close = Style.CloseButton( vgui.Create( "DButton", header ) )
	close.DoClick = Fullscreen.Close
	header.PerformLayout = function( self, w )
		local scale = math.min( 1, math.max( w - 290, 120 ) / total )
		local x = w - 56 - total * scale
		for _, button in ipairs( buttons ) do
			local width = ( button.dmWidth + 6 ) * scale - 6
			button:SetPos( x, 12 )
			button:SetSize( width, 32 )
			x = x + width + 6
		end
		close:SetPos( w - 44, 12 )
		close:SetSize( 32, 32 )
	end
	local footer = vgui.Create( "DPanel", frame )
	local barH = DM.Keycaps.BarHeight( KEY_HINTS, frame:GetWide() )
	footer:SetPos( 0, frame:GetTall() - barH )
	footer:SetSize( frame:GetWide(), barH )
	footer.Paint = function( _, w, h ) DM.Keycaps.DrawBar( 0, 0, w, h, KEY_HINTS ) end

	frame.Think = function( self )
		local view = self.dmView
		if not view then return end

		local mx, my = gui.MousePos()

		if drag.pending and input.IsMouseDown( MOUSE_RIGHT ) then
			if math.abs( mx - drag.startX ) + math.abs( my - drag.startY ) > 5 then
				drag.pending = false
				drag.active = true
				drag.mode = "pan"
				drag.x, drag.y = mx, my
			end
		end

		if drag.active then
			local dx, dy = mx - drag.x, my - drag.y
			drag.x, drag.y = mx, my

			if drag.mode == "orbit" then
				rig.yaw = math.NormalizeAngle( rig.yaw - dx * 0.4 )
				if not useTopDown() then
					rig.pitch = Util.Clamp( rig.pitch + dy * 0.3, 5, 89.5 )
				end
			else

				local scale = ( view.ortho and view.ortho * 2 or rig.distance ) / math.max( view.h, 1 )
				local right = view.angles:Right()
				local up = view.angles:Up()
				rig.focus = rig.focus - right * ( dx * scale ) - up * ( dy * scale )
			end

			if not input.IsMouseDown( MOUSE_LEFT ) and not input.IsMouseDown( MOUSE_RIGHT ) then
				drag.active = false
			end
		end

		hoveredPoi = poiUnderCursor( view, mx, my, 18 )

		local speed = ( view.ortho and view.ortho or rig.distance ) * 0.012
		local forward = Angle( 0, rig.yaw, 0 ):Forward()
		local right = Angle( 0, rig.yaw, 0 ):Right()

		if input.IsKeyDown( KEY_W ) then rig.focus = rig.focus + forward * speed end
		if input.IsKeyDown( KEY_S ) then rig.focus = rig.focus - forward * speed end
		if input.IsKeyDown( KEY_A ) then rig.focus = rig.focus - right * speed end
		if input.IsKeyDown( KEY_D ) then rig.focus = rig.focus + right * speed end
	end

	frame.OnMousePressed = function( self, code )
		local view = self.dmView
		if not view then return end

		local mx, my = gui.MousePos()
		if mx < view.x or mx > view.x + view.w or my < view.y or my > view.y + view.h then return end

		if code == MOUSE_LEFT then
			local poi = poiUnderCursor( view, mx, my, 18 )

			if poi then
				DM.Navigation.SetDestination( poi.pos, poi.name )
				surface.PlaySound( "buttons/button14.wav" )
				return
			end

			drag.active = true
			drag.mode = "orbit"
			drag.x, drag.y = mx, my
			return
		end

		if code == MOUSE_RIGHT then

			drag.pending = true
			drag.x, drag.y = mx, my
			drag.startX, drag.startY = mx, my
			return
		end

		if code == MOUSE_MIDDLE then
			drag.active = true
			drag.mode = "pan"
			drag.x, drag.y = mx, my
		end
	end

	local function openContextMenu( view, mx, my )
		local hit, hitNormal = worldUnderCursor( view, mx - view.x, my - view.y )
		if not hit then return end

		local menu = Style.Menu( DermaMenu() )
		local function option( label, callback ) return Style.MenuOption( menu:AddOption( DM.L( label ), callback ) ) end

		option( "Navigate here", function()
			DM.Navigation.SetDestination( hit, "Marked position", hitNormal )
		end )

		if DM.Config.Get( "dm_sv_player_waypoints" ) then
			option( "Place marker", function()
				DM.Waypoints.Set( hit, LocalPlayer():Nick() )
			end )

			option( "Remove my marker", function()
				DM.Waypoints.Clear()
			end )
		end

		if DM.Navigation.HasDestination() then
			menu:AddSpacer()
			option( "Clear route", function()
				DM.Navigation.Clear()
			end )
		end

		menu:Open()
	end

	frame.OnMouseReleased = function( self, code )
		if code == MOUSE_RIGHT and drag.pending then
			local mx, my = gui.MousePos()
			local moved = math.abs( mx - drag.startX ) + math.abs( my - drag.startY )

			drag.pending = false
			drag.active = false

			if moved <= 5 and self.dmView then
				openContextMenu( self.dmView, mx, my )
			end

			return
		end

		drag.pending = false
		drag.active = false
	end

	frame.OnMouseWheeled = function( self, delta )
		local view = self.dmView
		local mx, my = gui.MousePos()
		if not view or mx < view.x or mx > view.x + view.w or my < view.y or my > view.y + view.h then return end
		local step = 1 - delta * 0.12
		rig.distance = Util.Clamp( rig.distance * step, 300, 80000 )
		return true
	end

end

function Fullscreen.Toggle()
	if Fullscreen.IsOpen() then
		Fullscreen.Close()
	else
		Fullscreen.Open()
	end
end

local edge = {}

local function pressed( key )
	if key <= 0 then return false end

	local down = input.IsKeyDown( key ) or input.IsMouseDown( key )
	local was = edge[key]
	edge[key] = down

	return down and not was
end

local function typing()
	local focus = vgui.GetKeyboardFocus()
	return IsValid( focus )
end

hook.Add( "Think", "dm_fullscreen_keys", function()
	local mapKey = DM.Config.GetMapKey()
	local toggle = pressed( mapKey )
	local escape = pressed( KEY_ESCAPE )

	if Fullscreen.IsOpen() then
		if toggle or escape then
			Fullscreen.Close()
			return
		end

		if pressed( KEY_F ) then Fullscreen.FocusPlayer() end
		if pressed( KEY_R ) then Fullscreen.FrameMap() end
		if pressed( KEY_T ) then rig.topDown = not useTopDown() end
		if pressed( KEY_O ) then rig.ortho = not useOrtho() end
		return
	end

	if not toggle then return end
	if gui.IsGameUIVisible() then return end
	if DM.Editor and DM.Editor.IsOpen() then return end
	if DM.SettingsUI and DM.SettingsUI.IsOpen() then return end
	if typing() then return end

	Fullscreen.Open()
end )

hook.Add( "OnPauseMenuOpen", "dm_fullscreen_escape", function()
	if Fullscreen.IsOpen() then
		Fullscreen.Close()
		return false
	end
end )

-- Bloque uniquement une association de la commande de carte à M.
-- bind (string), pressed (bool), key (number). Renvoie true pour bloquer la commande.
hook.Add( "PlayerBindPress", "dm_fullscreen_map_bind", function( _, bind, pressed, key )
	if not pressed or key ~= KEY_M then return end
	if string.Trim( input.TranslateAlias( bind ) or bind ):lower() == "dm_map" then return true end
end )

concommand.Add( "dm_map", function()
	Fullscreen.Toggle()
end, nil, "Toggles the fullscreen minimap." )

