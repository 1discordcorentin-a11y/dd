-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_laptop/cl_init.lua
include( "shared.lua" )

--[[
	VARS
--]]
local rgb_col
local power_btn_col
local health_bar_clr
local temp_bar_clr
local battery_bar_clr

-- Perf : couleur scratch du clavier RGB (un Color() était alloué par frame).
local rgb_keyboard_clr = Color( 100, 0, 0, 255 )

-- Store output lines so it scrolls over time
ENT.ConsoleLines = ENT.ConsoleLines or {}
ENT.LastConsoleUpdate = 0

--[[
	SCREEN RENDER TARGETS
--]]
-- Perf : même principe que ch_bitminer_shelf. L'écran de minage (≈ 50 boîtes + 35 textes détourés) est rendu
-- dans un RenderTarget à 10 Hz, et tout de suite quand le survol, le verrou, la crypto, la console ou le curseur
-- clignotant changent, puis affiché en un seul quad par frame. Seuls les pictogrammes animés sont dessinés
-- à chaque frame. Les clics restent gérés côté serveur (init.lua).
-- Un RT nommé n'est jamais libéré par le moteur : pool borné, réattribué à l'écran le moins récemment
-- affiché, et repli sur le dessin direct quand tous les RT servent déjà dans la frame.
local SCREEN_W, SCREEN_H = 2360, 1290
local RT_W, RT_H = 1024, 512
local RT_POOL_SIZE = 4
local RT_REFRESH_DELAY = 0.1
local RT_SCALE = math.min( RT_W / SCREEN_W, RT_H / SCREEN_H )
local RT_U, RT_V = SCREEN_W * RT_SCALE / RT_W, SCREEN_H * RT_SCALE / RT_H
local rt_pool = {}
local rt_matrix = Matrix()
rt_matrix:Scale( Vector( RT_SCALE, RT_SCALE, 1 ) )

