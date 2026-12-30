-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardframe.lua
---@class ReScoreboardFrame : PANEL
---@field main ReScoreboardMain
---@field telemetryFrame? RuTelemetryFrame
---
---@field lastTryToClose? number
local PANEL = {}

function PANEL:CreateTelemetryFrame(experimentId)
	if not RuTelemetry then
		return
	end

	local frame = self

	self.telemetryFrame = self:Add("RuTelemetryFrame") --[[@as RuTelemetryFrame]]
	self.telemetryFrame:SetExperimentId(experimentId)
	self.telemetryFrame:SetDraggable(false)

	function self.telemetryFrame:OnRemove()
		frame.telemetryFrame = nil

		frame:TryFindAndCreateTelemetryFrame()

		-- HACK: make it size correctly
		timer.Simple(0, function()
			if IsValid(frame) then
				frame:InvalidateLayout(true)
			end
		end)
	end

	self:InvalidateLayout()
end

function PANEL:TryFindAndCreateTelemetryFrame()
	if not RuTelemetry then
		return
	end

	local nextAskedExperimentId = next(RuTelemetry.availableAnswers)

	if nextAskedExperimentId then
		self:CreateTelemetryFrame(nextAskedExperimentId)
	end
end

local IGNORE_PERFORM_LAYOUT

---@protected
---@diagnostic disable-next-line: unused-local
function PANEL:PerformLayout(w, h)
	if IGNORE_PERFORM_LAYOUT then
		return
	end

	self.main:SetSize(math.max(800, ScreenScale(300)), h - ScreenScaleH(40))

	if not IsValid(self.telemetryFrame) then
		self.main:Center()
	else
		IGNORE_PERFORM_LAYOUT = true

		self.telemetryFrame:SetWide((w - self.main:GetWide()) / 2)
		self.telemetryFrame:SizeToMenu()

		local pad = (w - self.telemetryFrame:GetWide() - self.main:GetWide()) / 2

		self.main:SetPos(pad, (h - self.main:GetTall()) / 2)

		-- HACK: make that shit correctly size
		timer.Simple(0, function()
			timer.Simple(0, function()
				if IsValid(self.telemetryFrame) then
					self.telemetryFrame:SetPos(
						w - self.telemetryFrame:GetWide() - pad / 2,
						h / 2 - self.telemetryFrame:GetTall() / 2
					)
				end

				self:InvalidateLayout(true)

				IGNORE_PERFORM_LAYOUT = nil
			end)
		end)
	end
end

---@protected
function PANEL:OnScreenSizeChanged()
	self:InvalidateLayout()
end

function PANEL:OnKeyCodePressed(key)
	local showScoresKey = input.LookupBinding("+showscores") or "tab"

	if key == input.GetKeyCode(showScoresKey) then
		if self.lastTryToClose and (self.lastTryToClose + ReScoreboard.forceCloseThreshold) > SysTime() then
			ReScoreboard:close(true)
		else
			self.lastTryToClose = SysTime()

			ReScoreboard:notifyRepeatToClose(showScoresKey)
		end
	end

	return true
end

---@private
function PANEL:Init()
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self:Dock(FILL --[[@as DOCK]])

	self.main = self:Add("ReScoreboardMain") --[[@as ReScoreboardMain]]
	self.main.frame = self

	if RuTelemetry then
		self:TryFindAndCreateTelemetryFrame()

		hook.Add(RuTelemetry.HOOK_ASK, self, function(_, experimentId)
			if not IsValid(self.telemetryFrame) then
				self:CreateTelemetryFrame(experimentId)
			end
		end)
	end

	cvars.AddChangeCallback(ReScoreboard.re_scoreboard_view:GetName(), function(_, _, newView)
		if IsValid(self) then
			self.main:SetStyle(newView)
		end
	end, "ReScoreboardFrame")

	-- remove focus if pressed escape
	hook.Add("OnPauseMenuShow", self, function()
		if not self:IsKeyboardInputEnabled() then
			return
		end

		self:SetKeyboardInputEnabled(false)
		self.main:SetKeyboardInputEnabled(false)

		return false
	end)
end

vgui.Register("ReScoreboardFrame", PANEL, "EditablePanel")

