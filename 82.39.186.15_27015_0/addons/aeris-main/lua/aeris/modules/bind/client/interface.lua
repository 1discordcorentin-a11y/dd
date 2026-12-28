-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bind/client/interface.lua
local BINDS = Aeris.Bind.Constants["binds"]

local ROW_HEIGHT = 54
local ROW_PADDING = 18
local KEY_WIDTH = 100
local KEY_HEIGHT = 38
local KEY_GAP = 8
local KEY_LONG = 8
local SEARCH_WIDTH = 196
local SEARCH_HEIGHT = 40
local SEARCH_RIGHT = 80
local USAGE_INTERVAL = 0.2
local LOCKED_ALPHA = 130
local HINT = "Clic droit : retirer une touche. Enregistré automatiquement."

local BANNED_KEYS = {
	[MOUSE_LEFT] = true,
	[MOUSE_RIGHT] = true,
	[KEY_ESCAPE] = true,
	[KEY_CAPSLOCKTOGGLE] = true,
	[KEY_NUMLOCKTOGGLE] = true,
	[KEY_CAPSLOCK] = true,
	[KEY_NUMLOCK] = true
}

local CHARACTERS = {
	{id = "trainer", title = "DRESSEUR", locked = "DRESSEUR (réservé au dresseur)"},
	{id = "pokemon", title = "POKÉMON", locked = "POKÉMON (réservé au Pokémon)"}
}

for _, bindConfig in ipairs(BINDS) do
	Aeris.Bind:InitBind(bindConfig)
end

local function GetSlots(bindConfig)
	return {
		{convar = bindConfig.convar_name, default = bindConfig.default_key},
		{
			convar = Aeris.Bind:GetSecondaryConVar(bindConfig.convar_name),
			default = bindConfig.default_key_secondary or KEY_NONE
		}
	}
end

local function UpdateUsage(page)
	page.usage = {}

	for _, bindConfig in ipairs(BINDS) do
		if not Aeris.Bind:IsForCharacter(bindConfig, page.character) then continue end

		for _, slot in ipairs(GetSlots(bindConfig)) do
			local code = Aeris.Bind:GetBindCode(slot.convar, slot.default)
			if code == KEY_NONE then continue end

			page.usage[code] = page.usage[code] or {}
			page.usage[code][bindConfig.label] = true
		end
	end
end

local function GetConflict(page, bindConfig)
	for _, slot in ipairs(GetSlots(bindConfig)) do
		local labels = page.usage[Aeris.Bind:GetBindCode(slot.convar, slot.default)] or {}

		for label in pairs(labels) do
			if label ~= bindConfig.label then return "Même touche que : " .. label end
		end
	end
end

