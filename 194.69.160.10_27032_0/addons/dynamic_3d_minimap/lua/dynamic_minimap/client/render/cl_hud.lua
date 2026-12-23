-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_hud.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.HUD = DM.HUD or {}
local HUD = DM.HUD

local lastRender = 0
local rtMaterial = nil
local rtSize = 0
local hudView = nil

local CARDINALS = {
	{ yaw = 90,  text = "N" },
	{ yaw = 0,   text = "E" },
	{ yaw = 270, text = "S" },
	{ yaw = 180, text = "W" },
}

function HUD.GetRect()

	if DM.Config.Get( "dm_sv_hud_lock" ) then
		local unit = ScrH() * 0.01
		local size = DM.Config.Get( "dm_sv_hud_size" ) * unit
		local offsetX = DM.Config.Get( "dm_sv_hud_offset_x" ) * unit
		local offsetY = DM.Config.Get( "dm_sv_hud_offset_y" ) * unit
		local corner = DM.Config.Get( "dm_sv_hud_corner" )

		local x = ( corner == 1 or corner == 3 ) and ( ScrW() - size - offsetX ) or offsetX
		local y = ( corner == 2 or corner == 3 ) and ( ScrH() - size - offsetY ) or offsetY

		return Util.Clamp( x, 0, ScrW() - size ), Util.Clamp( y, 0, ScrH() - size ), size
	end

	local size = DM.Config.Get( "dm_cl_hud_size" )
	local margin = DM.Config.Get( "dm_cl_hud_margin" )
	local corner = DM.Config.Get( "dm_cl_hud_corner" )

	local x, y

	if corner == 0 then
		x, y = margin, margin
	elseif corner == 1 then
		x, y = ScrW() - size - margin, margin
	elseif corner == 3 then
		x, y = ScrW() - size - margin, ScrH() - size - margin
	else
		x, y = margin, ScrH() - size - margin
	end

	return x, y, size
end

function HUD.GetView() return hudView end

function HUD.ShouldDraw()
	if not DM.Config.Get( "dm_sv_enabled" ) then return false end
	if not DM.Config.Get( "dm_cl_enabled" ) then return false end

	local ply = LocalPlayer()
	if not IsValid( ply ) then return false end

	if DM.Editor and DM.Editor.IsOpen() then return false end
	if DM.Fullscreen and DM.Fullscreen.IsOpen() then return false end
	if DM.Loading.IsFullscreen() then return false end

	if hook.Run( "DynamicMinimapShouldDrawHUD" ) == false then return false end

	return true
end

local function isSquare()
	return DM.Config.Get( "dm_cl_hud_shape" ) == 1
end

HUD.IsSquare = isSquare

local function drawCircularTexture( material, x, y, size, alpha )
	local bg = DM.Themes.GetActive().background

	if isSquare() then
		draw.NoTexture()
		surface.SetDrawColor( bg.r, bg.g, bg.b, alpha )
		surface.DrawRect( x, y, size, size )

		surface.SetMaterial( material )
		surface.SetDrawColor( 255, 255, 255, alpha )
		surface.DrawTexturedRect( x, y, size, size )
		return
	end

	local radius = size * 0.5
	local poly = Util.Circle( x + radius, y + radius, radius, 72 )

	render.ClearStencil()
	render.SetStencilEnable( true )
	render.SetStencilWriteMask( 0xFF )
	render.SetStencilTestMask( 0xFF )
	render.SetStencilReferenceValue( 1 )
	render.SetStencilCompareFunction( STENCIL_ALWAYS )
	render.SetStencilPassOperation( STENCIL_REPLACE )
	render.SetStencilFailOperation( STENCIL_KEEP )
	render.SetStencilZFailOperation( STENCIL_KEEP )

	draw.NoTexture()
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.DrawPoly( poly )

	render.SetStencilCompareFunction( STENCIL_EQUAL )
	render.SetStencilPassOperation( STENCIL_KEEP )

	draw.NoTexture()
	surface.SetDrawColor( bg.r, bg.g, bg.b, alpha )
	surface.DrawRect( x, y, size, size )

	surface.SetMaterial( material )
	surface.SetDrawColor( 255, 255, 255, alpha )
	surface.DrawTexturedRect( x, y, size, size )

	render.SetStencilEnable( false )
