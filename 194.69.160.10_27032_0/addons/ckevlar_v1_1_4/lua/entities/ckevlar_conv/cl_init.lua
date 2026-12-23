-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/entities/ckevlar_conv/cl_init.lua
include("shared.lua")
surface.CreateFont("Title",{font = "Arial",extended = false,size = 35, weight = 300})
surface.CreateFont("Time",{font = "Arial",extended = false,size = 55, weight = 100})


function ENT:Initialize()
	self.mkevlar = Material( "icons/x2kevlar.png" )
	self.mceramic = Material( "icons/x2ceramic.png" )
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
	self.x2CountItems = 0
	self.CountTime = false
	self.TimeLeft = 0	
	self.LampColor = Color(255,0,0,255)
	self.delay = 0
end

net.Receive("Dox2CountItems", function()
	eself = net.ReadEntity()
	eself.x2CountItems = net.ReadInt(4) -- ceramic
end)

net.Receive("DoCountItems", function()
	eself = net.ReadEntity()
	eself.CountItems = net.ReadInt(4) --kevlar
end)

net.Receive("DoWork1", function()
	eself = net.ReadEntity()
	eself.EnableTime = false
	eself.trans = 255
	eself.rspeed = -120
	eself.work_icon = Material( "icons/work.png" )
	eself.TimeLeft = net.ReadInt(8)
	eself.CountTime = true
	eself.LampColor = net.ReadColor()
end)

net.Receive("DoWork2", function()
	eself = net.ReadEntity()
	eself.EnableTime = false
	eself.trans = 255
	eself.rspeed = -120
	eself.work_icon = Material( "icons/work.png" )
	eself.TimeLeft = net.ReadInt(8)
	eself.CountTime = true
	eself.LampColor = net.ReadColor()
end)
	
net.Receive("DoTransConv", function()
	eself = net.ReadEntity()
	eself.EnableTime = true 
	eself.rspeed = -40
	eself.work_icon = Material( "icons/waiting.png" ) 
	eself.CountItems = 0
	eself.x2CountItems = 0
	eself.CountTime = false
	eself.LampColor = net.ReadColor()
end)

local toDraw3d = {}

local sprites3d = 0

local toDraw2d = {}

local sprites2d = 0

local material = Material( "sprites/light_ignorez" )

function draw.VectorSprite( position, size, color, constantSize )
	if ( not isvector( position ) ) then
		error( "bad argument #1 to draw.DrawVectorSprite ( Vector expected, got " .. type( position ) .. " )" )
	end

	if ( not isnumber( size ) ) then
		error( "bad argument #2 to draw.DrawVectorSprite ( number expected, got " .. type( size ) .. " )" )
	end

	if ( not IsColor( color ) ) then
		error( "bad argument #3 to draw.DrawVectorSprite ( Color expected, got " .. type( color ) .. " )" )
	end

	local tbl = { position, size, color }

	if ( constantSize ) then
		sprites2d = sprites2d + 1
		toDraw2d[sprites2d] = tbl
	else
		sprites3d = sprites3d + 1
		toDraw3d[sprites3d] = tbl
	end
end

local render_SetMaterial = render.SetMaterial
local render_DrawSprite = render.DrawSprite
hook.Add( "PreDrawEffects", "draw.VectorSprite", function()
	if ( sprites3d ~= 0 ) then
		render_SetMaterial( material )

		for i = 1, sprites3d do
			local info = toDraw3d[i]
			toDraw3d[i] = nil -- Clear the table every frame

			render_DrawSprite( info[1], info[2], info[2], info[3] )
		end

		sprites3d = 0
	end
end )

local surface_SetMaterial = surface.SetMaterial
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawTexturedRect = surface.DrawTexturedRect
hook.Add( "DrawOverlay", "draw.VectorSprite", function()
	if ( sprites2d ~= 0 ) then
		surface_SetMaterial( material )

		for i = 1, sprites2d do
			local info = toDraw2d[i]
			toDraw2d[i] = nil

			local pos2d = info[1]:ToScreen()

			if pos2d.visible then
				surface_SetDrawColor( info[3] )
				surface_DrawTexturedRect( pos2d.x, pos2d.y, info[2], info[2] )
			end
		end

		sprites2d = 0
	end
end )

local material =  Material( "sprites/light_ignorez" )

function ENT:ILamp()
	local up = self:GetAngles():Up()
	local LightPos = self:GetPos() + self:GetUp()*16 + self:GetForward()* 19 + self:GetRight() * 29.5
	render.SetMaterial( material )
	local ViewNormal = self:GetPos() - EyePos()
	local Distance = ViewNormal:Length()
	ViewNormal:Normalize()
	local Visibile = util.PixelVisible( LightPos, 4, self.PixVis )
	if ( !Visibile || Visibile < 0.1 ) then return end
	local c = self:GetColor()
	local Alpha = 255 * Visibile
	local spriteColor = self.LampColor
	render.DrawSprite( LightPos, 35, 35, spriteColor )
end

function ENT:Draw()

	self:DrawModel()
	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 900) then
		self:ILamp()
	end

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
	anglogo:RotateAroundAxis(oang:Up(), 90)
	--ang1:RotateAroundAxis(oang:Forward(), 0)
	
	pos0 = pos1 + oang:Forward() + oang:Up() + oang:Right()

	if dist < min and dist < max then
		if(Conveyor.Config.ShowCircle == true) then
			cam.Start3D2D(pos0 + oang:Up()* -18 + oang:Right()* -40,ang1,0.1)
				surface.SetMaterial(self.work_icon)
				surface.SetDrawColor( Color(Conveyor.Config.Red, Conveyor.Config.Green, Conveyor.Config.Blue,self.trans))
				surface.DrawTexturedRectRotated( 0, 0,500,500, CurTime() % 360 * self.rspeed)
			cam.End3D2D()
		end
			//print(self:GetClass())
			--      + Angle(180,270,-90)          



		cam.Start3D2D(pos0 + oang:Forward()* 17 + oang:Up()* 13 + oang:Right() * 6,anglogo + Angle(0,0,-270) ,0.1)

			surface.SetMaterial(self.mkevlar)
			surface.SetDrawColor( 155, 155, 155,self.IMGtrans)
			surface.DrawTexturedRect(self.IMGanim, 0, 126, 126 )
			draw.SimpleText( self.x2CountItems .. "/" .. Conveyor.Config.CountOfCeramic,"Title",self.IMGanim+230,105,Color(190,190,190,self.IMGtrans),TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)	
			surface.SetMaterial(self.mceramic)
			surface.SetDrawColor( 155, 155, 155,self.IMGtrans)
			surface.DrawTexturedRect(self.IMGanim+130, 0, 126, 126 )
			draw.SimpleText( self.CountItems .. "/" .. Conveyor.Config.CountOfKevlar,"Title",self.IMGanim+80,105,Color(190,190,190,self.IMGtrans),TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)	
			draw.SimpleText(" = " .. self.TimeLeft .. "s","Time",self.IMGanim+250,50,Color(190,190,190,self.IMGtrans),TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
		cam.End3D2D()
	end
end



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
			self.TimeLeft = 0 
		end
		self.delay = CurTime() + 1
	end
end