-- ConsoleLines est partagé par tous les laptops (table de l'ENT) : compteur des lignes ajoutées, tous écrans.
local console_serial = 0

local function update_console( self, cur_time, bitcoin_rate )
	if self.NextConsoleUpdate and cur_time < self.NextConsoleUpdate then return end

	self.LastConsoleUpdate = cur_time
	self.NextConsoleUpdate = cur_time + math.random( CH_Bitminers.Config.LaptopConsoleUpdateInterval[1], CH_Bitminers.Config.LaptopConsoleUpdateInterval[2] )

	local messages = {
		"> Mining block... " .. string.format( "%.8f", math.Rand( 0.00001, 0.001 ) ) .. " " .. CH_Bitminers.ResourceOf( self ).Unit .. " found",
		"> Connecting to blockchain node...",
		"> Hash rate: " .. math.random( 100, 600 ) .. " MH/s",
		"> Block confirmed. Reward received.",
		"> Synchronizing wallet...",
		"> New transaction added to mempool",
		"> Difficulty adjusted to " .. math.random( 50000, 80000 ),
		"> Verifying block integrity...",
		"> Broadcasting new block to peers...",
		"> Node latency: " .. math.random( 20, 90 ) .. "ms",
		"> Uploading block data to network...",
		"> Mining thread #1 active...",
		"> Mining thread #2 active...",
		"> Wallet balance updated.",
		"> RPC handshake successful.",
		"> Received new job from pool.",
		"> GPU temperature: " .. self:GetTemperature() .. "°C",
		"> Power usage: " .. math.random( 120, 320 ) .. "W",
		"> Submitting share...",
		"> Share accepted!",
		"> Share rejected (stale)",
		"> Reconnecting to node...",
		"> Validating transaction signatures...",
		"> Network difficulty: " .. math.random( 60000, 95000 ),
		"> Estimated time to block: " .. math.random( 2, 8 ) .. " min",
		"> New peer connected: " .. math.random( 32, 255 ) .. "." .. math.random( 0, 255 ) .. "." .. math.random( 0, 255 ) .. "." .. math.random( 0, 255 ),
		"> Block height: " .. math.random( 800000, 1000000 ),
		"> Received reward confirmation.",
		"> Updating local ledger...",
		"> Wallet sync: " .. math.random( 90, 100 ) .. "%",
		"> Fetching current " .. CH_Bitminers.ResourceOf( self ).Unit .. "/EUR rate...",
		"> " .. CH_Bitminers.ResourceOf( self ).Unit .. "/EUR: " .. bitcoin_rate .. " EUR",
		"> Allocating new memory buffer...",
		"> Compiling new hash target...",
		"> GPU fan speed: " .. math.random( 45, 90 ) .. "%",
		"> Job queue size: " .. math.random( 1, 6 ),
		"> Connection stable.",
		"> Network peers: " .. math.random( 8, 25 ),
		"> Sending heartbeat to pool...",
		"> Session uptime: " .. math.random( 10, 360 ) .. " min",
		"> Block candidate submitted to network.",
		"> Hashrate stabilized.",
		"> Fetching peer statistics...",
		"> Backup pool standby: enabled.",
		"> Pool ping: " .. math.random( 20, 70 ) .. " ms",
		"> Verifying payout address...",
		"> Transaction broadcast complete.",
		"> Wallet file encrypted successfully.",
		"> New difficulty target received.",
		"> Checking DAG integrity...",
		"> GPU overclock profile loaded.",
		"> Block validation succeeded.",
		"> Stratum connection alive.",
		"> Auto-tuning miner threads...",
		"> Received payout from pool.",
	}

	table.insert( self.ConsoleLines, messages[ math.random( #messages ) ] )

	-- Limit number of lines (so it scrolls)
	if #self.ConsoleLines > 9 then
		table.remove( self.ConsoleLines, 1 )
	end

	console_serial = console_serial + 1
end

-- Partie statique de l'écran de minage (pictogrammes animés exclus, voir draw_animated).
local function draw_screen( self, tr, bitcoin_rate, cursor_on )
	--Background for 76561198152707596
	surface.SetDrawColor( CH_Bitminers.Colors.BG )
	surface.DrawRect( 0, 0, 2360, 1290 )

	-- DRAW BITCOINS MINED IN CAPACITY
	-- Outline
	draw.RoundedBox( 8, 100, 100, 1000, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 100 + 2, 100 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.HealthIcon )
	surface.DrawTexturedRect( 130, 130, 90, 90 )

	-- Text
	local calc_mined_perc = math.Round( self:GetBitcoinsMined() / ( CH_Bitminers.Config.LaptopMaxBitcoinsMined * CH_Bitminers.MinerScale( self ) ) * 100, 1 )

	draw.SimpleTextOutlined( "CAPACITY", "CH_Bitminers_Font_Size85", 100, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( calc_mined_perc .."%", "CH_Bitminers_Font_Size65", 1080, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing capacity
	draw.RoundedBox( 8, 250, 150, 680, 50, CH_Bitminers.Colors.GrayAlpha )

	if calc_mined_perc >= 75 then
		health_bar_clr = CH_Bitminers.Colors.Red
	elseif calc_mined_perc >= 50 then
		health_bar_clr = CH_Bitminers.Colors.Orange
	else
		health_bar_clr =  CH_Bitminers.Colors.Green
	end

	draw.RoundedBox( 8, 250, 150, math.Clamp( calc_mined_perc * 6.8, 0, 680 ), 50, health_bar_clr )

	-- DRAW MINING TERMINAL
	-- Outline
	draw.RoundedBox( 8, 100, 370, 1000, 420, color_black )

	-- Front
	draw.RoundedBox( 8, 100 + 2, 370 + 2, 1000 - 4, 420 - 4, CH_Bitminers.Colors.GrayBG )

	-- Text
	draw.SimpleTextOutlined( "CONSOLE", "CH_Bitminers_Font_Size85", 100, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )

	-- CONSOLE (nouvelles lignes ajoutées par update_console)
	local y = 410
	for _, line in ipairs( self.ConsoleLines ) do
		draw.SimpleTextOutlined( line, "CH_Bitminers_Font_Size60", 130, y, CH_Bitminers.Colors.ConsoleGreen, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
		y = y + 40
	end

	-- Blinking cursor
	if cursor_on then
		draw.SimpleTextOutlined( "_", "CH_Bitminers_Font_Size60", 130, y - 10, CH_Bitminers.Colors.ConsoleGreen, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	end

	-- WITHDRAW BUTTON
	-- Outline
	draw.RoundedBox( 8, 100, 910, 1000, 300, color_black )

	-- Front
	draw.RoundedBox( 8, 100 + 2, 910 + 2, 1000 - 4, 300 - 4, CH_Bitminers.Colors.GrayBG )

	if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.withdraw_one, CH_Bitminers.Config.LaptopScreenPositions.withdraw_two ) then
		-- Outline
		draw.RoundedBox( 8, 150, 1060, 900, 120, color_black )

		-- Front
		draw.RoundedBox( 8, 150 + 2, 1060 + 2, 900 - 4, 120 - 4, CH_Bitminers.Colors.GreenButtonHover )
	else
		-- Outline
		draw.RoundedBox( 8, 150, 1060, 900, 120, color_black )

		-- Front
		draw.RoundedBox( 8, 150 + 2, 1060 + 2, 900 - 4, 120 - 4, CH_Bitminers.Colors.GreenButton )
	end

	if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
		draw.SimpleTextOutlined( "Take ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Name, "CH_Bitminers_Font_Size85", 605, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		draw.SimpleTextOutlined( math.Round( self:GetBitcoinsMined(), 3 ) .. " ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency, "CH_Bitminers_Font_Size110", 605, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		if CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ] then
			local crypto_price = CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Price
			draw.SimpleTextOutlined( "1 ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency .." = ".. CH_Bitminers.FormatMoney( crypto_price ), "CH_Bitminers_Font_Size60", 605, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		end
	else
		local resource = CH_Bitminers.ResourceOf( self )
		draw.SimpleTextOutlined( "Vendre " .. resource.Name .. " (" .. CH_Bitminers.FormatAmount( self:GetBitcoinsMined() ) .. " " .. resource.Unit .. ")", "CH_Bitminers_Font_Size75", 605, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		draw.SimpleTextOutlined( "1 ".. resource.Unit .." = "..CH_Bitminers.FormatMoney( bitcoin_rate ), "CH_Bitminers_Font_Size60", 605, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		if bitcoin_rate then
			draw.SimpleTextOutlined( CH_Bitminers.FormatMoney( math.Round( self:GetBitcoinsMined() * bitcoin_rate ) ), "CH_Bitminers_Font_Size110", 605, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		end
	end

	-- HEALTH
	-- Outline
	draw.RoundedBox( 8, 1270, 100, 1000, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 1270 + 2, 100 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.MinerIcon )
	surface.DrawTexturedRect( 1300, 130, 90, 90 )

	local calc_health = math.Round( self:Health() / self:GetMaxHealth() * 100 )

	draw.SimpleTextOutlined( "LAPTOP HEALTH", "CH_Bitminers_Font_Size85", 1270, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( calc_health .."%", "CH_Bitminers_Font_Size65", 2250, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing health
	draw.RoundedBox( 8, 1420, 150, 680, 50, CH_Bitminers.Colors.GrayAlpha )

	if self:Health() >= ( self:GetMaxHealth() / 1.3 ) then
		health_bar_clr = CH_Bitminers.Colors.Green
	elseif self:Health() >= ( self:GetMaxHealth() / 2 ) then
		health_bar_clr = CH_Bitminers.Colors.Orange
	else
		health_bar_clr =  CH_Bitminers.Colors.Red
	end

	draw.RoundedBox( 8, 1420, 150, math.Clamp( calc_health * 6.8, 0, 680 ), 50, health_bar_clr )

	-- TEMPERATURE
	-- Outline
	draw.RoundedBox( 8, 1270, 370, 1000, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 1270 + 2, 370 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.TemperatureIcon )
	surface.DrawTexturedRect( 1300, 400, 90, 90 )

	draw.SimpleTextOutlined( "TEMPERATURE", "CH_Bitminers_Font_Size85", 1270, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( math.Round( self:GetTemperature(), 1 ) .."°", "CH_Bitminers_Font_Size65", 2250, 445, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	if self:GetTemperature() <= 33 then
		temp_bar_clr = CH_Bitminers.Colors.Green
	elseif self:GetTemperature() <= 66 then
		temp_bar_clr = CH_Bitminers.Colors.Orange
	elseif self:GetTemperature() <= 100 then
		temp_bar_clr =  CH_Bitminers.Colors.Red
	end

	-- Rect showing temp
	draw.RoundedBox( 8, 1420, 420, 680, 50, CH_Bitminers.Colors.GrayAlpha )

	draw.RoundedBox( 8, 1420, 420, self:GetTemperature() * 6.8, 50, temp_bar_clr )

	--BATTERY LEVEL
	-- Outline
	draw.RoundedBox( 8, 1270, 640, 1000, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 1270 + 2, 640 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.PowerIcon )
	surface.DrawTexturedRect( 1300, 670, 90, 90 )

	local calc_battery = math.Round( self:GetBatteryCapacity() / 100 * 100, 1 )

	draw.SimpleTextOutlined( "BATTERY CAPACITY", "CH_Bitminers_Font_Size85", 1270, 590, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( calc_battery .."%", "CH_Bitminers_Font_Size65", 2250, 715, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing battery capacity
	draw.RoundedBox( 8, 1420, 690, 680, 50, CH_Bitminers.Colors.GrayAlpha )

	if calc_battery >= 70 then
		battery_bar_clr = CH_Bitminers.Colors.Green
	elseif calc_battery >= 35 then
		battery_bar_clr = CH_Bitminers.Colors.Orange
	else
		battery_bar_clr =  CH_Bitminers.Colors.Red
	end

	draw.RoundedBox( 8, 1420, 690, math.Clamp( calc_battery * 6.8, 0, 680 ), 50, battery_bar_clr )

	-- KEYBOARD BUTTON (pictogramme pulsé : draw_animated)
	-- Outline
	draw.RoundedBox( 64, 1270, 1030, 180, 180, color_black )

	-- Front
	draw.RoundedBox( 64, 1270 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )

	-- POWER BUTTON
	-- Outline
	draw.RoundedBox( 64, 1550, 1030, 180, 180, color_black )

	-- Front
	draw.RoundedBox( 64, 1550 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )

	if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.power_btn_small_one, CH_Bitminers.Config.LaptopScreenPositions.power_btn_small_two ) then
		power_btn_col = CH_Bitminers.Colors.Red
	else
		power_btn_col = color_white
	end

	surface.SetDrawColor( power_btn_col )
	surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
	surface.DrawTexturedRect( 1565, 1045, 150, 150 )

	-- LOCK/UNLOCK BUTTON
	-- Outline
	draw.RoundedBox( 64, 1820, 1030, 180, 180, color_black )

	-- Front
	draw.RoundedBox( 64, 1820 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )

	surface.SetDrawColor( color_white )

	if self:GetIsHacked() then
		surface.SetMaterial( CH_Bitminers.Materials.UnlockIcon )
	else
		surface.SetMaterial( CH_Bitminers.Materials.LockIcon )
	end

	surface.DrawTexturedRect( 1847.5, 1050, 130, 130 )

	-- Draw current mined coin based on Cryptos if extension is enabled (pictogramme : draw_animated)
	-- Outline
	draw.RoundedBox( 64, 2090, 1030, 180, 180, color_black )

	-- Front
	draw.RoundedBox( 64, 2090 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )

	if CH_Bitminers.Config.EnableBitminerSell then
		-- SELL BUTTON
		-- Outline
		draw.RoundedBox( 64, 1820, 820, 180, 180, color_black )

		-- Front
		draw.RoundedBox( 64, 1820 + 2, 820 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )

		if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.sell_btn_one, CH_Bitminers.Config.LaptopScreenPositions.sell_btn_two ) then
			surface.SetDrawColor( CH_Bitminers.Colors.Green )
		else
			surface.SetDrawColor( color_white )
		end

		surface.SetMaterial( CH_Bitminers.Materials.SellIcon )
		surface.DrawTexturedRect( 1835, 832.5, 150, 150 )
	end

	-- DECIBEL BUTTON
	-- Outline
	draw.RoundedBox( 64, 2090, 820, 180, 180, color_black )

	-- Front
	draw.RoundedBox( 64, 2090 + 2, 820 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )

	draw.SimpleTextOutlined( self:GetDecibel().. "dB", "CH_Bitminers_Font_Size50", 2180, 860, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.DecibelIcon )
	surface.DrawTexturedRect( 2130, 885, 100, 100 )
end

-- Pictogrammes animés, dessinés à chaque frame par-dessus leur fond. Aucun élément statique dessiné après eux
-- dans l'ordre d'origine ne les recouvre (vente et décibels s'arrêtent à y = 1000), l'écran est donc inchangé.
local function draw_animated( self, tr, cur_time )
	-- KEYBOARD BUTTON (le survol ne changeait rien : les deux branches d'origine étaient identiques)
	rgb_keyboard_clr.r = 100 + math.sin( cur_time * 2 ) * 50

	if self:GetRGBInstalled() then
		rgb_col = self:GetRGBEnabled() and rgb_keyboard_clr or color_white
	else
		rgb_col = CH_Bitminers.Colors.GrayAlpha
	end

	surface.SetDrawColor( rgb_col )
	surface.SetMaterial( CH_Bitminers.Materials.KeyboardIcon )
	surface.DrawTexturedRect( 1285, 1045, 150, 150, 0 )

	-- Draw current mined coin based on Cryptos if extension is enabled
	if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
		surface.SetMaterial( CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Icon )
	else
		surface.SetMaterial( CH_Bitminers.Materials.BTCIcon )
	end

	surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )

	local hovered = tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.change_mined_crypto_btn_one, CH_Bitminers.Config.LaptopScreenPositions.change_mined_crypto_btn_two )

	-- Military RP : pictogramme de la ressource minée (la pièce bitcoin tourne comme avant).
	if not CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_Bitminers.ResourceOf( self ).Icon ~= "btc" then
		CH_Bitminers.DrawResourceIcon( CH_Bitminers.ResourceIndex( self ), 2107, 1045, 150, "CH_Bitminers_Font_Size40", hovered and 255 or 200 )
	elseif hovered then
		surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )
		surface.DrawTexturedRect( 2107.5, 1045, 150, 150 )
	else
		surface.DrawTexturedRectRotated( 2180, 1120, 150, 150, cur_time * 100 )
	end
end

local function acquire_screen_slot( ent, frame )
	local slot = ent.CH_ScreenSlot

	-- rt_pool[ slot.index ] == slot : un emplacement d'un pool antérieur (rechargement Lua) est abandonné.
	if slot and slot.owner == ent and rt_pool[ slot.index ] == slot then
		slot.frame = frame

		return slot
	end

	local lru

	for i = 1, RT_POOL_SIZE do
		local candidate = rt_pool[ i ]

		if not candidate then
			local name = "ch_bitminer_laptop_screen_" .. i
			local rt = GetRenderTargetEx( name, RT_W, RT_H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
				bit.bor( 2, 4, 8, 256 ), 0, IMAGE_FORMAT_RGB888 )

			candidate = {
				index = i,
				frame = 0,
				rt = rt,
				mat = CreateMaterial( name, "UnlitGeneric", { [ "$basetexture" ] = rt:GetName() } ),
			}
			rt_pool[ i ] = candidate
		end

		if not IsValid( candidate.owner ) then
			lru = candidate
			break
		end

		if not lru or candidate.frame < lru.frame then
			lru = candidate
		end
	end

	-- Tous les RT affichent déjà un autre écran dans cette frame : dessin direct plutôt que d'en voler un visible.
	if lru.frame == frame then return end

	lru.owner = ent
	lru.frame = frame
	lru.next_refresh = 0
	ent.CH_ScreenSlot = lru

	return lru
end

local function refresh_screen( ent, tr, bitcoin_rate, cursor_on )
	local slot = acquire_screen_slot( ent, FrameNumber() )

	if not slot then return end

	-- Survol des boutons dessinés dans le RT, états changés par un clic, nouvelle ligne de console
	-- et clignotement du curseur : rafraîchissement immédiat.
	local config = CH_Bitminers.Config
	local positions = config.LaptopScreenPositions
	local hover = ( tr:WithinAABox( positions.withdraw_one, positions.withdraw_two ) and 1 or 0 )
		+ ( tr:WithinAABox( positions.power_btn_small_one, positions.power_btn_small_two ) and 2 or 0 )
		+ ( config.EnableBitminerSell and tr:WithinAABox( positions.sell_btn_one, positions.sell_btn_two ) and 4 or 0 )
	local state = ( ent:GetIsHacked() and 1 or 0 ) + ( cursor_on and 2 or 0 ) + ent:GetCryptoIntegrationIndex() * 4
	local now = RealTime()

	if hover == slot.hover and state == slot.state and console_serial == slot.console and now < slot.next_refresh then
		return slot
	end

	slot.hover = hover
	slot.state = state
	slot.console = console_serial
	slot.next_refresh = now + RT_REFRESH_DELAY

	-- Les plans de coupe d'une passe de reflet d'eau découperaient aussi ce dessin 2D.
	local bg = CH_Bitminers.Colors.BG
	local clipping = render.EnableClipping( false )

	render.PushRenderTarget( slot.rt )
	render.Clear( bg.r, bg.g, bg.b, 255 )
	cam.Start2D()
	cam.PushModelMatrix( rt_matrix )
		draw_screen( ent, tr, bitcoin_rate, cursor_on )
	cam.PopModelMatrix()
	cam.End2D()
	render.PopRenderTarget()
	render.EnableClipping( clipping )

	return slot
end

function ENT:DrawTranslucent()
	self:DrawModel()

	local ply = LocalPlayer()

	-- Distance check
	if ply:GetPos():DistToSqr( self:GetPos() ) >= CH_Bitminers.Config.DistanceTo3D2D then
		return
	end

	local pos = self:GetPos()
	local ang = self:GetAngles()

	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), -90 )
	ang:RotateAroundAxis( ang:Forward(), -8.7 )

	pos = pos + self:GetUp() * 11.75 + self:GetForward() * -2.02 + self:GetRight() * 8.85

	-- Perf : surface 3D2D visible uniquement de face ; inutile de construire l'écran vu de dos.
	local to_eye = EyePos()
	to_eye:Sub( pos )

	if to_eye:Dot( ang:Up() ) <= 0 then
		return
	end

	local tr = self:WorldToLocal( ply:GetEyeTrace().HitPos )

	local bitcoin_rate = CH_Bitminers.RateOf( self )
	local cur_time = CurTime()
	local is_hacking = self.HackingCountdown and self.HackingCountdown > cur_time
	local cursor_on = math.sin( cur_time * 5 ) > 0

	-- Le RT se rafraîchit hors de cam.Start3D2D ; seul l'écran de minage passe par lui.
	local slot

	if self:GetIsMining() and self:GetHasPower() and not is_hacking then
		update_console( self, cur_time, bitcoin_rate )
		slot = refresh_screen( self, tr, bitcoin_rate, cursor_on )
	end

	cam.Start3D2D( pos, ang, 0.0075 )
		if not self:GetIsMining() and self:GetHasPower() then
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2360, 1290 )

			if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.power_btn_one, CH_Bitminers.Config.LaptopScreenPositions.power_btn_two ) then
				if self:GetHasPower() then
					power_btn_col = CH_Bitminers.Colors.GreenButton
				end
			else
				power_btn_col = color_white
			end

			surface.SetDrawColor( power_btn_col )
			surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
			surface.DrawTexturedRect( 785, 250, 750, 750 )
		elseif self:GetHasPower() and is_hacking then
			-- IS BEING HACKED
			surface.SetDrawColor( CH_Bitminers.Colors.Green )
			surface.DrawRect( 0, 0, 2360, 1290 )

			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.HackingIcon )
			surface.DrawTexturedRect( 830, 125, 700, 700 )

			-- Moving rect & text
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 430, 950, 1500, 200 )

			surface.SetDrawColor( CH_Bitminers.Colors.GrayAlpha )
			surface.DrawRect( 430, 950, ( self.HackingCountdown - cur_time ) * ( 1500 / CH_Bitminers_DLC.Config.BitminerHackingTime ), 200 )

			draw.DrawText( "HACKING BITMINER", "CH_Bitminers_Font_Size85", 1180, 970, color_white, TEXT_ALIGN_CENTER )
			draw.DrawText( string.ToMinutesSeconds( math.Round( self.HackingCountdown - cur_time ) ), "CH_Bitminers_Font_Size85", 1180, 1040, color_white, TEXT_ALIGN_CENTER )
		elseif self:GetHasPower() then
			if slot then
				-- Pas d'écriture de profondeur : les pictogrammes coplanaires dessinés ensuite ne scintillent pas.
				render.OverrideDepthEnable( true, false )
				surface.SetDrawColor( color_white )
				surface.SetMaterial( slot.mat )
				surface.DrawTexturedRectUV( 0, 0, SCREEN_W, SCREEN_H, 0, 0, RT_U, RT_V )
				render.OverrideDepthEnable( false, false )
			else
				draw_screen( self, tr, bitcoin_rate, cursor_on )
			end

			draw_animated( self, tr, cur_time )
		end
	cam.End3D2D()
end

