-- oink.industries
-- lua source: @entities/ch_atm/cl_crypto_mrp.lua













local S = ENT.MRP_Shared
local imgui, sw, sh = S.imgui, S.sw, S.sh
local pos, ang, scale = S.pos, S.ang, S.scale
local mat_back, mat_page_back, mat_page_next = S.mat_back, S.mat_page_back, S.mat_page_next

local col_dim = Color( 255, 255, 255, 115 )
local col_grid = Color( 255, 255, 255, 18 )
local col_tab = Color( 255, 255, 255, 15 )
local col_tab_hover = Color( 255, 255, 255, 40 )
local col_fill_up = Color( 75, 174, 79, 40 )
local col_fill_down = Color( 243, 66, 53, 40 )


local col_cash = Color( 133, 187, 101 )
local col_bank = Color( 93, 173, 226 )
local col_pill_text = Color( 17, 17, 17 )

surface.CreateFont( "CH_ATM_MRP_Name", { font = "Roboto Condensed", size = 60, weight = 700 } )
surface.CreateFont( "CH_ATM_MRP_NameSmall", { font = "Roboto Condensed", size = 44, weight = 700 } )
surface.CreateFont( "CH_ATM_MRP_Price", { font = "Roboto Condensed", size = 54, weight = 500 } )
surface.CreateFont( "CH_ATM_MRP_PriceBold", { font = "Roboto Condensed", size = 54, weight = 700 } )
surface.CreateFont( "CH_ATM_MRP_PriceSmall", { font = "Roboto Condensed", size = 42, weight = 500 } )
surface.CreateFont( "CH_ATM_MRP_PriceSmallBold", { font = "Roboto Condensed", size = 42, weight = 700 } )
surface.CreateFont( "CH_ATM_MRP_Text", { font = "Roboto Condensed", size = 28, weight = 500 } )
surface.CreateFont( "CH_ATM_MRP_TextBold", { font = "Roboto Condensed", size = 28, weight = 700 } )
surface.CreateFont( "CH_ATM_MRP_Axis", { font = "Roboto Condensed", size = 17, weight = 500 } )

local RANGES = {
{ tab = "24 h", label = "sur 24 heures", date = "%H:%M" },
{ tab = "7 j", label = "sur 7 jours", date = "%d/%m" },
{ tab = "30 j", label = "sur 30 jours", date = "%d/%m" },
}
local DEFAULT_RANGE = 3




local function formatNumber( value, decimals )
value = tonumber( value ) or 0
local text = string.format( "%." .. decimals .. "f", math.abs( value ) )
local int, dec = string.match( text, "^(%d+)%.?(%d*)$" )
if not int then return text end

local grouped = string.gsub( string.reverse( string.gsub( string.reverse( int ), "(%d%d%d)", "%1 " ) ), "^ ", "" )
if dec ~= "" then
grouped = grouped .. "," .. dec
end
return ( value < 0 and "-" or "" ) .. grouped
end

local function priceDecimals( price )
price = math.abs( tonumber( price ) or 0 )
if price >= 1 then return 2 end
if price >= 0.01 then return 4 end
return 6
end

local function moneyWithSymbol( text )
local ply = LocalPlayer()
local symbol = ParadoxMRP and ParadoxMRP.GetCurrency and ParadoxMRP.GetCurrency( ply ) or "€"
if ParadoxMRP and ParadoxMRP.Settings and ParadoxMRP.Settings.currencyLeft then
return symbol .. " " .. text
end
return text .. " " .. symbol
end


local function formatPrice( value, decimals )
return moneyWithSymbol( formatNumber( value, decimals or priceDecimals( value ) ) )
end


local function formatMoney( value )
return CH_CryptoCurrencies.FormatMoney( math.floor( tonumber( value ) or 0 ) )
end


local function formatCrypto( amount )
local text = formatNumber( amount, 7 )
if string.find( text, ",", 1, true ) then
text = string.gsub( string.gsub( text, "0+$", "" ), ",$", "" )
end
return text
end

local function symbolOf( crypto )

return crypto.Currency == "EOR" and "once" or crypto.Currency
end

local function walletAmount( ply, crypto )
local wallet = ply.CH_CryptoCurrencies_Wallet and ply.CH_CryptoCurrencies_Wallet[ crypto.Currency ]
return wallet and tonumber( wallet.Amount ) or 0
end



local function typedCrypto( input_text, owns )
local amount = tonumber( input_text ) or 0
if amount > owns and amount - owns <= 1e-7 then return owns end
return amount
end



local function moneySource( use_bank )
if use_bank then
return "en banque", "votre compte passera à ", col_bank
end
return "en liquide", "votre liquide passera à ", col_cash
end

local function playerMoney( ply, use_bank )
if use_bank then
return CH_ATM.GetMoneyBankAccount( ply ) or 0
end
return CH_CryptoCurrencies.GetMoney( ply ) or 0
end


function CH_ATM.MRP_PriceLabel( crypto )
local price = tonumber( crypto.Price ) or 0
return "1 " .. symbolOf( crypto ) .. " = " .. formatPrice( price, price >= 1000 and 0 or nil )
end





CH_ATM.MRP_History = CH_ATM.MRP_History or {}
local next_request = {}
local queued = {}

net.Receive( "CH_CryptoCurrencies_Net_PriceHistory", function()
local index = net.ReadUInt( 6 )
local range = net.ReadUInt( 2 )
local count = net.ReadUInt( 8 )

local entry = { received = CurTime(), values = {}, times = {} }
for i = 1, count do
entry.times[ i ] = net.ReadUInt( 32 )
entry.values[ i ] = net.ReadFloat()
end

CH_ATM.MRP_History[ index .. ":" .. range ] = entry
end )

local function flushRequests()
if #queued == 0 then return end
if util.NetworkStringToID( "CH_CryptoCurrencies_Net_PriceHistory" ) == 0 then
queued = {}
return
end

