-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_module/cl_init.lua
include("shared.lua")
local Ability_BG_Icon = Material("materials/zerochain/zrush/ui/zrush_circle.png", "smooth")
local Ability_speed_Icon = Material("materials/zerochain/zrush/ui/zrush_module_speed.png", "smooth")
local Ability_production_Icon = Material("materials/zerochain/zrush/ui/zrush_module_production.png", "smooth")
local Ability_antijam_Icon = Material("materials/zerochain/zrush/ui/zrush_module_antijam.png", "smooth")
local Ability_cooling_Icon = Material("materials/zerochain/zrush/ui/zrush_module_cooling.png", "smooth")
local Ability_morepipes_Icon = Material("materials/zerochain/zrush/ui/zrush_module_morepipes.png", "smooth")
local Ability_refine_Icon = Material("materials/zerochain/zrush/ui/zrush_module_refining.png", "smooth")

//----------------------------//
function ENT:Draw()

	self:DrawModel()

	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 200)then

		self:Draw_MainInfo()

	end

end

function ENT:Draw_MainInfo()

	local moduledata = zrush.f.zrush_FindModuleDataByID( self:GetAbilityID() )
	if(moduledata ~= nil && IsValid(self))then
		local mType = 	moduledata.Type
		local mAmount = moduledata.BoostAmount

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

		local nAng = self:GetAngles()
		nAng:RotateAroundAxis(self:GetForward(),-180)
		local attach = self:GetAttachment(1)
		local nPosA = attach.Pos + self:GetRight()*5 + self:GetForward()*-5 + self:GetUp()*-4.5

		local text = "nil"

		if(mType == "ExtraPipes")then
			text =  "+"..tostring(mAmount)
		else
			text =  "+"..tostring((100*mAmount)).."%"
		end

		cam.Start3D2D(nPosA , nAng, 0.1)
			surface.SetDrawColor( Color(70,70,70) )
			surface.SetMaterial(Ability_BG_Icon)
			surface.DrawTexturedRect( 0 , 0,100,100 )
			draw.NoTexture()

			surface.SetDrawColor( moduledata.ModuleColor )
			surface.SetMaterial(mIcon)
			surface.DrawTexturedRect( 15, 15,70,70 )
			draw.NoTexture()

			draw.DrawText( text, "zrush_module_font01", 55, 30, Color(255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
		cam.End3D2D()
	end
end

function ENT:DrawTranslucent()
	self:Draw()
end


function ENT:Think()
	self:SetNextClientThink( CurTime())
    return true
end

