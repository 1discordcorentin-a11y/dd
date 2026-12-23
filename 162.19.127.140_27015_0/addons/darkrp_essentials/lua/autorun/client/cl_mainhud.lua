-- oink.industries
-- lua source: addons/darkrp_essentials/lua/autorun/client/cl_mainhud.lua
if( CLIENT ) then
	if( CUSTOM_ADDONS.CONFIG.Enable_HUD == true ) then
		local HUDsToHide = {
			["DarkRP_HUD"] = true,
			["DarkRP_EntityDisplay"] = false,
			["DarkRP_LocalPlayerHUD"] = true,
			["DarkRP_Hungermod"] = false,
			["DarkRP_Agenda"] = false,
			["DarkRP_LockdownHUD"] = false,
			["DarkRP_ArrestedHUD"] = false,
			["CHudAmmo"] = false,
			["CHudBattery"] = true,
			["CHudHealth"] = true,
			["CHudHintDisplay"] = true
		}

		hook.Add( "HUDShouldDraw", "HUDHiderHook", function( name )
			if ( HUDsToHide[ name ] ) then return false end
		end )

		//Local material caches
		local NameMat = Material( "materials/cs_hud/name.png" )
		local JobMat = Material( "materials/cs_hud/job.png" )
		local WalletMat = Material( "materials/cs_hud/wallet.png" )
		//Local Variables
		local BarHeight = 26
		local BarWidth = ScrW()/6

		local Health = 100
		local Armor = 255

		local currentMoney = 0

		local x = ScrW()
		local y = ScrH()

		--allows to draw thicker boxes
		function draw.OutlinedBox( x, y, w, h, thickness, clr )
			surface.SetDrawColor( clr )
			for i=0, thickness - 1 do
				surface.DrawOutlinedRect( x + i, y + i, w - i * 2, h - i * 2 )
			end
		end

		// Allows for smooth money drawing
		hook.Add( "Initialize", "SmoothMoneyHookInit", function()

			hook.Add( "Think", "SmoothMoneyHookThink", function()

				LocalPlayer().DarkRPVars = LocalPlayer().DarkRPVars or {}

				LocalPlayer().DarkRPVars.money = LocalPlayer().DarkRPVars.money or 0

				if LocalPlayer().DarkRPVars.money != currentMoney then

					currentMoney = Lerp( 0.05, currentMoney, LocalPlayer().DarkRPVars.money )

				end

			end )

		end )

		hook.Add( "HUDPaint", "Custom_MainHUD", function()
			//Prevents HUD from drawing if LocalPlayer() is dead.
			local ply = LocalPlayer() -- Allows LocalPlayer() to be called as 'ply', makes writing it out easier.
			if( !ply:Alive() ) then return end

			ply.DarkRPVars = ply.DarkRPVars or {}

			ply.DarkRPVars.money = ply.DarkRPVars.money or 0
			ply.DarkRPVars.job = ply.DarkRPVars.job or "Error"
			ply.DarkRPVars.salary = ply.DarkRPVars.salary or 0

		// DRAWS PLAYER ENTITY INFORMATION
			//Defines Text widths/heights
			surface.SetFont( "HUD_Bar_Font_sm" )
			local NameTxtX, NameTxtY = surface.GetTextSize( ply:Nick() )
			surface.SetFont( "HUD_Bar_Font_sm" )
			local JobTxtX, JobTxtY = surface.GetTextSize( ply.DarkRPVars.job .. " " .. DarkRP.formatMoney( ply.DarkRPVars.salary ) .."/H" )
			surface.SetFont( "HUD_Bar_Font_sm" )
			local WalletTxtX, WalletTxtY = surface.GetTextSize( DarkRP.formatMoney( math.Round(currentMoney) ) )

			surface.SetFont( "HUD_Bar_Font" )
			local HealthTxtX, HealthTxtY = surface.GetTextSize( ply:Health() )

			surface.SetFont( "HUD_Bar_Font" )
			local ArmorTxtX, ArmorTxtY = surface.GetTextSize( ply:Armor() )

			local MainWidth = NameTxtX+JobTxtX+WalletTxtX+(3*(24+4))+(3*10)
			local MainBarWidth = MainWidth-25
			//Draws Background of HUD
			surface.SetDrawColor( 57, 60, 69, 255 )
			surface.DrawRect( 5, ScrH()-130, MainWidth, 125 )

			surface.SetDrawColor( 35, 38, 45, 255 )
			surface.DrawRect( 5, ScrH()-130, MainWidth, 35 )

			draw.GradientBox( 5-1, ScrH()-98, MainWidth, 3, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

		// PLAYER INFORMATION
			--Name
			surface.SetMaterial( NameMat )
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.DrawTexturedRect( 5+4, ScrH()-130+4, 24, 24 )

			draw.SimpleText( ply:Nick(), "HUD_Bar_Font_sm", 5+4+24+4, ScrH()-130+(35/2), Color( 255, 255, 255, 255 ), 0, TEXT_ALIGN_CENTER )

			--Job
			surface.SetMaterial( JobMat )
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.DrawTexturedRect( 5+4+24+4+NameTxtX+10, ScrH()-130+4, 24, 24 )

			draw.SimpleText( ply.DarkRPVars.job .. " " .. DarkRP.formatMoney( ply.DarkRPVars.salary ) .."/H", "HUD_Bar_Font_sm", 5+4+24+4+NameTxtX+10+24+4, ScrH()-130+(35/2), Color( 255, 255, 255, 255 ), 0, TEXT_ALIGN_CENTER )

			--Wallet
			surface.SetMaterial( WalletMat )
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.DrawTexturedRect( 5+4+24+4+NameTxtX+10+24+4+JobTxtX+10, ScrH()-130+4, 24, 24 )

			draw.SimpleText( DarkRP.formatMoney( math.Round(currentMoney) ), "HUD_Bar_Font_sm", 5+4+24+4+NameTxtX+10+24+4+JobTxtX+10+24+4, ScrH()-130+(35/2), Color( 255, 255, 255, 255 ), 0, TEXT_ALIGN_CENTER )

			//Draws Background of Health bar
			surface.SetDrawColor( 35, 38, 45, 255 )
			surface.DrawRect( 10, ScrH()-90, (MainBarWidth/4)*3, 35 )

			//Draws Health bar

			Health = Lerp(2 * FrameTime() , Health , LocalPlayer():Health())
			surface.SetDrawColor( 255, 80, 80, 255 )
			surface.DrawRect( 10+5, ScrH()-85, math.Clamp( (Health/ply:GetMaxHealth())*((MainBarWidth/4)*3)-10, 0, ((MainBarWidth/4)*3)-10 ), 25 )

			surface.SetDrawColor( 35, 38, 45, 255 )
			surface.DrawRect( 10+((MainBarWidth/4)*3)-10+10+15, ScrH()-90, ((MainBarWidth/4)*1), 35 )

			surface.SetDrawColor( 255, 80, 80, 255 )
			surface.DrawRect( 10+((MainBarWidth/4)*3)-10+10+15, ScrH()-57, ((MainBarWidth/4)*1), 2 )

			draw.SimpleText( ply:Health(), "HUD_Bar_Font", 10+((MainBarWidth/4)*3)-10+10+15+(((MainBarWidth/4)*1)/2), ScrH()-90+(33/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			//Draws Background of Armor bar
			surface.SetDrawColor( 35, 38, 45, 255 )
			surface.DrawRect( 10, ScrH()-45, ((MainBarWidth/4)*3), 35 )

			//Draws Armor bar

			Armor = Lerp(2 * FrameTime() , Armor , LocalPlayer():Armor())
			surface.SetDrawColor( 90, 114, 236, 255 )
			surface.DrawRect( 10+5, ScrH()-40, math.Clamp( (Armor/255)*((MainBarWidth/4)*3)-10, 0, ((MainBarWidth/4)*3)-10 ), 25 )

			surface.SetDrawColor( 35, 38, 45, 255 )
			surface.DrawRect( 10+((MainBarWidth/4)*3)-10+10+15, ScrH()-45, ((MainBarWidth/4)*1), 35 )

			surface.SetDrawColor( 90, 114, 236, 255 )
			surface.DrawRect( 10+((MainBarWidth/4)*3)-10+10+15, ScrH()-12, ((MainBarWidth/4)*1), 2 )

			draw.SimpleText( ply:Armor(), "HUD_Bar_Font", 10+((MainBarWidth/4)*3)-10+10+15+(((MainBarWidth/4)*1)/2), ScrH()-45+(33/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		end )
	end
end

