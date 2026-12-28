-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/client/components.lua
local StaffMenu = Aeris.StaffMenu
local CFG = StaffMenu.Config
local UI = Aeris.Settings.UI
local COLORS = UI.Colors

local ENTRY_HEIGHT = 44
local CHIP_HEIGHT = 34
local CHIP_PADDING = 28
local ROW_HEIGHT = 42
local ROW_GAP = 4
local LIST_HEIGHT = 230
local SEARCH_MIN = 7
local CHECK_DELAY = 0.5
local MESSAGE_TIME = 5
local ELLIPSIS = "…"

local function TextWidth(text, font)
	surface.SetFont(font)

	return (surface.GetTextSize(text))
end

function StaffMenu.Ellipsis(text, font, width)
	if TextWidth(text, font) <= width then return text end

	local length = utf8.len(text) or 0
	while length > 1 do
		length = length - 1
		local short = utf8.sub(text, 1, length) .. ELLIPSIS
		if TextWidth(short, font) <= width then return short end
	end

	return ELLIPSIS
end

function StaffMenu.Notify(text, isError)
	local frame = StaffMenu.Frame
	if IsValid(frame) and not frame.bClosing then
		frame.Message = {text = text, isError = isError, expires = RealTime() + MESSAGE_TIME}

		return
	end

	notification.AddLegacy(text, isError and NOTIFY_ERROR or NOTIFY_HINT, MESSAGE_TIME)
end

