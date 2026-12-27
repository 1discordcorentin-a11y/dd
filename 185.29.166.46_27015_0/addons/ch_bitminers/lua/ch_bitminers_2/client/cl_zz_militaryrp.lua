-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/client/cl_zz_militaryrp.lua
-- Military RP : cours des ressources minables et menu de choix de la ressource (Bitminers 2).
-- Chargé après les autres fichiers client (ordre alphabétique de l'initialiseur).
local resources = CH_Bitminers.Config.Resources

-- Cours envoyés par le serveur (voir sv_zz_militaryrp.lua).
net.Receive( "CH_Bitminers_Net_ResourceRates", function()
	local count = net.ReadUInt( 4 )

	for index = 1, count do
		local rate = net.ReadUInt( 32 )
		if resources[ index ] then
			CH_Bitminers.ResourceRates[ index ] = CH_Bitminers.ClampResourceRate( index, rate )
		end
	end
end )

-- Écran « Bitcoin Price » : cours du bitcoin, ou de la première ressource si le BTC est retiré.
local btc_index = 1
for index, resource in ipairs( resources ) do
	if resource.Symbol == "BTC" then
		btc_index = index
		break
	end
end

-- Écran « Bitcoin Price » avec l'addon Cryptocurrencies : indice du BTC dans sa liste (l'addon d'origine
-- ne le renseignait pas). L'addon crypto se charge après le Bitminer, d'où la recherche différée.
local function find_crypto_btc()
	local currencies = CH_CryptoCurrencies and CH_CryptoCurrencies.Config and CH_CryptoCurrencies.Config.Currencies
	if not currencies then return end

	for index, crypto in ipairs( currencies ) do
		if crypto.Currency == "BTC" then
			CH_Bitminers.CryptoBTCIndexCL = index
			return
		end
	end
end
hook.Add( "InitPostEntity", "CH_Bitminers_MRP_CryptoBTC", find_crypto_btc )
find_crypto_btc()

function CH_Bitminers.BitcoinScreenRate()
	return CH_Bitminers.ResourceRates[ btc_index ] or resources[ btc_index ].Reference
end

-- Pictogrammes des ressources : image de l'addon pour le bitcoin, polygones pour l'éther et les lingots
-- (rien à télécharger pour les joueurs). Les polygones sont calculés une fois par position et taille.
local ingot_palettes = {
	XAU = { top = Color( 255, 222, 120 ), front = Color( 222, 168, 42 ), edge = Color( 255, 240, 175 ), stamp = Color( 150, 102, 10 ), text = "Au" },
	XAG = { top = Color( 236, 240, 246 ), front = Color( 168, 176, 190 ), edge = Color( 255, 255, 255 ), stamp = Color( 95, 102, 115 ), text = "Ag" },
}
local eth_colors = {
	Color( 160, 168, 236 ), Color( 112, 120, 200 ), Color( 128, 136, 214 ), Color( 82, 90, 168 ), Color( 160, 168, 236 ), Color( 112, 120, 200 ),
}
-- Facettes du losange Ethereum, dans un carré unité.
local eth_faces = {
	{ 0.5, 0.04, 0.5, 0.38, 0.2, 0.52 },
	{ 0.5, 0.04, 0.8, 0.52, 0.5, 0.38 },
	{ 0.2, 0.52, 0.5, 0.38, 0.5, 0.65 },
	{ 0.5, 0.38, 0.8, 0.52, 0.5, 0.65 },
	{ 0.2, 0.57, 0.5, 0.71, 0.5, 0.96 },
	{ 0.5, 0.71, 0.8, 0.57, 0.5, 0.96 },
}
-- Un lingot dans sa boîte : face du dessus, face avant, liseré de lumière.
local ingot_faces = {
	{ "top", 0.17, 0, 0.83, 0, 0.91, 0.3, 0.09, 0.3 },
	{ "front", 0.09, 0.3, 0.91, 0.3, 1, 1, 0, 1 },
	{ "edge", 0.09, 0.3, 0.91, 0.3, 0.915, 0.35, 0.085, 0.35 },
}
-- Pile de trois lingots : boîtes (x, y, largeur, hauteur) dans le carré unité, dessinées dans cet ordre.
local ingot_stack = { { 0.02, 0.6, 0.48, 0.3 }, { 0.5, 0.6, 0.48, 0.3 }, { 0.26, 0.31, 0.48, 0.3 } }

