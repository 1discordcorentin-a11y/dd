-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/touch_permission/vgui/ppppermissionscombobox_cl.lua
---@class PppPermissionsComboBox : PANEL, DComboBox
---@field curTouchPerm PPP.TouchPermission
local PANEL = {}

---@param touchPerm PPP.TouchPermission
---@param touchPermInt integer
---@diagnostic disable-next-line: unused
function PANEL:OnChoose(touchPerm, touchPermInt)
	-- for override
end

---@protected
function PANEL:OnSelect(_, _, v)
	self.curTouchPerm = v

	self:OnChoose(v, PPP.touchPermissionToInt[v])
end

---@param newTouchPerm PPP.TouchPermission
function PANEL:Update(newTouchPerm)
	if self.curTouchPerm == newTouchPerm then
		return
	end

	self.curTouchPerm = newTouchPerm

	self:Clear()

	for _, choice in ipairs({
		{ label = "Полный запрет", value = "none", icon = "icon16/cross.png" },
		{
			label = "Интерактивность (использовать, ездить, смотреть)",
			value = "interact",
			icon = "icon16/eye.png",
		},
		{
			label = "Модификация (двигать, менять свойства, красить)",
			value = "modify",
			icon = "icon16/mouse.png",
		},
		{ label = "Полный доступ (даже удалять)", value = "alter", icon = "icon16/tick.png" },
	}) do
		local eq = newTouchPerm == choice.value

		self:AddChoice(choice.label, choice.value, eq, choice.icon)
	end
end

vgui.Register("PppPermissionsComboBox", PANEL, "DComboBox")

