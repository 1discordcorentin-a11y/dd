-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/za_ui.lua
Aeris.ZA.UI = Aeris.ZA.UI or {}

local UI = Aeris.ZA.UI
local RNDX = setmetatable({}, {__index = function(_, key) return Argon.RNDX[key] end})
local HOVER_SPEED = 12
local THUMB_PATH = "materials/aeris/createur_za/vignettes/"
local ICON_PATH = "materials/aeris/createur_za/icones/"
local SLIDER_H = 46
local SWATCH_COLUMNS = 9
local MIN_FONT_PIXELS = 12
local REFERENCE_H = 1080
local NAME_SIZE = 16

UI.Colors = {
	Panel = Color(252, 254, 255, 246),
	Card = Color(238, 245, 253),
	CardHover = Color(219, 234, 252),
	Brand = Color(26, 117, 234),
	BrandHover = Color(58, 142, 248),
	Text = Color(16, 32, 68),
	Soft = Color(92, 111, 140),
	Track = Color(215, 226, 240),
	Danger = Color(222, 62, 68),
	DangerHover = Color(240, 92, 97),
	Shadow = Color(4, 14, 38, 90),
	Dark = Color(11, 28, 64, 205),
	DarkHover = Color(26, 52, 104, 225),
	Line = Color(11, 34, 82, 20)
}

local COLORS = UI.Colors
local materials = {}

local function getImage(path)
	if not materials[path] then materials[path] = Material(path, "smooth mips") end

	return materials[path]
end

function UI.Icon(name)
	return getImage(ICON_PATH .. name .. ".png")
end

function UI.Thumb(name)
	return getImage(THUMB_PATH .. name .. ".png")
end

function UI.GetModelThumb(model)
	if not string.StartsWith(model, Aeris.ZA.MODELS) then return end

	local id = string.gsub(string.StripExtension(string.GetFileFromFilename(model)), "^p[12]_", "")

	return Aeris.ZA.ITEM_BY_ID[id] and UI.Thumb(id)
end

function UI.Font(size, weight)
	return Aeris:Font(math.max(size, math.ceil(MIN_FONT_PIXELS * REFERENCE_H / ScrH())), weight or "Medium")
end

function UI.Text(text, size, weight, x, y, color, alignX, alignY)
	return draw.SimpleText(text, UI.Font(size, weight), x, y, color or COLORS.Text, alignX or TEXT_ALIGN_LEFT,
		alignY or TEXT_ALIGN_CENTER)
end

function UI.Click()
	surface.PlaySound("garrysmod/ui_click.wav")
end

local function updateHover(panel)
	panel.hover = Lerp(math.min(1, RealFrameTime() * HOVER_SPEED), panel.hover or 0, panel:IsHovered() and 1 or 0)

	return panel.hover
end

function UI.Panel(parent, x, y, w, h)
	local panel = vgui.Create("DPanel", parent)
	panel:SetPos(x, y)
	panel:SetSize(w, h)
	panel.Paint = function(_, width, height)
		RNDX.DrawShadows(RY(26), 0, 0, width, height, COLORS.Shadow, RY(8), RY(20))
		RNDX.Draw(RY(26), 0, 0, width, height, COLORS.Panel)
	end

	return panel
end

function UI.Button(parent, options)
	local button = vgui.Create("DButton", parent)
	button:SetText("")
	button:SetSize(options.w, options.h)
	button.options = options
	if options.tip then button:SetTooltip(options.tip) end
	button.Paint = function(self, w, h)
		local hover = updateHover(self)
		local isActive = options.isActive and options.isActive()
		local isEnabled = not options.isEnabled or options.isEnabled()
		local base = isActive and COLORS.Brand or options.color or COLORS.Dark
		local over = isActive and COLORS.BrandHover or options.hover or COLORS.DarkHover
		local radius = options.radius or h / 2
		surface.SetAlphaMultiplier(isEnabled and 1 or 0.4)
		RNDX.Draw(radius, 0, 0, w, h, base:Lerp(over, hover))
		local text = isActive and color_white or options.text or color_white
		local textW = options.label and UI.GetWidth(options.label, options.size or 20, "SemiBold") or 0
		local iconSize = options.icon and (options.iconSize or RY(24)) or 0
		local gap = options.icon and options.label and RY(10) or 0
		local x = (w - textW - iconSize - gap) / 2
		if options.icon then
			RNDX.DrawMaterial(0, x, (h - iconSize) / 2, iconSize, iconSize, text, UI.Icon(options.icon))
		end
		if options.label then
			UI.Text(options.label, options.size or 20, "SemiBold", x + iconSize + gap, h / 2, text)
		end
		surface.SetAlphaMultiplier(1)

		return true
	end
	button.DoClick = function()
		if options.isEnabled and not options.isEnabled() then return end

		UI.Click()
		options.click()
	end

	return button
