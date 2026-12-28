-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/client/commands.lua
local StaffMenu = Aeris.StaffMenu
local CFG = StaffMenu.Config
local UI = Aeris.Settings.UI
local COLORS = UI.Colors

local LIST_WIDTH = 270
local GROUP_HEIGHT = 44
local GAP = 24
local TITLE_HEIGHT = 74
local COLUMNS = 3
local BUTTON_HEIGHT = 38
local BUTTON_GAP = 8
local ROW_PADDING = 18
local SECTION_WIDTH = 0.28

local DANGER = Color(196, 44, 52)
local DANGER_TINT = Color(253, 233, 234)
local GIVE = Color(22, 118, 62)
local GIVE_TINT = Color(226, 246, 233)

local FOLDED_ACCENTS = {
	["\195\128"] = "a", ["\195\137"] = "e", ["\195\160"] = "a", ["\195\162"] = "a", ["\195\167"] = "c",
	["\195\168"] = "e", ["\195\169"] = "e", ["\195\170"] = "e", ["\195\174"] = "i", ["\195\180"] = "o",
	["\195\187"] = "u"
}

function StaffMenu:CanTarget(argument, target)
	local ply = LocalPlayer()
	if not IsValid(target) or not target:sam_get_nwvar("is_authed") then return false end
	if argument.cant_target_self and target == ply then return false end

	return argument.allow_higher_target == true or (argument.can_target or ply.CanTarget)(ply, target)
end

function StaffMenu:GetPlayersSignature()
	local parts = {}
	for i, ply in ipairs(player.GetAll()) do
		parts[i] = ply:UserID() .. ply:GetUserGroup() .. ply:Nick()
			.. tostring(ply:sam_get_nwvar("is_authed"))
	end

	return table.concat(parts, "\n")
end

function StaffMenu:GetPlayerItems(argument)
	local items = {}
	for _, ply in ipairs(player.GetAll()) do
		if not argument or self:CanTarget(argument, ply) then
			items[#items + 1] = {
				value = ply,
				label = ply:Nick(),
				sub = ply:GetUserGroup(),
				search = ply:SteamName() .. " " .. ply:SteamID() .. " " .. (ply:SteamID64() or "")
			}
		end
	end

	table.sort(items, function(a, b) return string.lower(a.label) < string.lower(b.label) end)

	return items
end

function StaffMenu:GetCommandLabel(command)
	return CFG.Labels[command.name] or command.name
end

function StaffMenu:GetCommandHelp(command)
	local name = "!" .. command.name
	if not command.help or not string.StartsWith(command.category, "Aeris") then return name end

	return name .. " · " .. command.help
end

function StaffMenu:GetCommands()
	local available = {}
	for _, command in ipairs(sam.command.get_commands()) do
		if not command.menu_hide and self:CanRun(LocalPlayer(), command) then
			available[command.name] = command
		end
	end

	return available
end

