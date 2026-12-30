-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardplayerprefix.lua
---@class ReScoreboardPlayerPrefix : PANEL, CLibLego
---@field player Player
---@field bgColor Color
---@field main ReScoreboardMain
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

PANEL.IsRow = false

function PANEL:Rebuild()
	self:Clear()

	local parts = CustomChat.Tags.byId[self.player:SteamID()]

	if not parts then
		self:Hide()

		return
	end

	self:Show()

	local copiedParts = {}

	for _, part in ipairs(parts) do
		if part[1] ~= "NAME_COL" and part[1] ~= "MESSAGE_COL" then
			table.insert(copiedParts, part)
		end
	end

	local blendsWithBg = false

	for _, part in ipairs(copiedParts) do
		local clr = Color(part[2], part[3], part[4])

		blendsWithBg = ReScoreboard:colorBlendsWith(clr, self.bgColor, 2) < 1

		if blendsWithBg then
			break
		end
	end

	for i, part in ipairs(copiedParts) do
		local text = part[1]:gsub("%s*:[%w_]+:%s*", "") -- strip emojis
		local clr = Color(part[2], part[3], part[4])

		if i == 1 then
			text = text:TrimLeft()
		elseif i == #copiedParts then
			text = text:TrimRight()
		end

		local partPnl = self:Add("ReScoreboardLabel") --[[@as ReScoreboardLabel]]
		partPnl:SetText(text)
		partPnl:SetTextColor(clr)

		if blendsWithBg then
			partPnl.drawShadow = {
				color = ReScoreboard:colorContrast(clr, self.bgColor, 4.5),
				font = self.main.fontMdShadow,
				passes = 5,
			}
		end

		self:AddElements({
			{
				partPnl,
				Rules = { InheritLength = { SizeToContents = { X = true } } },
				Padding = { Left = i == 1 and 2 or 0, Right = i == #copiedParts and 2 or 0 },
			},
		})
	end
end

function PANEL:PerformLayout(w, h)
	for _, part in ipairs(self:GetChildren()) do
		---@cast part DLabel

		part:SetFont(self.main.fontMd)
	end

	CLibLego.PerformLayout(self, w, h)
end

function PANEL:SetPlayer(ply)
	self.player = ply

	self:Rebuild()
end

---@private
function PANEL:Init()
	hook.Add("NetPrefs_OnChange", self, function(_, _, key)
		if key == "customchat.tags" then
			self:Rebuild()
		end
	end, POST_HOOK)
end

vgui.Register("ReScoreboardPlayerPrefix", PANEL, "CLibLego")

