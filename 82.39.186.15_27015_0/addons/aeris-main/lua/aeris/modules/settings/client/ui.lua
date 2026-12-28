-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/settings/client/ui.lua
Aeris.Settings.UI = Aeris.Settings.UI or {}

local UI = Aeris.Settings.UI

UI.Colors = {
	Text = Color(15, 42, 78),
	Muted = Color(15, 42, 78, 190),
	Background = Color(234, 240, 248),
	Card = Color(255, 255, 255),
	Track = Color(215, 228, 247),
	Line = Color(234, 240, 248),
	Accent = Color(22, 124, 250),
	AccentDark = Color(24, 87, 213),
	Off = Color(168, 182, 202),
	Warning = Color(222, 104, 20),
	White = Color(255, 255, 255)
}

local COLORS = UI.Colors
local GAP = 10
local ROW_PADDING = 18
local TOGGLE_HEIGHT = 64
local SLIDER_HEIGHT = 50
local SLIDER_WIDTH = 226
local VALUE_WIDTH = 62
local KNOB_SIZE = 20
local BUTTON_HEIGHT = 42
local SIDEBAR_WIDTH = 216
local SIDEBAR_HEADER = 100
local NAV_HEIGHT = 54
local RADIUS = 22
local SCROLLBAR_WIDTH = 8
local SCROLLBAR_GAP = 12
local ICON_SIZE = 24
local ESCAPE_DELAY = 0.3
local PADDING = 28
local FADE_TIME = 0.15

local SIDEBAR_COLOR = Color(28, 150, 240)
local SIDEBAR_SHADE = Color(2, 81, 178)
local NAV_HOVER = Color(255, 255, 255, 36)
local NAV_LINE = Color(255, 255, 255, 50)

function UI.AddSection(parent, label)
	local title = parent:Add("DPanel")
	title:Dock(TOP)
	title:SetTall(RY(30))
	title.Paint = function()
		draw.SimpleText(label, Aeris:Font(16, "Bold"), RY(4), 0, COLORS.Muted)
	end

	return title
end

function UI.AddCard(parent)
	local card = parent:Add("DPanel")
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, RY(20))
	card:SetTall(0)
	card.rows = 0
	card.Paint = function(_, w, h)
		Argon.RNDX.Draw(RY(14), 0, 0, w, h, COLORS.Card)
	end

	return card
end

function UI.AddRow(card, height, class)
	local row = card:Add(class or "DPanel")
	row:Dock(TOP)
	row:SetTall(RY(height))
	row.hasLine = card.rows > 0
	card.rows = card.rows + 1
	card:SetTall(card:GetTall() + row:GetTall())

	return row
end

function UI.PaintLine(row, w)
	if not row.hasLine then return end

	surface.SetDrawColor(COLORS.Line)
	surface.DrawRect(RY(ROW_PADDING), 0, w - RY(ROW_PADDING) * 2, math.max(1, RY(2)))
end

local function PaintSwitch(row, w, h, isOn)
	local RNDX = Argon.RNDX
	local width, height = RY(48), RY(26)
	local x, y = w - width - RY(ROW_PADDING), (h - height) / 2
	row.progress = math.Approach(row.progress, isOn and 1 or 0, FrameTime() * 8)

	RNDX.Draw(height / 2, x, y, width, height, isOn and COLORS.Accent or COLORS.Off)
	RNDX.DrawCircle(
		x + Lerp(row.progress, height / 2, width - height / 2), y + height / 2, height - RY(6), COLORS.White
	)
end

