-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/!telemetry/vgui/rutelemetryframe.lua
---@class RuTelemetryFrame : PANEL, DFrame
---@field menu RuTelemetryMenu
local PANEL = {}

local DFrame = baseclass.Get("DFrame") --[[@as PANEL]]

function PANEL:SizeToMenu()
	self.menu:InvalidateLayout(true)

	local _, pt, _, pb = self:GetDockPadding()
	local _, menuH = self.menu:GetContentSize()

	local h = pt + pb + menuH

	self:SetTall(h)
end

---@param topic string
function PANEL:SetTopic(topic)
	self.menu:SetTopic(topic)

	self:SizeToMenu()
end

---@param answers { [1]: string, [2]: string }[]
function PANEL:SetAnswers(answers)
	self.menu:SetAnswers(answers)

	self:SizeToMenu()
end

---@param changes { [1]: "+"|"-"|"=", [2]: string }[]
function PANEL:SetChanges(changes)
	self.menu:SetChanges(changes)

	self:SizeToMenu()
end

---@param id integer
function PANEL:SetExperimentId(id)
	self.menu:SetExperimentId(id)

	self:SizeToMenu()
end

function PANEL:Init()
	local frame = self

    self:SetTitle("Опрос!")
    self:SetIcon("icon16/error.png")
	self:ShowCloseButton(false)

	self.menu = self:Add("RuTelemetryMenu")
	self.menu:Dock(FILL)

	function self.menu:OnAnswer()
		frame:AlphaTo(0, 1.5, 3, function()
			frame:Close()
		end)
	end
end

vgui.Register("RuTelemetryFrame", PANEL, "DFrame")

