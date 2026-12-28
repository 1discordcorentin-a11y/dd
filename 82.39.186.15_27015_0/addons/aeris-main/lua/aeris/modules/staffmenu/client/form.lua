-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/client/form.lua
local StaffMenu = Aeris.StaffMenu
local CFG = StaffMenu.Config
local UI = Aeris.Settings.UI
local COLORS = UI.Colors

local TITLE_HEIGHT = 74
local FOOTER_HEIGHT = 46
local GAP = 10
local MAX_SHOWN_RANGE = 1000000

local DANGER = Color(214, 56, 62)
local DANGER_HOVER = Color(235, 84, 88)

local Fields = {}

local function SanitizeArgument(text)
	return (string.gsub(string.gsub(tostring(text), "\"", "'"), "%c", " "))
end

local function Send(command, arguments)
	local parts = {"sam \"" .. command.name .. "\""}
	for _, argument in ipairs(arguments) do
		parts[#parts + 1] = "\"" .. SanitizeArgument(argument) .. "\""
	end

	local text = table.concat(parts, " ")
	if #text > CFG.MaxCommandLength then
		StaffMenu.Notify("Texte trop long, raccourcissez-le.", true)

		return
	end

	LocalPlayer():ConCommand(text)
	StaffMenu.Notify("Commande envoyée : " .. StaffMenu:GetCommandLabel(command))

	if not CFG.ClosesMenu[command.name] then return end
	if IsValid(StaffMenu.Frame) then StaffMenu.Frame:Close() end
	if IsValid(Aeris.Scoreboard.vMainFrame) then Aeris.Scoreboard:CloseScoreboard() end
end

function StaffMenu:Execute(command, getArguments, confirmation)
	local function execute()
		if not self:CanRun(LocalPlayer(), command) then
			return StaffMenu.Notify("Votre rang ne permet plus cette commande.", true)
		end

		local arguments, reason = getArguments()
		if not arguments then return StaffMenu.Notify(reason, true) end

		Send(command, arguments)
	end

	if not confirmation and not CFG.Dangerous[command.name] then return execute() end

	Aeris.Modals:CreateModal({
		title = "Confirmer",
		content = StaffMenu.Ellipsis(
			self:GetCommandLabel(command) .. (confirmation and " : " .. confirmation or ""),
			Aeris:Font(20, "Bold"), RY(540)
		),
		type = "two-choices",
		confirm = "Confirmer",
		callback = execute
	})
end

function StaffMenu:GetTargetArgument(targets, argument)
	local valid = {}
	for _, target in ipairs(targets) do
		if self:CanTarget(argument, target) then valid[#valid + 1] = target end
	end

	if #valid == 0 or #valid < #targets then return nil, "Un joueur choisi est parti ou n'est plus accessible." end
	if #valid == 1 and not valid[1]:IsBot() then return valid[1]:SteamID() end
	if #valid > 1 and #valid == #self:GetPlayerItems(argument) then return "*" end

	for i, target in ipairs(valid) do
		valid[i] = target:EntIndex()
	end

	return "#" .. table.concat(valid, ",")
end

local function GetArgumentLabel(argument)
	local label = CFG.Arguments[argument.hint or argument.name] or argument.hint or argument.name

	return argument.optional and label .. " (facultatif)" or label
end

local function AddTextField(form, index, placeholder, validate)
	local box
	box = StaffMenu.AddEntry(form.Scroll, placeholder, function(text)
		form.Values[index] = validate(text)
		box.Invalid = text ~= "" and form.Values[index] == nil
	end)
	box.Entry.OnEnter = function()
		form:Submit()
	end
	form.Values[index] = validate("")

	return box
end

local function AddChoiceField(form, index, argument, items)
	form.Values[index] = argument.optional and "" or nil

	StaffMenu.AddChoiceList(form.Scroll, {
		getItems = function() return items end,
		onChange = function(selected)
			form.Values[index] = next(selected) or argument.optional and "" or nil
		end
	})
end

local function PassesCheck(argument, value)
	return not argument.check or argument.check(value, LocalPlayer())
end

function Fields.player(form, index, argument)
	form.Values[index] = argument.optional and "" or nil

	StaffMenu.AddChoiceList(form.Scroll, {
		multi = not argument.single_target,
		empty = "Aucun joueur accessible",
		getItems = function() return StaffMenu:GetPlayerItems(argument) end,
		getSignature = function() return StaffMenu:GetPlayersSignature() end,
		onChange = function(selected)
			local targets = table.GetKeys(selected)
			form.Targets = targets
			form.Values[index] = #targets > 0 and function()
				return StaffMenu:GetTargetArgument(targets, argument)
			end or argument.optional and "" or nil
		end
	})
end

function Fields.rank(form, index, argument)
	local items = {}
	for name in SortedPairsByMemberValue(sam.ranks.get_ranks(), "immunity", true) do
		if PassesCheck(argument, name) then items[#items + 1] = {value = name, label = name} end
	end

	AddChoiceField(form, index, argument, items)
end

function Fields.map(form, index, argument)
	local items = {}
	if argument.optional then items[1] = {value = "None", label = "Aucune"} end

	for _, name in ipairs(sam.get_global("Maps", {})) do
		if not argument.exclude_current or name ~= game.GetMap() then
			items[#items + 1] = {value = name, label = name}
		end
	end

	AddChoiceField(form, index, argument, items)
	if argument.optional then form.Values[index] = "None" end
end

function Fields.dropdown(form, index, argument)
	local items = {}
	for _, option in pairs(argument.options or {}) do
		items[#items + 1] = {value = option, label = tostring(option)}
	end

	AddChoiceField(form, index, argument, items)
end

function Fields.steamid(form, index)
	form.SteamBox = AddTextField(form, index, "STEAM_0:… ou 7656119…", function(text)
		return (sam.is_steamid(text) or sam.is_steamid64(text)) and text or nil
	end)
end

function Fields.number(form, index, argument)
	local placeholder = argument.min and "Minimum " .. argument.min or "Nombre"
	if argument.min and argument.max and argument.max <= MAX_SHOWN_RANGE then
		placeholder = "De " .. argument.min .. " à " .. argument.max
	end
	if argument.default then placeholder = placeholder .. " (" .. argument.default .. " si vide)" end

	AddTextField(form, index, placeholder, function(text)
		if text == "" then return argument.optional and "" or nil end

		local number = tonumber(text)
		if not number or number ~= number then return nil end
		if argument.min and number < argument.min or argument.max and number > argument.max then return nil end

		return tostring(number)
	end)
end

local function GetDurationLimit(command, argument)
	local limit = argument.max
	if command.name ~= "ban" and command.name ~= "banid" then return limit end

	local rankLimit = LocalPlayer():GetBanLimit()

	return rankLimit and rankLimit > 0 and rankLimit or limit
end

local function ParseDuration(text)
	for _, duration in ipairs(CFG.Durations) do
		if text == duration.label then return duration.minutes end
	end

	text = string.gsub(text, "%s", "")

	return sam.parse_length((string.gsub(string.lower(text), "%a+", CFG.DurationAliases)))
end

function Fields.length(form, index, argument)
	local limit = GetDurationLimit(form.Command, argument)
	local minimum = argument.min or 0
	local labels = {}

	for _, duration in ipairs(CFG.Durations) do
		local fits = not limit or duration.minutes > 0 and duration.minutes <= limit
		if fits and (duration.minutes == 0 or duration.minutes >= minimum) then
			labels[#labels + 1] = duration.label
		end
	end

	local placeholder = "Exemples : 30 min, 2h, 3j, 1 mois"
	if limit then
		placeholder = placeholder .. " (maximum " .. StaffMenu.FormatDuration(limit) .. ")"
	elseif argument.default then
		placeholder = placeholder .. " (vide : " .. StaffMenu.FormatDuration(argument.default) .. ")"
	end

	local box = AddTextField(form, index, placeholder, function(text)
		if text == "" then return argument.optional and "" or nil end

		local duration = ParseDuration(text)
		if not duration or limit and (duration == 0 or duration > limit) then return nil end
		if duration > 0 and duration < minimum then return nil end

		return tostring(duration)
	end)

	StaffMenu.AddChips(form.Scroll, labels, function(i)
		box.Entry:SetText(labels[i])
		box.Entry:OnValueChange()
	end)
end

function Fields.text(form, index, argument)
	local suggestions = CFG.Suggestions[argument.hint]
	local source = suggestions and suggestions()
	if source then
		local items = {}
		for id, data in pairs(source) do
			if PassesCheck(argument, id) then
				items[#items + 1] = {value = id, label = data.name or id, sub = data.name and id}
			end
		end
		table.sort(items, function(a, b) return a.label < b.label end)

		return AddChoiceField(form, index, argument, items)
	end

	local placeholder = argument.hint == "reason" and "Aucune raison donnée" or argument.default or "Écrivez ici…"
	local box = AddTextField(form, index, tostring(placeholder), function(text)
		if text == "" then return argument.optional and "" or nil end

		return PassesCheck(argument, text) and text or nil
	end)
	if argument.hint ~= "reason" then return end

	local reasons = Aeris.Warn.Config.QuickReasons
	StaffMenu.AddChips(form.Scroll, reasons, function(i)
		box.Entry:SetText(reasons[i])
		box.Entry:OnValueChange()
	end)
end

local function IsFormReady(form)
	for i = 1, #form.Command.args do
		if form.Values[i] == nil then return false end
	end

	return true
end

local function ResolveArguments(command, values)
	local arguments = {}
	for i = 1, #command.args do
		local value, reason = values[i], nil
		if isfunction(value) then value, reason = value() end
		if value == nil then return nil, reason or "Formulaire incomplet." end

		arguments[i] = value
	end

	return arguments
end

local function GetDurationText(form)
	for i, argument in ipairs(form.Command.args) do
		if argument.name == "length" then
			local minutes = tonumber(form.Values[i]) or argument.default or 0
			local limit = GetDurationLimit(form.Command, argument)

			return StaffMenu.FormatDuration(minutes == 0 and limit or minutes)
		end
	end
end

local function GetConfirmation(form)
	local targets = form.Targets or {}
	if #targets < 2 and not CFG.Dangerous[form.Command.name] then return end

	local parts = {}
	if #targets > 1 then
		parts[1] = #targets .. " joueurs"
	elseif IsValid(targets[1]) then
		parts[1] = targets[1]:Nick()
	end
	parts[#parts + 1] = GetDurationText(form)

	return #parts > 0 and table.concat(parts, " · ") or nil
end

local function SubmitForm(form)
	if not IsFormReady(form) then
		return StaffMenu.Notify("Remplissez les champs obligatoires.", true)
	end

	local command, values = form.Command, form.Values
	StaffMenu:Execute(command, function() return ResolveArguments(command, values) end, GetConfirmation(form))
end

local function AddFooter(form, onBack)
	local footer = form:Add("DPanel")
	footer:Dock(BOTTOM)
	footer:DockMargin(0, RY(GAP), UI.ScrollSpace() * 2, 0)
	footer:SetTall(RY(FOOTER_HEIGHT))
	footer:SetPaintBackground(false)

	if onBack then
		local back = UI.AddTextButton(footer, "Retour")
		back:Dock(LEFT)
		back:DockMargin(0, 0, RY(GAP), 0)
		back:SetWide(RY(150))
		back.ClickSound = "common_cancel"
		back.DoClick = onBack
	end

	local isDangerous = CFG.Dangerous[form.Command.name]
	local run = footer:Add("Aeris:Button")
	run:Dock(FILL)
	run:SetText("")
	run.Paint = function(self, w, h)
		local ready = IsFormReady(form)
		local idle = isDangerous and DANGER or COLORS.AccentDark
		local hovered = isDangerous and DANGER_HOVER or COLORS.Accent
		local background = not ready and COLORS.Off or self:IsHovered() and hovered or idle
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, background)
		draw.SimpleText(
			ready and "Exécuter" or "Remplissez les champs obligatoires", Aeris:Font(17, "Bold"), w / 2, h / 2,
			COLORS.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)
	end
	run.DoClick = function()
		form:Submit()
	end
end

function StaffMenu:FillForm(parent, command, target, onBack)
	parent:Clear()

	local form = parent:Add("DPanel")
	form:Dock(FILL)
	form.Command = command
	form.Values = {}
	form.Submit = SubmitForm
	form.Paint = function(_, w)
		local font, helpFont = Aeris:Font(24, "Bold"), Aeris:Font(15, "Medium")
		draw.SimpleText(StaffMenu.Ellipsis(StaffMenu:GetCommandLabel(command), font, w), font, 0, 0, COLORS.Text)
		draw.SimpleText(
			StaffMenu.Ellipsis(StaffMenu:GetCommandHelp(command), helpFont, w), helpFont, 0, RY(32), COLORS.Muted
		)
	end

	AddFooter(form, onBack)

	form.Scroll = UI.AddScroll(form)
	form.Scroll:Dock(FILL)
	form.Scroll:DockMargin(0, RY(TITLE_HEIGHT), 0, 0)

	for i, argument in ipairs(command.args) do
		if target and argument.name == "player" and not form.Targets then
			local targets = {target}
			form.Targets = targets
			form.Values[i] = function() return StaffMenu:GetTargetArgument(targets, argument) end
		else
			UI.AddSection(form.Scroll, GetArgumentLabel(argument))
			local field = Fields[argument.name] or Fields.text
			field(form, i, argument)
		end
	end

	if form.Scroll:GetCanvas():ChildCount() == 0 then
		UI.AddSection(form.Scroll, "Rien à remplir pour cette commande.")
	end

	return form
end