function UI.AddToggle(card, options)
	local row = UI.AddRow(card, options.height or TOGGLE_HEIGHT, "Aeris:Button")
	row:SetText("")
	row.progress = options.get() and 1 or 0
	row.Paint = function(self, w, h)
		UI.PaintLine(self, w)

		local x, y = RY(ROW_PADDING), h / 2
		local color = self:IsHovered() and COLORS.AccentDark or COLORS.Text
		if options.description then
			draw.SimpleText(
				options.description, Aeris:Font(15, "Medium"), x, y + RY(11), COLORS.Muted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
			)
			y = y - RY(10)
		end

		draw.SimpleText(options.name, Aeris:Font(18, "Bold"), x, y, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		PaintSwitch(self, w, h, options.get())
	end
	row.DoClick = function()
		options.set(not options.get())
	end

	return row
end

local function PaintSlider(slider, w, h, options)
	local RNDX = Argon.RNDX
	local trackH = RY(8)
	local y = (h - trackH) / 2
	local inset = RY(KNOB_SIZE) / 2
	local travel = w - inset * 2
	local origin = math.max(0, -options.min / (options.max - options.min))
	local from, to = inset + origin * travel, inset + slider:GetSlideX() * travel
	if origin == 0 then from = 0 end

	RNDX.Draw(trackH / 2, 0, y, w, trackH, COLORS.Track)
	RNDX.Draw(trackH / 2, math.min(from, to), y, math.abs(to - from), trackH, COLORS.Accent)
end

function UI.AddSlider(card, options)
	local RNDX = Argon.RNDX
	local range = options.max - options.min

	local row = UI.AddRow(card, SLIDER_HEIGHT)
	row.Paint = function(self, w, h)
		UI.PaintLine(self, w)
		draw.SimpleText(
			options.name, Aeris:Font(17, "Medium"), RY(ROW_PADDING), h / 2, COLORS.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
		draw.SimpleText(
			options.format(options.get()), Aeris:Font(17, "Bold"), w - RY(ROW_PADDING), h / 2, COLORS.Text,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
		)
	end

	local slider = row:Add("DSlider")
	slider:Dock(RIGHT)
	slider:DockMargin(0, 0, RY(ROW_PADDING + VALUE_WIDTH), 0)
	slider:SetWide(RY(SLIDER_WIDTH))
	slider:SetLockY(0.5)
	slider:SetTrapInside(true)
	slider.TranslateValues = function(_, x, y)
		options.set(math.Round(options.min + x * range))

		return x, y
	end
	slider.Think = function(self)
		if self:IsEditing() then return end

		self:SetSlideX((options.get() - options.min) / range)
	end
	slider.Paint = function(self, w, h)
		PaintSlider(self, w, h, options)
	end
	slider.Knob:SetSize(RY(KNOB_SIZE), RY(KNOB_SIZE))
	slider.Knob.Paint = function(_, w, h)
		RNDX.DrawCircle(w / 2, h / 2, h, COLORS.Accent)
		RNDX.DrawCircle(w / 2, h / 2, h - RY(8), COLORS.White)
	end
end

function UI.AddGrid(parent, columns)
	local grid = parent:Add("DPanel")
	grid:Dock(TOP)
	grid:DockMargin(0, 0, 0, RY(20))
	grid:SetPaintBackground(false)
	grid.items = {}
	grid.PerformLayout = function(self, w)
		local gap, height = RY(GAP), RY(BUTTON_HEIGHT)
		local width = (w - gap * (columns - 1)) / columns

		for i, item in ipairs(self.items) do
			item:SetPos((i - 1) % columns * (width + gap), math.floor((i - 1) / columns) * (height + gap))
			item:SetSize(width, height)
		end

		self:SetTall(math.ceil(#self.items / columns) * (height + gap) - gap)
	end

	return grid
end

function UI.AddChoice(grid, label, isActive, onClick, textColor)
	local button = grid:Add("Aeris:Button")
	button:SetText("")
	button.Paint = function(self, w, h)
		local active = isActive()
		local background = active and COLORS.Accent or self:IsHovered() and COLORS.Track or COLORS.Card
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, background)
		draw.SimpleText(
			label, Aeris:Font(17, "Bold"), RY(14), h / 2, active and COLORS.White or textColor or COLORS.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end
	button.DoClick = onClick
	table.insert(grid.items, button)

	return button
end

function UI.AddTextButton(parent, label, primary)
	local button = parent:Add("Aeris:Button")
	button:SetText("")
	button.Paint = function(self, w, h)
		local idle = primary and COLORS.AccentDark or COLORS.Card
		local hovered = primary and COLORS.Accent or COLORS.Track
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, self:IsHovered() and hovered or idle)
		draw.SimpleText(
			label, Aeris:Font(17, "Bold"), w / 2, h / 2, primary and COLORS.White or COLORS.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)
	end

	return button
end

function UI.AddIconButton(parent, icon, size, iconSize)
	local button = parent:Add("Aeris:Button")
	button:SetText("")
	button:SetSize(size, size)
	button.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		RNDX.Draw(RY(8), 0, 0, w, h, self:IsHovered() and COLORS.Off or COLORS.Track)
		RNDX.DrawMaterial(
			0, (w - iconSize) / 2, (h - iconSize) / 2, iconSize, iconSize, COLORS.Text, Argon:Material(icon)
		)
	end

	return button
end

function UI.AddFooterButton(page, label, onClick)
	local button = UI.AddTextButton(page.Footer, label)
	button:Dock(RIGHT)
	button:DockMargin(RY(GAP), RY(16), 0, RY(20))
	button:SetWide(RY(166))
	button.DoClick = onClick

	return button
end

function UI.AddReset(page, onClick)
	local button = UI.AddFooterButton(page, "Par défaut", onClick)
	button.ClickSound = "common_reset"
end

function UI.AddNavButton(sidebar, page, isActive)
	local button = sidebar:Add("Aeris:Button")
	button:Dock(TOP)
	button:DockMargin(RY(14), 0, RY(14), RY(6))
	button:SetTall(RY(NAV_HEIGHT))
	button:SetText("")
	button.ClickSound = "common_tab"
	button.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		local active = isActive and isActive() or false
		local color = active and COLORS.AccentDark or COLORS.White
		local size = RY(page.iconSize or ICON_SIZE)

		if active or self:IsHovered() then
			RNDX.Draw(RY(14), 0, 0, w, h, active and COLORS.White or NAV_HOVER)
		end

		RNDX.DrawMaterial(0, RY(28) - size / 2, (h - size) / 2, size, size, color, Argon:Material(page.icon))
		draw.SimpleText(
			page.name, Aeris:Font(18, "Bold"), RY(54), h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end

	return button
end

function UI.AddSidebar(frame, title)
	local sidebar = frame:Add("DPanel")
	sidebar:Dock(LEFT)
	sidebar:DockPadding(0, RY(SIDEBAR_HEADER), 0, RY(14))
	sidebar:SetWide(RY(SIDEBAR_WIDTH))
	sidebar.Paint = function(_, w, h)
		local RNDX = Argon.RNDX
		local corners = RNDX.NO_TR + RNDX.NO_BR
		RNDX.Draw(RY(RADIUS), 0, 0, w, h, SIDEBAR_COLOR, corners)
		RNDX.DrawMaterial(
			RY(RADIUS), 0, 0, w, h, SIDEBAR_SHADE, Argon:Material("vgui/gradient-d"), corners
		)
		draw.SimpleText(title, Aeris:Font(30, "Bold"), RY(24), RY(26), COLORS.White)

		surface.SetDrawColor(NAV_LINE)
		surface.DrawRect(RY(24), h - RY(NAV_HEIGHT + 30), w - RY(48), math.max(1, RY(2)))
	end

	return sidebar
end

function UI.ScrollSpace()
	return RY(SCROLLBAR_GAP + SCROLLBAR_WIDTH)
end

function UI.AddScroll(parent)
	local content = parent:Add("DScrollPanel")
	content:SetPaintBackground(false)

	local bar = content:GetVBar()
	bar:SetWide(RY(SCROLLBAR_WIDTH))
	bar:SetHideButtons(true)
	bar.Paint = function(_, w, h)
		Argon.RNDX.Draw(w / 2, 0, 0, w, h, COLORS.Track)
	end
	bar.btnGrip.Paint = function(_, w, h)
		Argon.RNDX.Draw(w / 2, 0, 0, w, h, COLORS.Accent)
	end

	content.PerformLayout = function(self)
		self:PerformLayoutInternal()
		self:GetCanvas():DockPadding(0, 0, RY(SCROLLBAR_GAP + (bar.Enabled and 0 or SCROLLBAR_WIDTH)), 0)
	end

	Aeris.SetupSmoothScroll(content, bar)

	return content
end

local function AddCloseButton(frame)
	local size = RY(40)
	local close = UI.AddIconButton(frame, "aeris/close_icon.png", size, RY(16))
	close:SetPos(frame:GetWide() - size - RY(PADDING), RY(PADDING))
	close.ClickSound = false
	close.DoClick = function()
		frame:Close()
	end
	frame.CloseButton = close
end

local function CloseFrame(frame)
	if frame.bClosing then return end

	frame.bClosing = true
	frame:SetMouseInputEnabled(false)
	frame:SetKeyboardInputEnabled(false)
	frame:AlphaTo(0, FADE_TIME, 0, function()
		if IsValid(frame) then frame:Remove() end
	end)
end

local function ThinkFrame(frame)
	local escape = input.IsKeyDown(KEY_ESCAPE)
	local pressed = escape and not frame.escapeHeld
	frame.escapeHeld = escape

	if IsValid(Aeris.Modals.vMainMenu) or IsValid(frame.Capture) then
		frame.CloseCooldown = CurTime() + ESCAPE_DELAY

		return
	end

	if not pressed or frame.CloseCooldown > CurTime() then return end

	frame:Close()
	gui.HideGameUI()
end

function UI.CreateFrame(width, height)
	local frame = vgui.Create("Aeris:Frame")
	frame:SetSize(width, height)
	frame:MakePopup()
	frame:SetAlpha(0)
	frame:AlphaTo(255, FADE_TIME)
	frame.escapeHeld = true
	frame.Close = CloseFrame
	frame.Think = ThinkFrame
	frame.Paint = function(_, w, h)
		Argon.RNDX.Draw(RY(RADIUS), 0, 0, w, h, COLORS.Background)
	end
	frame.PaintOver = function(_, w, h)
		Argon.RNDX.DrawOutlined(RY(RADIUS), 0, 0, w, h, COLORS.White, RY(3))
	end
	AddCloseButton(frame)

	return frame
end

