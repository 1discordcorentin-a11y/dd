-- oink.industries
-- lua source: addons/darkrp_essentials/lua/entities/custom_bank/cl_init.lua
include('shared.lua')

function ENT:Draw()

    self:DrawModel()

	if( self:GetPos():Distance( LocalPlayer():GetPos() ) > 500 ) then return end

	local Pos = self:GetPos()
	local Ang = self:GetAngles()

	Ang:RotateAroundAxis(Ang:Up(), 90)

	//FRONT PANEL
	Ang:RotateAroundAxis(Ang:Forward(), 90)

	cam.Start3D2D( Pos + Ang:Up() * 32, Ang, 0.06 )
		//Bank name
		surface.SetFont( "BankEnt_Main_Font" )
		local BankNameX, BankNameY = surface.GetTextSize( "Federal Bank Vault" )
		BankNameX = BankNameX+35
		BankNameY = BankNameY+15

		surface.SetDrawColor( 35, 38, 45, 255 )
		surface.DrawRect( -(BankNameX/2), -900, BankNameX, BankNameY )

		draw.SimpleText( "Federal Bank Vault", "BankEnt_Main_Font", 0, -900+(BankNameY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		draw.GradientBox( -(BankNameX/2)-1, -900+BankNameY, BankNameX+1, 10, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

		//Money in bank
		surface.SetFont( "BankEnt_Main_Font_sm" )
		local BankValueX, BankValueY = surface.GetTextSize( DarkRP.formatMoney( self:GetMoneyInVault() ) )
		BankValueX = BankValueX+15
		BankValueY = BankValueY+5
		local BankMonDif = 40
		local BankMonEx = 65
		local bartab = {
			{ x = -(BankValueX/2)-BankMonEx, y = -900+BankNameY+10 },
			{ x = (BankValueX/2)+BankMonEx, y = -900+BankNameY+10 },
			{ x = (BankValueX/2)-BankMonDif+BankMonEx, y = -900+BankNameY+10+BankValueY },
			{ x = -(BankValueX/2)+BankMonDif-BankMonEx, y = -900+BankNameY+10+BankValueY }
		}

		surface.SetDrawColor( 36, 38, 45, 255 )
		draw.NoTexture()
		surface.DrawPoly( bartab )

		draw.SimpleText( DarkRP.formatMoney( self:GetMoneyInVault() ), "BankEnt_Main_Font_sm", 0, -900+BankNameY+10+BankValueY/2, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		//Money Increase Percent Bar
		draw.GradientBox( -(BankValueX/2)+BankMonDif-BankMonEx-1, -900+BankNameY+10+BankValueY, 2*((BankValueX/2)-BankMonDif+BankMonEx)+1, 5, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

		surface.SetDrawColor( 36, 38, 45, 255 )
		surface.DrawRect( -(BankValueX/2)+BankMonDif-BankMonEx, -900+BankNameY+10+BankValueY+5, 2*((BankValueX/2)-BankMonDif+BankMonEx), 40 )

		--Percentbar
		if( self:GetMoneyInVault() < CUSTOM_ADDONS.CONFIG.ENTS.BankVault.MaxAmount and self:GetRobberyState() == false ) then
			surface.SetDrawColor( 57, 60, 69, 150 )
			surface.DrawRect( -(BankValueX/2)+BankMonDif-BankMonEx, -900+BankNameY+10+BankValueY+5, math.Clamp(((100-(((self:GetTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.BankVault.IncreaseTime)*100))/100)*2*((BankValueX/2)-BankMonDif+BankMonEx),0,2*((BankValueX/2)-BankMonDif+BankMonEx)), 40 )
			draw.SimpleText( "+Money", "BankEnt_Main_Font_xsm", 0, -900+BankNameY+10+BankValueY+5+(40/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		elseif( self:GetRobberyState() == false ) then
			surface.SetDrawColor( 57, 60, 69, 150 )
			surface.DrawRect( -(BankValueX/2)+BankMonDif-BankMonEx, -900+BankNameY+10+BankValueY+5, 2*((BankValueX/2)-BankMonDif+BankMonEx), 40 )
			draw.SimpleText( "FULL", "BankEnt_Main_Font_xsm", 0, -900+BankNameY+10+BankValueY+5+(40/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			surface.SetDrawColor( 57, 60, 69, 150 )
			surface.DrawRect( -(BankValueX/2)+BankMonDif-BankMonEx, -900+BankNameY+10+BankValueY+5, 2*((BankValueX/2)-BankMonDif+BankMonEx), 40 )
			draw.SimpleText( "ROBBERY", "BankEnt_Main_Font_xsm", 0, -900+BankNameY+10+BankValueY+5+(40/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		//Robbery State
		surface.SetFont( "BankEnt_Main_Font_sm" )
		local BankStateX, BankStateY = 0, 0
		if( self:GetRobberyState() == false ) then
			if( self:GetTimeLeftTillRobbery() > 0 ) then
				BankStateX, BankStateY = surface.GetTextSize( "SECURE (" .. math.Round((self:GetTimeLeftTillRobbery()-CurTime())/60, 2) .. " mins left)" )
			else
				BankStateX, BankStateY = surface.GetTextSize( "SECURE (Robbable)" )
			end
		else
			BankStateX, BankStateY = surface.GetTextSize( "Robbery In Progress (" .. math.Round(100-(((self:GetRobTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.BankVault.RobTime)*100)) .. "%)" )
		end
		BankStateX = BankStateX+35
		BankStateY = BankStateY+15

		surface.SetDrawColor( 35, 38, 45, 255 )
		surface.DrawRect( -(BankStateX/2), -335, BankStateX, BankStateY )

		draw.GradientBox( -(BankStateX/2)-1, -335+BankStateY, BankStateX+1, 10, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

		if( self:GetRobberyState() == false ) then
			if( self:GetTimeLeftTillRobbery() > 0 ) then
				surface.SetDrawColor( 57, 60, 69, 150 )
				surface.DrawRect( -(BankStateX/2), -335, math.Clamp(((self:GetTimeLeftTillRobbery()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.BankVault.TimeBetweenRobberies)*BankStateX,0,BankStateX), BankStateY )
				draw.SimpleText( "SECURE (" .. math.Round((self:GetTimeLeftTillRobbery()-CurTime())/60, 2) .. " mins left)", "BankEnt_Main_Font_sm", 0, -335+(BankStateY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			else
				draw.SimpleText( "SECURE (Robbable)", "BankEnt_Main_Font_sm", 0, -335+(BankStateY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
		else
			surface.SetDrawColor( 57, 60, 69, 150 )
			surface.DrawRect( -(BankStateX/2), -335, math.Clamp(((100-(((self:GetRobTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.BankVault.RobTime)*100))/100)*BankStateX,0,BankStateX), BankStateY )
			draw.SimpleText( "Robbery In Progress (" .. math.Round(100-(((self:GetRobTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.BankVault.RobTime)*100)) .. "%)", "BankEnt_Main_Font_sm", 0, -335+(BankStateY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

	cam.End3D2D()
end

function ENT:Think()

	hook.Add( "HUDPaint", "CS_BANKROBBERY_HOOKPAINT", function()
		if( self:IsValid() ) then
			if( self != nil or tostring( self ) != "[NULL Entity]" ) then
				if( LocalPlayer() == self:GetRobber() and self:GetRobberyState() == true ) then

					local text = "Breaking Into Vault (" .. math.Round(100-(((self:GetRobTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.BankVault.RobTime)*100)) .. "%)"

					surface.SetFont( "BankEnt_Main_Font_xsm" )
					local TextX, TextY = surface.GetTextSize( text )
					TextX = TextX+20
					TextY = TextY+10

					surface.SetDrawColor( 35, 38, 45, 255 )
					surface.DrawRect( (ScrW()/2)-(TextX/2), 100, TextX, TextY )

					surface.SetDrawColor( 57, 60, 69, 150 )
					surface.DrawRect( (ScrW()/2)-(TextX/2), 100, math.Clamp(((100-(((self:GetRobTimeLeft()-CurTime())/CUSTOM_ADDONS.CONFIG.ENTS.BankVault.RobTime)*100))/100)*TextX,0,TextX), TextY )

					draw.GradientBox( (ScrW()/2)-(TextX/2)-1, 100+TextY, TextX+1, 4, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )

					draw.SimpleText( text, "BankEnt_Main_Font_xsm", ScrW()/2, 100+(TextY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
		end
	end )

end

