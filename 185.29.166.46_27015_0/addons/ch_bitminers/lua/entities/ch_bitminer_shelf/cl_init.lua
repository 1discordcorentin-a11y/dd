-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_shelf/cl_init.lua
include( "shared.lua" )

--[[
	VARS
--]]
local mat_rgb_btn
local rgb_col
local power_btn_col
local health_bar_clr
local stress_bar_clr
local temp_bar_clr

--[[
	CIRCLES
--]]
local back_circle_capacity = CH_Bitminers.UTIL_CreateCircle( 290, 715, 180, 80, 360, 150 ) -- Back circle
local front_circle_capacity = CH_Bitminers.UTIL_CreateCircle( 290, 715, 180, 40, 360, 130 ) -- Front circle

local back_circle_watts = CH_Bitminers.UTIL_CreateCircle( 765, 715, 180, 80, 360, 150 ) -- Back circle
local front_circle_watts = CH_Bitminers.UTIL_CreateCircle( 765, 715, 180, 40, 360, 130 ) -- Front circle

-- Perf : couleur scratch du pictogramme batterie faible (un Color() était alloué par frame).
local low_battery_clr = Color( 255, 255, 255, 255 )

--[[
	SCREEN RENDER TARGETS
--]]
-- Perf : l'écran de minage (≈ 60 boîtes + 30 textes détourés) est rendu dans un RenderTarget à 10 Hz,
-- et tout de suite quand le survol, le verrou ou la crypto changent, puis affiché en un seul quad par frame.
-- Seuls les pictogrammes animés sont dessinés à chaque frame. Les clics restent gérés côté serveur (init.lua).
-- Un RT nommé n'est jamais libéré par le moteur : pool borné, réattribué à l'écran le moins récemment affiché,
-- et repli sur le dessin direct quand tous les RT servent déjà dans la frame.
local SCREEN_W, SCREEN_H = 2145, 1275
local RT_W, RT_H = 1024, 512
local RT_POOL_SIZE = 4
local RT_REFRESH_DELAY = 0.1
local RT_SCALE = math.min( RT_W / SCREEN_W, RT_H / SCREEN_H )
local RT_U, RT_V = SCREEN_W * RT_SCALE / RT_W, SCREEN_H * RT_SCALE / RT_H
local rt_pool = {}
local rt_matrix = Matrix()
rt_matrix:Scale( Vector( RT_SCALE, RT_SCALE, 1 ) )

