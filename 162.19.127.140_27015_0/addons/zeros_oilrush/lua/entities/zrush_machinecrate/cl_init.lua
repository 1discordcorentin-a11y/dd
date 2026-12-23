-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_machinecrate/cl_init.lua
include("shared.lua")

local Ability_BG_Icon = Material("materials/zerochain/zrush/ui/zrush_circle.png", "smooth")
local Ability_speed_Icon = Material("materials/zerochain/zrush/ui/zrush_module_speed.png", "smooth")
local Ability_production_Icon = Material("materials/zerochain/zrush/ui/zrush_module_production.png", "smooth")
local Ability_antijam_Icon = Material("materials/zerochain/zrush/ui/zrush_module_antijam.png", "smooth")
local Ability_cooling_Icon = Material("materials/zerochain/zrush/ui/zrush_module_cooling.png", "smooth")
local Ability_morepipes_Icon = Material("materials/zerochain/zrush/ui/zrush_module_morepipes.png", "smooth")
local Ability_refine_Icon = Material("materials/zerochain/zrush/ui/zrush_module_refining.png", "smooth")

local Machine_Icons = {
	["Drill"] = Material("materials/zerochain/zrush/ui/zrush_machine_drilltower.png", "smooth"),
	["Burner"] = Material("materials/zerochain/zrush/ui/zrush_machine_burner.png", "smooth"),
	["Pump"] = Material("materials/zerochain/zrush/ui/zrush_machine_pump.png", "smooth"),
	["Refinery"] = Material("materials/zerochain/zrush/ui/zrush_machine_refinery.png", "smooth"),
}


function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()

	self:DrawModel()

	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 500)then
		self:Draw_MainInfo(-90,9)
		self:Draw_MainInfo(90,-9)
	end

end

// This gets called from then machine options box
net.Receive( "zrush_MachineCrate_AddModules_net", function( len, ply )
	local entIndex = net.ReadFloat()
	local mTable = net.ReadTable()
	local ent = Entity(entIndex)

	if(IsValid(ent))then
		ent:AddModules_cl(mTable)
	end
end)

function ENT:AddModules_cl(mTable)
	self.InstalledModules = {}
	table.CopyFromTo( mTable,self.InstalledModules)
end

function ENT:Draw_MainInfo(angoffset,posoffset)

	local nAng = self:GetAngles()
	nAng:RotateAroundAxis(self:GetRight(),angoffset)
	nAng:RotateAroundAxis(self:GetForward(),90)

	local nPosA = self:GetPos() + self:GetForward()*posoffset + self:GetUp()*5

	cam.Start3D2D(nPosA , nAng, 0.1)

		local mId = self:GetMachineID()
		local text = "nil"
		local Occupied = self:GetOccupiedByUser()

		if(mId ~= "nil")then
			surface.SetDrawColor( Color(255,255,255,35) )
			surface.SetMaterial(Machine_Icons[mId])
			surface.DrawTexturedRect( -120, -73,240,240 )
			draw.NoTexture()
		end


		if(mId == "nil")then
			text = zrush.language.MachineCrate["BuyMachine"]
		else
			text = zrush.language.MachineCrate[mId]
		end


		draw.RoundedBox( 25, -200, -60, 400, 100, Color(0,0,0,200) )

		draw.DrawText(text, "zrush_machinecrate_font01",0,  -60,  Color(255,255,255,255), TEXT_ALIGN_CENTER )


		if(self.InstalledModules && table.Count(self.InstalledModules) > 0)then
			draw.RoundedBox( 25, -200, 45, 400, 100, Color(0,0,0,200) )

			for k, v in pairs(self.InstalledModules) do
				local mData = zrush.AbilityModules[v+1]
				if(mData)then

					local mType = mData.Type
					local mAmount = mData.BoostAmount

					local mIcon = Ability_BG_Icon

					if(mType == "SpeedBoost")then
						mIcon = Ability_speed_Icon
					elseif(mType == "ProductionBoost")then
						mIcon = Ability_production_Icon
					elseif(mType == "AntiJamBoost")then
						mIcon = Ability_antijam_Icon
					elseif(mType == "CoolingBoost")then
						mIcon = Ability_cooling_Icon
					elseif(mType == "ExtraPipes")then
						mIcon = Ability_morepipes_Icon
					elseif(mType == "RefineBoost")then
						mIcon = Ability_refine_Icon
					end


					local text = "nil"

					if(mType == "ExtraPipes")then
						text =  "+"..tostring(mAmount)
					else
						text =  "+"..tostring((100*mAmount)).."%"
					end

					surface.SetDrawColor( Color(70,70,70) )
					surface.SetMaterial(Ability_BG_Icon)
					surface.DrawTexturedRect( -300 + (100*k), 45,100,100 )
					draw.NoTexture()

					surface.SetDrawColor( mData.ModuleColor )
					surface.SetMaterial(mIcon)
					surface.DrawTexturedRect( -286+ (100*k), 60,70,70 )
					draw.NoTexture()

					draw.DrawText( text, "zrush_machinecrate_font02", -250 + (100*k), 80, Color(255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
				end
			end
		end

		if(Occupied ~= "nil")then
			draw.DrawText(zrush.language.MachineCrate["Occupied"]..player.GetBySteamID(Occupied):Nick().."!"  , "zrush_machinecrate_font02",0,  0,  Color(200,75,75,255), TEXT_ALIGN_CENTER )
		end
	cam.End3D2D()
end


function ENT:OnRemove()

end

