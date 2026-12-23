-- oink.industries
-- lua source: addons/darkrp_essentials/lua/entities/custom_depositbox/cl_init.lua
include('shared.lua')

local ClockMat = Material( "materials/cs_entities/clock.png" )

function ENT:Draw()

    self:DrawModel()

	if( self:GetPos():Distance( LocalPlayer():GetPos() ) > 500 ) then return end

	local Pos = self:GetPos()
	local Ang = self:GetAngles()

	Ang:RotateAroundAxis(Ang:Up(), 90)

	//FRONT PANEL
	Ang:RotateAroundAxis(Ang:Forward(), 90)

	cam.Start3D2D( Pos + Ang:Up() * 12, Ang, 0.06 )

      surface.SetFont( "DepositBox_Main_Font" )
      local NameTxtX, NameTxtY = surface.GetTextSize( "DEPOSIT BOXES" )
      local timeleft = math.Round((self:GetTimeLeftTillRobbery()-CurTime()), 2)
      local timeleftText = string.FormattedTime( timeleft, "%02i:%02i" )
      if( timeleft < 0 ) then
        timeleftText = "00:00"
      else
        timeleftText = string.FormattedTime( timeleft, "%02i:%02i" )
      end
      local TimeLeftTxtX, TimeLeftTxtY = surface.GetTextSize( timeleftText )

      local width = (35+NameTxtX+15+(150-10)-40+25+TimeLeftTxtX+35)
      surface.SetDrawColor( 35, 38, 45, 255 )
      surface.DrawRect( -(width/2), -185, width, 150 )

      draw.GradientBox( -(width/2), -185+150-10, width, 10, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

      draw.SimpleText( "DEPOSIT BOXES", "DepositBox_Main_Font", -(width/2)+35, -185+((150-10)/2), Color( 255, 255, 255, 255 ), 0, TEXT_ALIGN_CENTER )

      surface.SetMaterial( ClockMat )
  		surface.SetDrawColor( 255, 255, 255, 255 )
  		surface.DrawTexturedRect( -(width/2)+35+NameTxtX+15, -185+((150-10)/2)-(((150-10)-40)/2), (150-10)-40, (150-10)-40 )

      if( timeleft > 0 ) then
        draw.SimpleText( string.FormattedTime( timeleft, "%02i:%02i" ), "DepositBox_Main_Font", -(width/2)+35+NameTxtX+15+((150-10)-40)+25, -185+((150-10)/2), Color( 255, 255, 255, 255 ), 0, TEXT_ALIGN_CENTER )
      else
        draw.SimpleText( "00:00", "DepositBox_Main_Font", -(width/2)+35+NameTxtX+15+((150-10)-40)+25, -185+((150-10)/2), Color( 255, 255, 255, 255 ), 0, TEXT_ALIGN_CENTER )
      end

	cam.End3D2D()
end

function ENT:Think()

	hook.Add( "HUDPaint", "CS_BOXROBBERY_HOOKPAINT", function()
		if( self:IsValid() ) then
			if( self != nil or tostring( self ) != "[NULL Entity]" ) then
				if( LocalPlayer() == self:GetRobber() and self:GetRobberyState() == true ) then

					local text = "Breaking Into Deposit Box (" .. math.Clamp( math.Round(100-(((self:GetRobTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes.RobTime)*100)), 0, 100 ) .. "%)"

					surface.SetFont( "BankEnt_Main_Font_xsm" )
					local TextX, TextY = surface.GetTextSize( text )
					TextX = TextX+20
					TextY = TextY+10

					surface.SetDrawColor( 35, 38, 45, 255 )
					surface.DrawRect( (ScrW()/2)-(TextX/2), 100, TextX, TextY )

					surface.SetDrawColor( 57, 60, 69, 255 )
					surface.DrawRect( (ScrW()/2)-(TextX/2), 100, math.Clamp(((100-(((self:GetRobTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes.RobTime)*100))/100)*TextX,0,TextX), TextY )

					draw.GradientBox( (ScrW()/2)-(TextX/2)-1, 100+TextY, TextX+1, 4, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

					draw.SimpleText( text, "BankEnt_Main_Font_xsm", ScrW()/2, 100+(TextY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
		end
	end )

end

