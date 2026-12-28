-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/client/players.lua
local StaffMenu = Aeris.StaffMenu
local CFG = StaffMenu.Config
local UI = Aeris.Settings.UI
local COLORS = UI.Colors

local LIST_WIDTH = 350
local GAP = 24
local HEADER_HEIGHT = 104
local AVATAR_SIZE = 72
local AVATAR_RESOLUTION = 128
local COLUMNS = 3
local SECONDS_PER_MINUTE = 60

local DANGER = Color(214, 56, 62)

local function CopySteamID(steamID)
	SetClipboardText(steamID)
	StaffMenu.Notify("SteamID copié.")
end

local function AddAvatar(header, target)
	local holder = header:Add("DPanel")
	holder:SetSize(RY(AVATAR_SIZE), RY(AVATAR_SIZE))
	holder:SetPos(RY(16), RY((HEADER_HEIGHT - AVATAR_SIZE) / 2))
	holder:SetMouseInputEnabled(false)

	local avatar = holder:Add("AvatarImage")
	avatar:Dock(FILL)
	avatar:SetPlayer(target, AVATAR_RESOLUTION)
	avatar:SetPaintedManually(true)
	holder.Paint = function(_, w, h)
		Argon:StencilMask(function()
			Argon.RNDX.Draw(RY(12), 0, 0, w, h, COLORS.White)
		end, function()
			avatar:PaintManual()
		end)
	end
end

local function PaintHeader(target, info, w, h)
	local x = RY(AVATAR_SIZE + 34)
	local font, subFont = Aeris:Font(24, "Bold"), Aeris:Font(15, "Medium")
	local width = w - x - RY(150)

	Argon.RNDX.Draw(RY(14), 0, 0, w, h, COLORS.Card)
	draw.SimpleText(StaffMenu.Ellipsis(info.name, font, width), font, x, RY(16), COLORS.Text)

	if not IsValid(target) then
		return draw.SimpleText("A quitté le serveur · " .. info.steamID, subFont, x, RY(48), COLORS.Warning)
	end

	local minutes = math.floor(target:sam_get_play_time() / SECONDS_PER_MINUTE)
	local identity = target:SteamName() .. " · " .. target:GetUserGroup() .. " · " .. info.steamID
	local playTime = minutes > 0 and StaffMenu.FormatDuration(minutes) or "Moins d'une minute"
	local health = math.max(0, target:Health()) .. "/" .. target:GetMaxHealth()
	local state = health .. " PV · " .. target:Ping() .. " ms · " .. playTime .. " de jeu"

	draw.SimpleText(StaffMenu.Ellipsis(identity, subFont, width), subFont, x, RY(48), COLORS.Muted)
	draw.SimpleText(StaffMenu.Ellipsis(state, subFont, width), subFont, x, RY(69), COLORS.Muted)
end

local function AddHeader(parent, target, info)
	local header = parent:Add("DPanel")
	header:Dock(TOP)
	header:DockMargin(0, 0, UI.ScrollSpace(), RY(18))
	header:SetTall(RY(HEADER_HEIGHT))
	header.Paint = function(_, w, h)
		PaintHeader(target, info, w, h)
	end
	AddAvatar(header, target)

	local copy = UI.AddTextButton(header, "Copier l'ID")
	copy:Dock(RIGHT)
	copy:DockMargin(0, RY(32), RY(16), RY(32))
	copy:SetWide(RY(120))
	copy.DoClick = function()
		CopySteamID(info.steamID)
	end
end

local function GetPlayerArgument(command)
	local argument = command.args[1]
	if argument and argument.name == "player" then return argument end
end

local function RunQuickAction(action, command, target)
	local argument = GetPlayerArgument(command)

	StaffMenu:Execute(command, function()
		local input, reason = StaffMenu:GetTargetArgument({target}, argument)
		if not input then return nil, reason end

		return {input, action.arguments and action.arguments(target)}
	end)
end

local function IsActionAvailable(action, commands, target)
	if action.visible and not action.visible(target) then return false end
	if action.check then return action.check(LocalPlayer()) end

	local command = commands[action.command]

	return command ~= nil and StaffMenu:CanTarget(GetPlayerArgument(command), target)
