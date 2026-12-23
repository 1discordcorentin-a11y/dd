-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_fuelbuyer_npc/cl_init.lua
include("shared.lua")

function ENT:Draw()

	self:DrawModel()
	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 500)then
		self:DrawInfo()
	end
	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 150)then
		self:DrawDetailInfo()
	end
end

function ENT:DrawInfo()
  	local Pos = self:GetPos()+self:GetUp()*80
	Pos = Pos + self:GetUp()*math.abs(math.sin(CurTime()) * 1)
	local Ang = Angle( 0, LocalPlayer():EyeAngles().y - 90, 90 )
	local progress = 1 / zrush.config.FuelBuyer.MaxBuyRate * self:GetPrice_Mul()

	cam.Start3D2D(Pos , Ang, 0.1)
		draw.RoundedBox( 25, -200, 50, 400, 50, Color(0,0,0,200) )

		local sellProfit = self:GetPrice_Mul()
		sellProfit = sellProfit - 100

		local pColor = zrush.f.zrush_LerpColor(progress, Color(255,30,30), Color(30,255,30))

		if(sellProfit < 0)then
			sellProfit =  sellProfit
		else
			sellProfit =  "+ "..sellProfit
		end

		draw.DrawText(zrush.language.NPC["Profit"], "zrush_npc_font02",-175, 60, Color(255,255,255), TEXT_ALIGN_LEFT )
		draw.DrawText(sellProfit.."%", "zrush_npc_font02",190, 62, pColor, TEXT_ALIGN_RIGHT )
		draw.SimpleTextOutlined(zrush.language.NPC["FuelBuyer"], "zrush_npc_font01", 0,0, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color( 0, 0, 0, 25) )
	cam.End3D2D()
end


// Lets sort the fuel table only once so we dont need do redo it all the time in update
local FuelTableSorted = {}
table.CopyFromTo( zrush.Fuel, FuelTableSorted )
table.sort( FuelTableSorted, function( a, b ) return a.price > b.price end )


local offsetX,offsetY = -140,125
local fuelIcon = Material("materials/zerochain/zrush/ui/ui_barrel_icon.png")

function ENT:DrawResourceItem(fuelData,xpos,ypos,size)

	local sellProfit = self:GetPrice_Mul() / 100
	local price = math.Round(fuelData.price * sellProfit)

	surface.SetDrawColor( fuelData.color )
	surface.SetMaterial(fuelIcon)
	surface.DrawTexturedRect( xpos+offsetX, ypos+offsetY,size,size )
	draw.NoTexture()

	draw.DrawText(zrush.config.Currency..price, "zrush_npc_font03",xpos+offsetX+25,  ypos+offsetY+size*0.1,   Color(255,255,255), TEXT_ALIGN_LEFT  )
end
function ENT:DrawDetailInfo()
  	local Pos = self:GetPos()+self:GetUp()*80
	Pos = Pos + self:GetUp()*math.abs(math.sin(CurTime()) * 1)
	local Ang = Angle( 0, LocalPlayer():EyeAngles().y - 90, 90 )

	cam.Start3D2D(Pos , Ang, 0.1)
		draw.RoundedBox( 25, -200, 110, 120, 45+(30*table.Count(zrush.Fuel)), Color(0,0,0,200) )
		draw.DrawText(zrush.config.Currency.." / "..zrush.config.UoM, "zrush_npc_font02",-140, 120, Color(255,255,255), TEXT_ALIGN_CENTER )

		for k, v in pairs(FuelTableSorted) do
			self:DrawResourceItem(v,-50,30*k,20)
		end
	cam.End3D2D()
end

