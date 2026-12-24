-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/ui/cl_style.lua
local DM = DynamicMinimap
local L = DM.L

DM.UIStyle = DM.UIStyle or {}
local Style = DM.UIStyle

Style.Colors = {
	panel = Color( 27, 29, 34 ), header = Color( 31, 33, 39 ),
	field = Color( 21, 23, 28 ), row = Color( 38, 41, 48 ),
	outline = Color( 48, 51, 58 ), text = Color( 225, 228, 234 ),
	textDim = Color( 148, 154, 167 ), accent = Color( 113, 156, 255 ),
	active = Color( 45, 60, 88 ), hover = Color( 47, 51, 60 ),
	accentHover = Color( 138, 174, 255 ),
}
local C = Style.Colors

surface.CreateFont( "DM_Editor", { font = "Roboto", size = 14, weight = 400, extended = true } )
surface.CreateFont( "DM_EditorSmall", { font = "Roboto", size = 13, weight = 400, extended = true } )
surface.CreateFont( "DM_EditorHeading", { font = "Roboto", size = 14, weight = 600, extended = true } )

local captions = {}
function Style.Caption( key )
	local text = L( key )
	if captions[text] then return captions[text] end
	local chars = {}
	for _, code in utf8.codes( text ) do
		if ( code >= 65 and code <= 90 ) or ( code >= 192 and code <= 222 and code ~= 215 )
			or ( code >= 1040 and code <= 1071 ) then code = code + 32
		elseif code == 1025 then code = 1105 end
		if #chars == 0 then
			if ( code >= 97 and code <= 122 ) or ( code >= 224 and code <= 254 and code ~= 247 )
				or ( code >= 1072 and code <= 1103 ) then code = code - 32
			elseif code == 1105 then code = 1025 end
		end
		chars[#chars + 1] = utf8.char( code )
	end
	local result = table.concat( chars )
	captions[text] = result
	return result
end

function Style.FitText( panel, text, font, width )
	if panel.dmFitText == text and panel.dmFitWidth == width and panel.dmFitFont == font then
		return panel.dmFitted
	end
	panel.dmFitText, panel.dmFitWidth, panel.dmFitFont = text, width, font
	surface.SetFont( font )
	local fitted = text
	if surface.GetTextSize( text ) > width then
		local low, high = 0, utf8.len( text ) or 0
		while low < high do
			local middle = math.ceil( ( low + high ) * 0.5 )
			if surface.GetTextSize( utf8.sub( text, 1, middle ) .. "…" ) <= width then low = middle
			else high = middle - 1 end
		end
		fitted = low > 0 and utf8.sub( text, 1, low ) .. "…" or ""
	end
	panel.dmFitted = fitted
	return fitted
end

function Style.Scroll( scroll )
	local bar = scroll:GetVBar()
	bar:SetWide( 5 )
	bar:SetHideButtons( true )
	bar.Paint = function() end
	bar.btnGrip.Paint = function( self, w, h )
		draw.RoundedBox( 2, 0, 0, w, h, self:IsHovered() and C.textDim or C.outline )
	end
	return scroll
end

function Style.MenuOption( option )
	option:SetFont( "DM_Editor" )
	option:SetTextColor( C.text )
	option.UpdateColours = function( self ) self:SetTextStyleColor( C.text ) end

	option.Paint = function( self, w, h )
		if not self:IsHovered() then return end

		local accent = C.accent
		draw.RoundedBox( 3, 2, 1, w - 4, h - 2, Color( accent.r, accent.g, accent.b, 70 ) )
	end

	return option
end

function Style.Menu( menu )
	menu:SetPaintBackground( false )
	menu:SetDrawColumn( false )

	menu.Paint = function( _, w, h )
		draw.RoundedBox( 4, 0, 0, w, h, C.header )

		surface.SetDrawColor( C.outline )
		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
	end

	return menu
end

function Style.Button( button, text, active )
	text = Style.Caption( text )
	button:SetText( "" )
	button:SetTooltip( text )
	button.Paint = function( self, w, h )
		local enabled = self:IsEnabled()
		local selected = active and active()
		draw.RoundedBox( 3, 0, 0, w, h, selected and ( enabled and C.active or C.hover ) or
			( enabled and self:IsHovered() and C.hover or C.row ) )
		draw.SimpleText( Style.FitText( self, text, "DM_Editor", w - 16 ), "DM_Editor",
			w * 0.5, h * 0.5, enabled and ( selected and C.accent or C.text ) or C.textDim,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	return button
end

function Style.CloseButton( button )
	button:SetText( "" )
	button:SetTooltip( Style.Caption( "close" ) )
	button.Paint = function( self, w, h )
		if self:IsHovered() then draw.RoundedBox( 3, 0, 0, w, h, C.hover ) end
		surface.SetDrawColor( self:IsHovered() and C.text or C.textDim )
		local x, y = math.floor( w * 0.5 ), math.floor( h * 0.5 )
		surface.DrawLine( x - 4, y - 4, x + 4, y + 4 )
		surface.DrawLine( x + 4, y - 4, x - 4, y + 4 )
	end
	return button
end

