-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/cl_loading.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.Loading = DM.Loading or {}
local Loading = DM.Loading

local state = {
	active   = false,
	kind     = "panel",
	title    = "",
	progress = 0,
	shown    = 0,
}

function Loading.Show( kind, title )
	state.active   = true
	state.kind     = kind or "panel"
	state.title    = DM.L( title or "WORKING" )
	state.progress = 0
	state.shown    = 0
end

function Loading.SetProgress( progress )
	state.progress = Util.Clamp( progress or 0, 0, 1 )
end

function Loading.Hide()
	state.active = false
end

function Loading.IsFullscreen()
	return state.active and state.kind == "fullscreen"
end

function Loading.Draw( x, y, size, square )
	local theme = DM.Themes.GetActive()
	local ui = theme.ui
	local bg = theme.background

	local cx, cy = x + size * 0.5, y + size * 0.5
	local progress = state.shown

	draw.NoTexture()
	surface.SetDrawColor( bg.r, bg.g, bg.b, 235 )

	if square then
		surface.DrawRect( x, y, size, size )
	else
		surface.DrawPoly( Util.Circle( cx, cy, size * 0.5, 64 ) )
	end

	if square then
		local barH = math.max( size * 0.035, 4 )
		local barY = y + size - barH - 8

		surface.SetDrawColor( 0, 0, 0, 150 )
		surface.DrawRect( x + 8, barY, size - 16, barH )

		surface.SetDrawColor( ui.accent.r, ui.accent.g, ui.accent.b, 255 )
		surface.DrawRect( x + 8, barY, ( size - 16 ) * progress, barH )
	else
		local outer = size * 0.5 - 3
		local inner = outer - math.max( size * 0.03, 3 )

		surface.SetDrawColor( 0, 0, 0, 150 )
		Util.DrawArc( cx, cy, outer, inner, 1, 72 )

		surface.SetDrawColor( ui.accent.r, ui.accent.g, ui.accent.b, 255 )
		Util.DrawArc( cx, cy, outer, inner, progress, 72 )
	end

	local scale = size / 300

	draw.SimpleText( math.floor( progress * 100 ) .. "%", size > 220 and "DM_Big" or "DM_Title",
		cx, cy - 8 * scale, ui.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	draw.SimpleText( state.title, "DM_Small", cx, cy + 18 * scale,
		ui.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

local function paintFullscreen()
	local w, h = ScrW(), ScrH()

	surface.SetDrawColor( 8, 9, 12, 255 )
	surface.DrawRect( 0, 0, w, h )

	local size = math.min( w, h ) * 0.32
	Loading.Draw( w * 0.5 - size * 0.5, h * 0.5 - size * 0.5, size, false )
end

hook.Add( "HUDPaint", "dm_loading", function()
	if not state.active then return end

	state.shown = Util.Approach( state.shown, state.progress, 12, FrameTime() )

	if state.kind == "fullscreen" then
		paintFullscreen()
	end
end )

hook.Add( "HUDShouldDraw", "dm_loading_hide", function( name )
	if not Loading.IsFullscreen() then return end
	if name == "CHudCrosshair" or name == "CHudWeaponSelection" or name == "CHudAmmo" then
		return false
	end
end )