end

function UI.GetWidth(text, size, weight)
	surface.SetFont(UI.Font(size, weight))

	return (surface.GetTextSize(text))
end

function UI.Scroll(parent, x, y, w, h)
	local scroll = vgui.Create("DScrollPanel", parent)
	scroll:SetPos(x, y)
	scroll:SetSize(w, h)
	local bar = scroll:GetVBar()
	bar:SetWide(RY(6))
	bar:SetHideButtons(true)
	bar.Paint = function(_, width, height) RNDX.Draw(width / 2, 0, 0, width, height, COLORS.Card) end
	bar.btnGrip.Paint = function(_, width, height) RNDX.Draw(width / 2, 0, 0, width, height, COLORS.Track) end

	return scroll
end

local function dock(parent, class, height, top)
	local panel = vgui.Create(class, parent)
	panel:Dock(TOP)
	panel:SetTall(height)
	panel:DockMargin(0, top or 0, RY(14), 0)

	return panel
end
UI.Dock = dock

function UI.Section(parent, title, top)
	local panel = dock(parent, "DPanel", RY(34), RY(top or 14))
	panel.Paint = function(_, _, h) UI.Text(title, 21, "Bold", 0, h / 2, COLORS.Text) end

	return panel
end

function UI.Slider(parent, options)
	local min, max = options.min or -1, options.max or 1
	local panel = dock(parent, "DButton", RY(SLIDER_H), RY(4))
	panel:SetText("")
	panel:SetCursor("sizewe")
	panel.OnMousePressed = function(self, code)
		if code == MOUSE_RIGHT and options.default then
			options.set(options.default)
			options.commit()

			return
		end
		self.isDragging = true
		self:MouseCapture(true)
		self:OnCursorMoved(self:ScreenToLocal(gui.MousePos()))
	end
	panel.OnMouseReleased = function(self)
		if not self.isDragging then return end

		self.isDragging = false
		self:MouseCapture(false)
		options.commit()
	end
	panel.OnCursorMoved = function(self, x)
		if not self.isDragging then return end

		local knob = RY(10)
		local part = math.Clamp((x - knob) / (self:GetWide() - knob * 2), 0, 1)
		local value = min + (max - min) * part
		if options.default and math.abs(value - options.default) < (max - min) * 0.02 then value = options.default end
		options.set(value)
	end
	panel.Paint = function(self, w, h)
		local value = options.get()
		local knob, lineY = RY(10), h - RY(13)
		local part = math.Clamp((value - min) / (max - min), 0, 1)
		local x = knob + (w - knob * 2) * part
		local start = options.default and knob + (w - knob * 2) * (options.default - min) / (max - min) or knob
		UI.Text(options.name, 19, "Medium", 0, RY(13), COLORS.Text)
		local label = options.format and options.format(value) or tostring(math.Round((value - (options.default or min))
			/ (max - min) * (options.default == 0 and 200 or 100)))
		UI.Text(label, 18, "SemiBold", w, RY(13), COLORS.Soft, TEXT_ALIGN_RIGHT)
		if options.paint then
			options.paint(knob, lineY - RY(5), w - knob * 2, RY(10))
		else
			RNDX.Draw(RY(3), knob, lineY - RY(3), w - knob * 2, RY(6), COLORS.Track)
			RNDX.Draw(RY(3), math.min(start, x), lineY - RY(3), math.abs(x - start), RY(6), COLORS.Brand)
		end
		local size = RY(18 + 3 * updateHover(self))
		RNDX.DrawCircle(x, lineY, size + RY(5), color_white)
		RNDX.DrawCircle(x, lineY, size - RY(3), options.knob and options.knob() or COLORS.Brand)

		return true
	end

	return panel
end

