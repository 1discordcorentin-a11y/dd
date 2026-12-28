-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/settings/client/main.lua
local Settings = Aeris.Settings
local UI = Settings.UI
local COLORS = UI.Colors

local FRAME_WIDTH = 820
local FRAME_MARGIN = 24
local PADDING = 28
local HEADER_HEIGHT = 100
local FOOTER_HEIGHT = 78
local FADE_TIME = 0.15

local function OpenGameOptions()
	Settings.Menu:Remove()
	gui.ActivateGameUI()
	RunConsoleCommand("gamemenucommand", "OpenOptionsDialog")
end

local function AddSidebar(frame)
	local sidebar = UI.AddSidebar(frame, "Paramètres")

	for _, page in ipairs(Settings.Pages) do
		local button = UI.AddNavButton(sidebar, page, function() return Settings.Page == page.id end)
		button.DoClick = function()
			Settings:ShowPage(page.id)
		end
	end

	local options = UI.AddNavButton(sidebar, {name = "Options du jeu", icon = "aeris/phone/icons/settings.png"})
	options:Dock(BOTTOM)
	options:DockMargin(RY(14), 0, RY(14), 0)
	options.DoClick = OpenGameOptions
end

local function AddHeader(page, info)
	local header = page:Add("DPanel")
	header:Dock(TOP)
	header:SetTall(RY(HEADER_HEIGHT))
	header.Paint = function()
		draw.SimpleText(info.title, Aeris:Font(30, "Bold"), RY(PADDING), RY(26), COLORS.Text)
		draw.SimpleText(info.subtitle, Aeris:Font(17, "Medium"), RY(PADDING), RY(59), COLORS.Muted)
	end
	page.Header = header
end

local function AddFooter(page)
	local footer = page:Add("DPanel")
	footer:Dock(BOTTOM)
	footer:DockMargin(RY(PADDING), 0, RY(PADDING), 0)
	footer:SetTall(RY(FOOTER_HEIGHT))
	footer.Paint = function(_, _, h)
		draw.SimpleText(
			page.Hint or "Enregistré automatiquement", Aeris:Font(15, "Medium"), RY(4), h / 2 - RY(2),
			COLORS.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end
	page.Footer = footer
end

local function GetPageInfo(id)
	for _, info in ipairs(Settings.Pages) do
		if info.id == id then return info end
	end

	return Settings.Pages[1]
end

function Settings:ShowPage(id)
	local frame = self.Menu
	local info = GetPageInfo(id)
	self.Page = info.id

	if IsValid(frame.Page) then
		frame.Page:SetVisible(false)
		frame.Page:Remove()
	end

	local page = frame:Add("DPanel")
	page:Dock(FILL)
	page:SetPaintBackground(false)
	page:SetAlpha(0)
	page:AlphaTo(255, FADE_TIME)
	frame.Page = page

	AddHeader(page, info)
	AddFooter(page)

	page.Content = UI.AddScroll(page)
	page.Content:Dock(FILL)
	page.Content:DockMargin(RY(PADDING), 0, RY(PADDING) - UI.ScrollSpace(), 0)

	info.fill(page)

	frame.CloseButton:MoveToFront()
end

function Settings:OpenMenu(id)
	if IsValid(self.Menu) then
		if not self.Menu.bClosing then return self:ShowPage(id or self.Page) end

		self.Menu:Remove()
	end

	local frame = UI.CreateFrame(RY(FRAME_WIDTH), ScrH() - RY(FRAME_MARGIN) * 2)
	frame:SetPos(ScrW() - frame:GetWide() - RY(FRAME_MARGIN), RY(FRAME_MARGIN))
	self.Menu = frame

	AddSidebar(frame)
	self:ShowPage(id or self.Page)
end

concommand.Add("aeris_parametres", function()
	Settings:OpenMenu()
end)

