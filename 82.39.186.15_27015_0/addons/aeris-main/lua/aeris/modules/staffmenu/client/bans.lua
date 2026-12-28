-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/client/bans.lua
local StaffMenu = Aeris.StaffMenu
local UI = Aeris.Settings.UI
local COLORS = UI.Colors

local PAGE_SIZE = 35
local ROW_HEIGHT = 76
local FOOTER_HEIGHT = 46
local SECONDS_PER_MINUTE = 60
local SEARCH_DELAY = 0.5
local SEARCH_TIMER = "aeris/staffmenu/search-bans"

local function GetAdminName(ban)
	if ban.admin_name ~= "" then return ban.admin_name end

	return ban.admin == "Console" and "Console" or ban.admin
end

local function GetTimeLeft(ban)
	local date = tonumber(ban.unban_date) or 0
	if date == 0 then return "Définitif" end

	return "Reste " .. StaffMenu.FormatDuration(math.max(1, math.ceil((date - os.time()) / SECONDS_PER_MINUTE)))
end

local function AddUnbanButton(row, ban, title)
	local command = StaffMenu:GetCommands().unban
	if not command then return end

	local button = UI.AddTextButton(row, "Débannir", true)
	button:Dock(RIGHT)
	button:DockMargin(0, RY(17), RY(16), RY(17))
	button:SetWide(RY(120))
	button.DoClick = function()
		StaffMenu:Execute(command, function() return {ban.steamid} end, title)
	end
end

local function AddBanRow(scroll, ban)
	local title = ban.name ~= "" and ban.name or ban.steamid
	local details = "Par " .. GetAdminName(ban) .. " · " .. GetTimeLeft(ban)
	if ban.name ~= "" then details = ban.steamid .. " · " .. details end

	local row = scroll:Add("DPanel")
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, RY(8))
	row:SetTall(RY(ROW_HEIGHT))
	row.Paint = function(_, w, h)
		local font, subFont = Aeris:Font(18, "Bold"), Aeris:Font(15, "Medium")
		local width = w - RY(180)
		Argon.RNDX.Draw(RY(14), 0, 0, w, h, COLORS.Card)
		draw.SimpleText(
			StaffMenu.Ellipsis(title .. " · " .. ban.reason, font, width), font, RY(18), RY(16), COLORS.Text
		)
		draw.SimpleText(StaffMenu.Ellipsis(details, subFont, width), subFont, RY(18), RY(42), COLORS.Muted)
	end
	AddUnbanButton(row, ban, title)
end

function StaffMenu:FillBans(page)
	local state = {page = 1, pages = 1, keyword = nil, status = "Chargement…"}
	local request

	StaffMenu.AddEntry(page.Content, "Rechercher un SteamID…", function(text)
		timer.Create(SEARCH_TIMER, SEARCH_DELAY, 1, function()
			state.keyword = text ~= "" and text or nil
			state.page = 1
			request()
		end)
	end)

	local footer = page.Content:Add("DPanel")
	footer:Dock(BOTTOM)
	footer:DockMargin(0, RY(10), UI.ScrollSpace(), 0)
	footer:SetTall(RY(FOOTER_HEIGHT))
	footer.Paint = function(_, w, h)
		draw.SimpleText(
			state.status, Aeris:Font(16, "Medium"), w / 2, h / 2, COLORS.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)
	end

	local scroll = UI.AddScroll(page.Content)
	scroll:Dock(FILL)

	local function addPageButton(label, side, step)
		local button = UI.AddTextButton(footer, label)
		button:Dock(side)
		button:SetWide(RY(150))
		button.DoClick = function()
			local target = state.page + step
			if target < 1 or target > state.pages then return end

			state.page = target
			request()
		end
	end
	addPageButton("Précédent", LEFT, -1)
	addPageButton("Suivant", RIGHT, 1)

	request = function()
		if not IsValid(scroll) or not LocalPlayer():HasPermission("manage_bans") then return end

		sam.netstream.async.Start("SAM.GetBans", nil, state.page, "DESC", state.keyword):done(function(data)
			if not IsValid(scroll) then return end

			local bans, count, corrected = unpack(data, 1, 3)
			state.page = math.max(1, corrected or state.page)
			local total = tonumber(count) or 0
			local label = total > 1 and " bans · page " or " ban · page "
			state.pages = math.max(1, math.ceil(total / PAGE_SIZE))
			state.status = total .. label .. state.page .. "/" .. state.pages

			scroll:Clear()
			for _, ban in ipairs(bans) do
				AddBanRow(scroll, ban)
			end
		end)
	end

	for _, event in ipairs({"SAM.BannedPlayer", "SAM.BannedSteamID", "SAM.EditedBan", "SAM.UnbannedSteamID"}) do
		hook.Add(event, "aeris/staffmenu/refresh-bans", function()
			request()
		end)
	end

	request()
end

