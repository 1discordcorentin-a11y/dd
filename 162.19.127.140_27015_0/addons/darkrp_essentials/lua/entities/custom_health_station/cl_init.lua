-- oink.industries
-- lua source: addons/darkrp_essentials/lua/entities/custom_health_station/cl_init.lua
include('shared.lua')

function ENT:Draw()

    self:DrawModel()
	self:SetColor( Color( 255, 80, 80, 255 ) )
	self:SetMaterial( "models/shiny" )

	if( self:GetPos():Distance( LocalPlayer():GetPos() ) > 500 ) then return end

	local Pos = self:GetPos()
	local Ang = self:GetAngles()

	//TOP PANEL
	Ang:RotateAroundAxis(Ang:Up(), 90)

	cam.Start3D2D(Pos + Ang:Up() * 8, Ang, 0.06)
    //Station name
        surface.SetFont( "StationEnt_Main_Font" )
        local StationNameX, StationNameY = surface.GetTextSize( "Health Station" )
        StationNameX = StationNameX+20
        StationNameY = StationNameY+5

        surface.SetDrawColor( 35, 38, 45, 255 )
        surface.DrawRect( -(StationNameX/2), -170, StationNameX, StationNameY )

        draw.SimpleText( "Health Station", "StationEnt_Main_Font", 0, -170+(StationNameY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

        draw.GradientBox( -(StationNameX/2)-1, -170+StationNameY, StationNameX+1, 10, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )


        //Health bit in center
		surface.SetFont( "StationEnt_Main_Font_sm" )
        local HealthX, HealthY = surface.GetTextSize( "Charge: " ..  self:GetNWInt("Health_amount") )
		HealthX = HealthX+20
		HealthY = HealthY+10
		local HealthDif = 40
		local HealthEx = 35
		local bartab = {
			{ x = -(HealthX/2)-HealthEx, y = -170+StationNameY+10 },
			{ x = (HealthX/2)+HealthEx, y = -170+StationNameY+10 },
			{ x = (HealthX/2)-HealthDif+HealthEx, y = -170+StationNameY+10+HealthY },
			{ x = -(HealthX/2)+HealthDif-HealthEx, y = -170+StationNameY+10+HealthY }
		}

        surface.SetDrawColor( 36, 38, 45, 255 )
		draw.NoTexture()
		surface.DrawPoly( bartab )

		draw.SimpleText( "Charge: " ..  self:GetNWInt("Health_amount"), "StationEnt_Main_Font_sm", 0, -170+StationNameY+10+HealthY/2, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

        //Owner name
        surface.SetFont( "StationEnt_Main_Font" )
		local HealthOwnX, HealthOwnY = surface.GetTextSize( tostring( self:Getowning_ent():Nick() ) )
		HealthOwnX = HealthOwnX+20
		HealthOwnY = HealthOwnY+5

        surface.SetDrawColor( 35, 38, 45, 255 )
        surface.DrawRect( -(HealthOwnX/2), -10, HealthOwnX, HealthOwnY )

        draw.SimpleText( tostring( self:Getowning_ent():Nick() ), "StationEnt_Main_Font", 0, -10+(HealthOwnY/2), Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

        draw.GradientBox( -(HealthOwnX/2)-1, -10+HealthOwnY, HealthOwnX+1, 10, 0, CUSTOM_ADDONS.CONFIG.LeftGradient, CUSTOM_ADDONS.CONFIG.RightGradient )
	cam.End3D2D()

	//FRONT PANEL
	Ang:RotateAroundAxis(Ang:Forward(), 90)

	cam.Start3D2D(Pos + Ang:Up() * 10.7, Ang, 0.11)
		//Station name
		surface.SetDrawColor( 35, 38, 45, 255 )
		surface.DrawRect( -95, -65, 190, 47 )

		surface.SetDrawColor( 57, 60, 69, 255 )
		surface.DrawRect( -95, -65, (self:GetNWInt("Health_amount")/CUSTOM_ADDONS.CONFIG.ENTS.HealthStation.Charge)*190, 47 )

	cam.End3D2D()
end