net.Start( "CH_CryptoCurrencies_Net_PriceHistory" )
net.WriteUInt( #queued, 7 )
for _, request in ipairs( queued ) do
net.WriteUInt( request[ 1 ], 6 )
net.WriteUInt( request[ 2 ], 2 )
end
net.SendToServer()

queued = {}
end

local function queueHistory( index, range )
local key = index .. ":" .. range
local entry = CH_ATM.MRP_History[ key ]
local max_age = ( entry and #entry.values == 0 ) and 60 or 600

if entry and CurTime() - entry.received <= max_age then return end
if ( next_request[ key ] or 0 ) > CurTime() or #queued >= 100 then return end
next_request[ key ] = CurTime() + 15

if #queued == 0 then
timer.Simple( 0, flushRequests )
end
queued[ #queued + 1 ] = { index, range }
end

local function getHistory( index, range )
queueHistory( index, range )
return CH_ATM.MRP_History[ index .. ":" .. range ]
end


local function prefetchAllHistory()
for index in ipairs( CH_CryptoCurrencies and CH_CryptoCurrencies.CryptosCL or {} ) do
for range = 1, 3 do
queueHistory( index, range )
end
end
end

for _, name in ipairs( { "CRYPTO_HomeScreen", "CRYPTO_BrowseCurrencies" } ) do
local original = ENT[ name ]
if original then
ENT[ name ] = function( self, ... )
prefetchAllHistory()
return original( self, ... )
end
end
end





local function drawParts( parts, x, y, align )
local widths, total = {}, 0
for i, part in ipairs( parts ) do
surface.SetFont( part[ 3 ] )
widths[ i ] = surface.GetTextSize( part[ 1 ] )
total = total + widths[ i ]
end

if align == TEXT_ALIGN_CENTER then
x = x - total / 2
elseif align == TEXT_ALIGN_RIGHT then
x = x - total
end

for i, part in ipairs( parts ) do
draw.SimpleText( part[ 1 ], part[ 3 ], x, y, part[ 2 ], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
x = x + widths[ i ]
end
return total
end

local function partsWidth( parts )
local total = 0
for _, part in ipairs( parts ) do
surface.SetFont( part[ 3 ] )
total = total + surface.GetTextSize( part[ 1 ] )
end
return total
end

local function thickLine( x1, y1, x2, y2, half )
local dx, dy = x2 - x1, y2 - y1
local length = math.sqrt( dx * dx + dy * dy )
if length <= 0 then return end

local nx, ny = dy / length * half, -dx / length * half
surface.DrawPoly( {
{ x = x1 + nx, y = y1 + ny },
{ x = x2 + nx, y = y2 + ny },
{ x = x2 - nx, y = y2 - ny },
{ x = x1 - nx, y = y1 - ny },
} )
end


local function buildChart( entry, x, y, w, h )
local values = entry.values
local count = #values

local low, high = math.huge, -math.huge
for i = 1, count do
low = math.min( low, values[ i ] )
high = math.max( high, values[ i ] )
end
local margin = ( high - low ) * 0.1
if margin <= 0 then margin = math.max( high * 0.01, 0.000001 ) end
low, high = low - margin, high + margin

local left, right, top, bottom = x + 14, x + w - 88, y + 10, y + h - 30
local function px( i ) return left + ( i - 1 ) * ( right - left ) / ( count - 1 ) end
local function py( v ) return top + ( high - v ) * ( bottom - top ) / ( high - low ) end

local geometry = { left = left, right = right, top = top, bottom = bottom, points = {}, fills = {}, grid = {}, dates = {} }

for i = 1, count do
geometry.points[ i ] = { px( i ), py( values[ i ] ) }
end

for i = 1, count - 1 do
local a, b = geometry.points[ i ], geometry.points[ i + 1 ]
geometry.fills[ i ] = {
{ x = a[ 1 ], y = a[ 2 ] },
{ x = b[ 1 ], y = b[ 2 ] },
{ x = b[ 1 ], y = bottom },
{ x = a[ 1 ], y = bottom },
}
end

local axis_decimals = high >= 100 and 0 or priceDecimals( high )
for k = 0, 3 do
local value = low + ( high - low ) * k / 3
geometry.grid[ #geometry.grid + 1 ] = { py( value ), formatPrice( value, axis_decimals ) }
end

local times = entry.times
for k = 0, 4 do
local i = math.Round( 1 + k * ( count - 1 ) / 4 )
geometry.dates[ #geometry.dates + 1 ] = { px( i ), times[ i ] }
end

return geometry
end

local col_crosshair = Color( 255, 255, 255, 110 )
local col_axis_tag = Color( 60, 60, 60, 255 )
local DAYS = { "dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam." }

local function hoverDate( range, time )
return DAYS[ tonumber( os.date( "%w", time ) ) + 1 ] .. " " .. os.date( range == 1 and "%d/%m/%Y %H:%M" or "%d/%m/%Y", time )
end

local function dashedLine( x, y, w, h )
local horizontal = w > h
local length = horizontal and w or h
for offset = 0, length, 10 do
local size = math.min( 5, length - offset )
if horizontal then
surface.DrawRect( x + offset, y, size, 1 )
else
surface.DrawRect( x, y + offset, 1, size )
end
end
end


local function hoveredPoint( geometry )
local mx, my = imgui.CursorPos()
if not mx or mx < geometry.left - 6 or mx > geometry.right + 6 or my < geometry.top - 10 or my > geometry.bottom + 10 then return end

local count = #geometry.points
return math.Clamp( math.Round( 1 + ( mx - geometry.left ) / ( geometry.right - geometry.left ) * ( count - 1 ) ), 1, count )
end



local function drawChartHover( entry, range, geometry, color, i )
local px, py = geometry.points[ i ][ 1 ], geometry.points[ i ][ 2 ]

surface.SetDrawColor( col_crosshair )
dashedLine( px, geometry.top, 1, geometry.bottom - geometry.top )
dashedLine( geometry.left, py, geometry.right - geometry.left, 1 )

draw.RoundedBox( 7, px - 7, py - 7, 14, 14, color_white )
draw.RoundedBox( 5, px - 5, py - 5, 10, 10, color )


local price = formatPrice( entry.values[ i ], entry.values[ i ] >= 100 and 0 or nil )
surface.SetFont( "CH_ATM_MRP_Axis" )
local price_w = surface.GetTextSize( price ) + 10
draw.RoundedBox( 4, geometry.right + 3, py - 11, price_w, 22, color )
draw.SimpleText( price, "CH_ATM_MRP_Axis", geometry.right + 8, py, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )


local date = hoverDate( range, entry.times[ i ] )
local date_w = surface.GetTextSize( date ) + 14
local date_x = math.Clamp( px - date_w / 2, geometry.left - 10, geometry.right + 80 - date_w )
draw.RoundedBox( 4, date_x, geometry.bottom + 4, date_w, 24, col_axis_tag )
draw.SimpleText( date, "CH_ATM_MRP_Axis", date_x + date_w / 2, geometry.bottom + 16, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

local function drawChart( entry, range, x, y, w, h, going_up )
if not entry then
draw.SimpleText( "Chargement du cours…", "CH_ATM_MRP_Text", x + w / 2, y + h / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
return
end
if #entry.values < 2 then
draw.SimpleText( "Cours indisponible pour le moment", "CH_ATM_MRP_Text", x + w / 2, y + h / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
return
end

entry.geometry = entry.geometry or buildChart( entry, x, y, w, h )
local geometry = entry.geometry


for _, line in ipairs( geometry.grid ) do
surface.SetDrawColor( col_grid )
surface.DrawRect( geometry.left, line[ 1 ], geometry.right - geometry.left, 1 )
draw.SimpleText( line[ 2 ], "CH_ATM_MRP_Axis", geometry.right + 8, line[ 1 ], col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

local hovered = hoveredPoint( geometry )


for k, date in ipairs( hovered and {} or geometry.dates ) do
local align = ( k == 1 and TEXT_ALIGN_LEFT ) or ( k == #geometry.dates and TEXT_ALIGN_RIGHT ) or TEXT_ALIGN_CENTER
draw.SimpleText( os.date( RANGES[ range ].date, date[ 2 ] ), "CH_ATM_MRP_Axis", date[ 1 ], geometry.bottom + 16, col_dim, align, TEXT_ALIGN_CENTER )
end

local color = going_up and CH_ATM.Colors.Green or CH_ATM.Colors.Red


draw.NoTexture()
surface.SetDrawColor( going_up and col_fill_up or col_fill_down )
for _, poly in ipairs( geometry.fills ) do
surface.DrawPoly( poly )
end


surface.SetDrawColor( color )
local points = geometry.points
for i = 1, #points - 1 do
thickLine( points[ i ][ 1 ], points[ i ][ 2 ], points[ i + 1 ][ 1 ], points[ i + 1 ][ 2 ], 1.5 )
end


local last = points[ #points ]
draw.RoundedBox( 5, last[ 1 ] - 5, last[ 2 ] - 5, 10, 10, color )

if hovered then
drawChartHover( entry, range, geometry, color, hovered )
end
return hovered
end




function ENT:MRP_DrawCryptoOverview( ply, crypto, pressing )
local index = self.CRYPTO_Index
local range = self.MRP_ChartRange or DEFAULT_RANGE
local symbol = symbolOf( crypto )
local price = tonumber( crypto.Price ) or 0


surface.SetDrawColor( color_white )
surface.SetMaterial( crypto.Icon )
surface.DrawTexturedRect( 40, 75, 110, 110 )

surface.SetFont( "CH_ATM_MRP_Name" )
local name_font = surface.GetTextSize( crypto.Name ) > 325 and "CH_ATM_MRP_NameSmall" or "CH_ATM_MRP_Name"
draw.SimpleText( crypto.Name, name_font, 165, 105, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
draw.SimpleText( "Prix actuel, 1 unité", "CH_ATM_Font_ATMScreen_Size25", 167, 157, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )


local price_parts = {
{ "1 " .. symbol .. " = ", color_white, "CH_ATM_MRP_Price" },
{ formatPrice( price ), color_white, "CH_ATM_MRP_PriceBold" },
}
if partsWidth( price_parts ) > 450 then
price_parts[ 1 ][ 3 ] = "CH_ATM_MRP_PriceSmall"
price_parts[ 2 ][ 3 ] = "CH_ATM_MRP_PriceSmallBold"
end
drawParts( price_parts, 40, 225, TEXT_ALIGN_LEFT )


local entry = getHistory( index, range )
local going_up = true
if entry and #entry.values >= 2 and entry.values[ 1 ] > 0 then
local change = ( price - entry.values[ 1 ] ) / entry.values[ 1 ] * 100
going_up = change >= 0

surface.SetDrawColor( color_white )
surface.SetMaterial( going_up and CH_CryptoCurrencies.Materials.ArrowUpIcon or CH_CryptoCurrencies.Materials.ArrowDownIcon )
surface.DrawTexturedRect( 40, 267, 22, 22 )

drawParts( {
{ ( going_up and "+" or "" ) .. formatNumber( change, 1 ) .. " %  ", going_up and CH_ATM.Colors.Green or CH_ATM.Colors.Red, "CH_ATM_MRP_Text" },
{ RANGES[ range ].label, col_dim, "CH_ATM_MRP_Text" },
}, 70, 278, TEXT_ALIGN_LEFT )
end


draw.RoundedBox( 8, 500, 68, 530, 245, CH_ATM.Colors.DarkGray )
draw.SimpleText( "Cours réel", "CH_ATM_Font_ATMScreen_Size25", 514, 91, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

local tab_x = 1020
for r = #RANGES, 1, -1 do
surface.SetFont( "CH_ATM_Font_ATMScreen_Size25" )
local tab_w = surface.GetTextSize( RANGES[ r ].tab ) + 24
tab_x = tab_x - tab_w

local hovering = imgui.IsHovering( tab_x, 76, tab_w, 30 )
if hovering and pressing then
self.MRP_ChartRange = r
end

draw.RoundedBox( 8, tab_x, 76, tab_w, 30, ( r == range and CH_ATM.Colors.GMSBlue ) or ( hovering and col_tab_hover ) or col_tab )
draw.SimpleText( RANGES[ r ].tab, "CH_ATM_Font_ATMScreen_Size25", tab_x + tab_w / 2, 91, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
tab_x = tab_x - 6
end

local hovered = drawChart( entry, range, 500, 112, 530, 200, going_up )


if hovered then
local value = entry.values[ hovered ]
local diff = value > 0 and ( price - value ) / value * 100 or 0
draw.RoundedBox( 8, 506, 74, 305, 34, CH_ATM.Colors.DarkGray )
drawParts( {
{ formatPrice( value ) .. "  ", color_white, "CH_ATM_MRP_TextBold" },
{ "aujourd'hui " .. ( diff >= 0 and "+" or "" ) .. formatNumber( diff, 1 ) .. " %", diff >= 0 and CH_ATM.Colors.Green or CH_ATM.Colors.Red, "CH_ATM_Font_ATMScreen_Size20" },
}, 514, 91, TEXT_ALIGN_LEFT )
end


local owns = walletAmount( ply, crypto )
local money = playerMoney( ply, self.MRP_UseBank )

draw.RoundedBox( 8, 40, 328, 990, 52, CH_ATM.Colors.DarkGray )
drawParts( {
{ "Crypto : ", color_white, "CH_ATM_MRP_Text" },
{ formatCrypto( owns ) .. " " .. symbol, color_white, "CH_ATM_MRP_TextBold" },
{ "  ≈ " .. formatMoney( owns * price ), col_dim, "CH_ATM_MRP_Text" },
}, 58, 354, TEXT_ALIGN_LEFT )


local x = 1012
local balances = {
{ "Banque", formatMoney( CH_ATM.GetMoneyBankAccount( ply ) or 0 ), col_bank },
{ "Liquide", formatMoney( CH_CryptoCurrencies.GetMoney( ply ) or 0 ), col_cash },
}
for _, balance in ipairs( balances ) do
surface.SetFont( "CH_ATM_MRP_TextBold" )
local amount_w = surface.GetTextSize( balance[ 2 ] )
draw.SimpleText( balance[ 2 ], "CH_ATM_MRP_TextBold", x, 354, balance[ 3 ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
x = x - amount_w - 8

surface.SetFont( "CH_ATM_Font_ATMScreen_Size20" )
local pill_w = surface.GetTextSize( balance[ 1 ] ) + 16
draw.RoundedBox( 6, x - pill_w, 340, pill_w, 28, balance[ 3 ] )
draw.SimpleText( balance[ 1 ], "CH_ATM_Font_ATMScreen_Size20", x - pill_w / 2, 354, col_pill_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
x = x - pill_w - 26
end

return owns, money, price, symbol
end


local function drawExitButton( self, ply, pressing )
if self.Mobile or not CH_ATM.Config.ActivateWithCreditCard then return end

local hovering = imgui.IsHovering( 1020, 10, 32, 32 )
surface.SetDrawColor( color_white )
surface.SetMaterial( CH_ATM.IconTheme.Icons[ CH_ATM.GetIconTheme( ply ) ].mat_exit_atm )
surface.DrawTexturedRect( 1020, 10, 32, 32 )

if hovering and pressing then
net.Start( "CH_ATM_Net_PullOutCreditCard" )
net.WriteEntity( self )
net.SendToServer()
end
end

local function drawBackButton( pressing )
local hovering = imgui.IsHovering( 20, 605, 32, 32 )
surface.SetDrawColor( not hovering and color_white or CH_ATM.Colors.GMSBlue )
surface.SetMaterial( mat_back )
surface.DrawTexturedRect( 20, 605, 32, 32 )

return hovering and pressing
end

local col_pill_idle = Color( 255, 255, 255, 10 )


local function drawSourceSelector( self, x, label, pressing )
local label_w = drawParts( { { label, color_white, "CH_ATM_Font_ATMScreen_Size30" } }, x, 405, TEXT_ALIGN_LEFT )
local pill_x = x + label_w + 12

local options = { { true, "Banque", col_bank } }
if not self.Mobile then table.insert(options, 1, { false, "Liquide", col_cash }) end
for _, option in ipairs(options) do
surface.SetFont( "CH_ATM_Font_ATMScreen_Size25" )
local pill_w = surface.GetTextSize( option[ 2 ] ) + 22
local selected = ( self.MRP_UseBank == true ) == option[ 1 ]
local hovering = imgui.IsHovering( pill_x, 390, pill_w, 32 )

if hovering and pressing and not selected then
surface.PlaySound( "UI/buttonclick.wav" )
self.MRP_UseBank = option[ 1 ]
self.MRP_Shortcut = nil
end

draw.RoundedBox( 6, pill_x, 390, pill_w, 32, option[ 3 ] )
if not selected then
draw.RoundedBox( 6, pill_x + 2, 392, pill_w - 4, 28, hovering and CH_ATM.Colors.LightGray or CH_ATM.Colors.DarkGray )
end
draw.SimpleText( option[ 2 ], "CH_ATM_Font_ATMScreen_Size25", pill_x + pill_w / 2, 406, selected and col_pill_text or option[ 3 ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
pill_x = pill_x + pill_w + 8
end
end


local function drawEntry( x, label, value, unit, source, selector )
if selector then
drawSourceSelector( selector[ 1 ], x, label, selector[ 2 ] )
else
draw.SimpleText( label, "CH_ATM_Font_ATMScreen_Size30", x, 407, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end
draw.RoundedBox( 8, x, 430, 380, 80, color_white )

local text_x = x + 8
if source then
draw.RoundedBoxEx( 8, x, 430, 10, 80, source[ 1 ], true, false, true, false )
text_x = x + 20
end

surface.SetFont( "CH_ATM_Font_ATMScreen_Size50" )
local room = x + 364 - text_x - surface.GetTextSize( unit )
local value_font = "CH_ATM_Font_ATMScreen_Size50"
for _, font in ipairs( { "CH_ATM_Font_ATMScreen_Size50", "CH_ATM_Font_ATMScreen_Size40", "CH_ATM_Font_ATMScreen_Size30", "CH_ATM_Font_ATMScreen_Size25" } ) do
value_font = font
surface.SetFont( font )
if surface.GetTextSize( value ) <= room then break end
end
draw.SimpleText( value, value_font, text_x, 470, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
draw.SimpleText( unit, "CH_ATM_Font_ATMScreen_Size50", x + 372, 470, color_black, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
end


local SHORTCUTS = { 0.1, 0.25, 0.5, 0.75, 1 }

local function drawShortcuts( self, pressing, fill )
local x = 100
for _, fraction in ipairs( SHORTCUTS ) do
local hovering = imgui.IsHovering( x, 568, 68, 52 )
if hovering and pressing then
surface.PlaySound( "UI/buttonclick.wav" )
self.CurrentInput = fill( fraction )
self.MRP_Shortcut = fraction
self.MRP_ShortcutInput = self.CurrentInput
end


local selected = self.MRP_Shortcut == fraction and self.MRP_ShortcutInput == self.CurrentInput and self.CurrentInput ~= ""
draw.RoundedBox( 8, x, 568, 68, 52, ( selected or hovering ) and CH_ATM.Colors.GMSBlue or CH_ATM.Colors.DarkGray )
draw.SimpleText( math.Round( fraction * 100 ) .. " %", "CH_ATM_Font_ATMScreen_Size25", x + 34, 594, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
x = x + 78
end
end


local function drawActionButton( self, pressing, label, color, color_hovered )
local hovering = imgui.IsHovering( 580, 568, 380, 52 )
draw.RoundedBox( 8, 580, 568, 380, 52, hovering and color_hovered or color )
draw.SimpleText( label, "CH_ATM_MRP_PriceSmallBold", 770, 594, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

if hovering and pressing then
surface.PlaySound( "UI/buttonclick.wav" )
self:KEYPAD_PerformAction()
return true
end
end


local function keypadAmount( amount )
amount = math.floor( ( tonumber( amount ) or 0 ) * 10000000 ) / 10000000
if amount <= 0 then return "" end

local text = string.gsub( string.gsub( string.format( "%.7f", amount ), "0+$", "" ), "%.$", "" )
return text
end

local function drawExchangeIcon()
surface.SetDrawColor( color_white )
surface.SetMaterial( CH_CryptoCurrencies.Materials.ArrowExchangeIcon )
surface.DrawTexturedRect( sw / 2 - 32, 438, 64, 64 )
end




function ENT:CRYPTO_BuyCryptoScreen( crypto_to_buy )
local ply = LocalPlayer()

self:GENERAL_KeyPad( "buy_crypto" )
self.CRYPTO_Index = crypto_to_buy

local crypto = CH_CryptoCurrencies.CryptosCL[ self.CRYPTO_Index ]

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()


surface.SetDrawColor( CH_ATM.Colors.DarkGray )
surface.DrawRect( 0, 0, sw, 50 )
draw.SimpleText( CH_CryptoCurrencies.LangString( "Buy" ) .. " " .. crypto.Name, "CH_ATM_Font_ATMScreen_Size35", sw / 2, 25, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
drawExitButton( self, ply, pressing )

local owns, money, price, symbol = self:MRP_DrawCryptoOverview( ply, crypto, pressing )


local pay = tonumber( self.CurrentInput ) or 0
self.CRYPTO_AmountToBuy = price > 0 and math.floor( pay / price * 10000000 ) / 10000000 or 0

local source_text, _, source_color = moneySource( self.MRP_UseBank )
drawEntry( 100, "Payer avec", formatMoney( pay ), "", { source_color }, { self, pressing } )
drawEntry( 580, "Vous recevez", formatCrypto( self.CRYPTO_AmountToBuy ), symbol )
drawExchangeIcon()


if pay > money then
draw.SimpleText( "Fonds insuffisants : vous avez " .. formatMoney( money ) .. " " .. source_text, "CH_ATM_MRP_Text", sw / 2, 536, CH_ATM.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
elseif pay > 0 then
local after = owns + self.CRYPTO_AmountToBuy
drawParts( {
{ "Après l'achat : ", col_dim, "CH_ATM_MRP_Text" },
{ formatCrypto( after ) .. " " .. symbol .. " ≈ " .. formatMoney( after * price ), color_white, "CH_ATM_MRP_Text" },
{ "   ·   il vous restera ", col_dim, "CH_ATM_MRP_Text" },
{ formatMoney( money - pay ) .. " " .. source_text, source_color, "CH_ATM_MRP_Text" },
}, sw / 2, 536, TEXT_ALIGN_CENTER )
else
draw.SimpleText( "Tapez sur le clavier la somme à investir", "CH_ATM_MRP_Text", sw / 2, 536, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end


drawShortcuts( self, pressing, function( fraction )
local amount = math.floor( money * fraction )
return amount > 0 and tostring( amount ) or ""
end )
if drawActionButton( self, pressing, CH_CryptoCurrencies.LangString( "Buy" ), CH_ATM.Colors.Green, CH_ATM.Colors.GreenHovered ) then
imgui.End3D2D()
return
end

if drawBackButton( pressing ) then
self:KEYPAD_ResetInput()
self:CRYPTO_BrowseCurrencies()
self:KEYPAD_Clear3D2D()
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end




function ENT:CRYPTO_SellCryptoScreen( crypto_to_sell )
local ply = LocalPlayer()

self:GENERAL_KeyPad( "sell_crypto" )
self.CRYPTO_Index = crypto_to_sell

local crypto = CH_CryptoCurrencies.CryptosCL[ self.CRYPTO_Index ]

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()


surface.SetDrawColor( CH_ATM.Colors.DarkGray )
surface.DrawRect( 0, 0, sw, 50 )
draw.SimpleText( CH_CryptoCurrencies.LangString( "Sell" ) .. " " .. crypto.Name, "CH_ATM_Font_ATMScreen_Size35", sw / 2, 25, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
drawExitButton( self, ply, pressing )

local owns, money, price, symbol = self:MRP_DrawCryptoOverview( ply, crypto, pressing )


self.CRYPTO_AmountToSell = typedCrypto( self.CurrentInput, owns )
local earn = math.Round( self.CRYPTO_AmountToSell * price )
local typed = self.CurrentInput ~= "" and string.Replace( self.CurrentInput, ".", "," ) or "0"

drawEntry( 100, "Vous vendez", typed, symbol )
local _, source_after, source_color = moneySource( self.MRP_UseBank )
drawEntry( 580, "Recevoir sur", formatMoney( earn ), "", { source_color }, { self, pressing } )
drawExchangeIcon()


if self.CRYPTO_AmountToSell > owns then
draw.SimpleText( "Vous n'avez que " .. formatCrypto( owns ) .. " " .. symbol, "CH_ATM_MRP_Text", sw / 2, 536, CH_ATM.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
elseif self.CRYPTO_AmountToSell > 0 then
local after = owns - self.CRYPTO_AmountToSell
drawParts( {
{ "Après la vente : ", col_dim, "CH_ATM_MRP_Text" },
{ formatCrypto( after ) .. " " .. symbol .. " ≈ " .. formatMoney( after * price ), color_white, "CH_ATM_MRP_Text" },
{ "   ·   " .. source_after, col_dim, "CH_ATM_MRP_Text" },
{ formatMoney( money + earn ), source_color, "CH_ATM_MRP_Text" },
}, sw / 2, 536, TEXT_ALIGN_CENTER )
else
draw.SimpleText( "Tapez sur le clavier la quantité à vendre", "CH_ATM_MRP_Text", sw / 2, 536, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end


drawShortcuts( self, pressing, function( fraction )
return keypadAmount( owns * fraction )
end )
if drawActionButton( self, pressing, CH_CryptoCurrencies.LangString( "Sell" ), CH_ATM.Colors.Red, CH_ATM.Colors.RedHovered ) then
imgui.End3D2D()
return
end

if drawBackButton( pressing ) then
self:KEYPAD_ResetInput()
self:CRYPTO_BrowseCurrencies()
self:KEYPAD_Clear3D2D()
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end




local function recipientName( ply, target )
local identity = ParadoxMRP and ParadoxMRP.Identity
local name = identity and identity.GetDisplayName and identity.GetDisplayName( target, ply ) or target:Nick()
if target.GetCharID and target:GetCharID() then
name = name .. " n°" .. target:GetCharID()
end
return name
end

function ENT:CRYPTO_SendCrypto( crypto_to_send )
local ply = LocalPlayer()

self:GENERAL_KeyPad( "send_crypto" )
self.CRYPTO_Index = crypto_to_send

local crypto = CH_CryptoCurrencies.CryptosCL[ self.CRYPTO_Index ]
local symbol = symbolOf( crypto )


local jobs = Paradox and Paradox.JobsByTeam
local my_job = jobs and jobs[ ply:Team() ]
local recipients = {}
for _, target in ipairs( player.GetAll() ) do
local job = jobs and jobs[ target:Team() ]
if target ~= ply and not target:IsBot() and my_job and job and job.faction == my_job.faction then
recipients[ #recipients + 1 ] = { ply = target, name = recipientName( ply, target ) }
end
end
table.sort( recipients, function( a, b ) return a.name < b.name end )

self.PAGES_SelectedOption = nil
self.PAGES_CurrentPage = 1
self.PAGES_PageContent = {}
self.PAGES_AmountOfPages = math.ceil( #recipients / 15 )
for count, recipient in ipairs( recipients ) do
local page = math.ceil( count / 15 )
self.PAGES_PageContent[ page ] = self.PAGES_PageContent[ page ] or {}
table.insert( self.PAGES_PageContent[ page ], recipient )
end

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()
local price = tonumber( crypto.Price ) or 0
local owns = walletAmount( ply, crypto )


surface.SetDrawColor( CH_ATM.Colors.DarkGray )
surface.DrawRect( 0, 0, sw, 50 )
drawParts( {
{ "Mon portefeuille : ", color_white, "CH_ATM_Font_ATMScreen_Size35" },
{ formatCrypto( owns ) .. " " .. symbol, color_white, "CH_ATM_Font_ATMScreen_Size35" },
{ "  ≈ " .. formatMoney( owns * price ), col_dim, "CH_ATM_Font_ATMScreen_Size35" },
}, sw / 2, 25, TEXT_ALIGN_CENTER )
drawExitButton( self, ply, pressing )


self.CRYPTO_AmountToSend = typedCrypto( self.CurrentInput, owns )
local selected = self.PAGES_SelectedOption

if #recipients == 0 then
draw.SimpleText( "Aucun membre de votre faction n'est connecté", "CH_ATM_Font_ATMScreen_Size45", sw / 2, 105, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
elseif not IsValid( selected ) then
draw.SimpleText( "Choisissez un membre de votre faction", "CH_ATM_Font_ATMScreen_Size45", sw / 2, 105, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
else
drawParts( {
{ "Vous envoyez ", col_dim, "CH_ATM_Font_ATMScreen_Size40" },
{ formatCrypto( self.CRYPTO_AmountToSend ) .. " " .. symbol, color_white, "CH_ATM_Font_ATMScreen_Size40" },
{ "  (≈ " .. formatMoney( self.CRYPTO_AmountToSend * price ) .. ")  à ", col_dim, "CH_ATM_Font_ATMScreen_Size40" },
{ recipientName( ply, selected ), color_white, "CH_ATM_Font_ATMScreen_Size40" },
}, sw / 2, 105, TEXT_ALIGN_CENTER )
end


local page = self.PAGES_PageContent[ self.PAGES_CurrentPage ]
if page then
for k, recipient in ipairs( page ) do
local column = ( k - 1 ) % 3
local row = math.floor( ( k - 1 ) / 3 )
local x_pos = 40 + column * 335
local y_pos = 160 + row * 65

local target = recipient.ply
local hovering = imgui.IsHovering( x_pos, y_pos, 300, 50 )
if hovering and pressing and IsValid( target ) then
self.PAGES_SelectedOption = target
end

local box_color = CH_ATM.Colors.DarkGray
if target == selected then
box_color = CH_ATM.Colors.Green
elseif hovering then
box_color = CH_ATM.Colors.GMSBlue
end
draw.RoundedBox( 8, x_pos, y_pos, 300, 50, box_color )

local name = IsValid( target ) and recipient.name or CH_ATM.LangString( "Disconnected Player" )
if string.len( name ) > 24 then
name = string.Left( name, 22 ) .. ".."
end
draw.SimpleText( name, "CH_ATM_Font_ATMScreen_Size30", x_pos + 15, y_pos + 25, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end


if self.PAGES_CurrentPage > 1 then
local hovering = imgui.IsHovering( 40, 475, 50, 50 )
surface.SetDrawColor( not hovering and color_white or CH_ATM.Colors.GMSBlue )
surface.SetMaterial( mat_page_back )
surface.DrawTexturedRect( 40, 475, 50, 50 )
if hovering and pressing then
self.PAGES_CurrentPage = self.PAGES_CurrentPage - 1
end
end

if self.PAGES_AmountOfPages > self.PAGES_CurrentPage then
local hovering = imgui.IsHovering( 970, 475, 50, 50 )
surface.SetDrawColor( not hovering and color_white or CH_ATM.Colors.GMSBlue )
surface.SetMaterial( mat_page_next )
surface.DrawTexturedRect( 970, 475, 50, 50 )
if hovering and pressing then
self.PAGES_CurrentPage = self.PAGES_CurrentPage + 1
end
end
end


draw.SimpleText( "Vous envoyez", "CH_ATM_Font_ATMScreen_Size30", sw / 2 - 300, 492, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
if self.CRYPTO_AmountToSend > owns then
draw.SimpleText( "Vous n'avez que " .. formatCrypto( owns ) .. " " .. symbol, "CH_ATM_Font_ATMScreen_Size30", sw / 2 + 300, 492, CH_ATM.Colors.Red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
end

draw.RoundedBox( 8, sw / 2 - 300, 510, 600, 80, color_white )
if #self.CurrentInput <= 0 then
draw.SimpleText( CH_ATM.LangString( "Enter the amount using the keypad" ), "CH_ATM_Font_ATMScreen_Size40", 245, 550, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
else
draw.SimpleText( string.Replace( self.CurrentInput, ".", "," ), "CH_ATM_Font_ATMScreen_Size50", 245, 550, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
draw.SimpleText( symbol, "CH_ATM_Font_ATMScreen_Size50", sw / 2 + 292, 550, color_black, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
end

if drawBackButton( pressing ) then
self:KEYPAD_ResetInput()
self:CRYPTO_SelectSendCrypto()
self:KEYPAD_Clear3D2D()
self.PAGES_CurrentPage = 1
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end


local acceptInput = ENT.KEYPAD_AcceptInput
function ENT:KEYPAD_AcceptInput( input )
if ( self.KEYPAD_CurrentScreen == "sell_crypto" or self.KEYPAD_CurrentScreen == "send_crypto" )
and ( input == "." or tonumber( input ) ) then
local text = self.CurrentInput or ""
local decimals = string.match( text, "%.(.*)$" )
if decimals then
if input == "." or #decimals >= 7 then return end
elseif input ~= "." and #text >= 9 then
return
end
end
return acceptInput( self, input )
end




local performAction = ENT.KEYPAD_PerformAction
function ENT:KEYPAD_PerformAction( ... )
if ( self.KEYPAD_CurrentScreen == "buy_crypto" or self.KEYPAD_CurrentScreen == "sell_crypto" )
and util.NetworkStringToID( "CH_CryptoCurrencies_Net_TradeSource" ) ~= 0 then
net.Start( "CH_CryptoCurrencies_Net_TradeSource" )
net.WriteBool( self.MRP_UseBank == true )
net.SendToServer()
end
return performAction( self, ... )
end








local col_transfer = Color( 179, 157, 219 )
local col_header = Color( 255, 255, 255, 130 )
local col_button_hover = Color( 42, 42, 42 )
local col_placeholder = Color( 120, 120, 120 )

surface.CreateFont( "CH_ATM_MRP_Pill", { font = "Roboto Condensed", size = 21, weight = 700 } )
surface.CreateFont( "CH_ATM_MRP_Header", { font = "Roboto Condensed", size = 32, weight = 700 } )


local function bankMoney( value )
return CH_ATM.FormatMoney( math.floor( tonumber( value ) or 0 ) )
end

local function cashOf( ply )
return tonumber( CH_ATM.GetMoney( ply ) ) or 0
end

local function bankOf( ply )
return tonumber( CH_ATM.GetMoneyBankAccount( ply ) ) or 0
end


local function lighter( color )
return Color( math.min( color.r + 25, 255 ), math.min( color.g + 25, 255 ), math.min( color.b + 25, 255 ) )
end


local function drawPill( text, x, y, color, font )
font = font or "CH_ATM_MRP_Pill"
surface.SetFont( font )
local w, h = surface.GetTextSize( text )
w, h = w + 18, math.max( h + 4, 28 )
draw.RoundedBox( 6, x, y - h / 2, w, h, color )
draw.SimpleText( text, font, x + w / 2, y, col_pill_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
return w
end

local function pillWidth( text, font )
surface.SetFont( font or "CH_ATM_MRP_Pill" )
return surface.GetTextSize( text ) + 18
end


local function drawArrow( x, y, len, thick, head )
draw.NoTexture()
surface.SetDrawColor( color_white )
surface.DrawRect( x, y - thick / 2, len - head, thick )
surface.DrawPoly( {
{ x = x + len - head - 1, y = y - head * 0.8 },
{ x = x + len, y = y },
{ x = x + len - head - 1, y = y + head * 0.8 },
} )
end


local FLOW_ARROW = 22
local function flowWidth( from, to )
return pillWidth( from[ 1 ] ) + FLOW_ARROW + pillWidth( to[ 1 ] )
end

local function drawFlow( from, to, x, y )
local w = drawPill( from[ 1 ], x, y, from[ 2 ] )
drawArrow( x + w + 4, y, FLOW_ARROW - 8, 2, 6 )
w = w + FLOW_ARROW
return w + drawPill( to[ 1 ], x + w, y, to[ 2 ] )
end

local CASH = { "Liquide", col_cash }
local BANK = { "Banque", col_bank }



local function drawBankHeader( self, ply, pressing, extra )
surface.SetDrawColor( CH_ATM.Colors.DarkGray )
surface.DrawRect( 0, 0, sw, 50 )

local groups = {
{ CASH, bankMoney( cashOf( ply ) ) },
{ BANK, bankMoney( bankOf( ply ) ) },
}
if extra then groups[ 3 ] = extra end
local total = 44 * ( #groups - 1 )
for _, group in ipairs( groups ) do

local pill_w = pillWidth( group[ 1 ][ 1 ] )
surface.SetFont( "CH_ATM_MRP_Header" )
group.w = pill_w + 10 + surface.GetTextSize( group[ 2 ] )
total = total + group.w
end

local x = sw / 2 - total / 2
for _, group in ipairs( groups ) do
local pill_w = drawPill( group[ 1 ][ 1 ], x, 25, group[ 1 ][ 2 ] )
draw.SimpleText( group[ 2 ], "CH_ATM_MRP_Header", x + pill_w + 10, 25, group[ 1 ][ 2 ], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
x = x + group.w + 44
end

draw.SimpleText( "Compte n° " .. ( ply.CH_ATM_AccountNumber or "?" ), "CH_ATM_Font_ATMScreen_Size20", 20, 25, col_header, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

drawExitButton( self, ply, pressing )
end


local function drawAccountCard( x, y, label, color, amount )
draw.RoundedBox( 10, x, y, 340, 120, CH_ATM.Colors.DarkGray )
draw.RoundedBoxEx( 10, x, y, 8, 120, color, true, false, true, false )
draw.SimpleText( label, "CH_ATM_Font_ATMScreen_Size30", x + 26, y + 36, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
draw.SimpleText( amount, "CH_ATM_MRP_PriceSmallBold", x + 24, y + 80, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end






function ENT:MRP_BankAmountScreen( o )
self:GENERAL_KeyPad( o.keypad )

local ply = LocalPlayer()

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()

drawBankHeader( self, ply, pressing )


local from, to = o.from( ply ), o.to( ply )
drawAccountCard( 110, 76, from[ 1 ], from[ 2 ], from[ 3 ] )
drawArrow( 488, 136, 84, 10, 22 )
drawAccountCard( 610, 76, to[ 1 ], to[ 2 ], to[ 3 ] )


draw.SimpleText( o.title, "CH_ATM_Font_ATMScreen_Size30", 230, 262, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
draw.RoundedBox( 8, 230, 284, 600, 80, color_white )
draw.RoundedBoxEx( 8, 230, 284, 10, 80, from[ 2 ], true, false, true, false )

local amount = tonumber( self.CurrentInput ) or 0
if #self.CurrentInput <= 0 then
draw.SimpleText( CH_ATM.LangString( "Enter the amount using the keypad" ), "CH_ATM_Font_ATMScreen_Size40", 254, 324, col_placeholder, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
else
draw.SimpleText( bankMoney( amount ), "CH_ATM_Font_ATMScreen_Size50", 254, 324, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end


if amount > from[ 4 ] then
draw.SimpleText( "Montant supérieur à votre solde " .. string.lower( from[ 1 ] ), "CH_ATM_MRP_Text", sw / 2, 398, CH_ATM.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
else
drawParts( o.after( ply, amount ), sw / 2, 398, TEXT_ALIGN_CENTER )
end


local hovering = imgui.IsHovering( 230, 432, 600, 64 )
draw.RoundedBox( 8, 230, 432, 600, 64, hovering and lighter( to[ 2 ] ) or to[ 2 ] )
draw.SimpleText( o.button, "CH_ATM_MRP_PriceSmallBold", sw / 2, 464, col_pill_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
if hovering and pressing and not self.ParadoxAwaiting then
surface.PlaySound( "UI/buttonclick.wav" )
self:KEYPAD_PerformAction()
end

if drawBackButton( pressing ) then
self:KEYPAD_ResetInput()
self:BANK_HomeScreen()
self:KEYPAD_Clear3D2D()
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end

local function afterPart( label, value, color, first )
return { ( first and "Après : " or " · " ) .. label .. " ", col_dim, "CH_ATM_MRP_Text" }, { bankMoney( value ), color, "CH_ATM_MRP_TextBold" }
end

function ENT:BANK_DepositBank()
self:MRP_BankAmountScreen( {
keypad = "deposit",
title = "Montant à déposer",
button = "Déposer à la banque",
from = function( ply ) local v = cashOf( ply ) return { "Liquide", col_cash, bankMoney( v ), v } end,
to = function( ply ) local v = bankOf( ply ) return { "Banque", col_bank, bankMoney( v ), v } end,
after = function( ply, amount )
local a, b = afterPart( "liquide", cashOf( ply ) - amount, col_cash, true )
local c, d = afterPart( "banque", bankOf( ply ) + amount, col_bank )
return { a, b, c, d }
end,
} )
end

function ENT:BANK_WithdrawBank()
self:MRP_BankAmountScreen( {
keypad = "withdraw",
title = "Montant à retirer",
button = "Retirer en liquide",
from = function( ply ) local v = bankOf( ply ) return { "Banque", col_bank, bankMoney( v ), v } end,
to = function( ply ) local v = cashOf( ply ) return { "Liquide", col_cash, bankMoney( v ), v } end,
after = function( ply, amount )
local a, b = afterPart( "banque", bankOf( ply ) - amount, col_bank, true )
local c, d = afterPart( "liquide", cashOf( ply ) + amount, col_cash )
return { a, b, c, d }
end,
} )
end

function ENT:BANK_DonateFaction()
self:MRP_BankAmountScreen( {
keypad = "donate",
title = "Montant du don",
button = "Donner à la faction",
from = function( ply ) local v = bankOf( ply ) return { "Banque", col_bank, bankMoney( v ), v } end,
to = function() return { "Faction", col_transfer, "Budget", math.huge } end,
after = function( ply, amount )
local a, b = afterPart( "banque", bankOf( ply ) - amount, col_bank, true )
return { a, b, { " · versé au budget de votre faction", col_dim, "CH_ATM_MRP_Text" } }
end,
} )
end




function ENT:BANK_HomeScreen()
if self.ParadoxAwaiting then return end
local ply = LocalPlayer()
local buttons = {
{ y = 62, mat = "mat_deposit", label = "Déposer", stripe = col_bank, flow = { CASH, BANK }, open = self.BANK_DepositBank },
{ y = 166, mat = "mat_withdraw", label = "Retirer", stripe = col_cash, flow = { BANK, CASH }, open = self.BANK_WithdrawBank },
{ y = 270, mat = "mat_send_money", label = "Virement", stripe = col_transfer, tag = "vers un joueur", open = self.BANK_TransferMoneyOptions },
{ y = 374, mat = "mat_bank", label = "Don à la faction", stripe = col_transfer, flow = { BANK, { "Faction", col_transfer } }, open = self.BANK_DonateFaction },
{ y = 478, mat = "mat_bank_history", label = "Historique", open = self.BANK_TransactionHistory },
}
if self.Mobile then
buttons = { buttons[3], buttons[4], buttons[5] }
for i, button in ipairs(buttons) do button.y = 100 + (i-1)*130 end
end
local btn_x, btn_w, btn_h = sw / 2 - 360, 720, 92

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()

drawBankHeader( self, ply, pressing )

for _, button in ipairs( buttons ) do
local y = button.y
local hovering = imgui.IsHovering( btn_x, y, btn_w, btn_h )

draw.RoundedBox( 8, btn_x, y, btn_w, btn_h, hovering and col_button_hover or CH_ATM.Colors.DarkGray )
if button.stripe then
draw.RoundedBoxEx( 8, btn_x, y, 10, btn_h, button.stripe, true, false, true, false )
end

surface.SetDrawColor( color_white )
surface.SetMaterial( CH_ATM.IconTheme.Icons[ CH_ATM.GetIconTheme() ][ button.mat ] )
surface.DrawTexturedRect( btn_x + 34, y + 14, 64, 64 )

draw.SimpleText( button.label, "CH_ATM_Font_ATMScreen_Size55", btn_x + 122, y + btn_h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

local right = btn_x + btn_w - 24
if button.flow then
drawFlow( button.flow[ 1 ], button.flow[ 2 ], right - flowWidth( button.flow[ 1 ], button.flow[ 2 ] ), y + btn_h / 2 )
elseif button.tag then
drawPill( button.tag, right - pillWidth( button.tag ), y + btn_h / 2, button.stripe )
end

if hovering and pressing then
surface.PlaySound( "UI/buttonclick.wav" )
button.open( self )
end
end


local hovering = imgui.IsHovering( 970, 570, 64, 64 )
surface.SetDrawColor( hovering and CH_ATM.Colors.GMSBlue or color_white )
surface.SetMaterial( CH_ATM.IconTheme.Icons[ CH_ATM.GetIconTheme( ply ) ].mat_settings )
surface.DrawTexturedRect( 970, 570, 64, 64 )
if hovering and pressing then
self:GENERAL_UserSettings()
end


if CH_CryptoCurrencies and drawBackButton( pressing ) then
self:GENERAL_HomePortal()
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end




local HISTORY_PER_PAGE = 6
local TRANSFER_ACTIONS = { transfer_in = true, transfer_out = true, transfer = true, faction = true }

local function historyStyle( action )
if action == "deposit" then
return { flow = { CASH, BANK }, color = col_bank }
elseif action == "withdraw" then
return { flow = { BANK, CASH }, color = col_cash, suffix = " en liquide" }
elseif TRANSFER_ACTIONS[ action ] then
return { pill = { action == "faction" and "Faction" or "Virement", col_transfer }, color = col_transfer }
end
return { pill = BANK, color = col_bank }
end

function ENT:BANK_TransactionHistory()
local ply = LocalPlayer()
ply.CH_ATM_Transactions = ply.CH_ATM_Transactions or {}

self.PAGES_AmountOfPages = math.max( math.ceil( #ply.CH_ATM_Transactions / HISTORY_PER_PAGE ), 1 )
self.PAGES_PageContent = {}
for i, trans in ipairs( ply.CH_ATM_Transactions ) do
local page = math.ceil( i / HISTORY_PER_PAGE )
self.PAGES_PageContent[ page ] = self.PAGES_PageContent[ page ] or {}
table.insert( self.PAGES_PageContent[ page ], trans )
end
self.PAGES_CurrentPage = math.Clamp( self.PAGES_CurrentPage or 1, 1, self.PAGES_AmountOfPages )

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()

drawBankHeader( self, ply, pressing )

local page = self.PAGES_PageContent[ self.PAGES_CurrentPage ]
if not page then
draw.SimpleText( "Aucune opération pour le moment", "CH_ATM_Font_ATMScreen_Size35", sw / 2, 300, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
else
for k, trans in ipairs( page ) do
local y = 70 + ( k - 1 ) * 74
local yc = y + 31
draw.RoundedBox( 8, 60, y, 940, 62, CH_ATM.Colors.DarkGray )

local style = historyStyle( trans.Action )
local x = 80
if style.flow then
x = x + drawFlow( style.flow[ 1 ], style.flow[ 2 ], x, yc )
else
x = x + drawPill( style.pill[ 1 ], x, yc, style.pill[ 2 ] )
end

local label = CH_ATM.ParadoxActionLabels[ trans.Action ] or trans.Action
if trans.Action == "crypto_in" then label = "Vente crypto" end
if trans.Action == "crypto_out" then label = "Achat crypto" end
draw.SimpleText( label .. " · " .. tostring( trans.TimeStamp or "" ), "CH_ATM_MRP_Text", x + 12, yc, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

local sign = CH_ATM.ParadoxIncoming[ trans.Action ] and "+" or "−"
if trans.Action == "withdraw" or trans.Action == "crypto_in" then sign = "+" end
draw.SimpleText( sign .. bankMoney( tonumber( trans.Amount ) or 0 ) .. ( style.suffix or "" ), "CH_ATM_MRP_TextBold", 980, yc, style.color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
end
end


if self.PAGES_AmountOfPages > 1 then
draw.SimpleText( self.PAGES_CurrentPage .. " / " .. self.PAGES_AmountOfPages, "CH_ATM_MRP_Text", sw / 2, 575, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end
if self.PAGES_CurrentPage > 1 then
local hovering = imgui.IsHovering( 40, 550, 50, 50 )
surface.SetDrawColor( not hovering and color_white or CH_ATM.Colors.GMSBlue )
surface.SetMaterial( mat_page_back )
surface.DrawTexturedRect( 40, 550, 50, 50 )
if hovering and pressing then
self.PAGES_CurrentPage = self.PAGES_CurrentPage - 1
end
end
if self.PAGES_AmountOfPages > self.PAGES_CurrentPage then
local hovering = imgui.IsHovering( 970, 550, 50, 50 )
surface.SetDrawColor( not hovering and color_white or CH_ATM.Colors.GMSBlue )
surface.SetMaterial( mat_page_next )
surface.DrawTexturedRect( 970, 550, 50, 50 )
if hovering and pressing then
self.PAGES_CurrentPage = self.PAGES_CurrentPage + 1
end
end

if drawBackButton( pressing ) then
self:BANK_HomeScreen()
self.PAGES_CurrentPage = 1
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end








local col_crypto = Color( 240, 185, 11 )
local CRYPTO_DUST = 0.000001

local function ownedAmount( ply, crypto )
local amount = walletAmount( ply, crypto )
return amount >= CRYPTO_DUST and amount or 0
end

local function cryptoWorth( ply )
local total = 0
for _, crypto in ipairs( CH_CryptoCurrencies.CryptosCL or {} ) do
total = total + ownedAmount( ply, crypto ) * ( tonumber( crypto.Price ) or 0 )
end
return total
end

local function drawCryptoHeader( self, ply, pressing )
drawBankHeader( self, ply, pressing, { { "Crypto", col_crypto }, formatMoney( cryptoWorth( ply ) ) } )
end


local function smallButton( x, y, w, h, label, color, color_hovered, pressing, font )
local hovering = imgui.IsHovering( x, y, w, h )
draw.RoundedBox( 7, x, y, w, h, hovering and color_hovered or color )
draw.SimpleText( label, font or "CH_ATM_MRP_TextBold", x + w / 2, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
return hovering and pressing
end


local function gridPosition( k )
return 50 + ( ( k - 1 ) % 2 ) * 500, 160 + math.floor( ( k - 1 ) / 2 ) * 100
end

local function drawPageButtons( self, pressing )
if self.PAGES_CurrentPage > 1 then
local hovering = imgui.IsHovering( 40, 550, 50, 50 )
surface.SetDrawColor( not hovering and color_white or CH_ATM.Colors.GMSBlue )
surface.SetMaterial( mat_page_back )
surface.DrawTexturedRect( 40, 550, 50, 50 )
if hovering and pressing then
self.PAGES_CurrentPage = self.PAGES_CurrentPage - 1
end
end
if self.PAGES_AmountOfPages > self.PAGES_CurrentPage then
local hovering = imgui.IsHovering( 970, 550, 50, 50 )
surface.SetDrawColor( not hovering and color_white or CH_ATM.Colors.GMSBlue )
surface.SetMaterial( mat_page_next )
surface.DrawTexturedRect( 970, 550, 50, 50 )
if hovering and pressing then
self.PAGES_CurrentPage = self.PAGES_CurrentPage + 1
end
end
end

local function paginate( self, list )
self.PAGES_AmountOfPages = math.ceil( #list / 8 )
self.PAGES_PageContent = {}
for i, item in ipairs( list ) do
local page = math.ceil( i / 8 )
self.PAGES_PageContent[ page ] = self.PAGES_PageContent[ page ] or {}
table.insert( self.PAGES_PageContent[ page ], item )
end
self.PAGES_CurrentPage = math.Clamp( self.PAGES_CurrentPage or 1, 1, math.max( self.PAGES_AmountOfPages, 1 ) )
end

surface.CreateFont( "CH_ATM_MRP_Small", { font = "Roboto Condensed", size = 22, weight = 500 } )
surface.CreateFont( "CH_ATM_MRP_SmallBold", { font = "Roboto Condensed", size = 24, weight = 700 } )
surface.CreateFont( "CH_ATM_MRP_Button", { font = "Roboto Condensed", size = 23, weight = 700 } )


local function drawCryptoCard( crypto, x, y, line_end )
draw.RoundedBox( 8, x, y, 450, 90, CH_ATM.Colors.DarkGray )
if crypto.Icon then
surface.SetDrawColor( color_white )
surface.SetMaterial( crypto.Icon )
surface.DrawTexturedRect( x + 5, y + 5, 80, 80 )
end

surface.SetDrawColor( CH_ATM.Colors.WhiteAlpha )
surface.DrawRect( x + 90, y + 10, 2.5, 70 )
surface.DrawRect( x + line_end, y + 10, 2.5, 70 )
surface.DrawRect( x + 98, y + 45, line_end - 106, 2.5 )
end


local function drawChange( crypto, right, y )
local change = tonumber( crypto.Change ) or 0
if change == 0 then return end

local color = change > 0 and CH_ATM.Colors.Green or CH_ATM.Colors.Red
local text = formatNumber( math.abs( change ), 1 ) .. "%"
surface.SetFont( "CH_ATM_MRP_SmallBold" )
local text_w = surface.GetTextSize( text )
draw.SimpleText( text, "CH_ATM_MRP_SmallBold", right, y, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

surface.SetDrawColor( color_white )
surface.SetMaterial( change > 0 and CH_CryptoCurrencies.Materials.ArrowUpIcon or CH_CryptoCurrencies.Materials.ArrowDownIcon )
surface.DrawTexturedRect( right - text_w - 18, y - 7, 14, 14 )
end




function ENT:CRYPTO_BrowseCurrencies()
prefetchAllHistory()

local ply = LocalPlayer()
local list = {}
for index, crypto in ipairs( CH_CryptoCurrencies.CryptosCL ) do
list[ #list + 1 ] = { index = index, crypto = crypto }
end
paginate( self, list )

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()

drawCryptoHeader( self, ply, pressing )
local title = CH_ATM.LangString( "Browse Cryptocurrencies" )
if self.PAGES_AmountOfPages > 1 then
title = title .. " (" .. self.PAGES_CurrentPage .. "/" .. self.PAGES_AmountOfPages .. ")"
end
draw.SimpleText( title, "CH_ATM_Font_ATMScreen_Size45", sw / 2, 105, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

for k, entry in ipairs( self.PAGES_PageContent[ self.PAGES_CurrentPage ] or {} ) do
local crypto, x, y = entry.crypto, gridPosition( k )
local price = tonumber( crypto.Price ) or 0
local owns = ownedAmount( ply, crypto )

drawCryptoCard( crypto, x, y, 342 )

draw.SimpleText( crypto.Name, "CH_ATM_Font_ATMScreen_Size30", x + 98, y + 24, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
draw.SimpleText( CH_ATM.MRP_PriceLabel( crypto ), "CH_ATM_MRP_Small", x + 98, y + 68, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
drawChange( crypto, x + 334, y + 68 )


if price > 0 then
if smallButton( x + 350, y + 9, 90, 33, CH_CryptoCurrencies.LangString( "Buy" ), CH_ATM.Colors.Green, CH_ATM.Colors.GreenHovered, pressing, "CH_ATM_MRP_Button" ) then
self:CRYPTO_BuyCryptoScreen( entry.index )
end
if owns > 0 and smallButton( x + 350, y + 48, 90, 33, CH_CryptoCurrencies.LangString( "Sell" ), CH_ATM.Colors.Red, CH_ATM.Colors.RedHovered, pressing, "CH_ATM_MRP_Button" ) then
self:CRYPTO_SellCryptoScreen( entry.index )
end
end
end

drawPageButtons( self, pressing )

if drawBackButton( pressing ) then
self:CRYPTO_HomeScreen()
self.PAGES_CurrentPage = 1
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end




function ENT:CRYPTO_Portfolio()
local ply = LocalPlayer()

local function refresh()
local list = {}
for index, crypto in ipairs( CH_CryptoCurrencies.CryptosCL ) do
if ownedAmount( ply, crypto ) > 0 then
list[ #list + 1 ] = { index = index, crypto = crypto }
end
end
paginate( self, list )
end
refresh()

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()

drawCryptoHeader( self, ply, pressing )

if self.PAGES_AmountOfPages > 0 then
local title = "Mon portefeuille crypto"
if self.PAGES_AmountOfPages > 1 then
title = title .. " (" .. self.PAGES_CurrentPage .. "/" .. self.PAGES_AmountOfPages .. ")"
end
draw.SimpleText( title, "CH_ATM_Font_ATMScreen_Size45", sw / 2, 105, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

for k, entry in ipairs( self.PAGES_PageContent[ self.PAGES_CurrentPage ] or {} ) do
local crypto, x, y = entry.crypto, gridPosition( k )
local owns = ownedAmount( ply, crypto )

drawCryptoCard( crypto, x, y, 440 )

draw.SimpleText( crypto.Name, "CH_ATM_Font_ATMScreen_Size30", x + 98, y + 24, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
local amount_w = drawParts( { { formatCrypto( owns ), color_white, "CH_ATM_MRP_SmallBold" } }, x + 98, y + 68, TEXT_ALIGN_LEFT )
draw.SimpleText( symbolOf( crypto ), "CH_ATM_Font_ATMScreen_Size20", x + 104 + amount_w, y + 69, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

draw.SimpleText( CH_CryptoCurrencies.LangString( "Worth" ), "CH_ATM_Font_ATMScreen_Size30", x + 432, y + 24, col_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
draw.SimpleText( formatMoney( owns * ( tonumber( crypto.Price ) or 0 ) ), "CH_ATM_MRP_SmallBold", x + 432, y + 68, col_crypto, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
end

drawParts( {
{ "Valeur totale : ", col_dim, "CH_ATM_MRP_Text" },
{ formatMoney( cryptoWorth( ply ) ), col_crypto, "CH_ATM_MRP_TextBold" },
}, sw / 2, 590, TEXT_ALIGN_CENTER )

drawPageButtons( self, pressing )
else

surface.SetDrawColor( color_white )
surface.SetMaterial( CH_ATM.IconTheme.Icons[ CH_ATM.GetIconTheme() ].mat_no_cryptos )
surface.DrawTexturedRect( sw / 2 - 110, 90, 220, 220 )
draw.SimpleText( "Aucune crypto dans votre portefeuille", "CH_ATM_Font_ATMScreen_Size35", sw / 2, 350, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

if smallButton( sw / 2 - 300, 410, 600, 90, CH_ATM.LangString( "Browse Cryptocurrencies" ), CH_ATM.Colors.DarkGray, CH_ATM.Colors.GMSBlue, pressing, "CH_ATM_Font_ATMScreen_Size45" ) then
self:CRYPTO_BrowseCurrencies()
end
end

if drawBackButton( pressing ) then
self:CRYPTO_HomeScreen()
self.PAGES_CurrentPage = 1
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end




function ENT:CRYPTO_HomeScreen()
prefetchAllHistory()

local ply = LocalPlayer()
local buttons = {
{ y = 100, mat = "mat_cryptos", label = CH_ATM.LangString( "Browse Cryptocurrencies" ), open = self.CRYPTO_BrowseCurrencies },
{ y = 230, mat = "mat_portfolio", label = CH_ATM.LangString( "Portfolio" ), open = self.CRYPTO_Portfolio },
{ y = 360, mat = "mat_send_crypto", label = CH_ATM.LangString( "Send Crypto" ), open = self.CRYPTO_SelectSendCrypto },
}
if CH_CryptoCurrencies.Config.EnableSQL then
buttons[ 4 ] = { y = 490, mat = "mat_history", label = CH_ATM.LangString( "Transaction History" ), open = self.CRYPTO_TransactionHistory }
end
local btn_x, btn_w, btn_h = sw / 2 - 400, 800, 100

self.Draw3D2DPage = function()
if imgui.Entity3D2D( self, pos, ang, scale ) then
local pressing = imgui.IsPressing()

drawCryptoHeader( self, ply, pressing )

for _, button in ipairs( buttons ) do
local y = button.y
local hovering = imgui.IsHovering( btn_x, y, btn_w, btn_h )
draw.RoundedBox( 8, btn_x, y, btn_w, btn_h, hovering and CH_ATM.Colors.GMSBlue or CH_ATM.Colors.DarkGray )

surface.SetDrawColor( color_white )
surface.SetMaterial( CH_ATM.IconTheme.Icons[ CH_ATM.GetIconTheme() ][ button.mat ] )
surface.DrawTexturedRect( 150, y + 10, 80, 80 )
draw.SimpleText( button.label, "CH_ATM_Font_ATMScreen_Size55", sw / 2, y + btn_h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

if hovering and pressing then
button.open( self )
end
end

local hovering = imgui.IsHovering( 970, 570, 64, 64 )
surface.SetDrawColor( hovering and CH_ATM.Colors.GMSBlue or color_white )
surface.SetMaterial( CH_ATM.IconTheme.Icons[ CH_ATM.GetIconTheme( ply ) ].mat_settings )
surface.DrawTexturedRect( 970, 570, 64, 64 )
if hovering and pressing then
self:GENERAL_UserSettings()
end

if drawBackButton( pressing ) then
self:GENERAL_HomePortal()
end

imgui.xCursor( 0, 0, sw, sh )
imgui.End3D2D()
end
end
end