function StaffMenu.FormatDuration(minutes)
	if minutes <= 0 then return "Définitif" end

	local parts = {}
	for _, unit in ipairs(CFG.DurationUnits) do
		local count = math.floor(minutes / unit.minutes)
		if count > 0 and #parts < 2 then
			parts[#parts + 1] = count .. " " .. (count > 1 and unit.many or unit.one)
			minutes = minutes - count * unit.minutes
		end
	end

	return #parts > 0 and table.concat(parts, " ") or "Moins d'une minute"
end

function StaffMenu.AddEntry(parent, placeholder, onChange)
	local box = parent:Add("DPanel")
	box:Dock(TOP)
	box:DockMargin(0, 0, UI.ScrollSpace(), RY(10))
	box:SetTall(RY(ENTRY_HEIGHT))

	local entry = box:Add("DTextEntry")
	entry:Dock(FILL)
	entry:DockMargin(RY(14), 0, RY(14), 0)
	entry:SetFont(Aeris:Font(17, "Medium"))
	entry:SetUpdateOnType(true)
	entry:SetDrawLanguageID(false)
	entry.Paint = function(self, w, h)
		if self:GetText() == "" then
			local font = self:GetFont()
			draw.SimpleText(
				StaffMenu.Ellipsis(placeholder, font, w - RY(6)), font, RY(3), h / 2, COLORS.Muted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
			)
		end
		self:DrawTextEntryText(COLORS.Text, COLORS.Accent, COLORS.Text)
	end
	entry.OnValueChange = function(self)
		onChange(string.Trim(self:GetText()))
	end

	box.Entry = entry
	box.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		RNDX.Draw(RY(12), 0, 0, w, h, COLORS.Card)
		if self.Invalid then
			RNDX.DrawOutlined(RY(12), 0, 0, w, h, COLORS.Warning, RY(2))
		elseif entry:HasFocus() then
			RNDX.DrawOutlined(RY(12), 0, 0, w, h, COLORS.Accent, RY(2))
		end
	end

	return box
end

function StaffMenu.AddChips(parent, labels, onClick)
	local layout = parent:Add("DIconLayout")
	layout:Dock(TOP)
	layout:DockMargin(0, 0, UI.ScrollSpace(), RY(10))
	layout:SetSpaceX(RY(8))
	layout:SetSpaceY(RY(8))

	local font = Aeris:Font(15, "Bold")
	for i, label in ipairs(labels) do
		local chip = layout:Add("Aeris:Button")
		chip:SetText("")
		chip:SetSize(TextWidth(label, font) + RY(CHIP_PADDING), RY(CHIP_HEIGHT))
		chip.Paint = function(self, w, h)
			Argon.RNDX.Draw(h / 2, 0, 0, w, h, self:IsHovered() and COLORS.Accent or COLORS.Track)
			draw.SimpleText(
				label, font, w / 2, h / 2, self:IsHovered() and COLORS.White or COLORS.Text,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)
		end
		chip.DoClick = function()
			onClick(i)
		end
	end
end

local function AddChoiceRow(list, item)
	local row = list.Scroll:Add("Aeris:Button")
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, RY(ROW_GAP))
	row:SetTall(RY(ROW_HEIGHT))
	row:SetText("")
	row.Paint = function(self, w, h)
		local selected = list.Selected[item.value]
		local background = selected and COLORS.Accent or self:IsHovered() and COLORS.Track or COLORS.Card
		local subFont = Aeris:Font(14, "Medium")
		local subWidth = item.sub and TextWidth(item.sub, subFont) + RY(12) or 0
		local font = Aeris:Font(16, "Bold")

		Argon.RNDX.Draw(RY(10), 0, 0, w, h, background)
		draw.SimpleText(
			StaffMenu.Ellipsis(item.label, font, w - RY(28) - subWidth), font, RY(14), h / 2,
			selected and COLORS.White or COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
		if not item.sub then return end

		draw.SimpleText(
			item.sub, subFont, w - RY(14), h / 2, selected and COLORS.White or COLORS.Muted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
		)
	end
	row.DoClick = function()
		list:Choose(item.value)
	end
end

local function MatchesSearch(item, search)
	local text = item.label .. " " .. (item.sub or "") .. " " .. (item.search or tostring(item.value))

	return string.find(string.lower(text), search, 1, true) ~= nil
end

local ChoiceList = {}

function ChoiceList:Choose(value)
	if self.options.multi then
		self.Selected[value] = not self.Selected[value] or nil
	else
		self.Selected = {[value] = true}
	end

	self.options.onChange(self.Selected)
end

function ChoiceList:Rebuild()
	local items = self.options.getItems()
	local known = {}
	local shown = 0
	self.Items = items
	self.Scroll:Clear()

	for _, item in ipairs(items) do
		known[item.value] = true
		if shown < CFG.MaxChoices and MatchesSearch(item, self.Search) then
			shown = shown + 1
			AddChoiceRow(self, item)
		end
	end

	self.Shown = shown

	local lost = false
	for value in pairs(self.Selected) do
		if not known[value] then
			self.Selected[value] = nil
			lost = true
		end
	end
	if lost then self.options.onChange(self.Selected) end
end

function ChoiceList:Think()
	local signature = self.options.getSignature
	if not signature or self.nextCheck > RealTime() then return end

	self.nextCheck = RealTime() + CHECK_DELAY
	local current = signature()
	if current == self.signature then return end

	self.signature = current
	self:Rebuild()
end

function StaffMenu.AddChoiceList(parent, options)
	local list = parent:Add("DPanel")
	list:SetPaintBackground(false)
	list.options = options
	list.Selected = {}
	list.Search = ""
	list.nextCheck = RealTime() + CHECK_DELAY
	list.signature = options.getSignature and options.getSignature()
	list.Choose = ChoiceList.Choose
	list.Rebuild = ChoiceList.Rebuild
	list.Think = ChoiceList.Think

	if options.fill or #options.getItems() >= SEARCH_MIN then
		StaffMenu.AddEntry(list, "Rechercher…", function(text)
			list.Search = string.lower(text)
			list:Rebuild()
		end)
	end

	list.Scroll = UI.AddScroll(list)
	list.Scroll:Dock(FILL)
	list.Scroll.PaintOver = function(_, _, h)
		if list.Shown > 0 then return end

		draw.SimpleText(
			options.empty or "Aucun résultat", Aeris:Font(16, "Medium"), RY(4), math.min(h / 2, RY(20)), COLORS.Muted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end
	list:Rebuild()

	if options.fill then
		list:Dock(FILL)

		return list
	end

	local searchHeight = #list.Items >= SEARCH_MIN and RY(ENTRY_HEIGHT + 10) or 0
	local rows = math.max(1, #list.Items) * RY(ROW_HEIGHT + ROW_GAP)
	list:Dock(TOP)
	list:DockMargin(0, 0, 0, RY(10))
	list:SetTall(searchHeight + math.min(rows, RY(LIST_HEIGHT)))

	return list
end

