-- oink.industries
-- lua source: addons/darkrp_essentials/lua/autorun/client/cl_levelinghud.lua
if( CLIENT ) then
	if( CUSTOM_ADDONS.CONFIG.Enable_Leveling == true ) then
		-- General Variables
		local x, y = ScrW(), ScrH()
		local ply = LocalPlayer()
		local EXPBarHeightback = 20
		local EXPBarHeight = 17
		local LevelInfoWidth = ScrW()/8.5
		local LevelInfoHeight = 20

		local EXP = 0

		hook.Add("HUDPaint", "Custom_LevelingHUD", function()
			if( !LocalPlayer():Alive() ) then return end

			local percent = i_experience/(CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.OrignalEXPRequired*(CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.EXPRequiredIncrease^(i_level) ))
			percent = math.Clamp( percent, 0, (CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.OrignalEXPRequired*(CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.EXPRequiredIncrease^(i_level) )) )

			EXP = Lerp( 2 * FrameTime() , EXP , percent )

			--Background Bar
			surface.SetDrawColor( 35, 38, 45, 255 )
			surface.DrawRect( 0, 0, x, EXPBarHeightback )

			--EXP percent bar
			surface.SetDrawColor( 113, 190, 50, 255 )
			surface.DrawRect( 0, 0, (EXP)*x, EXPBarHeight )

			local expTxt = "EXP: " .. i_experience .. "/" .. math.Round(CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.OrignalEXPRequired*(CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.EXPRequiredIncrease^(i_level) ))
			draw.SimpleText( expTxt, "LevelingHUD_TargetID", ScrW()/2, EXPBarHeight/2+1, Color( 255, 255, 255, 255 ),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			// Level INFO
			draw.GradientBox( ScrW()/2-(LevelInfoWidth/2), EXPBarHeightback, LevelInfoWidth, 3, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )
			local bartab = {
				{ x = ScrW()/2-(LevelInfoWidth/2), y = EXPBarHeightback+3 },
				{ x = ScrW()/2-(LevelInfoWidth/2)+LevelInfoWidth, y = EXPBarHeightback+3 },
				{ x = ScrW()/2-(LevelInfoWidth/2)+LevelInfoWidth-LevelInfoHeight, y = EXPBarHeightback+3+LevelInfoHeight },
				{ x = ScrW()/2-(LevelInfoWidth/2)+LevelInfoHeight, y = EXPBarHeightback+3+LevelInfoHeight }
			}

			surface.SetDrawColor( 36, 38, 45, 255 )
			draw.NoTexture()
			surface.DrawPoly( bartab )

			draw.SimpleText( "LEVEL: " .. i_level, "LevelingHUD_TargetID", ScrW()/2, EXPBarHeightback+3+(LevelInfoHeight/2), Color( 255, 255, 255, 255 ),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		end )

		local P_BarWidth = ScrW()/10
		local P_BarHeight = 45

		hook.Add("HUDPaint", "Custom_PoliceLevelingHUD", function()

			for k, v in pairs( POLICE_LEVELING.CONFIG.AllowedTeams ) do
				if( LocalPlayer():Team() == v ) then
					--local HUDText = (i_policexp .. "%    LVl: " .. i_policelvl )

					draw.GradientBox( ScrW()-P_BarWidth, EXPBarHeightback, P_BarWidth, 3, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

					local bartab = {
						{ x = ScrW()-P_BarWidth, y = EXPBarHeightback+3 },
						{ x = ScrW(), y = EXPBarHeightback+3 },
						{ x = ScrW(), y = EXPBarHeightback+3+P_BarHeight },
						{ x = ScrW()-P_BarWidth+P_BarHeight, y = EXPBarHeightback+3+P_BarHeight }
					}

					surface.SetDrawColor( 36, 38, 45, 255 )
					draw.NoTexture()
					surface.DrawPoly( bartab )

					draw.SimpleText( "POLICE", "P_LevelingHUD_TargetID", ScrW()-((P_BarWidth-P_BarHeight)/2)-5, EXPBarHeightback+3+12, Color( 255, 255, 255, 255 ),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
					draw.SimpleText( i_policexp .. "% LVl: " .. i_policelvl, "P_LevelingHUD_TargetID_Small", ScrW()-((P_BarWidth-P_BarHeight)/2)-5, EXPBarHeightback+3+12+20, Color( 255, 255, 255, 255 ),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

				end
			end

		end )
	end
end

