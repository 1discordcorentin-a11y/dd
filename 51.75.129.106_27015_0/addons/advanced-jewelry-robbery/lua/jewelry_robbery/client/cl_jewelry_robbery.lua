-- oink.industries
-- lua source: addons/advanced-jewelry-robbery/lua/jewelry_robbery/client/cl_jewelry_robbery.lua
surface.CreateFont( "AdvancedRobbery.Font20", {
	font = "GeosansLight",
	extended = true,
	size = 20,
	weight = 750,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )


local lang = Jewelry_Robbery.Config.Language
local sentences = Jewelry_Robbery.Config.Lang

net.Receive("NetworkRobbery.Jewelry", function()
	Jewelry_Robbery.RobberyHasStarted = net.ReadBool()
	if Jewelry_Robbery.RobberyHasStarted then
		Jewelry_Robbery.TimeStart = net.ReadInt(32)
	else
		Jewelry_Robbery.TimeEnd = net.ReadInt(32)
	end
	if not IsValid(LocalPlayer()) or not LocalPlayer():IsPlayer() then
		return
	end
	if Jewelry_Robbery.RobberyHasStarted and AdvancedRobbery_IsPolice( LocalPlayer() ) then
		surface.PlaySound("ambient/alarms/manhack_alert_pass1.wav")
		JEWNOTIF(sentences[4][lang])
	end
end)

net.Receive("NetworkInfos.Jewelry", function()
	LocalPlayer().ListJewelry = net.ReadTable() or {}
end)

net.Receive("NetworkIconAlarm.Jewelry", function()
	Jewelry_Robbery.ListAlarm = net.ReadTable() or {}
end)

local jewelrylogo1 = Material( "materials/advancedrobbery/alarm.png" )
local jewelrylogo2 = Material( "materials/advancedrobbery/steal.png" )

local lastPress = 0
local isPressed = false
local lastEnt = NULL

Jewelry_Robbery.ListAlarm = Jewelry_Robbery.ListAlarm or {}
local JewelryRobberySavedEnts = {
    ["jewelryrobbery_alarm_base"] = true,
    ["jewelryrobbery_glass_base"] = true,
}

function Jewelry_Robbery.IsRobStarted()
	return Jewelry_Robbery.RobberyHasStarted
end

hook.Add("HUDPaint", "HUDPaint.Jewelry", function()
	
	if not AdvancedRobbery_IsPolice( LocalPlayer() ) then
		return
	end
	
	for	k, v in pairs( Jewelry_Robbery.ListAlarm ) do
		
		if not Jewelry_Robbery.DrawHUD["police_icon_alarm"] and v.type == "alarm" then continue end
		if not Jewelry_Robbery.DrawHUD["police_icon_glass"] and v.type == "glass" then continue end
		
		local pos = v.pos + Vector(0,0,20)
		local logo
		
		local dist = math.Round(pos:Distance(LocalPlayer():GetPos())/30)
		
		if dist < 5 then continue end
		
		if v.type == "alarm" then
			logo = jewelrylogo1
		elseif v.type == "glass" then
			logo = jewelrylogo2
		end
		
		local tscreen = pos:ToScreen()
		
		local alpha = math.Clamp(1-( 15-(dist-5))/15,0,1)
	
		surface.SetDrawColor( 255, 255, 255, 255 * alpha )
		surface.SetMaterial( logo )
		surface.DrawTexturedRect( tscreen.x-32/2, tscreen.y-32/2 - 15, 32, 32 )

		draw.SimpleText( dist.." m" , "AdvancedRobbery.Font20", tscreen.x-32/2, tscreen.y-32/2 + 15, Color(255,255,255,255* alpha),0)
		
	end

end)


Jewelry_Robbery.TouchePolice = KEY_E
local lastPress = 0
local isPressed = false
local lastEnt = NULL
local AllowedEntities = {
    -- ["jewelryrobbery_alarm"] = true,
    ["jewelryrobbery_glass_base"] = true,
}

hook.Add("Think", "Think.JewelryPolice", function()
	if IsValid(vgui.GetKeyboardFocus()) or gui.IsGameUIVisible() then isPressed = false return end
	if not Jewelry_Robbery.RobberyHasStarted or not AdvancedRobbery_IsPolice( LocalPlayer() ) then
		return
	end
	
	local ent = LocalPlayer():GetEyeTrace().Entity 
	
	if input.IsKeyDown( Jewelry_Robbery.TouchePolice ) and not isPressed then
		if (AllowedEntities[ent:GetClass()] or ent.Base and AllowedEntities[ent.Base]) and ent:GetPos():DistToSqr(LocalPlayer():GetPos()) < 150^2 then
			lastPress = CurTime()
			isPressed = true
			lastEnt = ent
		
		end		
	end
	if lastEnt != ent or !input.IsKeyDown( Jewelry_Robbery.TouchePolice )  or not IsValid(ent) or ent:GetPos():Distance(LocalPlayer():GetPos())>150 or not (AllowedEntities[ent:GetClass()] or ent.Base and AllowedEntities[ent.Base]) then
		isPressed = false
	end
end)

hook.Add( "PostDrawOpaqueRenderables", "PostDrawOpaqueRenderables.Jewelry", function()
	
	if AdvancedRobbery_IsPolice( LocalPlayer() ) then
		
		if not Jewelry_Robbery.RobberyHasStarted then return end
		if not Jewelry_Robbery.DrawHUD["3D2D_glass_police"] then return end
		
		for k, v in pairs( Jewelry_Robbery.ListGlass or {} ) do
		
			
			if not IsValid( v ) then  continue end
			
			local dist = LocalPlayer():GetPos():Distance(v:GetPos())
						
			if dist > 750 then continue end
			
			local angle = v:LocalToWorldAngles(v.displayAngles or Angle(0, 90, 90))
			local position = v:LocalToWorld(v.displayPos or Vector(18, 0, 17.5)) //GetPos() + angle:Up()*17.5 + angle:Forward()*18
			/*angle:RotateAroundAxis(angle:Forward(), 0);
			angle:RotateAroundAxis(angle:Right(),-90);
			angle:RotateAroundAxis(angle:Up(), 90);*/

			cam.Start3D2D(position,angle, 0.1)
				
				local alpha = (300-dist+150)/300
				-- draw.RoundedBox(10,-280/2,0,280,110,Color(200,200,200,20*alpha))
				
				draw.SimpleText(sentences[3][lang], "AdvancedRobbery.Font30b", 0,0,Color(255,255,255,255*alpha),1,0)
				
				local policemin = AdvancedRobbery.Config.NumberPoliceMin or 0
				
				draw.SimpleText( "Maintenir "..(Jewelry_Robbery.NomPolice or "E").." pendant 10 s", "AdvancedRobbery.Font30", 0,30,Color(255,255,255,255*alpha),1,0)

				draw.RoundedBox(10,-280/2+130/2,70,150,20,Color(34,48,77,230*alpha))
				
				local sizebox = 0
				
				if lastEnt == v and isPressed then
					sizebox = math.Clamp((CurTime()-lastPress)/10,0,1)
				end
				
				if sizebox >= 1 then
					net.Start("PoliceStop.Jewelry")
						net.WriteEntity(lastEnt)
					net.SendToServer()
				end
				
				draw.RoundedBox(10,-280/2+130/2,70,150*sizebox,20,Color(198,163,94,255*alpha))
				
			cam.End3D2D()
		end
	else
		if AdvancedRobbery.Config.IsRobberyLimitedToRobbers and not AdvancedRobbery_IsRobber( LocalPlayer() ) then return end

		if not Jewelry_Robbery.DrawHUD["3D2D_glass_robber"] then return end

		for k, v in pairs( Jewelry_Robbery.ListGlass or {} ) do
		
			if not IsValid( v ) then continue end
					
			if v:Health() <= 0 then continue end
		
			local dist = LocalPlayer():GetPos():Distance(v:GetPos())
					
			if dist > 750 then continue end
			
			local angle = v:LocalToWorldAngles(v.displayAngles or Angle(0, 90, 90))
			local position = v:LocalToWorld(v.displayPos or Vector(18, 0, 17.5))
			
			/*angle:RotateAroundAxis(angle:Forward(), 0);
			angle:RotateAroundAxis(angle:Right(),-90);
			angle:RotateAroundAxis(angle:Up(), 90);*/

			cam.Start3D2D(position,angle, 0.1)
				
				local alpha = (300-dist+150)/300
				-- draw.RoundedBox(10,-280/2,0,280,110,Color(200,200,200,20*alpha))
				
				draw.SimpleText(sentences[3][lang], "AdvancedRobbery.Font30b", 0,0,Color(255,255,255,255*alpha),1,0)
				
				if Jewelry_Robbery.RobberyHasStarted then
					draw.SimpleText( AdvancedRobbery.Language[ AdvancedRobbery.Lang ][ 24 ], "AdvancedRobbery.Font30", 0,30,Color(255,255,255,255*alpha),1,0)
					draw.SimpleText( sentences[5][lang], "AdvancedRobbery.Font30", 0,60,Color(255,255,255,255*alpha),1,0)
				
				else
					local police = AdvancedRobbery_CountPolice() or -1
					
					local policemin = AdvancedRobbery.Config.NumberPoliceMin or 0
					
					draw.SimpleText( AdvancedRobbery.Language[ AdvancedRobbery.Lang ][ 25 ].." : "..police.."/"..policemin, "AdvancedRobbery.Font30", 0,30,Color(255,255,255,255*alpha),1,0)
					
					local timing = 0
					timing = AdvancedRobbery.Config.TimeBetween2Robbery - ( CurTime() - ( Jewelry_Robbery.TimeEnd or ( ( Jewelry_Robbery.TimeStart ) and ( Jewelry_Robbery.TimeStart + AdvancedRobbery.Config.TimeToResetEverything ) ) or -AdvancedRobbery.Config.TimeBetween2Robbery ) )
					timing = math.Clamp( math.Round( timing ), 0, AdvancedRobbery.Config.TimeBetween2Robbery )
					draw.SimpleText( AdvancedRobbery.Language[ AdvancedRobbery.Lang ][ 26 ].." : "..timing.." "..AdvancedRobbery.Language[ AdvancedRobbery.Lang ][ 27 ], "AdvancedRobbery.Font30", 0,60,Color(255,255,255,255*alpha),1,0)
				
				end
				
			cam.End3D2D()
		end
	end
end)
