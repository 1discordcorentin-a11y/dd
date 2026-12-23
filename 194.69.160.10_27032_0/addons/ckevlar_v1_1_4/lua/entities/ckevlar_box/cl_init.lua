-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/entities/ckevlar_box/cl_init.lua
include("shared.lua")
surface.CreateFont("Armor",{font = "Arial",extended = false,size = 75, weight = 600})
surface.CreateFont("MenuAr",{font = "Arial",extended = false,size = 25, weight = 600})

function ENT:Initialize()
	self.mvest = Material( "icons/vest.png" )
	self.IMGanim = -50
	self.MaxCount = Box.Config.MaxCount
	self.ArIn = 0
	self.IMGtrans = 0
end

function ENT:Draw()
	self:DrawModel()
	local oang = self:GetAngles()
	local ang1 = self:GetAngles()
	local pos1 = self:GetPos()
    local viewdist = 1000
    local max = viewdist
    local min = viewdist * 0.75
    local dist = LocalPlayer():EyePos():Distance(self:GetPos())

	ang1:RotateAroundAxis(oang:Up(), 90)
	ang1:RotateAroundAxis(oang:Right(), -90)

	pos1 = pos1 + oang:Forward() * 18 + oang:Up() * 18 + oang:Right() * 20	

	if dist < min and dist < max then
		cam.Start3D2D( pos1,ang1,0.1)
			surface.SetMaterial(self.mvest)
			surface.SetDrawColor( 155, 155, 155,self.IMGtrans)
			surface.DrawTexturedRect(self.IMGanim -200 , -200, 200, 200 )
			draw.SimpleText(" = " .. self.ArIn .. " / " .. self.MaxCount,"Armor",self.IMGanim,-200,Color(190,190,190,self.IMGtrans),TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
		cam.End3D2D()
	end

end

function ENT:Think()
	if LocalPlayer():GetEyeTrace().Entity == self then
		if IsValid(!self.IMGtrans) then return end
		if self.IMGtrans < 255 then
			self.IMGtrans = self.IMGtrans + 1
			if self.IMGanim < -10 then 
				self.IMGanim = self.IMGanim + 1
			end
		end	
	else
		if IsValid(!self.IMGtrans) then return end
		if self.IMGtrans >= 0 then
			self.IMGtrans = self.IMGtrans - 1
			if self.IMGtrans == 0 then
				self.IMGanim = -50
			end	
		end	
	end
end

net.Receive("SendDermaS",function()
        selfie = net.ReadEntity()
		selfie.deni = 1
		

        selfie.frame = vgui.Create("DFrame")
        selfie.frame:SetSize(600,300)
        selfie.frame:SetTitle("")
        selfie.frame:Center()
        selfie.frame:SetVisible(true)
        selfie.frame:MakePopup()

        selfie.frame:ShowCloseButton(true)
        selfie.frame:SetScreenLock(true)
        selfie.frame:SetPaintShadow(false)
        selfie.frame.Paint = function(self,w,h)
        	draw.RoundedBox(0,0,0,w,h,Color(40,40,40,250))
        end
        selfie.frame:SetDeleteOnClose(true)

        selfie.frtitle = vgui.Create( "DLabel",selfie.frame )
        selfie.frtitle:SetPos( 7, 2 )
        selfie.frtitle:SetText("Box")
        selfie.frtitle:SetFont("MenuAr")
       	selfie.frtitle:SizeToContents(12)

        local x,y = selfie.frame:GetSize()	

        selfie.mainpanel = vgui.Create("DPanel",selfie.frame)
        selfie.mainpanel:SetPos(0,35)
        selfie.mainpanel:SetSize(x,y)
        selfie.mainpanel.Paint = function(self,w,h)
        	draw.RoundedBox(0,0,0,w,h,Color(25,25,25,150))
        end	

        local TakeArmor = vgui.Create( "DButton", selfie.frame ) // Create the button and parent it to the frame
		TakeArmor:SetText( "Take Armor" )	
		TakeArmor:SetColor( Color( 190, 190, 190 ) )		// Set the text on the button
		TakeArmor:SetPos( 180, 80 )					// Set the position on the frame
		TakeArmor:SetSize( 250, 70 )
		TakeArmor:SetFont("MenuAr")					// Set the size
		TakeArmor.Paint = function( self, w, h )
			draw.RoundedBox( 0, 0, 0, w, h, Color( 41, 128, 185, 250 ) ) -- Draw a blue button
		end
		TakeArmor.DoClick = function()
			if(selfie.ArIn > 0 ) then
				net.Start("SpawnArm")
				net.SendToServer()
				surface.PlaySound( "items/gift_pickup.wav" )
			else
				selfie.frame:Hide()
			end			
		end

        local SellArmor = vgui.Create( "DButton", selfie.frame ) // Create the button and parent it to the frame
		SellArmor:SetText( "Quick Sell" )					// Set the text on the button
		SellArmor:SetPos( 180, 200 )					// Set the position on the frame
		SellArmor:SetSize( 250, 70 )					// Set the size
		SellArmor:SetFont("MenuAr")		
		SellArmor.DoClick = function()				// A custom function run when clicked ( note the . instead of : )
			net.Start("SoldArm")
				selfie.frame:Hide()
				surface.PlaySound( "ambient/office/coinslot1.wav" )
			net.SendToServer()	
		end
--de_deploy.wav
end )

net.Receive("GiveArmFirst", function()
	eself = net.ReadEntity()
	eself.ArIn = net.ReadInt(4)
end)

net.Receive("GiveArmSecond", function()
	eself = net.ReadEntity()
	eself.ArIn = net.ReadInt(4)
end)

net.Receive("GiveArmNill", function()
	eself = net.ReadEntity()
	eself.ArIn = net.ReadInt(4)
end)
