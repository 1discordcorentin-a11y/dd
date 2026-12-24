-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/ui/cl_keycaps.lua
local DM = DynamicMinimap
if not DM.UIStyle then include( "dynamic_minimap/client/ui/cl_style.lua" ) end
local C = DM.UIStyle.Colors

DM.Keycaps = DM.Keycaps or {}
local Keycaps = DM.Keycaps

local CAP_H = 22
local CAP_PAD = 9
local CAP_GAP = 3
local GROUP_GAP = 18
local LABEL_GAP = 7

local function capWidth( text )
	surface.SetFont( "DM_EditorSmall" )
	local w = surface.GetTextSize( text )
	return math.max( w + CAP_PAD * 2, CAP_H )
end

local function drawCap( x, y, text, ui )
	local w = capWidth( text )

	draw.RoundedBox( 3, x, y, w, CAP_H, C.row )
	draw.SimpleText( text, "DM_EditorSmall", x + w * 0.5, y + CAP_H * 0.5,
		C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	return w
end

function Keycaps.GroupWidth( group )
	surface.SetFont( "DM_EditorSmall" )
	local text = DM.L( group.text )

	local w = 0
	for i, key in ipairs( group.keys ) do
		w = w + capWidth( key )
		if i > 1 then w = w + CAP_GAP end
	end

	return w + LABEL_GAP + surface.GetTextSize( text )
end

function Keycaps.DrawGroup( x, y, group, ui )
	local capY = y - CAP_H * 0.5
	local text = DM.L( group.text )

	for _, key in ipairs( group.keys ) do
		x = x + drawCap( x, capY, key, ui ) + CAP_GAP
	end

	x = x - CAP_GAP + LABEL_GAP

	draw.SimpleText( text, "DM_EditorSmall", x, y, ui.textDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	surface.SetFont( "DM_EditorSmall" )
	return x + surface.GetTextSize( text )
end

function Keycaps.DrawBar( x, y, w, h, groups )
	local ui = C

	surface.SetDrawColor( C.panel )
	surface.DrawRect( x, y, w, h )

	surface.SetDrawColor( C.outline )
	surface.DrawRect( x, y, w, 1 )

	local rows = { { total = 0, groups = {} } }
	local limit = w - 60

	for _, group in ipairs( groups ) do
		local width = Keycaps.GroupWidth( group ) + GROUP_GAP
		local row = rows[#rows]

		if row.total + width > limit and #row.groups > 0 then
			rows[#rows + 1] = { total = 0, groups = {} }
			row = rows[#rows]
		end

		row.total = row.total + width
		row.groups[#row.groups + 1] = group
	end

	local rowH = h / #rows

	for r, row in ipairs( rows ) do
		local cx = x + ( w - ( row.total - GROUP_GAP ) ) * 0.5
		local cy = y + rowH * ( r - 0.5 )

		for _, group in ipairs( row.groups ) do
			cx = Keycaps.DrawGroup( cx, cy, group, ui ) + GROUP_GAP
		end
	end
end

function Keycaps.BarHeight( groups, width )
	local limit = width - 60
	local rows, total = 1, 0

	for _, group in ipairs( groups ) do
		local groupWidth = Keycaps.GroupWidth( group ) + GROUP_GAP

		if total + groupWidth > limit and total > 0 then
			rows = rows + 1
			total = 0
		end

		total = total + groupWidth
	end

	return rows * ( CAP_H + 12 )
end

