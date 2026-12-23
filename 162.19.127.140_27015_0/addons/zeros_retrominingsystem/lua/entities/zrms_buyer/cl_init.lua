-- oink.industries
-- lua source: addons/zeros_retrominingsystem/lua/entities/zrms_buyer/cl_init.lua
include("shared.lua")


function ENT:Initialize()
	self.LastState = -1
end


function ENT:Draw()
	self:DrawModel()

	if zrmine.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 250) then
		self:DrawInfo()

		if zrmine.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 100) then
			self:DrawDetailInfo()
		end
	end
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:DrawInfo()
	local Pos = self:GetPos() + self:GetUp() * 80
	Pos = Pos + self:GetUp() * math.abs(math.sin(CurTime()) * 1)
	local Ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)

	cam.Start3D2D(Pos, Ang, 0.1)
		draw.RoundedBox(25, -200, 50, 400, 50, zrmine.default_colors["black01"])
		local sellProfit = self:GetBuyRate()
		sellProfit = sellProfit - 100
		local pColor = zrmine.default_colors["red02"]

		if (sellProfit < 0) then
			sellProfit = sellProfit
			pColor = zrmine.default_colors["red02"]
		else
			sellProfit = "+ " .. sellProfit
			pColor = zrmine.default_colors["green01"]
		end

		draw.DrawText(zrmine.language.NPC_SellProfit, "zrmine_npc_font2", -175, 60, zrmine.default_colors["white02"], TEXT_ALIGN_LEFT)
		draw.DrawText(sellProfit .. "%", "zrmine_npc_font2", 190, 62, pColor, TEXT_ALIGN_RIGHT)
		draw.SimpleTextOutlined(zrmine.language.NPC_Title, "zrmine_npc_font1", 0, 20, zrmine.default_colors["white02"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, zrmine.default_colors["black02"])
	cam.End3D2D()
end

local offsetX, offsetY = -140, 185
function ENT:DrawResourceItem(Info, color, xpos, ypos, size)
	surface.SetDrawColor(color)
	surface.SetMaterial(zrmine.default_materials["MetalBar"])
	surface.DrawTexturedRect(xpos + offsetX, ypos + offsetY, size, size)
	draw.NoTexture()
	draw.DrawText(Info, "zrmine_npc_font4", xpos + offsetX + 30, ypos + offsetY + size * 0.25, zrmine.default_colors["white02"], TEXT_ALIGN_LEFT)
end

function ENT:DrawDetailInfo()
	local Pos = self:GetPos() + self:GetUp() * 80
	Pos = Pos + self:GetUp() * math.abs(math.sin(CurTime()) * 1)
	local Ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	cam.Start3D2D(Pos, Ang, 0.1)

		draw.RoundedBox(25, -200, 110, 120, 160, zrmine.default_colors["black01"])
		draw.DrawText(zrmine.language.NPC_CashPerBar, "zrmine_npc_font3", -140, 120, zrmine.default_colors["white02"], TEXT_ALIGN_CENTER)

		local aIron = ": " .. zrmine.config.Currency .. math.Round(zrmine.config.BarValue["Iron"] * (self:GetBuyRate() / 100))
		local aBronze = ": " .. zrmine.config.Currency .. math.Round(zrmine.config.BarValue["Bronze"] * (self:GetBuyRate() / 100))
		local aSilver = ": " .. zrmine.config.Currency .. math.Round(zrmine.config.BarValue["Silver"] * (self:GetBuyRate() / 100))
		local aGold = ": " .. zrmine.config.Currency .. math.Round(zrmine.config.BarValue["Gold"] * (self:GetBuyRate() / 100))

		self:DrawResourceItem(aIron, zrmine.default_colors["Iron"], -55, -50, 30)
		self:DrawResourceItem(aBronze, zrmine.default_colors["Bronze"], -55, -25, 30)
		self:DrawResourceItem(aSilver, zrmine.default_colors["Silver"], -55, 0, 30)
		self:DrawResourceItem(aGold, zrmine.default_colors["Gold"], -55, 25, 30)
	cam.End3D2D()
end

function ENT:Think()

	self:AnimationHandler()

	self:SetNextClientThink(CurTime())
	return true
end


function ENT:AnimationHandler()

	local CurrentState = self:GetCurrentState()

	if self.LastState ~= CurrentState then
		self.LastState = CurrentState

		if self.LastState == 0 then
			zrmine.f.Animation(self, zrmine.config.MetalBuyer.anim_idle[math.random(#zrmine.config.MetalBuyer.anim_idle)], 2)
		elseif self.LastState == 1 then
			zrmine.f.Animation(self, zrmine.config.MetalBuyer.anim_sell[math.random(#zrmine.config.MetalBuyer.anim_sell)], 2)

			zrmine.f.EmitSoundENT("zrmine_npc_sell",self)
		elseif self.LastState == 2 then

			zrmine.f.EmitSoundENT("zrmine_npc_wrongjob",self)

		end
	end
end

