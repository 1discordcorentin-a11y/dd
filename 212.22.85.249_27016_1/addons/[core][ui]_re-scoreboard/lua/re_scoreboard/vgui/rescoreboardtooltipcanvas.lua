-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardtooltipcanvas.lua
---@class ReScoreboardTooltipCanvas : PANEL
---@field child Panel
---@field childOldParent Panel
---@field openedFor? Panel
---
---@field removeChildOnClose boolean
local PANEL = {}

PANEL.removeChildOnClose = false

function PANEL:GetContentSize()
	return self.child:GetContentSize()
end

function PANEL.SetText() end

function PANEL:OpenForPanel(openFor)
	self.openedFor = openFor

	self.child:Show()
	self.child:InvalidateLayout(true)
	self.child:SizeToContents()

	self:SizeToContentsX(4)
	self:SizeToContentsY(4)
end

function PANEL:SetContents(pnl, delete)
	self.removeChildOnClose = delete == true

	if IsValid(self.child) then
		self.child:Remove()
	end

	self.child = pnl
	self.childOldParent = pnl:GetParent()
	pnl:SetParent(self)
	pnl:Hide()
end

function PANEL:Close()
	if IsValid(self.child) then
		if self.removeChildOnClose then
			self.child:Remove()
		else
			self.child:Hide()
			self.child:SetParent(self.childOldParent)
		end
	end

	self:Remove()
end

local ignoreNextPerformLayout

function PANEL:PerformLayout()
	if ignoreNextPerformLayout then
		return
	end

	ignoreNextPerformLayout = true
	self:SizeToContentsX(4)
	self:SizeToContentsY(4)
	self:InvalidateLayout(true)
	ignoreNextPerformLayout = nil
end

---@protected
function PANEL:Think()
	if not IsValid(self.openedFor) then
		return self:Remove()
	end

	local wantedX, wantedY

	---@diagnostic disable-next-line: undefined-field
	if type(self.child.placeOn) == "table" then
		---@diagnostic disable-next-line: undefined-field
		---@type { panel: Panel, side: "top"|"left"|"right"|"bottom" }
		local placeOn = self.child.placeOn

		local x, y = placeOn.panel:LocalToScreen(0, 0)

		if placeOn.side == "top" then
			wantedX = x
			wantedY = y - placeOn.panel:GetTall()
		elseif placeOn.side == "left" then
			wantedX = x - self:GetWide()
			wantedY = y + (placeOn.panel:GetTall() - self:GetTall()) / 2
		elseif placeOn.side == "right" then
			wantedX = x + placeOn.panel:GetWide()
			wantedY = y + (placeOn.panel:GetTall() - self:GetTall()) / 2
		else --if placeOn.side == "bottom" then
			wantedX = x
			wantedY = y + placeOn.panel:GetTall()
		end
	else
		local cx, cy = input.GetCursorPos()

		wantedX = cx
		wantedY = cy - self:GetTall()
	end

	self:SetPos(math.Clamp(wantedX, 0, ScrW() - self:GetWide()), math.Clamp(wantedY, 0, ScrH() - self:GetTall()))
end

---@private
function PANEL:Init()
	self:SetDrawOnTop(true)
	self:NoClipping(true)
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
end

vgui.Register("ReScoreboardTooltipCanvas", PANEL, "Panel")

