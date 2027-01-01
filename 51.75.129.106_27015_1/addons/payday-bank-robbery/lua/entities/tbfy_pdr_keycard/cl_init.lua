-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_keycard/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()	
end

local LangTbl = PDRobberyConfig.Language[PDRobberyConfig.LanguageToUse]
function ENT:DrawHUD(x, y)
	draw.SimpleTextOutlined(LangTbl.Keycard, "paydayr_text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end