local function PaintKey(box, w, h, slot, capturing)
	local RNDX = Argon.RNDX
	local COLORS = Aeris.Settings.UI.Colors
	local highlighted = capturing or box:IsHovered()
	local key = capturing and "Appuyez..." or Aeris.Bind:GetKeyLabel(slot.convar, slot.default)
	local font = Aeris:Font(#key > KEY_LONG and 14 or 18, "Bold")

	RNDX.Draw(RY(10), 0, 0, w, h, highlighted and COLORS.Track or COLORS.Background)
	if capturing then RNDX.DrawOutlined(RY(10), 0, 0, w, h, COLORS.Accent, RY(3)) end
	draw.SimpleText(
		key == "" and "—" or key, font, w / 2, h / 2, key == "" and COLORS.Off or COLORS.Text,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
end

local function AddKeyBox(page, row, slot)
	local menu = Aeris.Settings.Menu
	local margin = RY(ROW_HEIGHT - KEY_HEIGHT) / 2

	local box = row:Add("Aeris:Button")
	box:Dock(RIGHT)
	box:DockMargin(RY(KEY_GAP), margin, 0, margin)
	box:SetWide(RY(KEY_WIDTH))
	box:SetText("")
	box.convar = slot.convar
	box.Paint = function(self, w, h)
		PaintKey(self, w, h, slot, menu.Capture == self)
	end
	box.DoClick = function(self)
		page.Search:KillFocus()
		menu.Capture = self
	end
	box.DoRightClick = function()
		menu.Capture = nil
		Aeris.Bind:SetBindValue(slot.convar, KEY_NONE, true, false)
	end
end

local function AddBindRow(page, card, bindConfig, locked)
	local UI = Aeris.Settings.UI
	local COLORS = UI.Colors

	local row = UI.AddRow(card, ROW_HEIGHT)
	row:DockPadding(0, 0, RY(ROW_PADDING), 0)
	row.Paint = function(self, w, h)
		UI.PaintLine(self, w)

		local x, y = RY(ROW_PADDING), h / 2
		if self.conflict then
			draw.SimpleText(
				self.conflict, Aeris:Font(14, "Medium"), x, y + RY(10), COLORS.Warning,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
			)
			y = y - RY(9)
		end

		draw.SimpleText(
			bindConfig.label, Aeris:Font(16, "Bold"), x, y, COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end

	local slots = GetSlots(bindConfig)
	AddKeyBox(page, row, slots[2])
	AddKeyBox(page, row, slots[1])

	if locked then return end

	row.bindConfig = bindConfig
	table.insert(page.rows, row)
end

local function AddGroup(page, title, character, filter, locked)
	local UI = Aeris.Settings.UI
	local card

	for _, bindConfig in ipairs(BINDS) do
		if bindConfig.character ~= character then continue end
		if not string.find(string.lower(bindConfig.label), filter, 1, true) then continue end

		if not card then
			local header = UI.AddSection(page.Content, title)
			header:SetAlpha(locked and LOCKED_ALPHA or 255)
			card = UI.AddCard(page.Content)
			card:SetAlpha(locked and LOCKED_ALPHA or 255)
			card:SetMouseInputEnabled(not locked)
		end

		AddBindRow(page, card, bindConfig, locked)
	end

	return card ~= nil
end

local function FillList(page)
	local filter = string.lower(string.Trim(page.Search:GetText()))
	local found = false

	page.Content:Clear()
	page.rows = {}
	Aeris.Settings.Menu.Capture = nil

	for _, character in ipairs(CHARACTERS) do
		if character.id ~= page.character then continue end

		found = AddGroup(page, character.title, character.id, filter, false)
	end

	found = AddGroup(page, "POUR TOUS", nil, filter, false) or found

	for _, character in ipairs(CHARACTERS) do
		if character.id == page.character then continue end

		found = AddGroup(page, character.locked, character.id, filter, true) or found
	end

	if not found then Aeris.Settings.UI.AddSection(page.Content, "AUCUNE ACTION TROUVÉE") end

	page.nextUsage = 0
end

local function ScanCapture(menu)
	if input.IsKeyDown(KEY_ESCAPE) then
		menu.Capture = nil

		return
	end

	for code = 1, BUTTON_CODE_LAST do
		if BANNED_KEYS[code] or not input.IsButtonDown(code) then continue end

		Aeris.Bind:SetBindValue(menu.Capture.convar, code, true, false)
		menu.Capture = nil

		return
	end
end

local function ThinkPage(page)
	local menu = Aeris.Settings.Menu
	local character = LocalPlayer():GetCharacterType()

	if character ~= page.character then
		page.character = character
		FillList(page)
	end

	if IsValid(menu.Capture) then ScanCapture(menu) end
	if page.nextUsage > RealTime() then return end

	page.nextUsage = RealTime() + USAGE_INTERVAL
	UpdateUsage(page)
	for _, row in ipairs(page.rows) do
		row.conflict = GetConflict(page, row.bindConfig)
	end
end

local function AddSearch(page)
	local COLORS = Aeris.Settings.UI.Colors
	local margin = RY(28)

	local background = page.Header:Add("DPanel")
	background:Dock(RIGHT)
	background:DockMargin(0, margin, RY(SEARCH_RIGHT), page.Header:GetTall() - margin - RY(SEARCH_HEIGHT))
	background:SetWide(RY(SEARCH_WIDTH))
	background.Paint = function(_, w, h)
		local size = RY(18)
		Argon.RNDX.Draw(RY(12), 0, 0, w, h, COLORS.Card)
		Argon.RNDX.DrawMaterial(
			0, RY(14), (h - size) / 2, size, size, COLORS.Muted, Argon:Material("aeris/scoreboard/search.png")
		)
	end

	local search = background:Add("DTextEntry")
	search:Dock(FILL)
	search:DockMargin(RY(40), 0, RY(10), 0)
	search:SetFont(Aeris:Font(17, "Medium"))
	search:SetDrawLanguageID(false)
	search.Paint = function(self, _, h)
		if self:GetText() == "" then
			draw.SimpleText(
				"Rechercher", self:GetFont(), RY(3), h / 2, COLORS.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
			)
		end

		self:DrawTextEntryText(COLORS.Text, COLORS.Accent, COLORS.Text)
	end
	search.OnChange = function()
		FillList(page)
	end
	page.Search = search
end

local function AskReset(character)
	if not character then return end

	Aeris.Modals:CreateModal({
		title = "Touches par dÉfaut",
		content = "Remettre toutes vos touches d'origine ?",
		type = "two-choices",
		confirm = "Remettre",
		callback = function()
			for _, bindConfig in ipairs(BINDS) do
				if not Aeris.Bind:IsForCharacter(bindConfig, character) then continue end

				for _, slot in ipairs(GetSlots(bindConfig)) do
					Aeris.Bind:SetBindValue(slot.convar, slot.default, true, false)
				end
			end
		end
	})
end

function Aeris.Bind:FillSettings(page)
	page.Hint = HINT
	page.character = LocalPlayer():GetCharacterType()

	AddSearch(page)
	FillList(page)

	page.Think = ThinkPage
	Aeris.Settings.UI.AddReset(page, function() AskReset(page.character) end)
end

function Aeris.Bind:OpenMenu()
	Aeris.Settings:OpenMenu("touches")
end

concommand.Add("aeris_bind_menu", function()
	Aeris.Bind:OpenMenu()
end)

Aeris.Bind:RegisterAction("bind_menu_open", function()
	Aeris.Bind:OpenMenu()
end)