-- Partie statique de l'écran de minage (pictogrammes animés exclus, voir draw_animated).
local function draw_screen( self, tr, bitcoin_rate )
	--Background for 76561198152707596
	surface.SetDrawColor( CH_Bitminers.Colors.BG )
	surface.DrawRect( 0, 0, 2145, 1275 )

	-- DRAW HEALTH
	-- Outline
	draw.RoundedBox( 8, 70, 100, 900, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 70 + 2, 100 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.HealthIcon )
	surface.DrawTexturedRect( 100, 130, 90, 90 )

	-- Text
	local calc_health = math.Round( self:Health() / self:GetMaxHealth() * 100 )

	draw.SimpleTextOutlined( "MINER HEALTH", "CH_Bitminers_Font_Size85", 70, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( calc_health .."%", "CH_Bitminers_Font_Size65", 950, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing health
	draw.RoundedBox( 8, 220, 150, 600, 50, CH_Bitminers.Colors.GrayAlpha )

	if self:Health() >= ( self:GetMaxHealth() / 1.3 ) then
		health_bar_clr = CH_Bitminers.Colors.Green
	elseif self:Health() >= ( self:GetMaxHealth() / 2 ) then
		health_bar_clr = CH_Bitminers.Colors.Orange
	else
		health_bar_clr =  CH_Bitminers.Colors.Red
	end

	draw.RoundedBox( 8, 220, 150, math.Clamp( calc_health * 6, 0, 600 ), 50, health_bar_clr )

	-- DRAW STRESS
	-- Outline
	draw.RoundedBox( 8, 70, 370, 900, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 70 + 2, 370 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.StressIcon )
	surface.DrawTexturedRect( 100, 400, 90, 90 )

	-- Text
	local calc_stress = math.Round( self:GetStressDamage() / CH_Bitminers.Config.BurnoutStressPointMax * 100 )

	draw.SimpleTextOutlined( "MINER STRESS", "CH_Bitminers_Font_Size85", 70, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( calc_stress .."%", "CH_Bitminers_Font_Size65", 950, 445, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing stress
	draw.RoundedBox( 8, 220, 420, 600, 50, CH_Bitminers.Colors.GrayAlpha )

	if calc_stress <= 40 then
		stress_bar_clr = CH_Bitminers.Colors.Green
	elseif calc_stress <= 70 then
		stress_bar_clr = CH_Bitminers.Colors.Orange
	else
		stress_bar_clr =  CH_Bitminers.Colors.Red
	end

	draw.RoundedBox( 8, 220, 420, math.Clamp( calc_stress * 6, 0, 600 ), 50, stress_bar_clr )

	-- DRAW CAPACITY
	CH_Bitminers.UTIL_DrawCircle( back_circle_capacity, CH_Bitminers.Colors.GrayBG ) -- Back circle

	-- Perf : le polygone (82 tables) n'est reconstruit que si la valeur change, au lieu de chaque frame.
	local max_mined = CH_Bitminers.Config.MaxBitcoinsMined * CH_Bitminers.MinerScale( self )
	local mined_bitcoins_degrees = math.Clamp( 361 * self:GetBitcoinsMined() / max_mined, 0, 361 )
	if self.CH_CapacityDegrees ~= mined_bitcoins_degrees then
		self.CH_CapacityDegrees = mined_bitcoins_degrees
		self.CH_CapacityCircle = CH_Bitminers.UTIL_CreateCircle( 290, 715, 180, 80, mined_bitcoins_degrees, 150 ) -- Money circle
	end
	CH_Bitminers.UTIL_DrawCircle( self.CH_CapacityCircle, CH_Bitminers.Colors.GMSBlue ) -- Money circle

	CH_Bitminers.UTIL_DrawCircle( front_circle_capacity, CH_Bitminers.Colors.BG ) -- Front circle

	draw.SimpleTextOutlined( "Mined", "CH_Bitminers_Font_Size60", 290, 640, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( math.Round( self:GetBitcoinsMined() / max_mined * 100, 1 ) .."%", "CH_Bitminers_Font_Size75", 290, 700, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

	draw.SimpleTextOutlined( CH_Bitminers.FormatAmount( self:GetBitcoinsMined() ) .." / ".. CH_Bitminers.FormatAmount( max_mined ), "CH_Bitminers_Font_Size50", 290, 760, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

	-- DRAW WATTS
	CH_Bitminers.UTIL_DrawCircle( back_circle_watts, CH_Bitminers.Colors.GrayBG ) -- Back circle

	local watts_generated_degrees = math.Clamp( 361 * self:GetWattsGenerated() / self:GetWattsRequired(), 0, 361 )
	if self.CH_WattsDegrees ~= watts_generated_degrees then
		self.CH_WattsDegrees = watts_generated_degrees
		self.CH_WattsCircle = CH_Bitminers.UTIL_CreateCircle( 765, 715, 180, 80, watts_generated_degrees, 150 ) -- Money circle
	end
	CH_Bitminers.UTIL_DrawCircle( self.CH_WattsCircle, CH_Bitminers.Colors.GMSBlue ) -- Money circle

	CH_Bitminers.UTIL_DrawCircle( front_circle_watts, CH_Bitminers.Colors.BG ) -- Front circle

	draw.SimpleTextOutlined( "Watts", "CH_Bitminers_Font_Size60", 770, 640, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( string.Comma( math.Round( self:GetWattsGenerated() ) ), "CH_Bitminers_Font_Size50", 770, 685, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

	draw.SimpleTextOutlined( "Required", "CH_Bitminers_Font_Size60", 770, 740, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( string.Comma( math.Round( self:GetWattsRequired() ) ), "CH_Bitminers_Font_Size50", 770, 785, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

	-- WITHDRAW BUTTON
	-- Outline
	draw.RoundedBox( 8, 70, 910, 900, 300, color_black )

	-- Front
	draw.RoundedBox( 8, 70 + 2, 910 + 2, 900 - 4, 300 - 4, CH_Bitminers.Colors.GrayBG )

	if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.withdraw_one, CH_Bitminers.Config.ScreenPositions.withdraw_two ) then
		-- Outline
		draw.RoundedBox( 8, 120, 1060, 800, 120, color_black )

		-- Front
		draw.RoundedBox( 8, 120 + 2, 1060 + 2, 800 - 4, 120 - 4, CH_Bitminers.Colors.GreenButtonHover )
	else
		-- Outline
		draw.RoundedBox( 8, 120, 1060, 800, 120, color_black )

		-- Front
		draw.RoundedBox( 8, 120 + 2, 1060 + 2, 800 - 4, 120 - 4, CH_Bitminers.Colors.GreenButton )
	end

	if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
		draw.SimpleTextOutlined( "Take ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Name, "CH_Bitminers_Font_Size85", 525, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		draw.SimpleTextOutlined( math.Round( self:GetBitcoinsMined(), 3 ) .. " ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency, "CH_Bitminers_Font_Size110", 525, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		if CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ] then
			local crypto_price = CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Price
			draw.SimpleTextOutlined( "1 ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency .." = ".. CH_Bitminers.FormatMoney( crypto_price ), "CH_Bitminers_Font_Size60", 525, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		end
	else
		local resource = CH_Bitminers.ResourceOf( self )
		draw.SimpleTextOutlined( "Vendre " .. resource.Name .. " (" .. CH_Bitminers.FormatAmount( self:GetBitcoinsMined() ) .. " " .. resource.Unit .. ")", "CH_Bitminers_Font_Size75", 525, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		draw.SimpleTextOutlined( "1 ".. resource.Unit .." = "..CH_Bitminers.FormatMoney( bitcoin_rate ), "CH_Bitminers_Font_Size60", 525, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

		if bitcoin_rate then
			draw.SimpleTextOutlined( CH_Bitminers.FormatMoney( math.Round( self:GetBitcoinsMined() * bitcoin_rate ) ), "CH_Bitminers_Font_Size110", 525, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		end
	end

	-- BITMINERS
	-- Outline
	draw.RoundedBox( 8, 1170, 100, 900, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 1170 + 2, 100 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.MinerIcon )
	surface.DrawTexturedRect( 1200, 130, 90, 90 )

	draw.SimpleTextOutlined( "MINERS", "CH_Bitminers_Font_Size85", 1170, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( self:GetMinersInstalled() .." / ".. self:GetMinersAllowed(), "CH_Bitminers_Font_Size65", 2050, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing amount of bitminers
	draw.RoundedBox( 8, 1320, 150, 600, 50, CH_Bitminers.Colors.GrayAlpha )

	local multiple_rate = 0

	if self:GetMinersAllowed() <= 4 then
		multiple_rate = 150
	elseif self:GetMinersAllowed() <= 8 then
		multiple_rate = 75
	elseif self:GetMinersAllowed() <= 12 then
		multiple_rate = 50
	elseif self:GetMinersAllowed() <= 16 then
		multiple_rate = 37.5
	end

	draw.RoundedBox( 8, 1320, 150, self:GetMinersInstalled() * multiple_rate, 50, CH_Bitminers.Colors.GMSBlue )

	-- UPS'S INSTALLED
	-- Outline
	draw.RoundedBox( 8, 1170, 370, 900, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 1170 + 2, 370 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.PowerIcon )
	surface.DrawTexturedRect( 1200, 400, 90, 90 )

	draw.SimpleTextOutlined( "POWER SUPPLIES", "CH_Bitminers_Font_Size85", 1170, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( self:GetUPSInstalled() .." / 4", "CH_Bitminers_Font_Size65", 2050, 445, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing amount of ups's installed
	draw.RoundedBox( 8, 1320, 420, 600, 50, CH_Bitminers.Colors.GrayAlpha )

	draw.RoundedBox( 8, 1320, 420, self:GetUPSInstalled() * 150, 50, CH_Bitminers.Colors.GMSBlue )

	-- VENTILATION
	-- Outline
	draw.RoundedBox( 8, 1170, 640, 900, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 1170 + 2, 640 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.FansIcon )
	surface.DrawTexturedRect( 1200, 670, 90, 90 )

	draw.SimpleTextOutlined( "VENTILATION", "CH_Bitminers_Font_Size85", 1170, 590, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( self:GetFansInstalled() .." / 3", "CH_Bitminers_Font_Size65", 2050, 715, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	-- Rect showing amount of ups's installed
	draw.RoundedBox( 8, 1320, 690, 600, 50, CH_Bitminers.Colors.GrayAlpha )

	draw.RoundedBox( 8, 1320, 690, self:GetFansInstalled() * 200, 50, CH_Bitminers.Colors.GMSBlue )

	-- TEMPERATURE
	-- Outline
	draw.RoundedBox( 8, 1170, 910, 900, 150, color_black )

	-- Front
	draw.RoundedBox( 8, 1170 + 2, 910 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )

	-- Icon
	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.TemperatureIcon )
	surface.DrawTexturedRect( 1200, 940, 90, 90 )

	draw.SimpleTextOutlined( "TEMPERATURE", "CH_Bitminers_Font_Size85", 1170, 860, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
	draw.SimpleTextOutlined( math.Round( self:GetTemperature(), 1 ) .."°", "CH_Bitminers_Font_Size65", 2050, 985, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, color_black )

	if self:GetTemperature() <= 33 then
		temp_bar_clr = CH_Bitminers.Colors.Green
	elseif self:GetTemperature() <= 66 then
		temp_bar_clr = CH_Bitminers.Colors.Orange
	elseif self:GetTemperature() <= 100 then
		temp_bar_clr =  CH_Bitminers.Colors.Red
	end

	-- Rect showing temp
	draw.RoundedBox( 8, 1320, 960, 600, 50, CH_Bitminers.Colors.GrayAlpha )

	draw.RoundedBox( 8, 1320, 960, self:GetTemperature() * 6, 50, temp_bar_clr )

	-- RGB BUTTON (pictogramme tournant : draw_animated)
	-- Outline
	draw.RoundedBox( 64, 1170, 1090, 120, 120, color_black )

	-- Front
	draw.RoundedBox( 64, 1170 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

	-- BATTERY BUTTON (pictogramme pulsé : draw_animated)
	-- Outline
	draw.RoundedBox( 64, 1328, 1090, 120, 120, color_black )

	-- Front
	draw.RoundedBox( 64, 1328 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

	-- POWER BUTTON
	-- Outline
	draw.RoundedBox( 64, 1486, 1090, 120, 120, color_black )

	-- Front
	draw.RoundedBox( 64, 1486 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

	if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.power_btn_small_one, CH_Bitminers.Config.ScreenPositions.power_btn_small_two ) then
		power_btn_col = CH_Bitminers.Colors.Red
	else
		power_btn_col = color_white
	end

	surface.SetDrawColor( power_btn_col )
	surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
	surface.DrawTexturedRect( 1497.5, 1100, 100, 100 )

	-- LOCK/UNLOCK BUTTON
	-- Outline
	draw.RoundedBox( 64, 1644, 1090, 120, 120, color_black )

	-- Front
	draw.RoundedBox( 64, 1644 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

	surface.SetDrawColor( color_white )
	if self:GetIsHacked() then
		surface.SetMaterial( CH_Bitminers.Materials.UnlockIcon )
	else
		surface.SetMaterial( CH_Bitminers.Materials.LockIcon )
	end
	surface.DrawTexturedRect( 1665, 1105, 80, 80 )

	-- EJECT BITMINER BUTTON
	if CH_Bitminers.Config.EnableEjectingBitminers then
		-- Outline
		draw.RoundedBox( 64, 1802, 1090, 120, 120, color_black )

		-- Front
		draw.RoundedBox( 64, 1802 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

		if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.eject_bitminer_btn_one, CH_Bitminers.Config.ScreenPositions.eject_bitminer_btn_two ) then
			surface.SetDrawColor( CH_Bitminers.Colors.Green )
		else
			surface.SetDrawColor( color_white )
		end

		surface.SetMaterial( CH_Bitminers.Materials.EjectMiner )
		surface.DrawTexturedRect( 1817.5, 1105, 90, 90 )
	end

	-- Draw current mined coin based on Cryptos if extension is enabled (pictogramme : draw_animated)
	-- Outline
	draw.RoundedBox( 64, 1960, 1090, 120, 120, color_black )

	-- Front
	draw.RoundedBox( 64, 1960 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

	-- MUTE UPGRADE PROGRESS
	-- Outline
	draw.RoundedBox( 64, 467.5, 580, 120, 120, color_black )

	-- Front
	draw.RoundedBox( 64, 467.5 + 2, 580 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

	draw.SimpleTextOutlined( self:GetDecibel().. "dB", "CH_Bitminers_Font_Size40", 530, 617.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )

	surface.SetDrawColor( color_white )
	surface.SetMaterial( CH_Bitminers.Materials.DecibelIcon )
	surface.DrawTexturedRect( 502.5, 632.5, 55, 55 )

	-- SELL BITMINER BUTTON
	if CH_Bitminers.Config.EnableBitminerSell then
		-- Outline
		draw.RoundedBox( 64, 467.5, 720, 120, 120, color_black )

		-- Front
		draw.RoundedBox( 64, 467.5 + 2, 720 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

		if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.sell_btn_one, CH_Bitminers.Config.ScreenPositions.sell_btn_two ) then
			surface.SetDrawColor( CH_Bitminers.Colors.Green )
		else
			surface.SetDrawColor( color_white )
		end

		surface.SetMaterial( CH_Bitminers.Materials.SellIcon )
		surface.DrawTexturedRect( 479, 729, 100, 100 )
	end
end

-- Pictogrammes animés, dessinés à chaque frame par-dessus leur fond. Aucun élément statique ne les recouvre
-- dans l'ordre d'origine, l'ordre de dessin est donc inchangé à l'écran.
local function draw_animated( self, tr, cur_time )
	-- RGB BUTTON
	if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.rgb_btn_one, CH_Bitminers.Config.ScreenPositions.rgb_btn_two ) then
		if self:GetRGBInstalled() then
			rgb_col = color_white
			mat_rgb_btn = self:GetRGBEnabled() and CH_Bitminers.Materials.RGBButtonOff or CH_Bitminers.Materials.RGBButtonOn
		else
			rgb_col = CH_Bitminers.Colors.GrayAlpha
			mat_rgb_btn = CH_Bitminers.Materials.RGBButtonOff
		end
	else
		if self:GetRGBInstalled() then
			rgb_col = color_white
			mat_rgb_btn = self:GetRGBEnabled() and CH_Bitminers.Materials.RGBButtonOn or CH_Bitminers.Materials.RGBButtonOff
		else
			rgb_col = CH_Bitminers.Colors.GrayAlpha
			mat_rgb_btn = CH_Bitminers.Materials.RGBButtonOff
		end
	end

	surface.SetDrawColor( rgb_col )
	surface.SetMaterial( mat_rgb_btn )
	surface.DrawTexturedRectRotated( 1230, 1150, 100, 100, cur_time * 360 )

	-- BATTERY BUTTON
	if self:GetWattsGenerated() < self:GetWattsRequired() then
		low_battery_clr.a = 150 * math.abs( math.sin( cur_time * 1.5 ) )
		surface.SetDrawColor( low_battery_clr )
		surface.SetMaterial( CH_Bitminers.Materials.LowBattery )
		surface.DrawTexturedRect( 1340, 1100, 100, 100 )
	else
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Bitminers.Materials.FullBattery )
		surface.DrawTexturedRect( 1340, 1100, 100, 100 )
	end

	-- Draw current mined coin based on Cryptos if extension is enabled
	if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
		surface.SetMaterial( CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Icon )
	else
		surface.SetMaterial( CH_Bitminers.Materials.BTCIcon )
	end
	surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )

	local hovered = tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.change_mined_crypto_btn_one, CH_Bitminers.Config.ScreenPositions.change_mined_crypto_btn_two )

	-- Military RP : pictogramme de la ressource minée (la pièce bitcoin tourne comme avant).
	if not CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_Bitminers.ResourceOf( self ).Icon ~= "btc" then
		CH_Bitminers.DrawResourceIcon( CH_Bitminers.ResourceIndex( self ), 1970, 1100, 100, "CH_Bitminers_Font_Size40", hovered and 255 or 200 )
	elseif hovered then
		surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )
		surface.DrawTexturedRect( 1970, 1100, 100, 100 )
	else
		surface.DrawTexturedRectRotated( 2020, 1150, 100, 100, cur_time * 100 )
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
			local name = "ch_bitminer_shelf_screen_" .. i
			local rt = GetRenderTargetEx( name, RT_W, RT_H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor( 2, 4, 8, 256 ), 0, IMAGE_FORMAT_RGB888 )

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

local function refresh_screen( ent, tr, bitcoin_rate )
	local slot = acquire_screen_slot( ent, FrameNumber() )

	if not slot then return end

	-- Survol des boutons dessinés dans le RT et états changés par un clic : rafraîchissement immédiat.
	local config = CH_Bitminers.Config
	local positions = config.ScreenPositions
	local hover = ( tr:WithinAABox( positions.withdraw_one, positions.withdraw_two ) and 1 or 0 )
		+ ( tr:WithinAABox( positions.power_btn_small_one, positions.power_btn_small_two ) and 2 or 0 )
		+ ( config.EnableEjectingBitminers
			and tr:WithinAABox( positions.eject_bitminer_btn_one, positions.eject_bitminer_btn_two ) and 4 or 0 )
		+ ( config.EnableBitminerSell and tr:WithinAABox( positions.sell_btn_one, positions.sell_btn_two ) and 8 or 0 )
	local state = ( ent:GetIsHacked() and 1 or 0 ) + ent:GetCryptoIntegrationIndex() * 2
	local now = RealTime()

	if hover == slot.hover and state == slot.state and now < slot.next_refresh then
		return slot
	end

	slot.hover = hover
	slot.state = state
	slot.next_refresh = now + RT_REFRESH_DELAY

	-- Les plans de coupe d'une passe de reflet d'eau découperaient aussi ce dessin 2D.
	local bg = CH_Bitminers.Colors.BG
	local clipping = render.EnableClipping( false )

	render.PushRenderTarget( slot.rt )
	render.Clear( bg.r, bg.g, bg.b, 255 )
	cam.Start2D()
	cam.PushModelMatrix( rt_matrix )
		draw_screen( ent, tr, bitcoin_rate )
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

	-- Perf : une seule lecture d'attachement (deux tables + Vector + Angle économisés par frame).
	local attachment = self:GetAttachment( 1 )
	local pos = attachment.Pos
	local ang = attachment.Ang

	-- Perf : une surface 3D2D n'est visible que de face (faces arrière éliminées par le rendu) ;
	-- vue de dos, l'écran (≈ 60 boîtes + 30 textes détourés) était construit pour rien.
	local to_eye = EyePos()
	to_eye:Sub( pos )
	if to_eye:Dot( ang:Up() ) <= 0 then
		return
	end

	local tr = self:WorldToLocal( ply:GetEyeTrace().HitPos )

	local bitcoin_rate = CH_Bitminers.RateOf( self )
	local cur_time = CurTime()
	local is_hacking = self.HackingCountdown and self.HackingCountdown > cur_time

	-- Le RT se rafraîchit hors de cam.Start3D2D ; seul l'écran de minage passe par lui.
	local slot

	if self:GetIsMining() and self:GetHasPower() and not is_hacking then
		slot = refresh_screen( self, tr, bitcoin_rate )
	end

	cam.Start3D2D( pos, ang, 0.01 )
		if not self:GetIsMining() and self:GetHasPower() then
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2145, 1275 )

			if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.power_btn_one, CH_Bitminers.Config.ScreenPositions.power_btn_two ) then
				if self:GetHasPower() then
					power_btn_col = CH_Bitminers.Colors.GreenButton
				end
			else
				power_btn_col = color_white
			end

			surface.SetDrawColor( power_btn_col )
			surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
			surface.DrawTexturedRect( 700, 250, 750, 750 )
		elseif self:GetHasPower() and is_hacking then
			-- IS BEING HACKED
			surface.SetDrawColor( CH_Bitminers.Colors.Green )
			surface.DrawRect( 0, 0, 2145, 1275 )

			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.HackingIcon )
			surface.DrawTexturedRect( 722.5, 125, 700, 700 )

			-- Moving rect & text
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 322.5, 950, 1500, 200 )

			surface.SetDrawColor( CH_Bitminers.Colors.GrayAlpha )
			surface.DrawRect( 322.5, 950, ( self.HackingCountdown - cur_time ) * ( 1500 / CH_Bitminers_DLC.Config.BitminerHackingTime ), 200 )

			draw.DrawText( "HACKING BITMINER", "CH_Bitminers_Font_Size85", 1072.5, 970, color_white, TEXT_ALIGN_CENTER )
			draw.DrawText( string.ToMinutesSeconds( math.Round( self.HackingCountdown - cur_time ) ), "CH_Bitminers_Font_Size85", 1072.5, 1040, color_white, TEXT_ALIGN_CENTER )
		elseif self:GetHasPower() then
			if slot then
				-- Pas d'écriture de profondeur : les pictogrammes coplanaires dessinés ensuite ne scintillent pas.
				render.OverrideDepthEnable( true, false )
				surface.SetDrawColor( color_white )
				surface.SetMaterial( slot.mat )
				surface.DrawTexturedRectUV( 0, 0, SCREEN_W, SCREEN_H, 0, 0, RT_U, RT_V )
				render.OverrideDepthEnable( false, false )
			else
				draw_screen( self, tr, bitcoin_rate )
			end

			draw_animated( self, tr, cur_time )
		else
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.LowBattery )
			surface.DrawTexturedRect( 700, 250, 750, 750 )
		end
	cam.End3D2D()
end