local function PickCommands(names, available, accepts, keepGaps)
	local commands = {}
	local count = 0

	for _, name in ipairs(names) do
		local command = available[name]
		available[name] = nil
		if command and accepts(command) then
			count = count + 1
			commands[#commands + 1] = command
		elseif keepGaps then
			commands[#commands + 1] = false
		end
	end

	return commands, count
end

local function AddSection(group, name, commands, count)
	if count == 0 then return end

	group.count = group.count + count
	group.sections[#group.sections + 1] = {name = name, commands = commands}
end

function StaffMenu:GetCommandGroups(accepts)
	local available = self:GetCommands()
	local groups = {}

	for _, info in ipairs(CFG.Groups) do
		local group = {name = info.name, count = 0, sections = {}}
		for _, section in ipairs(info.sections) do
			local commands, count = PickCommands(section.commands, available, function(command)
				return accepts(command, info.name .. " " .. section.name)
			end, info.aligned)
			AddSection(group, section.name, commands, count)
		end
		if group.count > 0 then groups[#groups + 1] = group end
	end

	local others = {}
	for name, command in SortedPairs(available) do
		others[command.category] = others[command.category] or {}
		table.insert(others[command.category], name)
	end

	for category, names in SortedPairs(others) do
		local group = {name = category, count = 0, sections = {}}
		local commands, count = PickCommands(names, available, function(command) return accepts(command, category) end)
		AddSection(group, nil, commands, count)
		if group.count > 0 then groups[#groups + 1] = group end
	end

	return groups
end

local function GetButtonColors(command)
	if CFG.Dangerous[command.name] then return DANGER, DANGER_TINT end
	if CFG.Gives[command.name] then return GIVE, GIVE_TINT end

	return COLORS.Text, COLORS.Background
end

local function AddCommandButton(row, command, isShort, onClick)
	local label = isShort and CFG.ShortLabels[command.name] or StaffMenu:GetCommandLabel(command)
	local color, tint = GetButtonColors(command)

	local button = row:Add("Aeris:Button")
	button:SetText("")
	button.CommandHelp = StaffMenu:GetCommandLabel(command) .. " · " .. StaffMenu:GetCommandHelp(command)
	button.Paint = function(self, w, h)
		local isHovered = self:IsHovered()
		local font = Aeris:Font(16, "Bold")
		Argon.RNDX.Draw(RY(10), 0, 0, w, h, isHovered and COLORS.Accent or tint)
		draw.SimpleText(
			StaffMenu.Ellipsis(label, font, w - RY(12)), font, w / 2, h / 2, isHovered and COLORS.White or color,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)
	end
	button.DoClick = function()
		onClick(command)
	end

	return button
end

local function LayoutSection(row, w)
	local gap, height = RY(BUTTON_GAP), RY(BUTTON_HEIGHT)
	local left = RY(ROW_PADDING) + (row.sectionName and math.floor(w * SECTION_WIDTH) or 0)
	local width = (w - left - RY(ROW_PADDING) - gap * (COLUMNS - 1)) / COLUMNS

	for i, button in pairs(row.buttons) do
		local column, line = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
		button:SetPos(left + column * (width + gap), gap + line * (height + gap))
		button:SetSize(width, height)
	end
end

local function AddSectionRow(card, section, onClick)
	local lines = math.ceil(#section.commands / COLUMNS)
	local row = UI.AddRow(card, lines * (BUTTON_HEIGHT + BUTTON_GAP) + BUTTON_GAP)
	row.sectionName = section.name
	row.buttons = {}
	row.PerformLayout = LayoutSection
	row.Paint = function(self, w, h)
		UI.PaintLine(self, w)
		if not section.name then return end

		local font = Aeris:Font(16, "Bold")
		draw.SimpleText(
			StaffMenu.Ellipsis(section.name, font, w * SECTION_WIDTH - RY(BUTTON_GAP)), font, RY(ROW_PADDING), h / 2,
			COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end

	for i, command in ipairs(section.commands) do
		if command then row.buttons[i] = AddCommandButton(row, command, section.name ~= nil, onClick) end
	end
end

function StaffMenu:AddCommandCard(scroll, group, onClick)
	local card = UI.AddCard(scroll)
	for _, section in ipairs(group.sections) do
		AddSectionRow(card, section, onClick)
	end
end

local function FoldText(text)
	return (string.gsub(string.lower(text), "\195[\128-\191]", FOLDED_ACCENTS))
end

local function MatchesCommand(command, context, search)
	local text = table.concat({
		command.name, StaffMenu:GetCommandLabel(command), command.help or "", table.concat(command.aliases, " "), context
	}, " ")

	return string.find(FoldText(text), search, 1, true) ~= nil
end

local function AddGroupButton(scroll, page, group)
	local button = scroll:Add("Aeris:Button")
	button:Dock(TOP)
	button:DockMargin(0, 0, 0, RY(4))
	button:SetTall(RY(GROUP_HEIGHT))
	button:SetText("")
	button.ClickSound = "common_tab"
	button.Paint = function(self, w, h)
		local isSelected = page.Search == "" and StaffMenu.CommandGroup == group.name
		if isSelected or self:IsHovered() then
			Argon.RNDX.Draw(RY(10), 0, 0, w, h, isSelected and COLORS.Accent or COLORS.Track)
		end

		draw.SimpleText(
			group.name, Aeris:Font(17, "Bold"), RY(14), h / 2, isSelected and COLORS.White or COLORS.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
		draw.SimpleText(
			group.count, Aeris:Font(15, "Medium"), w - RY(14), h / 2, isSelected and COLORS.White or COLORS.Muted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
		)
	end
	button.DoClick = function()
		StaffMenu.CommandGroup = group.name
		page.Entry:SetText("")
		page.Search = ""
		StaffMenu:ShowCommands(page)
	end
end

local function GetShownGroups(page)
	if page.Search ~= "" then
		return StaffMenu:GetCommandGroups(function(command, context)
			return MatchesCommand(command, context, page.Search)
		end)
	end

	for _, group in ipairs(page.Groups) do
		if group.name == StaffMenu.CommandGroup then return {group} end
	end

	return {}
end

local function PaintCommands(body, w)
	local isSearch = body.Search ~= ""
	local title = isSearch and "Résultats de la recherche" or StaffMenu.CommandGroup or "Aucune commande"
	local hint = "Choisissez une action · en rouge : confirmation demandée"
	if isSearch and body.IsEmpty then hint = "Aucune commande ne correspond" end

	local hovered = vgui.GetHoveredPanel()
	if IsValid(hovered) and hovered.CommandHelp then hint = hovered.CommandHelp end

	local font = Aeris:Font(15, "Medium")
	draw.SimpleText(title, Aeris:Font(24, "Bold"), 0, 0, COLORS.Text)
	draw.SimpleText(StaffMenu.Ellipsis(hint, font, w), font, 0, RY(32), COLORS.Muted)
end

function StaffMenu:ShowCommands(page)
	page.Body:Clear()

	local groups = GetShownGroups(page)
	local body = page.Body:Add("DPanel")
	body:Dock(FILL)
	body.Search = page.Search
	body.IsEmpty = #groups == 0
	body.Paint = PaintCommands

	local scroll = UI.AddScroll(body)
	scroll:Dock(FILL)
	scroll:DockMargin(0, RY(TITLE_HEIGHT), 0, 0)

	for _, group in ipairs(groups) do
		if page.Search ~= "" then UI.AddSection(scroll, group.name) end
		self:AddCommandCard(scroll, group, function(command)
			self:FillForm(page.Body, command, nil, function() self:ShowCommands(page) end)
		end)
	end
end

function StaffMenu:FillCommands(page)
	local left = page.Content:Add("DPanel")
	left:Dock(LEFT)
	left:DockMargin(0, 0, RY(GAP) - UI.ScrollSpace(), 0)
	left:SetWide(RY(LIST_WIDTH) + UI.ScrollSpace())
	left:SetPaintBackground(false)

	page.Body = page.Content:Add("DPanel")
	page.Body:Dock(FILL)
	page.Body:SetPaintBackground(false)
	page.Search = ""
	page.Entry = StaffMenu.AddEntry(left, "Rechercher…", function(text)
		page.Search = FoldText(text)
		self:ShowCommands(page)
	end).Entry
	page.Groups = self:GetCommandGroups(function() return true end)

	local names = {}
	local scroll = UI.AddScroll(left)
	scroll:Dock(FILL)
	for _, group in ipairs(page.Groups) do
		names[group.name] = true
		AddGroupButton(scroll, page, group)
	end
	if not names[self.CommandGroup] then self.CommandGroup = page.Groups[1] and page.Groups[1].name end

	self:ShowCommands(page)
end

