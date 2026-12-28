-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/pokemon_frame.lua
local Creator = Aeris.ZA.Creator
local Scene = Aeris.ZA.Scene
local UI = Aeris.ZA.UI
local COLORS = UI.Colors
local VIEW_NAME = "pokemon"
local VIEW_FILL = 3
local CAMERA_SHIFT = 0.03
local MARGIN = 36
local PANEL_Y = 80
local LIST_W, INFO_W = 500, 400
local PADDING = 28
local TEXT_SIZE = 18
local LINE_H = 25
local TILE_H, TAG_H = 66, 34
local GAP = 8
local LBS_PER_KG = 2.20462
local ALL = "tous"
local STATS = {{"attack", "Attaque"}, {"defense", "Défense"}, {"speed", "Vitesse"}}

local view = {pitch = 5, up = 0, distance = 0}
Aeris.ZA.VIEWS[VIEW_NAME] = view

local function getTypes(pokemon)
	return istable(pokemon.type) and pokemon.type or {pokemon.type}
end

local function getStarters()
	local pokemons = {}
	for i, id in ipairs(Aeris.CharacterCreator:GetStarterPokemonIDs()) do
		pokemons[i] = Aeris.CharacterCreator:GetPokemonByID(id)
	end

	return pokemons
end

local function getFilters()
	local filters, known = {{key = ALL, name = "Tous"}}, {}
	for _, pokemon in ipairs(getStarters()) do
		local key = Aeris.CharacterCreator:GetPokemonType(pokemon.type)
		if not known[key] then filters[#filters + 1] = {key = key, name = Aeris.Config.PokemonTypes[key].name} end
		known[key] = true
	end

	return filters
end

local function isShown(pokemon)
	local search = string.lower(string.Trim(Creator.search))
	local isFound = string.find(pokemon.id, search, 1, true) or string.find(string.lower(pokemon.name), search, 1, true)

	return isFound and (Creator.filter == ALL or table.HasValue(getTypes(pokemon), Creator.filter))
end

local function formatNumber(value)
	return (string.gsub(string.format("%.1f", value), "%.", ","))
end

local function addEntry(parent, placeholder, key)
	local entry = UI.Entry(parent, {
		get = function() return Creator[key] end,
		set = function(value)
			Creator[key] = value
			if key == "search" then Creator.ShowPokemons() end
		end,
		commit = function() end
	})
	local paint = entry.Paint
	entry.Paint = function(self, w, h)
		paint(self, w, h)
		if self:GetText() == "" then UI.Text(placeholder, TEXT_SIZE, "Medium", RY(6), h / 2, COLORS.Soft) end
	end

	return entry
end

local function addText(parent, text, width, top)
	local lines = UI.Wrap(text, TEXT_SIZE, width)
	local panel = UI.Dock(parent, "DPanel", #lines * RY(LINE_H), RY(top))
	panel.Paint = function()
		for i, line in ipairs(lines) do
			UI.Text(line, TEXT_SIZE, "Medium", 0, (i - 0.5) * RY(LINE_H), COLORS.Soft)
		end
	end
end

local function addTiles(parent, tiles, top)
	local panel = UI.Dock(parent, "DPanel", RY(TILE_H), RY(top))
	panel.Paint = function(_, w, h)
		local width = (w - RY(GAP) * (#tiles - 1)) / #tiles
		for i, tile in ipairs(tiles) do
			local x = (i - 1) * (width + RY(GAP))
			Argon.RNDX.Draw(RY(14), x, 0, width, h, COLORS.Card)
			UI.Text(tile[1], 16, "Medium", x + width / 2, h * 0.3, COLORS.Soft, TEXT_ALIGN_CENTER)
			UI.Text(tile[2], 20, "SemiBold", x + width / 2, h * 0.68, COLORS.Text, TEXT_ALIGN_CENTER)
		end
	end
end

local function addTypes(parent, types, width, top)
	local tags, x, y = {}, 0, 0
	for _, key in ipairs(types) do
		local data = Aeris.Config.PokemonTypes[key]
		local w = UI.GetWidth(data.name, TEXT_SIZE, "SemiBold") + RY(44)
		if x + w > width then x, y = 0, y + RY(TAG_H + GAP) end
		tags[#tags + 1] = {name = data.name, color = data.color1, x = x, y = y, w = w}
		x = x + w + RY(GAP)
	end
	local panel = UI.Dock(parent, "DPanel", y + RY(TAG_H), RY(top))
	panel.Paint = function()
		for _, tag in ipairs(tags) do
			Argon.RNDX.Draw(RY(TAG_H / 2), tag.x, tag.y, tag.w, RY(TAG_H), COLORS.Card)
			Argon.RNDX.DrawCircle(tag.x + RY(18), tag.y + RY(TAG_H / 2), RY(14), tag.color)
			UI.Text(tag.name, TEXT_SIZE, "SemiBold", tag.x + RY(32), tag.y + RY(TAG_H / 2), COLORS.Text)
		end
	end
end

local function getDefenses(pokemon, isResistant)
	local types = {}
	for key, value in SortedPairs(pokemon.defenses) do
		if value == isResistant then types[#types + 1] = key end
	end

	return types
end

local function showInfo()
	local pokemon, scroll = Creator.pokemon, Creator.info
	local width = RY(INFO_W - PADDING * 2)
	scroll:Clear()
	scroll:GetVBar():SetScroll(0)
	addTypes(scroll, getTypes(pokemon), width, 0)
	addText(scroll, pokemon.description, width, 12)
	addTiles(scroll, {
		{"Taille", formatNumber(pokemon.tall) .. " m"},
		{"Poids", formatNumber(pokemon.weight) .. " kg (" .. formatNumber(pokemon.weight * LBS_PER_KG) .. " lbs)"}
	}, 14)

	local stats = {{"PV", pokemon.hp}}
	local base = Aeris.Stats.BaseStats[pokemon.id] or {}
	for i, stat in ipairs(STATS) do stats[i + 1] = {stat[2], base[stat[1]] or "-"} end
	UI.Section(scroll, "Statistiques")
	addTiles(scroll, stats, 4)

	UI.Section(scroll, "Résiste à")
	addTypes(scroll, getDefenses(pokemon, true), width, 4)
	UI.Section(scroll, "Craint")
	addTypes(scroll, getDefenses(pokemon, false), width, 4)
end

local function select(pokemon)
	local isFirst = Creator.pokemon == nil
	Creator.pokemon = pokemon
	Scene.Clear()
	local actor = Scene.AddPokemon(pokemon.model, 0)
	Creator.actor, Scene.focus = actor, actor

	local scale, sequence = actor.ent:GetModelScale(), actor.ent:GetSequenceInfo(actor.ent:GetSequence())
	local size = (sequence.bbmax - sequence.bbmin) * scale
	actor.ground = math.max(0, -sequence.bbmin.z * scale)
	view.up = size.z / 2
	view.distance = math.max(size.y, size.z) * VIEW_FILL
	Scene.SetView(VIEW_NAME, isFirst)
	showInfo()
end

function Creator.ShowPokemons()
	local scroll, items = Creator.scroll, {}
	for _, pokemon in ipairs(getStarters()) do
		if isShown(pokemon) then
			items[#items + 1] = {key = pokemon.id, name = pokemon.name, paint = function(w, h)
				local size = math.min(w, h) - RY(6)
				Aeris.PokemonIcon:Draw(Argon.RNDX, pokemon.id, (w - size) / 2, RY(6), size, size)
			end}
		end
	end
	scroll:Clear()
	scroll:GetVBar():SetScroll(0)
	if not items[1] then return addText(scroll, "Aucun Pokémon trouvé.", scroll:GetWide(), 4) end

	UI.Grid(scroll, {
		items = items, columns = 4, commit = function() end, get = function() return Creator.pokemon.id end,
		set = function(id)
			if id ~= Creator.pokemon.id then select(Aeris.CharacterCreator:GetPokemonByID(id)) end
		end
	})
end

local function addHolder(panel, y, height)
	local holder = vgui.Create("DPanel", panel)
	holder:SetPos(RY(PADDING), y)
	holder:SetSize(panel:GetWide() - RY(PADDING + 14), height)
	holder.Paint = nil

	return holder
end

local function addList(frame)
	local height = ScrH() - RY(PANEL_Y * 2)
	local panel = UI.Panel(frame, RY(MARGIN), RY(PANEL_Y), RY(LIST_W), height)
	local paint = panel.Paint
	panel.Paint = function(self, w, h)
		paint(self, w, h)
		UI.Text("Votre Pokémon", 30, "Bold", RY(PADDING), RY(44), COLORS.Text)
	end
	addEntry(addHolder(panel, RY(74), RY(56)), "Rechercher un Pokémon", "search")
	UI.Choices(addHolder(panel, RY(134), RY(46)), {
		items = getFilters(), commit = Creator.ShowPokemons,
		get = function() return Creator.filter end,
		set = function(value) Creator.filter = value end
	})
	Creator.scroll = UI.Scroll(panel, RY(PADDING), RY(190), RY(LIST_W - PADDING - 14), height - RY(212))
end

local function addInfo(frame)
	local height = ScrH() - RY(PANEL_Y + 120)
	local panel = UI.Panel(frame, ScrW() - RY(MARGIN + INFO_W), RY(PANEL_Y), RY(INFO_W), height)
	local paint = panel.Paint
	panel.Paint = function(self, w, h)
		paint(self, w, h)
		UI.Text(Creator.pokemon.name, 30, "Bold", RY(PADDING), RY(42), COLORS.Text)
		UI.Text(Creator.pokemon.species, TEXT_SIZE, "Medium", RY(PADDING), RY(74), COLORS.Soft)
	end
	Creator.info = UI.Scroll(panel, RY(PADDING), RY(98), RY(INFO_W - PADDING - 14), height - RY(98 + 114))
	local holder = addHolder(panel, height - RY(106), RY(92))
	UI.Section(holder, "Surnom", 0)
	addEntry(holder, "Facultatif, " .. Aeris.Surnom:GetLengthText(), "surnom")
end

local function create()
	local surnom, message = string.Trim(Creator.surnom), nil
	if surnom ~= "" then surnom, message = Aeris.Surnom:Validate(surnom) end
	if not surnom then
		return Aeris.Modals:CreateModal({title = "Surnom invalide", content = message, confirm = "OK"})
	end

	Creator.Remove()
	Aeris:PlaySound("ccc/play", 0.4)
	net.Start("Aeris:CharacterCreator:SetPokemon")
	net.WriteUInt(Aeris.CharacterCreator.CreatingSlot or 1, 3)
	net.WriteString(Creator.pokemon.id)
	net.WriteString(surnom)
	net.SendToServer()
	Aeris.CharacterCreator.CreatingSlot = nil
end

local function addButtons(frame)
	local y = ScrH() - RY(96)
	UI.Button(frame, {w = RY(150), h = RY(60), label = "Retour", size = 21, click = Creator.Close})
		:SetPos(ScrW() - RY(MARGIN + INFO_W), y)
	UI.Button(frame, {
		w = RY(INFO_W - 162), h = RY(60), icon = "jouer", label = "Commencer", size = 21, color = COLORS.Brand,
		hover = COLORS.BrandHover, click = create
	}):SetPos(ScrW() - RY(MARGIN + INFO_W - 162), y)
end

function Aeris.CharacterCreator:OpenPokemonFrame()
	Creator.Remove()
	Creator.onDone, Creator.pokemon = nil, nil
	Creator.search, Creator.surnom, Creator.filter = "", "", ALL
	Scene.Open()
	Scene.shift = CAMERA_SHIFT

	local frame = vgui.Create("EditablePanel")
	frame:SetSize(ScrW(), ScrH())
	frame:MakePopup()
	Creator.frame, Scene.owner, self.vPokemonFrame = frame, frame, frame
	Creator.AddStage(frame)
	addList(frame)
	addInfo(frame)
	addButtons(frame)
	select(getStarters()[1])
	Creator.ShowPokemons()
end