end

local function screenRotation( view, worldYaw )
	return math.NormalizeAngle( view.yaw - worldYaw )
end

local function rotatePoint( px, py, rot )
	local rad = math.rad( rot )
	local c, s = math.cos( rad ), math.sin( rad )
	return px * c - py * s, px * s + py * c
end

local function projectToHUD( view, pos, x, y, size )
	local scale = size / math.max( view.w, 1 )
	local sx, sy, visible = Util.Project( view.projector, pos )

	local px = x + sx * scale
	local py = y + sy * scale

	local cx, cy = x + size * 0.5, y + size * 0.5
	local limit = size * 0.5 - 10

	local dx, dy = px - cx, py - cy

	if isSquare() then
		local inside = visible and math.abs( dx ) <= limit and math.abs( dy ) <= limit
		if inside then return px, py, true end

		if not visible then dx, dy = -dx, -dy end

		local scaleX = math.abs( dx ) > 0.001 and limit / math.abs( dx ) or math.huge
		local scaleY = math.abs( dy ) > 0.001 and limit / math.abs( dy ) or math.huge
		local edge = math.min( scaleX, scaleY )

		if edge == math.huge then return cx, cy - limit, false end

		return cx + dx * edge, cy + dy * edge, false
	end

	local distance = math.sqrt( dx * dx + dy * dy )

	if not visible or distance > limit then
		if distance < 0.001 then return cx, cy - limit, false end

		local nx, ny = dx / distance, dy / distance
		if not visible then nx, ny = -nx, -ny end

		return cx + nx * limit, cy + ny * limit, false
	end

	return px, py, true
end

HUD.ProjectToHUD = projectToHUD

local function drawDot( px, py, radius, color, outline )
	draw.NoTexture()

	if outline then
		surface.SetDrawColor( 0, 0, 0, 190 )
		surface.DrawPoly( Util.Circle( px, py, radius + 1.5, 14 ) )
	end

	surface.SetDrawColor( color.r, color.g, color.b, color.a or 255 )
	surface.DrawPoly( Util.Circle( px, py, radius, 14 ) )
end

HUD.DrawDot = drawDot