end

local function ShowForm(body, command, target)
	StaffMenu:FillForm(body, command, target, function()
		StaffMenu:FillActions(body, target)
	end)
end

local function GetActionState(target)
	local frozen = target:sam_get_nwvar("frozen") and 1 or 0
	local jailed = target:sam_get_nwvar("jailed") and 1 or 0

	return frozen .. jailed .. target:GetUserGroup()
end

function StaffMenu:FillActions(body, target)
	body:Clear()
	if not IsValid(target) then return end

	local commands = self:GetCommands()
	local shown = {}
	local state = GetActionState(target)
	local scroll = UI.AddScroll(body)
	scroll:Dock(FILL)

	local checkState = body:Add("DPanel")
	checkState:SetSize(0, 0)
	checkState.Think = function()
		if not IsValid(target) or GetActionState(target) == state then return end

		state = GetActionState(target)
		timer.Simple(0, function()
			if IsValid(scroll) then self:FillActions(body, target) end
		end)
	end

	local function never() return false end

	for _, group in ipairs(CFG.QuickActions) do
		local grid
		for _, action in ipairs(group.actions) do
			if action.command then shown[action.command] = true end
			if IsActionAvailable(action, commands, target) then
				if not grid then
					UI.AddSection(scroll, group.title)
					grid = UI.AddGrid(scroll, COLUMNS)
				end

				local command = commands[action.command]
				local color = CFG.Dangerous[action.command] and DANGER
				UI.AddChoice(grid, action.label, never, function()
					if not IsValid(target) then return end
					if action.run then return action.run(target) end
					if action.form then return ShowForm(body, command, target) end

					RunQuickAction(action, command, target)
				end, color)
			end
		end
	end

	local groups = self:GetCommandGroups(function(command)
		local argument = GetPlayerArgument(command)

		return argument ~= nil and not shown[command.name] and self:CanTarget(argument, target)
	end)
	for _, group in ipairs(groups) do
		UI.AddSection(scroll, group.name)
		self:AddCommandCard(scroll, group, function(command)
			ShowForm(body, command, target)
		end)
	end
end

local function ShowDeparted(body, info)
	body:Clear()

	local command = StaffMenu:GetCommands().banid
	if info.isBot or not command then return end

	local form = StaffMenu:FillForm(body, command)
	form.SteamBox.Entry:SetText(info.steamID)
	form.SteamBox.Entry:OnValueChange()
end

function StaffMenu:FillProfile(parent, target)
	parent:Clear()

	local profile = parent:Add("DPanel")
	profile:Dock(FILL)
	profile:SetPaintBackground(false)

	local info = {name = target:Nick(), steamID = target:SteamID(), isBot = target:IsBot()}
	AddHeader(profile, target, info)

	local body = profile:Add("DPanel")
	body:Dock(FILL)
	body:SetPaintBackground(false)
	self:FillActions(body, target)

	profile.Think = function(panel)
		if panel.Departed or IsValid(target) then return end

		panel.Departed = true
		ShowDeparted(body, info)
	end
end

function StaffMenu:FillPlayers(page)
	local left = page.Content:Add("DPanel")
	left:Dock(LEFT)
	left:DockMargin(0, 0, RY(GAP) - UI.ScrollSpace(), 0)
	left:SetWide(RY(LIST_WIDTH) + UI.ScrollSpace())
	left:SetPaintBackground(false)

	local body = page.Content:Add("DPanel")
	body:Dock(FILL)
	body.Paint = function(panel, w, h)
		if panel:ChildCount() > 0 then return end

		draw.SimpleText(
			"Choisissez un joueur à gauche", Aeris:Font(18, "Medium"), w / 2, h / 2, COLORS.Muted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)
	end

	StaffMenu.AddChoiceList(left, {
		fill = true,
		getItems = function() return self:GetPlayerItems() end,
		getSignature = function() return self:GetPlayersSignature() end,
		onChange = function(selected)
			local target = next(selected)
			if IsValid(target) then self:FillProfile(body, target) end
		end
	})
end

