-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/client/main.lua
local StaffMenu = Aeris.StaffMenu
local UI = Aeris.Settings.UI
local COLORS = UI.Colors

local FRAME_WIDTH = 1340
local FRAME_HEIGHT = 880
local PADDING = 28
local HEADER_HEIGHT = 100

local PAGES = {
	{
		id = "players",
		name = "Joueurs",
		subtitle = "Choisissez un joueur, puis une action",
		icon = "aeris/phone/icons/contacts.png",
		fill = function(page) StaffMenu:FillPlayers(page) end
	},
	{
		id = "commands",
		name = "Commandes",
		subtitle = "Toutes les commandes que votre rang permet",
		icon = "aeris/phone/icons/keypad.png",
		fill = function(page) StaffMenu:FillCommands(page) end
	},
	{
		id = "bans",
		name = "Bans",
		subtitle = "Les bans en cours, du plus récent au plus ancien",
		icon = "aeris/phone/icons/clock.png",
		permission = "manage_bans",
		fill = function(page) StaffMenu:FillBans(page) end
	}
}

local function CanSeePage(info)
	return not info.permission or LocalPlayer():HasPermission(info.permission)
end

local function GetPage(id)
	for _, info in ipairs(PAGES) do
		if info.id == id and CanSeePage(info) then return info end
	end

	return PAGES[1]
end

local function PaintMessage(frame, w)
	local message = frame.Message
	if not message or message.expires < RealTime() then return end

	draw.SimpleText(
		message.text, Aeris:Font(17, "Bold"), w - RY(PADDING + 60), RY(48),
		message.isError and COLORS.Warning or COLORS.AccentDark, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
	)
end

function StaffMenu:ShowPage(id)
	local frame = self.Frame
	local info = GetPage(id)
	self.Page = info.id

	if IsValid(frame.Page) then
		frame.Page:SetVisible(false)
		frame.Page:Remove()
	end

	local page = frame:Add("DPanel")
	page:Dock(FILL)
	page.Paint = function(_, w)
		draw.SimpleText(info.name, Aeris:Font(30, "Bold"), RY(PADDING), RY(26), COLORS.Text)
		draw.SimpleText(info.subtitle, Aeris:Font(17, "Medium"), RY(PADDING), RY(59), COLORS.Muted)
		PaintMessage(frame, w)
	end
	frame.Page = page

	page.Content = page:Add("DPanel")
	page.Content:Dock(FILL)
	page.Content:DockMargin(RY(PADDING), RY(HEADER_HEIGHT), RY(PADDING) - UI.ScrollSpace(), RY(PADDING))
	page.Content:SetPaintBackground(false)
	info.fill(page)

	frame.CloseButton:MoveToFront()
end

local function AddSidebar(frame)
	if IsValid(frame.Sidebar) then frame.Sidebar:Remove() end

	local sidebar = UI.AddSidebar(frame, "Menu staff")
	frame.Sidebar = sidebar

	for _, info in ipairs(PAGES) do
		if CanSeePage(info) then
			local button = UI.AddNavButton(sidebar, info, function() return StaffMenu.Page == info.id end)
			button.DoClick = function()
				StaffMenu:ShowPage(info.id)
			end
		end
	end

	local original = UI.AddNavButton(sidebar, {name = "Rangs (SAM)", icon = "aeris/phone/icons/settings.png"})
	original:Dock(BOTTOM)
	original:DockMargin(RY(14), 0, RY(14), 0)
	original.DoClick = function()
		StaffMenu:OpenOriginal()
	end
end

function StaffMenu:Open(id)
	if not self:CanOpen(LocalPlayer()) then
		return StaffMenu.Notify("Ce menu est réservé au staff.", true)
	end

	if IsValid(self.Frame) then
		if not self.Frame.bClosing then return self:ShowPage(id or self.Page) end

		self.Frame:Remove()
	end

	self.Frame = UI.CreateFrame(RY(FRAME_WIDTH), RY(FRAME_HEIGHT))
	self.Frame:Center()
	AddSidebar(self.Frame)
	self:ShowPage(id or self.Page)
end

function StaffMenu:Toggle()
	if IsValid(self.Frame) and not self.Frame.bClosing then return self.Frame:Close() end

	self:Open()
end

function StaffMenu:OpenOriginal()
	if not self:CanOpen(LocalPlayer()) then
		return StaffMenu.Notify("Ce menu est réservé au staff.", true)
	end

	if IsValid(self.Frame) then self.Frame:Close() end
	self.OpenSam()
end

local function RefreshRights()
	timer.Create("aeris/staffmenu/refresh-rights", 0.1, 1, function()
		if not IsValid(StaffMenu.Frame) or StaffMenu.Frame.bClosing then return end
		if not StaffMenu:CanOpen(LocalPlayer()) then return StaffMenu.Frame:Close() end

		AddSidebar(StaffMenu.Frame)
		StaffMenu:ShowPage(StaffMenu.Page)
	end)
end

hook.Add("SAM.ChangedPlayerRank", "aeris/staffmenu/refresh-rights", function(ply)
	if ply == LocalPlayer() then RefreshRights() end
end)

for _, event in ipairs({"SAM.RankPermissionGiven", "SAM.RankPermissionTaken", "SAM.ChangedInheritRank"}) do
	hook.Add(event, "aeris/staffmenu/refresh-rights", RefreshRights)
end

hook.Add("Initialize", "aeris/staffmenu/replace-sam-menu", function()
	StaffMenu.OpenSam = sam.menu.open_menu

	function sam.menu.open_menu()
		StaffMenu:Toggle()
	end
end)

concommand.Add("aeris_menu_sam", function()
	StaffMenu:OpenOriginal()
end)

