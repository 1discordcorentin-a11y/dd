-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardlabel.lua
---@class ReScoreboardLabel : PANEL, DLabel
---@field drawShadow? { font: string, color: Color, margin?: number, passes?: integer }
local PANEL = {}

local Label = FindMetaTable("Panel") --[[@as PANEL]]

function PANEL:GetContentSize()
	local w, h = Label.GetContentSize(self)

	if self.drawShadow and self.drawShadow.margin then
		w = w + self.drawShadow.margin * 2
		h = h + self.drawShadow.margin * 2
	end

	return w, h
end

-- content alignment is laid out like a number pad:
-- 1 bottom-left, 2 bottom-center, 3 bottom-right,
-- 4 middle-left, 5 center, 6 middle-right,
-- 7 top-left, 8 top-center, 9 top-right
local HORIZONTAL_ALIGNS = {
	{ fraction = 0, textAlign = TEXT_ALIGN_LEFT },
	{ fraction = 0.5, textAlign = TEXT_ALIGN_CENTER },
	{ fraction = 1, textAlign = TEXT_ALIGN_RIGHT },
}

local VERTICAL_ALIGNS = {
	{ fraction = 1, textAlign = TEXT_ALIGN_BOTTOM },
	{ fraction = 0.5, textAlign = TEXT_ALIGN_CENTER },
	{ fraction = 0, textAlign = TEXT_ALIGN_TOP },
}

---@protected
function PANEL:Paint(w, h)
	if not self.drawShadow then
		return
	end

	local text = self:GetText()

	if text == "" then
		return
	end

	local align = self:GetContentAlignment()

	local horizontal = HORIZONTAL_ALIGNS[(align - 1) % 3 + 1]
	local vertical = VERTICAL_ALIGNS[math.floor((align - 1) / 3) + 1]

	local x, y = w * horizontal.fraction, h * vertical.fraction

	for _ = 1, self.drawShadow.passes or 1 do
		draw.SimpleText(
			text,
			self.drawShadow.font,
			x,
			y,
			self.drawShadow.color,
			horizontal.textAlign,
			vertical.textAlign
		)
	end
end

vgui.Register("ReScoreboardLabel", PANEL, "DLabel")