local function poly( coords, x, y, w, h, bx, by, bw, bh, first )
	local verts = {}
	for i = first, #coords, 2 do
		verts[ #verts + 1 ] = { x = x + ( bx + coords[ i ] * bw ) * w, y = y + ( by + coords[ i + 1 ] * bh ) * h }
	end

	-- surface.DrawPoly n'accepte que le sens horaire (y vers le bas).
	local area = 0
	for i = 1, #verts do
		local a, b = verts[ i ], verts[ i % #verts + 1 ]
		area = area + ( a.x * b.y - b.x * a.y )
	end
	if area < 0 then
		for i = 1, math.floor( #verts / 2 ) do
			verts[ i ], verts[ #verts - i + 1 ] = verts[ #verts - i + 1 ], verts[ i ]
		end
	end

	return verts
end

local icon_cache = {}
local image_materials = {}

local function build_icon( resource, x, y, size )
	local parts = {}

	if resource.Icon == "eth" then
		for i, face in ipairs( eth_faces ) do
			parts[ #parts + 1 ] = { eth_colors[ i ], poly( face, x, y, size, size, 0, 0, 1, 1, 1 ) }
		end
	else
		local palette = ingot_palettes[ resource.Symbol ] or ingot_palettes.XAU
		for _, box in ipairs( ingot_stack ) do
			for _, face in ipairs( ingot_faces ) do
				parts[ #parts + 1 ] = { palette[ face[1] ], poly( face, x, y, size, size, box[1], box[2], box[3], box[4], 2 ) }
			end
		end
		parts.stamp = palette
	end

	return parts
end

function CH_Bitminers.DrawResourceIcon( index, x, y, size, font, alpha )
	local resource = resources[ index ] or resources[1]

	if resource.Icon == "image" and resource.Image then
		image_materials[ index ] = image_materials[ index ] or Material( resource.Image, "smooth mips" )
		surface.SetMaterial( image_materials[ index ] )
		surface.SetDrawColor( 255, 255, 255, alpha or 255 )
		surface.DrawTexturedRect( x, y, size, size )
		return
	end

	if resource.Icon == "btc" then
		surface.SetMaterial( CH_Bitminers.Materials.BTCIcon )
		surface.SetDrawColor( 255, 255, 255, alpha or 255 )
		surface.DrawTexturedRect( x, y, size, size )
		return
	end

	local key = index .. ":" .. x .. ":" .. y .. ":" .. size
	local parts = icon_cache[ key ]
	if not parts then
		parts = build_icon( resource, x, y, size )
		icon_cache[ key ] = parts
	end

	draw.NoTexture()
	for i = 1, #parts do
		local col = parts[ i ][1]
		surface.SetDrawColor( col.r, col.g, col.b, alpha or 255 )
		surface.DrawPoly( parts[ i ][2] )
	end

	-- Poinçon sur la face avant du lingot du dessus.
	if parts.stamp and font then
		draw.SimpleText( parts.stamp.text, font, x + size * 0.5, y + size * 0.5, parts.stamp.stamp, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
end

local function create_fonts()
	surface.CreateFont( "CH_Bitminers_MRP_Title", { font = "Montserrat", size = math.max( 20, ScreenScale( 9 ) ), weight = 700 } )
	surface.CreateFont( "CH_Bitminers_MRP_Name", { font = "Montserrat", size = math.max( 18, ScreenScale( 7.5 ) ), weight = 600 } )
	surface.CreateFont( "CH_Bitminers_MRP_Stamp", { font = "Montserrat", size = math.max( 11, ScreenScale( 4 ) ), weight = 800 } )
	surface.CreateFont( "CH_Bitminers_MRP_Small", { font = "Montserrat", size = math.max( 15, ScreenScale( 5.5 ) ), weight = 500 } )
end
create_fonts()
hook.Add( "OnScreenSizeChanged", "CH_Bitminers_MRP_Fonts", create_fonts )

local color_text_dim = Color( 175, 185, 195 )
local color_selected = Color( 0, 180, 83, 40 )
local color_hover = Color( 255, 255, 255, 12 )

local menu

net.Receive( "CH_Bitminers_Net_OpenResourceMenu", function()
	local bitminer = net.ReadEntity()
	if not IsValid( bitminer ) then return end

	if IsValid( menu ) then menu:Remove() end

	local scr_w, scr_h = ScrW(), ScrH()
	local row_h = math.Round( scr_h * 0.075 )
	local pad = math.Round( scr_h * 0.012 )
	local header_h = math.Round( scr_h * 0.06 )
	local w = math.Round( math.max( 420, scr_w * 0.26 ) )
	local h = header_h + pad + #resources * ( row_h + pad ) + math.Round( scr_h * 0.04 )

	menu = vgui.Create( "DFrame" )
	menu:SetTitle( "" )
	menu:SetSize( w, h )
	menu:Center()
	menu:SetDraggable( false )
	menu:ShowCloseButton( false )
	menu:MakePopup()
	menu.Paint = function( self, pw, ph )
		draw.RoundedBox( 8, 0, 0, pw, ph, CH_Bitminers.Colors.BG )
		draw.RoundedBoxEx( 8, 0, 0, pw, header_h, CH_Bitminers.Colors.GrayBG, true, true, false, false )
		draw.SimpleText( "Que voulez-vous miner ?", "CH_Bitminers_MRP_Title", pad * 1.5, header_h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( "Le stock actuel est vendu avant le changement.", "CH_Bitminers_MRP_Small", pw / 2, ph - math.Round( scr_h * 0.02 ), color_text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	menu.Think = function( self )
		if not IsValid( bitminer ) or LocalPlayer():GetPos():DistToSqr( bitminer:GetPos() ) > 10000 then
			self:Remove()
		end
	end

	local close = vgui.Create( "DButton", menu )
	close:SetSize( header_h * 0.6, header_h * 0.6 )
	close:SetPos( w - header_h * 0.8, header_h * 0.2 )
	close:SetText( "" )
	close.Paint = function( self, bw, bh )
		draw.SimpleText( "✕", "CH_Bitminers_MRP_Name", bw / 2, bh / 2, self:IsHovered() and CH_Bitminers.Colors.Red or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	close.DoClick = function()
		menu:Remove()
	end

	for index, resource in ipairs( resources ) do
		local row = vgui.Create( "DButton", menu )
		row:SetPos( pad, header_h + pad + ( index - 1 ) * ( row_h + pad ) )
		row:SetSize( w - pad * 2, row_h )
		row:SetText( "" )
		row.Paint = function( self, bw, bh )
			local current = CH_Bitminers.ResourceIndex( bitminer ) == index

			draw.RoundedBox( 6, 0, 0, bw, bh, CH_Bitminers.Colors.GrayBG )
			if current then
				draw.RoundedBox( 6, 0, 0, bw, bh, color_selected )
			elseif self:IsHovered() then
				draw.RoundedBox( 6, 0, 0, bw, bh, color_hover )
			end
			draw.RoundedBoxEx( 6, 0, 0, 6, bh, resource.Color, true, false, true, false )

			local icon = math.floor( bh * 0.72 )
			local text_x = pad * 2 + icon
			CH_Bitminers.DrawResourceIcon( index, math.floor( pad * 1.2 ), math.floor( ( bh - icon ) / 2 ), icon, "CH_Bitminers_MRP_Stamp" )

			draw.SimpleText( resource.Name, "CH_Bitminers_MRP_Name", text_x, bh * 0.36, resource.Color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( current and "En cours de minage" or "Cliquer pour miner", "CH_Bitminers_MRP_Small", text_x, bh * 0.7, current and CH_Bitminers.Colors.Green or color_text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( "1 " .. resource.Unit .. " = " .. CH_Bitminers.FormatMoney( CH_Bitminers.ResourceRates[ index ] ), "CH_Bitminers_MRP_Name", bw - pad * 1.5, bh / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		end
		row.DoClick = function()
			if CH_Bitminers.ResourceIndex( bitminer ) ~= index then
				net.Start( "CH_Bitminers_Net_SelectResource" )
					net.WriteEntity( bitminer )
					net.WriteUInt( index, 4 )
				net.SendToServer()
			end

			menu:Remove()
		end
	end
end )

