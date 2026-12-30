-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/pamframe_cl.lua
---@class PamFrame : PANEL, DFrame
---@field menu PamMenu
local PANEL = {}

function PANEL:Init()
	self:SetSize(600, 400)
	self:SetTitle("Админ меню")
	self:SetIcon("icon16/shield.png")
    self:SetSizable(true)
    self:SetScreenLock(true)
	self:Center()
	self:MakePopup()

	self.menu = self:Add("PamMenu") --[[@as PamMenu]]
	self.menu:Dock(FILL --[[@as DOCK]])
end

vgui.Register("PamFrame", PANEL, "DFrame")

