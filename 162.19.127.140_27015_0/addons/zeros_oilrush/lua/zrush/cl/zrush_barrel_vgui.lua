-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/cl/zrush_barrel_vgui.lua
if !CLIENT then return end

util.PrecacheSound("zrush/zrush_ui_hover.wav")
util.PrecacheSound("zrush/zrush_command.wav")

local wMod = ScrW() / 1920
local hMod = ScrH() / 1080

local zrush_BarrelMenu = {}
local zrush_BarrelMain = {}

local ButtonIcon = Material("materials/zerochain/zrush/ui/zrush_button.png", "smooth")
local squareIcon = Material("materials/zerochain/zrush/ui/zrush_square.png", "smooth")
local circleeIcon = Material("materials/zerochain/zrush/ui/zrush_circle.png", "smooth")
local Button02Icon = Material("materials/zerochain/zrush/ui/zrush_button02.png", "smooth")


/////////// General

local function zrush_OpenUI()
	if IsValid(zrush_BarrelMenu_panel) then
		zrush_BarrelMenu_panel:SetVisible(true)

		local barrel = Entity(LocalPlayer().zrush_BarrelIndex)
		local fuelData = zrush.Fuel[barrel:GetFuelTypeID()]

		if(IsValid(zrush_BarrelMain.SplitButton) && IsValid(zrush_BarrelMain.FuelAmount) && IsValid(zrush_BarrelMain.Title)) then

			if(zrush.config.VCMod)then
				local vcmodfuel = "nil"
				if(fuelData.vcmodfuel == 0)then
					vcmodfuel = "Petrol"
				else
					vcmodfuel = "Diesel"
				end


				local str = zrush.language.VGUI.Barrel["SpawnVCModFuelCan"]
			    str = string.Replace( str, "$fueltype", vcmodfuel)
				zrush_BarrelMain.SplitButton:SetText(str)
			end

			zrush_BarrelMain.FuelAmount:SetText(zrush.language.VGUI.Barrel["FuelAmount"]..math.Round(barrel:GetFuel()))
			zrush_BarrelMain.Title:SetText(fuelData.name)
			zrush_BarrelMain.Title:SetColor(fuelData.color)
			//local col = fuelData.color
			//zrush_BarrelMain.ImageBG:SetColor(Color(col.r*0.5,col.g*0.5,col.b*0.5,col.a))
		end

	else
		zrush_BarrelMenu_panel = vgui.Create( "zrush_vgui_BarrelMenu" )
	end
end

local function zrush_CloseUI()
	if IsValid(zrush_BarrelMenu_panel) then
		if(zrush.config.Debug)then
			zrush_BarrelMenu_panel:Remove()
		else
			zrush_BarrelMenu_panel:SetVisible(false)
		end
	end

	net.Start("zrush_FuelSplitUIGotClosed_net")
	net.WriteFloat(LocalPlayer().zrush_BarrelIndex)
	net.SendToServer()
end
///////////



