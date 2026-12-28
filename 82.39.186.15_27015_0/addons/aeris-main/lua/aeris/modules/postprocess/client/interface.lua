-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/postprocess/client/interface.lua
local PostProcess = Aeris.PostProcess
local CONFIG = PostProcess.Config

local PRESET_COLUMNS = 3
local EFFECT_HEIGHT = 54
local DELETE_SIZE = 26

local function AddEffect(parent, effect)
	local UI = Aeris.Settings.UI

	local function isOn()
		return PostProcess.Effects[effect.id].on
	end

	local card = UI.AddCard(parent)
	card:DockMargin(0, 0, 0, RY(10))
	UI.AddToggle(card, {
		name = effect.name,
		height = EFFECT_HEIGHT,
		get = isOn,
		set = function(value) PostProcess:SetEffect(effect.id, value) end
	})
	local closedHeight = card:GetTall()

	for _, param in ipairs(effect.params) do
		UI.AddSlider(card, {
			name = param.name,
			min = param.min,
			max = param.max,
			get = function() return PostProcess.Effects[effect.id][param.id] end,
			set = function(value) PostProcess:SetValue(effect.id, param.id, value) end,
			format = function(value) return param.min < 0 and value > 0 and "+" .. value or value end
		})
	end

	local openHeight = card:GetTall()
	card:SetTall(isOn() and openHeight or closedHeight)
	card.Think = function(self)
		local target = isOn() and openHeight or closedHeight
		if self:GetTall() == target then return end

		self:SetTall(math.Approach(self:GetTall(), target, math.max(1, FrameTime() * RY(1400))))
	end
end

local function AddPreset(grid, key, preset)
	return Aeris.Settings.UI.AddChoice(grid, preset.name, function()
		return PostProcess.Enabled and PostProcess.Preset == key
	end, function()
		PostProcess:ApplyPreset(key, preset.effects)
	end)
end

local function ConfirmDelete(name, onDeleted)
	Aeris.Modals:CreateModal({
		title = "Supprimer",
		content = "Supprimer le préréglage « " .. name .. " » ?",
		type = "two-choices",
		confirm = "Supprimer",
		callback = function()
			PostProcess:DeletePreset(name)
			onDeleted()
		end
	})
end

local function AddDeleteButton(button, name, onDeleted)
	local delete = Aeris.Settings.UI.AddIconButton(button, "aeris/close_icon.png", RY(DELETE_SIZE), RY(10))
	delete.DoClick = function()
		ConfirmDelete(name, onDeleted)
	end
	button.PerformLayout = function(_, w, h)
		delete:SetPos(w - delete:GetWide() - RY(8), (h - delete:GetTall()) / 2)
	end
end

local function AskPresetName(onSaved)
	Aeris.Modals:CreateModal({
		title = "Nouveau prÉrÉglage",
		content = "Donnez un nom à vos réglages actuels.",
		type = "textentry",
		placeholder = "Nom du préréglage",
		confirm = "Enregistrer",
		callback = function(_, data)
			PostProcess:SavePreset(data.entry_value or "")
			onSaved()
		end
	})
end

local function FillPresets(grid)
	grid:Clear()
	grid.items = {}

	local function refresh()
		if IsValid(grid) then FillPresets(grid) end
	end

	for _, preset in ipairs(CONFIG.Presets) do
		AddPreset(grid, preset.id, preset)
	end

	for _, preset in ipairs(PostProcess.Saved) do
		AddDeleteButton(AddPreset(grid, "saved:" .. preset.name, preset), preset.name, refresh)
	end

	if #PostProcess.Saved < CONFIG.MaxSaved then
		local save = Aeris.Settings.UI.AddTextButton(grid, "+ Enregistrer", true)
		save.DoClick = function()
			AskPresetName(refresh)
		end
		table.insert(grid.items, save)
	end

	grid:InvalidateLayout()
end

function PostProcess:FillSettings(page)
	local UI = Aeris.Settings.UI

	UI.AddToggle(UI.AddCard(page.Content), {
		name = "Activer les effets visuels",
		description = "Tout couper d'un coup sans perdre vos réglages",
		get = function() return self.Enabled end,
		set = function(value) self:SetEnabled(value) end
	})

	UI.AddSection(page.Content, "PRÉRÉGLAGES")
	FillPresets(UI.AddGrid(page.Content, PRESET_COLUMNS))

	UI.AddSection(page.Content, "EFFETS")
	for _, effect in ipairs(CONFIG.Effects) do
		AddEffect(page.Content, effect)
	end

	UI.AddReset(page, function() self:Reset() end)

	local compare = UI.AddFooterButton(page, "Maintenir : avant", function() end)
	compare.Think = function(button)
		self:SetBypass(button:IsDown())
	end
	page.OnRemove = function()
		self:SetBypass(false)
	end
end

concommand.Add("aeris_postprocess", function()
	Aeris.Settings:OpenMenu("effets")
end)

