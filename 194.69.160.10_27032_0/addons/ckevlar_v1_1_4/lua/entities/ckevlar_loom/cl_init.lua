-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/entities/ckevlar_loom/cl_init.lua
include("shared.lua")
surface.CreateFont("Title",{font = "Arial",extended = false,size = 35, weight = 300})
surface.CreateFont("Time",{font = "Arial",extended = false,size = 55, weight = 100})


function ENT:Initialize()
	self.mclay = Material( "icons/x2cloth.png" )
	self.work_icon = Material( "icons/waiting.png" )
	self.PixVis = util.GetPixelVisibleHandle()
	self.EnableTime = true
	self.trans = 255
	self.IMGtrans = 0
	self.hide = true
	self.show = false
	self.rspeed = -40
	self.IMGanim = -50
	self.CountItems = 0
	self.CountTime = false
	self.TimeLeft = 0	
	self.delay = 0
end



function ENT:Draw()

	self:DrawModel()

	local alpha = 255
    local viewdist = 1000

    local max = viewdist
    local min = viewdist * 0.75

    local dist = LocalPlayer():EyePos():Distance(self:GetPos())

	local oang = self:GetAngles()
	
	local ang1 = self:GetAngles()
	local anglogo = self:GetAngles()
	local pos1 = self:GetPos()
	
	ang1:RotateAroundAxis(oang:Up(), 0)
	anglogo:RotateAroundAxis(oang:Up(), -130)
	--ang1:RotateAroundAxis(oang:Forward(), 0)
	
	pos0 = pos1 + oang:Forward() + oang:Up() + oang:Right()

	if dist < min and dist < max then
		if(Loom.Config.ShowCircle == true) then
			cam.Start3D2D(pos0,ang1,0.1)
				surface.SetMaterial(self.work_icon)
				surface.SetDrawColor( Color(Loom.Config.Red, Loom.Config.Green, Loom.Config.Blue,self.trans))
				surface.DrawTexturedRectRotated( 0, 0,500,500, CurTime() % 360 * self.rspeed)
			cam.End3D2D()
		end
			//print(self:GetClass())
			--      + Angle(180,270,-90)          



		cam.Start3D2D(pos0 + oang:Forward()* -10.5 + oang:Up()* 30 + oang:Right() * -8,anglogo + Angle(0,0,-270) ,0.1)

			surface.SetMaterial(self.mclay)
			surface.SetDrawColor( 155, 155, 155,self.IMGtrans)
			surface.DrawTexturedRect(self.IMGanim,0, 156, 156 )
			draw.SimpleText( self.CountItems .. "/" .. Loom.Config.CountOfClay,"Title",self.IMGanim+120,105,Color(190,190,190,self.IMGtrans),TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)	
			draw.SimpleText( self.TimeLeft .. "s","Time",self.IMGanim+30,50,Color(190,190,190,self.IMGtrans),TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
		cam.End3D2D()
	end		

end

net.Receive("DoCountLoom", function()
	eself = net.ReadEntity()
	eself.CountItems = net.ReadInt(4)
end)

net.Receive("DoWorkLoom", function()
	eself = net.ReadEntity()
	eself.EnableTime = false
	eself.trans = 255
	eself.rspeed = -120
	eself.work_icon = Material( "icons/work.png" )
	eself.TimeLeft = net.ReadInt(8)
	eself.CountTime = true
end)
	
net.Receive("DoTransLoom", function()
	eself = net.ReadEntity()
	eself.EnableTime = true 
	eself.rspeed = -40
	eself.work_icon = Material( "icons/waiting.png" ) 
	eself.CountItems = 0
	eself.CountTime = false
	eself.TimeLeft = net.ReadInt(4)
end)

function ENT:Think()

	if self.hide and self.EnableTime == true then
		if self.trans <= 0 then -- stop decreasing it at (or under) 0
		  self.show = true
		  self.hide = false
		  --print("revers " .. self.trans)
		end
		self.trans = self.trans - 1
	end



	if self.show and self.EnableTime == true then
		if self.trans >= 255 then -- stop increasing it at 255
			--print("topf")
			self.hide = true
			self.show = false
		end
		self.trans = self.trans + 1
	end



	if LocalPlayer():GetEyeTrace().Entity == self then
		if self.IMGtrans < 255 then
			self.IMGtrans = self.IMGtrans + 1
			if self.IMGanim < -10 then 
				self.IMGanim = self.IMGanim + 1
			end
		end	
	else
		if self.IMGtrans >= 0 then
			self.IMGtrans = self.IMGtrans - 1
			if self.IMGtrans == 0 then
				self.IMGanim = -50
			end	
		end	
	end
	

		if( self.CountTime  == true) then	
		
			if CurTime() < self.delay then return end
				self.TimeLeft = self.TimeLeft - 1
			if self.TimeLeft <= 0 then
				self.CountTime  = false
			end
			self.delay = CurTime() + 1
		end
end



