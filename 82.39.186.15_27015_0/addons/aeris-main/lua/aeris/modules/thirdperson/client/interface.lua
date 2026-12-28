-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/thirdperson/client/interface.lua
local ThirdPerson = Aeris.ThirdPerson
local CONFIG = ThirdPerson.Config

local VIEW_COLUMNS = 3
local FIRST_PERSON = 5
local VIEWS = {
	{mode = 1, name = "Derrière"},
	{mode = 2, name = "Épaule droite"},
	{mode = 3, name = "Épaule gauche"},
	{mode = 4, name = "De face"},
	{mode = FIRST_PERSON, name = "1re personne"}
}

local function AddViews(page)
	local UI = Aeris.Settings.UI
	UI.AddSection(page.Content, "VUE")

	local grid = UI.AddGrid(page.Content, VIEW_COLUMNS)
	for _, view in ipairs(VIEWS) do
		UI.AddChoice(grid, view.name, function()
			return ThirdPerson.Mode == view.mode
		end, function()
			ThirdPerson:SetMode(view.mode)
		end)
	end
end

local function AddSliders(page)
	local UI = Aeris.Settings.UI
	local distance, fov = CONFIG.Distance, CONFIG.FovOffset
	UI.AddSection(page.Content, "3E PERSONNE")

	local card = UI.AddCard(page.Content)
	UI.AddSlider(card, {
		name = "Distance",
		min = distance.min,
		max = distance.max,
		get = function() return ThirdPerson.Distance end,
		set = function(value) ThirdPerson:SetDistance(value) end,
		format = function(value) return math.Round(value / distance.default * 100) .. " %" end
	})
	UI.AddSlider(card, {
		name = "Champ de vision",
		min = fov.min,
		max = fov.max,
		get = function() return ThirdPerson.FovOffset end,
		set = function(value) ThirdPerson:SetFovOffset(value) end,
		format = function(value) return (value > 0 and "+" or "") .. value .. "°" end
	})
	card.Think = function(self)
		local dragging = self.preview and input.IsMouseDown(MOUSE_LEFT)
		self.preview = dragging or self:IsHovered() or self:IsChildHovered()
	end
	ThirdPerson.Menu = card
end

local function AddMotion(page)
	local UI = Aeris.Settings.UI
	local motion = CONFIG.Motion
	UI.AddSection(page.Content, "1RE PERSONNE (DRESSEUR)")

	UI.AddSlider(UI.AddCard(page.Content), {
		name = "Mouvements",
		min = motion.min,
		max = motion.max,
		get = function() return ThirdPerson.Motion end,
		set = function(value) ThirdPerson:SetMotion(value) end,
		format = function(value) return value .. " %" end
	})
end

function ThirdPerson:FillSettings(page)
	AddViews(page)
	AddSliders(page)
	AddMotion(page)

	page.Think = function()
		if self.Mode == FIRST_PERSON then
			page.Hint = "Survolez les curseurs de la 3e personne pour la voir"

			return
		end

		local key = Aeris.Bind:GetBindValue("aeris_thirdperson_key", KEY_F1)
		page.Hint = key ~= "" and "En jeu, touche " .. key .. " pour changer de vue" or nil
	end

	Aeris.Settings.UI.AddReset(page, function()
		self:SetDistance(CONFIG.Distance.default)
		self:SetFovOffset(CONFIG.FovOffset.default)
		self:SetMotion(CONFIG.Motion.default)
	end)
end

concommand.Add("aeris_camera", function()
	Aeris.Settings:OpenMenu("camera")
end)