local function drawRing( x, y, size, view, ui, alpha )
	local radius = size * 0.5
	local cx, cy = x + radius, y + radius

	surface.SetDrawColor( ui.outline.r, ui.outline.g, ui.outline.b, alpha )

	if isSquare() then
		surface.DrawOutlinedRect( x, y, size, size, 2 )
	else
		local ring = Util.Circle( cx, cy, radius - 1, 72 )
		for i = 1, #ring do
			local a = ring[i]
			local b = ring[i % #ring + 1]
			surface.DrawLine( a.x, a.y, b.x, b.y )
		end
	end

	if not DM.Config.Get( "dm_cl_hud_ring" ) then return end

	local inset = radius - 14

	for _, mark in ipairs( CARDINALS ) do
		local rot = screenRotation( view, mark.yaw )
		local dx, dy = rotatePoint( 0, -inset, rot )

		if isSquare() then
			local longest = math.max( math.abs( dx ), math.abs( dy ) )
			if longest > 0.001 then
				local push = inset / longest
				dx, dy = dx * push, dy * push
			end
		end

		local col = mark.text == "N" and ui.accent or ui.textDim
		draw.SimpleText( mark.text, "DM_Tiny", cx + dx, cy + dy,
			Color( col.r, col.g, col.b, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
end

local function drawMarkers( x, y, size, view, ui, alpha )
	local doc = DM.MapData.Get()

	for _, poi in ipairs( doc.pois ) do
		local px, py, inside = projectToHUD( view, poi.pos, x, y, size )
		local col = Color( poi.color.r, poi.color.g, poi.color.b, alpha )

		drawDot( px, py, inside and 4 or 3, col, true )

		if inside and DM.Config.Get( "dm_cl_labels" ) then
			draw.SimpleText( poi.name, "DM_Tiny", px, py - 12,
				Color( col.r, col.g, col.b, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
		end
	end

	if DM.Config.Get( "dm_sv_player_waypoints" ) then
		for _, mark in pairs( DM.Waypoints.GetAll() ) do
			local px, py = projectToHUD( view, mark.pos, x, y, size )
			drawDot( px, py, 3.5, Color( mark.r, mark.g, mark.b, alpha ), true )
		end
	end

	local destination = DM.Navigation.GetDestination()
	if destination then
		local px, py = projectToHUD( view, destination, x, y, size )
		local col = ui.path

		drawDot( px, py, 5, Color( col.r, col.g, col.b, alpha ), true )
		draw.SimpleText( Util.FormatDistance( DM.Navigation.GetRemaining() ), "DM_Tiny",
			px, py + 8, Color( col.r, col.g, col.b, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
	end
end

local function drawFooter( x, y, size, alpha )
	local zone = DM.Zones.GetCurrent()
	local name = zone and zone.name or ""
	if name == "" then return end

	draw.SimpleText( name, "DM_ZoneLabelSmall", x + size * 0.5, y + size + 4,
		Color( 255, 255, 255, alpha ),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
end

local function updateTexture( size )
	local target = DM.Config.Get( "dm_cl_rt_size" )

	local pot = 256
	while pot * 2 <= target do pot = pot * 2 end

	local fpsCap = DM.Config.Get( "dm_cl_hud_fps" )
	local now = RealTime()

	local needsRender = rtMaterial == nil
		or pot ~= rtSize
		or fpsCap <= 0
		or ( now - lastRender ) >= ( 1 / fpsCap )

	local view = DM.Camera.BuildFollowView( pot, pot )
	hudView = view

	if not needsRender then return end

	lastRender = now
	rtSize = pot

	local clipZ = DM.Indoor.GetViewClipZ( view )
	local hasZones = #DM.MapData.Get().zones > 0
	local pixels = pot / math.max( size, 1 )

	local _, mat = DM.Renderer.DrawToTexture( "hud", pot, view, {
		clipZ       = clipZ,
		zoneFilter  = DM.RenderZones.Filter,
		props       = true,
		navigation  = true,
		zoneVolumes = hasZones,
		zoneAlpha   = 0.85,
		zoneLabels  = hasZones and DM.Config.Get( "dm_cl_labels" ) and {
			maxDistance = 6000,
			minPixels   = 12 * pixels,
			maxPixels   = 46 * pixels,
		} or nil,
		pathWidth   = 14,
	} )

	rtMaterial = mat
end

hook.Add( "HUDPaint", "dm_hud_paint", function()
	if not HUD.ShouldDraw() then return end

	local x, y, size = HUD.GetRect()
	local ui = DM.Themes.GetActive().ui
	local alpha = DM.Config.Get( "dm_cl_hud_alpha" )
	local square = isSquare()

	if DM.Bake.IsBusy() or not DM.Bake.IsReady() then
		if DM.Bake.IsBusy() then
			DM.Loading.Draw( x, y, size, square )
		else
			local bg = DM.Themes.GetActive().background

			draw.NoTexture()
			surface.SetDrawColor( bg.r, bg.g, bg.b, alpha * 0.85 )

			if square then
				surface.DrawRect( x, y, size, size )
			else
				surface.DrawPoly( Util.Circle( x + size * 0.5, y + size * 0.5, size * 0.5, 64 ) )
			end

			draw.SimpleText( DM.L( "MINIMAP OFFLINE" ), "DM_Small",
				x + size * 0.5, y + size * 0.5, ui.textDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		drawRing( x, y, size, hudView or DM.Camera.BuildFollowView( size, size ), ui, alpha )
		return
	end

	updateTexture( size )

	if not rtMaterial then return end

	drawCircularTexture( rtMaterial, x, y, size, alpha )
	drawRing( x, y, size, hudView, ui, alpha )
	drawMarkers( x, y, size, hudView, ui, alpha )

	drawFooter( x, y, size, alpha )
end )

