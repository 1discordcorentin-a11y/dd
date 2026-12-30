-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/touch_permission/vgui/ppppermissionsframe_cl.lua
---@class PppPermissionsFrame : PANEL, DFrame
---@field menu PppPermissionsMenu
local PANEL = {}

function PANEL:Init()
	self:SetTitle("Настройки защиты пропов")
	self:SetIcon("icon16/bricks.png")
	self:SetSize(ScreenScale(300), ScreenScaleH(200))
	self:SetSizable(true)
	self:MakePopup()
	self:Center()

	self.menu = self:Add("PppPermissionsMenu") --[[@as PppPermissionsMenu]]
	self.menu:Dock(FILL --[[@as DOCK]])
end

vgui.Register("PppPermissionsFrame", PANEL, "DFrame")

