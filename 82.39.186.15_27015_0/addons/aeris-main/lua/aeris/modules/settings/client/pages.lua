-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/settings/client/pages.lua
local Settings = Aeris.Settings
local UI = Settings.UI

local DEFAULT_OST_VOLUME = 0.5

local function FormatPercent(value)
	return value .. " %"
end

local function FillConVars(page, groups, addRow)
	local convars = {}

	for _, group in ipairs(groups) do
		local card

		for _, option in ipairs(group.rows) do
			local convar = GetConVar(option.convar)
			if not convar then continue end

			if not card then
				UI.AddSection(page.Content, group.title)
				card = UI.AddCard(page.Content)
			end

			addRow(card, option, convar)
			table.insert(convars, convar)
		end
	end

	return function()
		for _, convar in ipairs(convars) do
			convar:SetString(convar:GetDefault())
		end
	end
end

function Settings:FillToggles(page)
	UI.AddReset(page, FillConVars(page, self.Toggles, function(card, option, convar)
		if option.max then
			UI.AddSlider(card, {
				name = option.name,
				min = option.min,
				max = option.max,
				get = function() return convar:GetInt() end,
				set = function(value) convar:SetInt(value) end,
				format = FormatPercent
			})

			return
		end

		UI.AddToggle(card, {
			name = option.name,
			description = option.description,
			get = function() return convar:GetBool() end,
			set = function(value) convar:SetBool(value) end
		})
	end))
	UI.AddFooterButton(page, "Tutoriel", function()
		self.Menu:Remove()
		Aeris.Tutorial:OpenMenu()
	end)
end

function Settings:FillVolumes(page)
	local resetConVars = FillConVars(page, self.Volumes, function(card, option, convar)
		UI.AddSlider(card, {
			name = option.name,
			min = 0,
			max = 100,
			get = function() return math.Round(convar:GetFloat() * 100) end,
			set = function(value) convar:SetFloat(value / 100) end,
			format = FormatPercent
		})
	end)

	UI.AddSection(page.Content, "MUSIQUE")
	UI.AddSlider(UI.AddCard(page.Content), {
		name = "OST Player",
		min = 0,
		max = 100,
		get = function() return math.Round(Aeris.Musique.Volume * 100) end,
		set = function(value) Aeris.Musique:SetVolume(value / 100) end,
		format = FormatPercent
	})

	UI.AddReset(page, function()
		resetConVars()
		Aeris.Musique:SetVolume(DEFAULT_OST_VOLUME)
	end)
end

