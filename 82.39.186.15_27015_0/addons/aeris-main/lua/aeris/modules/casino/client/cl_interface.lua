-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/client/cl_interface.lua
local Casino = Aeris.Casino
local CFG = Casino.Config
local Kit = {}
Casino.Kit = Kit

local BAR_W, BAR_H, BAR_BOTTOM = 1000, 104, 36
local PAD = 22
local MONEY_W = 190
local CHIP_SIZE, CHIP_GAP = 62, 10
local BUTTON_W, BUTTON_H = 200, 54
local RULES_W, RULES_X, RULES_Y = 330, 36, 150
local STATUS_Y, STATUS_H = 56, 58
local LINE_H = 25
local HOVER_SPEED = 12

local COLORS_BY_ORDER = {
	Color(47, 125, 225), Color(28, 150, 96), Color(214, 48, 56), Color(34, 34, 40), Color(126, 62, 196)
}

local chipColors = {}
for _, chip in ipairs(CFG.Chips) do
	chipColors[chip.value] = chip.color
end

function Kit.CanAfford(amount)
	return (LocalPlayer():getDarkRPVar("money") or 0) >= amount
end

local function drawChip(size, color, value, hover, isSelected)
	local center, diameter = size / 2, size * (0.86 + 0.08 * hover)
	Argon.RNDX.DrawCircle(center, center, diameter, color)
	Argon.RNDX.DrawCircleOutlined(center, center, diameter * 0.9, color_white, RY(3))
	Argon.RNDX.DrawCircle(center, center, diameter * 0.68, color)
	if isSelected then
		Argon.RNDX.DrawCircleOutlined(center, center, size, Aeris.NPC.UI.Colors.Brand, RY(3))
	end
	local font = Aeris:Font(value < 1000 and 19 or 16, "Bold")
	draw.SimpleText(value, font, center, center, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function Kit.AddChips(bar, values, getSelected, onSelect, shouldShow)
	local size = RY(CHIP_SIZE)
	for i, value in ipairs(values) do
		local color = chipColors[value] or COLORS_BY_ORDER[i]
		local chip = bar:Add("Aeris:Button")
		chip:SetSize(size, size)
		chip:SetPos(RY(PAD + MONEY_W + 14) + (i - 1) * (size + RY(CHIP_GAP)), (bar:GetTall() - size) / 2)
		chip:SetText("")
		chip.ClickSound = false
		chip.ShouldShow = shouldShow
		chip.Paint = function(self, w)
			self.hover = Lerp(FrameTime() * HOVER_SPEED, self.hover or 0, self:IsHovered() and 1 or 0)
			drawChip(w, color, value, self.hover, getSelected and getSelected() == value)
		end
		chip.DoClick = function()
			Casino:PlayAt(Casino:GetOpened(), "chip", 0.4)
			onSelect(value)
		end
	end
end

function Kit.AddButton(bar, slot, action)
	local width, height = RY(BUTTON_W), RY(BUTTON_H)
	local button = Aeris.NPC.UI.CreateButton(bar, action)
	button:SetSize(width, height)
	button:SetPos(bar:GetWide() - RY(PAD) - slot * width - (slot - 1) * RY(CHIP_GAP), (bar:GetTall() - height) / 2)

	return button
end

local function createBar(frame, station, view)
	local UI = Aeris.NPC.UI
	local bar = frame:Add("DPanel")
	bar:SetSize(RY(BAR_W), RY(BAR_H))
	bar:SetPos((ScrW() - bar:GetWide()) / 2, ScrH() - RY(BAR_BOTTOM) - bar:GetTall())
	bar.Paint = function(_, w, h)
		local isClipping = DisableClipping(true)
		UI.DrawPanel(RY(22), 0, 0, w, h)
		UI.DrawName(view.Config.title, RY(PAD), -RY(18), 22, RY(36))
		DisableClipping(isClipping)

		local boxH = RY(54)
		Argon.RNDX.Draw(RY(12), RY(PAD), (h - boxH) / 2, RY(MONEY_W), boxH, UI.Colors.Surface)
		local money, font = LocalPlayer():getDarkRPVar("money") or 0, Aeris:Font(23, "Bold")
		local x = RY(PAD) + (RY(MONEY_W) - UI.GetPriceWidth(money, font, RY(24))) / 2
		UI.DrawPrice(money, x, h / 2, font, UI.Colors.Text, RY(24))
	end
	bar.Think = function(self)
		for _, child in ipairs(self:GetChildren()) do
			if child.ShouldShow then child:SetVisible(child.ShouldShow()) end
		end
	end
	view.BuildBar(bar, station, frame)

	local close = UI.CreateCloseButton(frame, function()
		frame:Remove()
	end)
	close:SetPos(bar:GetX() + bar:GetWide() - close:GetWide() - RY(PAD), bar:GetY() - close:GetTall() / 2)
end

local function createRules(frame, view)
	local UI = Aeris.NPC.UI
	local width = RY(RULES_W)
	local pad = RY(PAD)
	local font = Aeris:Font(17, "SemiBold")
	local lines = {}
	for _, rule in ipairs(view.Config.Rules) do
		for _, line in ipairs(string.Explode("\n", DarkRP.textWrap(rule, font, width - pad * 2))) do
			lines[#lines + 1] = line
		end
		lines[#lines + 1] = false
	end

	local rules = frame:Add("DPanel")
	rules:SetPos(RY(RULES_X), RY(RULES_Y))
	rules:SetSize(width, ScrH())
	rules:SetMouseInputEnabled(false)
	rules.Paint = function(self, w, h)
		local height = self.height or 0
		UI.DrawPanel(RY(20), 0, RY(18), w, height)
		UI.DrawName("Règles", pad, 0, 22, RY(36))

		local y = RY(18 + 32)
		if view.PaintRules then y = view.PaintRules(pad, y, w - pad * 2) end
		for _, line in ipairs(lines) do
			if line then
				draw.SimpleText(line, font, pad, y, UI.Colors.Text)
				y = y + RY(LINE_H - 3)
			else
				y = y + RY(6)
			end
		end
		self.height = y - RY(18) + RY(12)
	end
end

local function paintStatus(station, view)
	local UI = Aeris.NPC.UI
	local text, mood = view.GetStatus(station)
	local font = Aeris:Font(27, "Bold")
	local width, height = Argon:GetTextWidth(text, font) + RY(60), RY(STATUS_H)
	local x, y = (ScrW() - width) / 2, RY(STATUS_Y)
	local color = mood == "good" and UI.Colors.Good or mood == "bad" and UI.Colors.Danger or UI.Colors.Panel
	Argon.RNDX.DrawShadows(height / 2, x, y, width, height, Aeris.HUD.Colors.Shadow, RY(10), RY(24))
	Argon.RNDX.Draw(height / 2, x, y, width, height, color)
	draw.SimpleText(text, font, ScrW() / 2, y + height / 2, mood and color_white or UI.Colors.Text, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

function Casino:OpenInterface(station)
	if IsValid(self.vInterface) then self.vInterface:Remove() end

	local view = self.Views[station.kind]
	self.Atlas.IsWanted = true
	Aeris.HUD.Hidden = true

	local frame = vgui.Create("Aeris:Frame")
	frame:SetSize(ScrW(), ScrH())
	frame:MakePopup()
	frame:SetAlpha(0)
	frame:AlphaTo(255, 0.3, 0.3)
	self.vInterface = frame

	frame.Paint = function()
		if view.PaintOverlay then view.PaintOverlay(station) end
		paintStatus(station, view)
	end
	local think = frame.Think
	frame.Think = function(this)
		if view.Think then view.Think(station, this) end
		think(this)
	end
	frame.OnRemove = function()
		Aeris.HUD.Hidden = nil
		if view.Close then view.Close(station) end
		self:OnInterfaceClosed()
	end

	if view.Open then view.Open(frame, station) end
	createBar(frame, station, view)
	createRules(frame, view)
end

