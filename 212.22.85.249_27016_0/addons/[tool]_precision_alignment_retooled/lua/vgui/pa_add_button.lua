-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/vgui/pa_add_button.lua
local ADD_BUTTON = {}
function ADD_BUTTON:Init()
	self:SetSize(26, 25)
	self:SetText( "+" )
	self:SetTooltip( "Add this value to primary value" )
end

vgui.Register("PA_Add_Button", ADD_BUTTON, "PA_Function_Button")
