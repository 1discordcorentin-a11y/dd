-- oink.industries
-- lua source: addons/darkrp_essentials/lua/autorun/client/cl_leveling_notifications.lua
if( CUSTOM_ADDONS.CONFIG.Enable_Leveling == true ) then
	local TextColor = Color( 255,255,255,150 )
	local BackColor = Color( 0, 0, 0, 100 )

	local Notifications = {}

	local AlphaFade = 100
	local function DrawNotification( x, y, w, h, text, col, reason )

		local width = ScrW()/8.5-40

		AlphaFade = math.min( AlphaFade + 3, 255 )

		surface.SetDrawColor( 36, 38, 45, AlphaFade )
		surface.DrawRect((x/2)-(width/2), y, width, h)


		draw.SimpleText( string.upper(text), "LevelingHUD_TargetID_not", (x/2), y+(h/2), Color( 255, 255, 255, AlphaFade ),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		draw.GradientBox( (x/2)-(width/2)-1, y+h, width, 3, 0, Color( 253, 86, 86, AlphaFade ), Color( 252, 139, 86, AlphaFade ) )

		surface.SetFont( "LevelingHUD_TargetIDSmall" )
		local reasonX, reasonY = surface.GetTextSize( reason )
		reasonX = reasonX+20
		reasonY = reasonY+7

		local bartab = {
			{ x = (x/2)-(width/2), y = y+h+3 },
			{ x = (x/2)-(width/2)+width, y = y+h+3 },
			{ x = (x/2)-(width/2)+width-15, y = y+h+3+reasonY },
			{ x = (x/2)-(width/2)+15, y = y+h+3+reasonY }
		}

		surface.SetDrawColor( 36, 38, 45, AlphaFade )
		draw.NoTexture()
		surface.DrawPoly( bartab )

		draw.SimpleText( string.upper(reason), "LevelingHUD_TargetIDSmall", (x/2), y+h+3+(reasonY/2), Color( 255, 255, 255, AlphaFade ),TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	end

	local function LevelingNotifyRepeat( x, y, w, h, txt, inputtime, reason )
		if( !Notifications[1] ) then
			table.insert( Notifications, 1, {
				x = x,
				y = y,
				w = w,
				h = h,

				text = txt,
				time = CurTime() + inputtime,
				col = Color( 255,255,255,240 ),
				reasontxt = reason
			} )
		else
			timer.Simple( inputtime, function()
				LevelingNotifyRepeat( x, y, w, h, txt, inputtime, reason )
			end )
		end
	end

	local function LevelingAddNotify( txt, time, reason )

		local w = 0
		surface.SetFont( "LevelingHUD_TargetIDSmall" )
		local reasonX = (surface.GetTextSize( reason ) + 10 )
		surface.SetFont( "LevelingHUD_TargetID" )
		local txtX = (surface.GetTextSize( txt ) + 5 + 25)

		if( txtX > reasonX ) then
			w = txtX
		else
			w = reasonX
		end

		local h = 25
		local x = ScrW()
		local y = 43

		LevelingNotifyRepeat( x, y, w, h, txt, time, reason )
	end

	hook.Add( "HUDPaint", "CS_Levelingsystem_hook", function()
		for k, v in ipairs( Notifications ) do
			DrawNotification( math.floor( v.x ), math.floor( v.y ), v.w, v.h, v.text, v.col, v.reasontxt )

			--v.x = Lerp( FrameTime() * 5, v.x, v.time > CurTime() and ScrW() - v.w - 10 or ScrW() + 1 )
			v.y = Lerp( FrameTime() * 0, v.y, v.y+2 )
		end

		for k, v in ipairs( Notifications ) do
			if v.x >= ScrW() and v.time < CurTime() then
				AlphaFade = 100
				table.remove( Notifications, k )
			end
		end
	end )

	net.Receive( "AddLvlNotify", function( len, pl )
		local msg = net.ReadString()
		local time = net.ReadInt( 8 )
		local reason = net.ReadString()
		LevelingAddNotify( msg, time, reason )
	end )
end
