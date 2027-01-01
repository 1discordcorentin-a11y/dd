-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_item/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()	
end

function ENT:DrawHUD(x, y)
	draw.SimpleTextOutlined(self:GetItemName(), "paydayr_text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
	if self:GetAmount() > 0 then
		draw.SimpleTextOutlined(PD_FormatMoney(self:GetAmount()), "paydayr_text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
	end
end