/////////// Init
local fuelIcon = Material("materials/zerochain/zrush/ui/ui_barrel_icon.png")
function zrush_BarrelMenu:Init()
	self:SetSize( 300*wMod, 400*hMod )
	self:Center()
	self:MakePopup()

	local barrel = Entity(LocalPlayer().zrush_BarrelIndex)
	local fuelData = zrush.Fuel[barrel:GetFuelTypeID()]

	zrush_BarrelMain.ImageBG = vgui.Create( "DImage", self )
	zrush_BarrelMain.ImageBG:SetPos( -50*wMod, -2*hMod )
	zrush_BarrelMain.ImageBG:SetSize( 400*wMod, 400*hMod )
	zrush_BarrelMain.ImageBG:SetAutoDelete(true)
	zrush_BarrelMain.ImageBG.Paint = function( self, w, h )

		//local col = fuelData.color
		//surface.SetDrawColor( Color(col.r*0.7,col.g*0.7,col.b*0.7,col.a) )
		surface.SetDrawColor(100,100,100,255)
		surface.SetMaterial( fuelIcon )
		surface.DrawTexturedRect( 0, 0, w, h  )
	end

	/*
	zrush_BarrelMain.Title = vgui.Create( "DLabel", self )
	zrush_BarrelMain.Title:SetPos( 30*wMod, 25*hMod )
	zrush_BarrelMain.Title:SetSize( 600*wMod, 125*hMod )
	zrush_BarrelMain.Title:SetFont( "zrush_vgui_font01" )
	zrush_BarrelMain.Title:SetText(zrush.language.VGUI.Barrel["BarrelMenu"])
	zrush_BarrelMain.Title:SetColor(Color(255,255,255,255))
	*/

	zrush_BarrelMain.Title = vgui.Create( "DLabel", self )
	zrush_BarrelMain.Title:SetPos( 45*wMod, 25*hMod )
	zrush_BarrelMain.Title:SetSize( 200*wMod, 125*hMod )
	zrush_BarrelMain.Title:SetFont( "zrush_vgui_font03" )
	zrush_BarrelMain.Title:SetText(fuelData.name)
	zrush_BarrelMain.Title:SetColor(fuelData.color)
	zrush_BarrelMain.Title:SetWrap(true)

	zrush_BarrelMain.close = vgui.Create( "DButton", self )
	zrush_BarrelMain.close:SetText("")
	zrush_BarrelMain.close:SetPos( 236*wMod, 0*hMod  )
	zrush_BarrelMain.close:SetSize( 50*wMod, 50*hMod )
	zrush_BarrelMain.close.DoClick = function()
		zrush_CloseUI()
	end
	zrush_BarrelMain.close.Paint = function( self, w, h )
		if zrush_BarrelMain.close:IsHovered() then
			surface.SetDrawColor( 255, 160, 160, 255 )
		else
			surface.SetDrawColor( 255, 125, 125, 255 )
		end
		surface.SetMaterial( Button02Icon )
		surface.DrawTexturedRect( 0, 0, w, h )

		surface.SetFont( "zrush_vgui_font03" )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( 17*wMod, 11*hMod )
		surface.DrawText( "X" )
	end

	if(zrush.config.VCMod)then
		local vcmodfuel = "nil"
		if(fuelData.vcmodfuel == 0)then
			vcmodfuel = "Petrol"
		else
			vcmodfuel = "Diesel"
		end

		zrush_BarrelMain.SplitButton = vgui.Create( "DButton", self )

		local str = zrush.language.VGUI.Barrel["SpawnVCModFuelCan"]
	    str = string.Replace( str, "$fueltype", vcmodfuel)
		zrush_BarrelMain.SplitButton:SetText(str)
		zrush_BarrelMain.SplitButton:SetFont("zrush_vgui_font09")
		zrush_BarrelMain.SplitButton:SetTextColor(Color(255, 255, 255, 255) )
		zrush_BarrelMain.SplitButton:SetContentAlignment(5)
		zrush_BarrelMain.SplitButton:SetPos( 50*wMod, 280*hMod  )
		zrush_BarrelMain.SplitButton:SetSize( 200*wMod, 50*hMod )
		zrush_BarrelMain.SplitButton.DoClick = function()
			net.Start("zrush_BarrelSplitFuel_net")
			net.WriteFloat(LocalPlayer().zrush_BarrelIndex)
			net.SendToServer()
			zrush_CloseUI()
		end
		zrush_BarrelMain.SplitButton.Paint = function( self, w, h )
			if !zrush_BarrelMain.SplitButton:IsHovered() then
				surface.SetDrawColor( 11, 179, 215, 255 )
			else
				surface.SetDrawColor( 13, 212, 255, 255 )
			end
			surface.SetMaterial( ButtonIcon )
			surface.DrawTexturedRect( 0, 0, w, h  )

		end

		zrush_BarrelMain.Info = vgui.Create( "DLabel", self )
		zrush_BarrelMain.Info:SetPos( 50*wMod, 325*hMod )
		zrush_BarrelMain.Info:SetSize( 225*wMod, 70*hMod )
		zrush_BarrelMain.Info:SetFont( "zrush_vgui_font04" )
		zrush_BarrelMain.Info:SetText(zrush.language.VGUI.Barrel["BarrelMenuInfo"])
		zrush_BarrelMain.Info:SetColor(Color(255,255,255,255))
		zrush_BarrelMain.Info:SetContentAlignment( 5 )
		zrush_BarrelMain.Info:SetWrap(true)
	end

	/*
	zrush_BarrelMain.FuelName = vgui.Create( "DLabel", self )
	zrush_BarrelMain.FuelName:SetPos( 50*wMod, 102*hMod )
	zrush_BarrelMain.FuelName:SetSize( 600*wMod, 125*hMod )
	zrush_BarrelMain.FuelName:SetFont( "zrush_vgui_font02" )
	zrush_BarrelMain.FuelName:SetText(fuelData.name)
	zrush_BarrelMain.FuelName:SetColor(fuelData.color)
	*/

	zrush_BarrelMain.FuelAmount = vgui.Create( "DLabel", self )
	zrush_BarrelMain.FuelAmount:SetPos( 50*wMod, 115*hMod )
	zrush_BarrelMain.FuelAmount:SetSize( 600*wMod, 125*hMod )
	zrush_BarrelMain.FuelAmount:SetFont( "zrush_vgui_font02" )
	zrush_BarrelMain.FuelAmount:SetText(zrush.language.VGUI.Barrel["FuelAmount"]..math.Round(barrel:GetFuel()))
	zrush_BarrelMain.FuelAmount:SetColor(Color(255,255,255,255))

	zrush_BarrelMain.AbsorbButton = vgui.Create( "DButton", self )
	zrush_BarrelMain.AbsorbButton:SetText(zrush.language.VGUI.Barrel["Collect"])
	zrush_BarrelMain.AbsorbButton:SetFont("zrush_vgui_font09")
	zrush_BarrelMain.AbsorbButton:SetTextColor(Color(255, 255, 255, 255) )
	//zrush_BarrelMain.AbsorbButton:SetWrap(true)
	zrush_BarrelMain.AbsorbButton:SetContentAlignment(5)
	zrush_BarrelMain.AbsorbButton:SetPos( 50*wMod, 205*hMod  )
	zrush_BarrelMain.AbsorbButton:SetSize( 200*wMod, 50*hMod )
	zrush_BarrelMain.AbsorbButton.DoClick = function()
		net.Start("zrush_BarrelCollectFuel_net")
		net.WriteFloat(LocalPlayer().zrush_BarrelIndex)
		net.SendToServer()
		zrush_CloseUI()
	end
	zrush_BarrelMain.AbsorbButton.Paint = function( self, w, h )
		if !zrush_BarrelMain.AbsorbButton:IsHovered() then
			surface.SetDrawColor( 2, 189, 158, 255 )
		else
			surface.SetDrawColor( 3, 255, 213, 255 )
		end
		surface.SetMaterial( ButtonIcon )
		surface.DrawTexturedRect( 0, 0, w, h  )

		/*
		surface.SetFont( "zrush_vgui_font09" )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( 17*wMod, 15*hMod )
		surface.DrawText( zrush.language.VGUI.Barrel["Collect"] )
		*/
	end
end

function zrush_BarrelMenu:Paint( w, h )
	surface.SetDrawColor( 70, 70, 70,0 )
	surface.SetMaterial(squareIcon)
	surface.DrawTexturedRect( 0, 0, w, h )
end
///////////



vgui.Register( "zrush_vgui_BarrelMenu", zrush_BarrelMenu, "Panel" )

// This opens the machine ui for a user
net.Receive( "zrush_OpenFuelSplitUI_net", function( len )
	LocalPlayer().zrush_BarrelIndex = net.ReadFloat()
	zrush_OpenUI()
end)

// This close the ui
net.Receive("zrush_CloseFuelSplitUI_net",function(len,ply)
	local entIndex = net.ReadFloat()
	if(entIndex == LocalPlayer().zrush_BarrelIndex)then
		zrush_CloseUI()
	end
end)