function UI.Choices(parent, options)
	local height, gap = RY(40), RY(8)
	local columns = options.columns or #options.items
	local rows = math.ceil(#options.items / columns)
	local panel = dock(parent, "DPanel", rows * (height + gap) - gap, RY(4))
	panel.Paint = nil
	for i, item in ipairs(options.items) do
		local button = UI.Button(panel, {
			w = 10, h = height, label = item.name, size = 18, radius = RY(12), color = COLORS.Card, hover = COLORS.CardHover,
			text = COLORS.Text,
			isActive = function() return options.get() == item.key end,
			click = function()
				options.set(item.key)
				options.commit()
			end
		})
		button.index = i - 1
	end
	panel.PerformLayout = function(self, w)
		local width = (w - gap * (columns - 1)) / columns
		for _, button in ipairs(self:GetChildren()) do
			button:SetPos(button.index % columns * (width + gap), math.floor(button.index / columns) * (height + gap))
			button:SetSize(width, height)
		end
	end

	return panel
end

local function drawCard(self, w, h, isActive)
	local hover = updateHover(self)
	RNDX.Draw(RY(14), 0, 0, w, h, COLORS.Card:Lerp(COLORS.CardHover, hover))
	if isActive then RNDX.DrawOutlined(RY(14), 0, 0, w, h, COLORS.Brand, RY(3)) end
end

function UI.Grid(parent, options)
	local columns, gap = options.columns or 4, RY(8)
	local nameH = options.hasNames == false and 0 or RY(42)
	local panel = dock(parent, "DPanel", 10, RY(4))
	panel.Paint = nil
	for i, item in ipairs(options.items) do
		local card = vgui.Create("DButton", panel)
		card:SetText("")
		card.index = i - 1
		card.Paint = function(self, w, h)
			drawCard(self, w, h, options.get() == item.key)
			if item.paint then
				item.paint(w, h - nameH)
			elseif item.image then
				local size = math.min(w, h - nameH) - RY(6)
				RNDX.DrawMaterial(RY(10), (w - size) / 2, RY(4), size, size, color_white, UI.Thumb(item.image))
			end
			if nameH > 0 then
				local lines = UI.Wrap(item.name, NAME_SIZE, w - RY(8))
				for line, text in ipairs(lines) do
					UI.Text(text, NAME_SIZE, "Medium", w / 2, h - nameH / 2 + (line - (#lines + 1) / 2) * RY(17), COLORS.Text,
						TEXT_ALIGN_CENTER)
				end
			end

			return true
		end
		card.DoClick = function()
			UI.Click()
			options.set(item.key)
			options.commit()
		end
	end
	panel.PerformLayout = function(self, w)
		local width = math.floor((w - gap * (columns - 1)) / columns)
		local height = (options.ratio or 1) * width + nameH
		for _, card in ipairs(self:GetChildren()) do
			card:SetPos(card.index % columns * (width + gap), math.floor(card.index / columns) * (height + gap))
			card:SetSize(width, height)
		end
		self:SetTall(math.ceil(#options.items / columns) * (height + gap) - gap)
	end

	return panel
end

local wrapped = {}

function UI.Wrap(text, size, width)
	local key = text .. size .. math.floor(width)
	if wrapped[key] then return wrapped[key] end

	local lines, line = {}, ""
	for word in string.gmatch(text, "%S+") do
		local try = line == "" and word or line .. " " .. word
		if line ~= "" and UI.GetWidth(try, size, "Medium") > width then
			lines[#lines + 1] = line
			line = word
		else
			line = try
		end
	end
	lines[#lines + 1] = line
	wrapped[key] = lines

	return lines
end

local function addColorSliders(parent, options)
	local function read()
		local color = options.get()
		local hue, saturation, value = ColorToHSV(Color(color[1], color[2], color[3]))

		return parent.hue or hue, saturation, value
	end
	local function write(hue, saturation, value)
		parent.hue = hue
		local color = HSVToColor(hue, saturation, value)
		options.set({math.Round(color.r), math.Round(color.g), math.Round(color.b)})
	end
	local function paintSteps(getColor)
		return function(x, y, w, h)
			local steps = 24
			for i = 0, steps - 1 do
				local flags = RNDX.NO_TL + RNDX.NO_TR + RNDX.NO_BL + RNDX.NO_BR
				if i == 0 then flags = RNDX.NO_TR + RNDX.NO_BR end
				if i == steps - 1 then flags = RNDX.NO_TL + RNDX.NO_BL end
				RNDX.Draw(h / 2, x + w * i / steps, y, math.ceil(w / steps) + 1, h, getColor((i + 0.5) / steps), flags)
			end
		end
	end
	local function knob()
		local color = options.get()

		return Color(color[1], color[2], color[3])
	end
	UI.Slider(parent, {
		name = "Teinte", min = 0, max = 359, knob = knob, commit = options.commit,
		get = function() return (read()) end,
		set = function(new)
			local _, saturation, value = read()
			write(new, saturation, value)
		end,
		paint = paintSteps(function(part) return HSVToColor(part * 359, 0.75, 0.9) end)
	})
	UI.Slider(parent, {
		name = "Intensité", min = 0, max = 1, knob = knob, commit = options.commit,
		get = function() return select(2, read()) end,
		set = function(new)
			local hue, _, value = read()
			write(hue, new, value)
		end,
		paint = paintSteps(function(part)
			local hue, _, value = read()

			return HSVToColor(hue, part, value)
		end)
	})
	UI.Slider(parent, {
		name = "Clarté", min = 0.05, max = 1, knob = knob, commit = options.commit,
		get = function() return select(3, read()) end,
		set = function(new)
			local hue, saturation = read()
			write(hue, saturation, new)
		end,
		paint = paintSteps(function(part)
			local hue, saturation = read()

			return HSVToColor(hue, saturation, part)
		end)
	})
end

local function isSame(a, b)
	return a[1] == b.r and a[2] == b.g and a[3] == b.b
end

function UI.Swatches(parent, options)
	local size, gap = RY(38), RY(8)
	local total = #options.palette + (options.isFixed and 0 or 1)
	local rows = math.ceil(total / SWATCH_COLUMNS)
	local panel = dock(parent, "DPanel", rows * (size + gap), RY(6))
	panel.Paint = nil
	local extra = dock(parent, "DPanel", 0, 0)
	extra.Paint = nil
	for i = 1, total do
		local color = options.palette[i]
		local button = vgui.Create("DButton", panel)
		button:SetText("")
		button:SetSize(size, size)
		button:SetPos((i - 1) % SWATCH_COLUMNS * (size + gap), math.floor((i - 1) / SWATCH_COLUMNS) * (size + gap))
		if not color then button:SetTooltip("Couleur libre") end
		button.Paint = function(self, w, h)
			local isActive = color and isSame(options.get(), color)
			local diameter = w - RY(6) + RY(3) * updateHover(self)
			if color then
				RNDX.DrawCircle(w / 2, h / 2, diameter, color)
				RNDX.DrawCircleOutlined(w / 2, h / 2, diameter, COLORS.Line, RY(1))
			else
				RNDX.DrawMaterial(diameter / 2, (w - diameter) / 2, (h - diameter) / 2, diameter, diameter, color_white,
					UI.Icon("roue"))
			end
			if isActive then RNDX.DrawCircleOutlined(w / 2, h / 2, w, COLORS.Brand, RY(3)) end

			return true
		end
		button.DoClick = function()
			UI.Click()
			if color then
				extra.hue = nil
				options.set({color.r, color.g, color.b})
				options.commit()

				return
			end
			extra.isOpen = not extra.isOpen
			extra:Clear()
			if extra.isOpen then addColorSliders(extra, options) end
			extra:SetTall(extra.isOpen and RY(SLIDER_H + 4) * 3 + RY(6) or 0)
		end
	end

	return panel
end

function UI.Entry(parent, options)
	local panel = dock(parent, "DTextEntry", RY(50), RY(4))
	panel:SetFont(UI.Font(21, "Medium"))
	panel:SetText(options.get())
	panel:SetUpdateOnType(true)
	panel.OnValueChange = function(_, value) options.set(value) end
	panel.OnLoseFocus = function(self)
		options.commit()
		hook.Run("OnTextEntryLoseFocus", self)
	end
	panel.Paint = function(self, w, h)
		RNDX.Draw(RY(14), 0, 0, w, h, COLORS.Card)
		if self:HasFocus() then RNDX.DrawOutlined(RY(14), 0, 0, w, h, COLORS.Brand, RY(2)) end
		self:DrawTextEntryText(COLORS.Text, COLORS.BrandHover, COLORS.Text)
	end

	return panel
end

