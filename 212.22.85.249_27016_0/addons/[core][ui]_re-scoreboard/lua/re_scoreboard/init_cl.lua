-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/init_cl.lua
---@class ReScoreboard
---@field panel? ReScoreboardFrame
ReScoreboard = ReScoreboard or {}

---@type number
ReScoreboard.forceCloseThreshold = 2

---@type number
ReScoreboard.lastTryToClose = 0.0

---@return ReScoreboardFrame
function ReScoreboard:get()
	if not IsValid(self.panel) then
		self.panel = vgui.Create("ReScoreboardFrame") --[[@as ReScoreboardFrame]]
		self.panel:Hide()
	end

	return self.panel
end

---@param showScoresKey? string
---@diagnostic disable-next-line: unused
function ReScoreboard:notifyRepeatToClose(showScoresKey)
	showScoresKey = showScoresKey or input.LookupBinding("+showscores") or "tab"

	notification.AddLegacy(
		"Нажми ещё раз быстро "
			.. showScoresKey:upper()
			.. " чтобы насильно закрыть таб",
		NOTIFY_HINT,
		4
	)
end

function ReScoreboard:open()
	if self:get():IsVisible() then
		self.lastTryToClose = SysTime()
	end

	self:get():Show()
end

---@param force boolean
function ReScoreboard:close(force)
	if IsValid(self.panel) then
		---@cast self.panel -?

		if force ~= true and (self.lastTryToClose + self.forceCloseThreshold) < SysTime() then
			-- don't close if open profile
			if IsValid(self.panel.main.openedProfile) then
				return ReScoreboard:notifyRepeatToClose()
			end

			-- don't close if keyboard focus
			if self.panel:IsKeyboardInputEnabled() then
				return ReScoreboard:notifyRepeatToClose()
			end
		end

		RemoveTooltip()

		if cvars.Bool("developer") then
			self.panel:Remove()
		else
			self.panel:Hide()
		end
	end
end

if IsValid(ReScoreboard.panel) then
	ReScoreboard
		.panel--[[@cast -?]]
		:Remove()
end

