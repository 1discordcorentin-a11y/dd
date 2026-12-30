-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/!telemetry/vgui/rutelemetrymenu.lua
---@class RuTelemetryMenu : PANEL, CLibLego
---@field changes CLibLego
---@field topic DLabel
---@field thx4answer DLabel
---@field answers CLibLego
---
---@field experimentId integer
local PANEL = {}

PANEL.IsRow = true
PANEL.Spacing = 12

---@diagnostic disable-next-line: unused-local
function PANEL:OnAnswer(answer)
	-- for override
end

local THANKS = {
	"Спасибо за голос!",
	"Твой голос был учитан",
	"Норм.",
	"Долго думал над ответом?",
	"Потом ещё скажи что нет демократи...",
	"Путин! СВОбода выбора!",
}

---@param answer string
function PANEL:Answer(answer)
	self.thx4answer:Show()
	self.answers:Hide()

	self.thx4answer:SetText(THANKS[math.random(#THANKS)])

	RuTelemetry:answer(self.experimentId, answer)

	self:InvalidateLayout()

	self:OnAnswer(answer)
end

---@param topic string
function PANEL:SetTopic(topic)
	self.topic:SetText(topic)

	self:InvalidateLayout()
end

---@param answers { [1]: string, [2]: string }[]
function PANEL:SetAnswers(answers)
	local menu = self

	self.answers:Clear()

	local lastRow = nil

	for i, answer in ipairs(answers) do
		if not lastRow or (i - 1) % 2 == 0 then
			lastRow = vgui.Create("CLibLego")
			lastRow.IsRow = false
			lastRow.Spacing = 2

			self.answers:AddElements({ { lastRow, 24 } })
		end

		local btn = vgui.Create("DButton")
		btn:SetText(answer[1])

		function btn:DoClick()
			menu:Answer(answer[2])
		end

		lastRow:AddElements({ btn })
	end

	self:InvalidateLayout()
	self:InvalidateParent()
end

---@param changes RuTelemetry.Change[]
function PANEL:SetChanges(changes)
	self.changes:Clear()

	for _, change in ipairs(changes) do
		local clr

		if change[1] == "+" then
			clr = Color(210, 255, 210)
		elseif change[1] == "-" then
			clr = Color(255, 210, 210)
		elseif change[1] == "=" then
			clr = color_white
		elseif change[1] == "#" then
			clr = color_white
		elseif change[1] == "//" then
			clr = Color(200, 200, 200)
		end

		local label = vgui.Create("DLabel")

		if change[1] == "#" then
			label:SetFont(surface.QuickFont("Roboto", math.max(18, ScreenScaleH(8))))
		else
			label:SetFont(surface.QuickFont("Roboto", math.max(14, ScreenScaleH(6))))
		end

		label:SetText(change[1] .. " " .. change[2])
		label:SetTextColor(clr)
		label:SetWrap(true)

		if change[1] ~= "#" and change[1] ~= "//" then
			function label:Paint(w, h)
				local alpha = (self:GetAlpha() * surface.GetAlphaMultiplier()) / 255

				surface.SetAlphaMultiplier(0.05 * alpha)
				surface.SetDrawColor(clr)
				surface.DrawRect(0, 0, w, h)
				surface.SetAlphaMultiplier(1 * alpha)
			end
		end

		self.changes:AddElements({ { label, Rules = { InheritLength = { SizeToContents = { Y = true } } } } })
	end

	self:InvalidateLayout()
	self:InvalidateParent()
end

---@param id integer
function PANEL:SetExperimentId(id)
	local question = RuTelemetry.questions[id]

	self.experimentId = id
	self:SetTopic(question.topic)
	self:SetAnswers(question.answers)
	self:SetChanges(question.changes)

	self:InvalidateChildren()
	self:InvalidateParent()
end

function PANEL:UpdateFonts()
	self.topic:SetFont(surface.QuickFont("Roboto", math.max(16, ScreenScaleH(8))))

	self.thx4answer:SetFont(surface.QuickFont("Roboto", math.max(16, ScreenScaleH(8))))
end

function PANEL:OnScreenSizeChanged()
	self:UpdateFonts()
end

function PANEL:Init()
	self:AddElements({
		{
			"row",
			Key = "changes",
			Spacing = 4,
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = {},
		},
		{ "DLabel", Key = "topic", Rules = { InheritLength = { SizeToContents = { Y = true } } } },
		{ "DLabel", Key = "thx4answer", 24 },
		{
			"row",
			Key = "answers",
			Spacing = 2,
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = {},
		},
	})

	self.topic:SetTextColor(color_white)
	self.topic:SetWrap(true)

	self.thx4answer:SetTextColor(Color(80, 190, 80))
	self.thx4answer:SetContentAlignment(5 --[[ center ]])
	self.thx4answer:Hide()

	self:UpdateFonts()
end

vgui.Register("RuTelemetryMenu", PANEL, "CLibLego")

