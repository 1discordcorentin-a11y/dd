-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/za_creator.lua
Aeris.ZA.Creator = Aeris.ZA.Creator or {}

local Creator = Aeris.ZA.Creator
local Scene = Aeris.ZA.Scene
local Corps = Aeris.ZA.Corps
local UI = Aeris.ZA.UI
local COLORS = UI.Colors
local MAX_UNDO = 60
local CAMERA_SHIFT = 0.13
local PANEL_W = 500
local DRAG_TURN = 0.45
local AGE_MIN, AGE_MAX = 10, 99
local PREVIEW_SLOT = 1
local RESET_KEYS = {
	identite = {"taille", "peau"},
	visage = {"formes"},
	yeux = {
		"visage", "oeil_g", "oeil_d", "iris", "cils", "sourcils", "sourcils_couleur"
	},
	cheveux = {"cheveux", "meches", "frange"},
	maquillage = {"levres", "fard", "joues", "cernes", "rousseur", "grains"}
}
local TABS = {
	{key = "identite", name = "Identité", view = "corps"},
	{key = "visage", name = "Visage", view = "tete", isClear = true},
	{key = "yeux", name = "Yeux", view = "yeux", isClear = true},
	{key = "cheveux", name = "Cheveux", view = "cheveux"},
	{key = "maquillage", name = "Maquillage", view = "tete", isClear = true},
	{key = "tenue", name = "Tenue", view = "corps"},
	{key = "accessoires", name = "Accessoires", view = "cheveux"}
}
local SLOT_VIEWS = {
	haut = "haut", bas = "bas", tenue = "corps", chaussures = "pieds", jambes = "bas", coiffure = "cheveux",
	chapeau = "cheveux", lunettes = "yeux", boucles = "tete", gants = "bras_g", sac = "bas"
}

local function copy(sheet)
	return util.JSONToTable(util.TableToJSON(sheet))
end

local function commit()
	Creator.Commit()
end

local function getTab()
	for _, tab in ipairs(TABS) do
		if tab.key == Creator.tab then return tab end
	end
end

function Creator.Refresh()
	local sheet = Creator.sheet
	if getTab().isClear then
		sheet = table.Copy(sheet)
		sheet.frange = 0
	end
	Scene.Refresh(Creator.actor, sheet)
end

function Creator.Commit()
	local json = util.TableToJSON(Creator.sheet)
	if json == Creator.last then return end

	local undo = Creator.undo
	undo[#undo + 1] = Creator.last
	if #undo > MAX_UNDO then table.remove(undo, 1) end
	Creator.redo = {}
	Creator.last = json
end

local function isAllowed(slot, item)
	return not item.source or Creator.worn[slot] == item.id
end

local function getAllowed(slot)
	local items = {}
	for _, item in ipairs(Aeris.ZA.SLOTS[slot].items) do
		if isAllowed(slot, item) then items[#items + 1] = item end
	end

	return items
end

local function restore(from, to)
	local json = table.remove(from)
	if not json then return end

	to[#to + 1] = Creator.last
	Creator.last = json
	Creator.sheet = util.JSONToTable(json)
	Creator.Refresh()
	Creator.ShowTab(Creator.tab, true)
end

function Creator.Undo()
	restore(Creator.undo, Creator.redo)
end

function Creator.Redo()
	restore(Creator.redo, Creator.undo)
end

local function change(callback)
	return function(value)
		callback(Creator.sheet, value)
		Creator.Refresh()
	end
end

local function bind(key)
	return function() return Creator.sheet[key] end, change(function(sheet, value) sheet[key] = value end)
end

local function addSwatches(parent, title, palette, key, isFixed)
	UI.Section(parent, title)
	local get, set = bind(key)

	return UI.Swatches(parent, {
		palette = Aeris.ZA.PALETTES[palette], isFixed = isFixed, get = get, set = set, commit = commit
	})
end

local function getNamed(names, first)
	local items = {}
	for i, name in ipairs(names) do items[i] = {key = i - 1 + first, name = name} end

	return items
end

local function addShape(parent, shape)
	return UI.Slider(parent, {
		name = shape.name, default = 0, commit = commit,
		get = function() return Creator.sheet.formes[shape.key] or 0 end,
		set = change(function(sheet, value) sheet.formes[shape.key] = value ~= 0 and value or nil end)
	})
end

local function addShapes(parent, accept)
	local group
	for _, shape in ipairs(Aeris.ZA.SHAPES) do
		if accept(shape.group) then
			if shape.group ~= group then UI.Section(parent, shape.group == "Yeux" and "Forme" or shape.group) end
			group = shape.group
			addShape(parent, shape)
		end
	end
end

local function addPaint(parent, title, key, palette, top)
	UI.Section(parent, title, top)
	UI.Slider(parent, {
		name = "Intensité", min = 0, max = 1, commit = commit,
		get = function() return Creator.sheet[key].force end,
		set = change(function(sheet, value) sheet[key].force = value end)
	})
	UI.Swatches(parent, {
		palette = Aeris.ZA.PALETTES[palette], commit = commit,
		get = function() return Creator.sheet[key].couleur end,
		set = change(function(sheet, value)
			sheet[key].couleur = value
			if sheet[key].force == 0 then sheet[key].force = key == "levres" and 1 or 0.6 end
		end)
	})
end

local function swapBody(sheet, sex)
	local new = Aeris.ZA.Sheet.New(sex)
	sheet.sexe = sex
	sheet.objets.haut, sheet.objets.bas = new.objets.haut, new.objets.bas
	sheet.objets.coiffure, sheet.frange, sheet.cils = new.objets.coiffure, new.frange, new.cils
	sheet.objets.jambes, sheet.objets.chaussures = new.objets.jambes, new.objets.chaussures
end

local build = {}

function build.identite(parent)
	local identity = Creator.identity
	if identity then
		for _, field in ipairs({{"firstName", "Prénom"}, {"lastName", "Nom"}}) do
			UI.Section(parent, field[2], field[1] == "firstName" and 0 or 8)
			UI.Entry(parent, {
				get = function() return identity[field[1]] end,
				set = function(value) identity[field[1]] = value end,
				commit = function() end
			})
		end
		UI.Slider(parent, {
			name = "Âge", min = AGE_MIN, max = AGE_MAX, commit = function() end,
			format = function(value) return value .. " ans" end,
			get = function() return identity.age end,
			set = function(value) identity.age = math.Round(value) end
		})
	end
	UI.Section(parent, "Corps", identity and 14 or 0)
	UI.Choices(parent, {
		items = Aeris.ZA.SEXES, commit = commit,
		get = function() return Creator.sheet.sexe end,
		set = change(function(sheet, value) if sheet.sexe ~= value then swapBody(sheet, value) end end)
	})
	UI.Slider(parent, {
		name = "Taille", min = Aeris.ZA.Config.HeightMin, max = Aeris.ZA.Config.HeightMax,
		default = Aeris.ZA.Config.HeightDefault, commit = commit,
		format = function(value) return string.format("%d cm", math.Round(value * Aeris.ZA.CM_PER_SCALE)) end,
		get = function() return Creator.sheet.taille end,
		set = change(function(sheet, value) sheet.taille = value end)
	})
	addSwatches(parent, "Couleur de peau", "peau", "peau", true)
end

function build.visage(parent)
	UI.Section(parent, "Visages de départ", 0)
	local items = {}
	for i, face in ipairs(Aeris.ZA.FACES) do
		items[i] = {key = face.key, name = face.name, image = "visage_" .. face.key}
	end
	UI.Grid(parent, {
		items = items, columns = 3, ratio = 0.8, commit = commit, get = function() end,
		set = change(function(sheet, value)
			for _, face in ipairs(Aeris.ZA.FACES) do
				if face.key == value then sheet.formes = table.Copy(face.shapes) end
			end
		end)
	})
	addShapes(parent, function(group) return group ~= "Yeux" end)
end

function build.yeux(parent)
	UI.Section(parent, "Forme de base", 0)
	local shapes = getNamed(Aeris.ZA.EYE_SHAPES, 0)
	for _, shape in ipairs(shapes) do shape.image = "yeux_" .. shape.key end
	local getShape, setShape = bind("visage")
	UI.Grid(parent, {items = shapes, columns = 4, ratio = 0.62, commit = commit, get = getShape, set = setShape})
	addShapes(parent, function(group) return group == "Yeux" end)

	UI.Section(parent, "Couleur des yeux")
	Creator.eyeSide = Creator.eyeSide or "deux"
	UI.Choices(parent, {
		items = {
			{key = "deux", name = "Les deux"},
			{key = "oeil_d", name = "Œil droit"},
			{key = "oeil_g", name = "Œil gauche"}
		},
		commit = commit, get = function() return Creator.eyeSide end,
		set = function(value) Creator.eyeSide = value end
	})
	UI.Swatches(parent, {
		palette = Aeris.ZA.PALETTES.yeux, commit = commit,
		get = function() return Creator.sheet[Creator.eyeSide == "deux" and "oeil_g" or Creator.eyeSide] end,
		set = change(function(sheet, value)
			sheet.iris = 0
			if Creator.eyeSide ~= "oeil_d" then sheet.oeil_g = value end
			if Creator.eyeSide ~= "oeil_g" then sheet.oeil_d = value end
		end)
	})
	UI.Section(parent, "Motif de l'iris")
	local iris = getNamed(Aeris.ZA.IRIS, 0)
	for _, item in ipairs(iris) do
		item.paint = function(w, h) Aeris.ZA.Compo.DrawIris(item.key, Creator.sheet.oeil_g, w, h) end
	end
	local getIris, setIris = bind("iris")
	UI.Grid(parent, {items = iris, columns = 6, hasNames = false, commit = commit, get = getIris, set = setIris})

	UI.Section(parent, "Cils")
	local getLash, setLash = bind("cils")
	UI.Choices(parent, {items = getNamed(Aeris.ZA.LASHES, 1), commit = commit, get = getLash, set = setLash})
	UI.Section(parent, "Sourcils")
	local getBrow, setBrow = bind("sourcils")
	UI.Choices(parent, {items = table.Reverse(getNamed(Aeris.ZA.BROWS, 1)), commit = commit, get = getBrow, set = setBrow})
	local getColor, setColor = bind("sourcils_couleur")
	UI.Swatches(parent, {palette = Aeris.ZA.PALETTES.cheveux, commit = commit, get = getColor, set = setColor})
end

local NONE = "aucun"

local function addSlot(parent, slot, top)
	local data, allowed = Aeris.ZA.SLOTS[slot], getAllowed(slot)
	UI.Section(parent, data.name, top)
	local items = {}
	if data.optional then
		items[1] = {key = NONE, name = "Aucun", paint = function(w, h)
			local size = RY(38)
			Argon.RNDX.DrawMaterial(0, (w - size) / 2, (h - size) / 2 + RY(4), size, size, COLORS.Soft, UI.Icon("aucun"))
		end}
	end
	for _, item in ipairs(allowed) do
		items[#items + 1] = {key = item.id, name = item.name, image = item.id}
	end
	UI.Grid(parent, {
		items = items, columns = 4, commit = commit, get = function() return Creator.sheet.objets[slot] or NONE end,
		set = change(function(sheet, value)
			Scene.SetView(SLOT_VIEWS[slot])
			sheet.objets[slot] = value ~= NONE and value or nil
			sheet.teintes[slot] = nil
			if slot == "haut" or slot == "bas" then sheet.objets.tenue = nil end
			if data.hair and Aeris.ZA.ITEM_BY_ID[value].hasFront then sheet.frange = 0 end
		end)
	})
	if data.hair then return end

	UI.Swatches(parent, {
		palette = Aeris.ZA.PALETTES.tissu, commit = commit,
		get = function()
			local _, id = Corps.GetModel(Creator.sheet, slot)

			return Creator.sheet.teintes[slot] or id and Aeris.ZA.BASE_COLORS[string.sub(id, 1, 10)] or {0, 0, 0}
		end,
		set = change(function(sheet, value) sheet.teintes[slot] = value end)
	})
end

local function addTab(tab)
	return function(parent)
		local isFirst = true
		for _, slot in ipairs(Aeris.ZA.SLOT_ORDER) do
			if Aeris.ZA.SLOTS[slot].tab == tab and getAllowed(slot)[1] then
				addSlot(parent, slot, isFirst and 0 or 20)
				isFirst = false
			end
		end
		local note = UI.Dock(parent, "DPanel", RY(54), RY(16))
		note.Paint = function(_, _, h)
			UI.Text("D'autres pièces chez le vendeur de tenues", 17, "Medium", 0, h * 0.28, COLORS.Soft)
			UI.Text("et dans les coffres cosmétiques.", 17, "Medium", 0, h * 0.72, COLORS.Soft)
		end
	end
end
build.tenue = addTab("tenue")
build.accessoires = addTab("accessoires")

function build.cheveux(parent)
	addSlot(parent, "coiffure", 0)
	UI.Section(parent, "Frange")
	local bangs = getNamed(Aeris.ZA.BANGS, 0)
	local getBangs, setBangs = bind("frange")
	UI.Choices(parent, {items = bangs, columns = 3, commit = commit, get = getBangs, set = setBangs})
	UI.Section(parent, "Couleur")
	UI.Swatches(parent, {
		palette = Aeris.ZA.PALETTES.cheveux, commit = commit, get = function() return Creator.sheet.cheveux end,
		set = change(function(sheet, value)
			local wasPlain = util.TableToJSON(sheet.cheveux) == util.TableToJSON(sheet.meches)
			sheet.cheveux = value
			if wasPlain then sheet.meches = value end
		end)
	})
	addSwatches(parent, "Mèches", "cheveux", "meches")
end

local function addMoles(parent)
	UI.Section(parent, "Grains de beauté")
	local panel = UI.Dock(parent, "DPanel", RY(42), RY(4))
	panel.Paint = nil
	for i in ipairs(Aeris.ZA.MOLES) do
		local button = UI.Button(panel, {
			w = RY(42), h = RY(42), label = tostring(i), size = 18, color = COLORS.Card, hover = COLORS.CardHover,
			text = COLORS.Text,
			isActive = function() return Creator.sheet.grains[i] == true end,
			click = function()
				local moles = Creator.sheet.grains
				for j = 1, #Aeris.ZA.MOLES do moles[j] = moles[j] == true end
				moles[i] = not moles[i]
				Creator.Refresh()
				commit()
			end
		})
		button:SetPos((i - 1) * RY(52), 0)
	end
end

function build.maquillage(parent)
	addPaint(parent, "Lèvres", "levres", "levres", 0)
	addPaint(parent, "Fard à paupières", "fard", "fard")
	addPaint(parent, "Joues", "joues", "fard")
	UI.Section(parent, "Peau")
	UI.Slider(parent, {
		name = "Cernes", min = 0, max = 1, commit = commit, get = function() return Creator.sheet.cernes end,
		set = change(function(sheet, value) sheet.cernes = value end)
	})
	UI.Section(parent, "Taches de rousseur")
	local getFreckles, setFreckles = bind("rousseur")
	UI.Choices(parent, {
		items = getNamed(Aeris.ZA.FRECKLES, 0), columns = 2, commit = commit, get = getFreckles, set = setFreckles
	})
	addMoles(parent)
end

function Creator.ShowTab(key, keepsView)
	local scroll = Creator.scroll
	local offset = keepsView and Creator.tab == key and scroll:GetVBar():GetScroll() or 0
	Creator.tab = key
	scroll:Clear()
	build[key](scroll)
	scroll:InvalidateLayout(true)
	timer.Simple(0, function()
		if IsValid(scroll) then scroll:GetVBar():SetScroll(offset) end
	end)
	Creator.Refresh()
	if not keepsView then Scene.SetView(getTab().view) end
end

function Creator.ResetTab()
	local new = Aeris.ZA.Sheet.New(Creator.sheet.sexe)
	local tab = Creator.tab
	for _, key in ipairs(RESET_KEYS[tab] or {}) do Creator.sheet[key] = new[key] end
	if tab == "yeux" then
		for _, shape in ipairs(Aeris.ZA.SHAPES) do
			if shape.group == "Yeux" then Creator.sheet.formes[shape.key] = nil end
		end
	end
	for slot, data in pairs(Aeris.ZA.SLOTS) do
		if data.tab == tab then Creator.sheet.objets[slot], Creator.sheet.teintes[slot] = new.objets[slot], nil end
	end
	Creator.Refresh()
	commit()
	Creator.ShowTab(tab, true)
end

local function pick(list)
	local color = list[math.random(#list)]

	return {color.r, color.g, color.b}
end

local RANDOM_SHAPE = 0.7

function Creator.Randomize()
	local sheet = Creator.sheet
	local palettes = Aeris.ZA.PALETTES
	sheet.visage = math.random(0, #Aeris.ZA.EYE_SHAPES - 1)
	sheet.peau = pick(palettes.peau)
	sheet.formes = {}
	for _, shape in ipairs(Aeris.ZA.SHAPES) do sheet.formes[shape.key] = math.Rand(-RANDOM_SHAPE, RANDOM_SHAPE) end
	sheet.oeil_g = pick(palettes.yeux)
	sheet.oeil_d = math.random(8) == 1 and pick(palettes.yeux) or sheet.oeil_g
	sheet.iris = math.random(6) == 1 and math.random(#Aeris.ZA.IRIS - 1) or 0
	sheet.cheveux = pick(palettes.cheveux)
	sheet.meches = math.random(3) == 1 and pick(palettes.cheveux) or sheet.cheveux
	sheet.sourcils_couleur = sheet.cheveux
	sheet.sourcils = math.random(#Aeris.ZA.BROWS)
	sheet.frange = math.random(0, #Aeris.ZA.BANGS - 1)
	sheet.rousseur = math.random(4) == 1 and math.random(#Aeris.ZA.FRECKLES - 1) or 0
	sheet.teintes = {}
	for slot, data in pairs(Aeris.ZA.SLOTS) do
		local allowed = getAllowed(slot)
		local isSkipped = not allowed[1] or data.optional and math.random(4) > 1
		sheet.objets[slot] = not isSkipped and allowed[math.random(#allowed)].id or nil
		if not isSkipped and not data.hair and math.random(2) == 1 then sheet.teintes[slot] = pick(palettes.tissu) end
	end
	if Aeris.ZA.ITEM_BY_ID[sheet.objets.coiffure].hasFront then sheet.frange = 0 end
	Creator.Refresh()
	commit()
	Creator.ShowTab(Creator.tab, true)
end

function Creator.AddStage(frame)
	frame.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end

		self.dragX = gui.MouseX()
		self:MouseCapture(true)
	end
	frame.OnMouseReleased = function(self)
		self.dragX = nil
		self:MouseCapture(false)
	end
	frame.OnCursorMoved = function(self)
		if not self.dragX or not Scene.focus then return end

		local x = gui.MouseX()
		Scene.focus.goalYaw = Scene.focus.goalYaw + (x - self.dragX) * DRAG_TURN
		self.dragX = x
	end
	frame.OnMouseWheeled = function(_, delta) Scene.Zoom(delta) end
end

local function addRail(frame)
	local size, gap = RY(68), RY(12)
	local y = (ScrH() - #TABS * (size + gap) + gap) / 2
	for i, tab in ipairs(TABS) do
		local button = UI.Button(frame, {
			w = size, h = size, icon = tab.key, iconSize = RY(34), radius = RY(22),
			isActive = function() return Creator.tab == tab.key end,
			click = function() Creator.ShowTab(tab.key) end
		})
		button:SetPos(RY(36), y + (i - 1) * (size + gap))
	end
end

local function addPanel(frame)
	local height = ScrH() - RY(160)
	local panel = UI.Panel(frame, RY(124), RY(80), RY(PANEL_W), height)
	local paint = panel.Paint
	panel.Paint = function(self, w, h)
		paint(self, w, h)
		UI.Text(getTab().name, 30, "Bold", RY(28), RY(44), COLORS.Text)
	end
	local reset = UI.Button(panel, {
		w = RY(44), h = RY(44), icon = "annuler_tout", iconSize = RY(22), color = COLORS.Card, hover = COLORS.CardHover,
		text = COLORS.Text, tip = "Réinitialiser cette rubrique", click = Creator.ResetTab
	})
	reset:SetPos(RY(PANEL_W - 66), RY(22))
	Creator.scroll = UI.Scroll(panel, RY(28), RY(82), RY(PANEL_W - 42), height - RY(104))
end

local function addTools(frame)
	local size, gap = RY(54), RY(10)
	local tools = {
		{icon = "hasard", tip = "Au hasard", click = Creator.Randomize},
		{icon = "refaire", tip = "Rétablir", click = Creator.Redo, isEnabled = function() return #Creator.redo > 0 end},
		{icon = "annuler", tip = "Annuler", click = Creator.Undo, isEnabled = function() return #Creator.undo > 0 end}
	}
	for i, tool in ipairs(tools) do
		tool.w, tool.h, tool.iconSize = size, size, RY(26)
		UI.Button(frame, tool):SetPos(ScrW() - RY(36) - i * size - (i - 1) * gap, RY(36))
	end
	local cancel = UI.Button(frame, {
		w = RY(150), h = RY(60), label = Creator.identity and "Retour" or "Plus tard", size = 21, click = Creator.Close
	})
	cancel:SetPos(ScrW() - RY(36 + 230 + 12 + 150), ScrH() - RY(96))
	local save = UI.Button(frame, {
		w = RY(230), h = RY(60), icon = "valider", label = "Enregistrer", size = 21, color = COLORS.Brand,
		hover = COLORS.BrandHover, click = Creator.Save
	})
	save:SetPos(ScrW() - RY(36 + 230), ScrH() - RY(96))
end

local function addTries(frame)
	local width, padding = RY(180), RY(14)
	local buttonH, gap, titleH = RY(38), RY(6), RY(36)
	local groups = {
		{title = "Expression", items = Aeris.ZA.EXPRESSIONS,
			isActive = function(item) return Creator.actor.ent.ZaExpression == item.key end,
			click = function(item)
				local ent = Creator.actor.ent
				ent.ZaExpression = ent.ZaExpression ~= item.key and item.key or nil
			end},
		{title = "Animation", items = Aeris.ZA.ANIMATIONS,
			isActive = function(item) return Creator.actor.ent.ZaAnimation == item.key end,
			click = function(item)
				Scene.SetView("corps")
				Scene.Play(Creator.actor, item)
			end}
	}
	local y = RY(112)
	for _, group in ipairs(groups) do
		local height = titleH + #group.items * (buttonH + gap) + padding * 1.5
		local panel = UI.Panel(frame, ScrW() - RY(36) - width, y, width, height)
		local paint = panel.Paint
		panel.Paint = function(self, w, h)
			paint(self, w, h)
			UI.Text(group.title, 19, "Bold", w / 2, padding / 2 + titleH / 2 + RY(2), COLORS.Text, TEXT_ALIGN_CENTER)
		end
		for i, item in ipairs(group.items) do
			local button = UI.Button(panel, {
				w = width - padding * 2, h = buttonH, label = item.name, size = 17, radius = RY(12), color = COLORS.Card,
				hover = COLORS.CardHover, text = COLORS.Text, isActive = function() return group.isActive(item) end,
				click = function() group.click(item) end
			})
			button:SetPos(padding, padding / 2 + titleH + RY(4) + (i - 1) * (buttonH + gap))
		end
		y = y + height + RY(16)
	end
end

local function open(sheet)
	Creator.Remove()
	Creator.sheet = Aeris.ZA.Sheet.Copy(sheet)
	Creator.worn = table.Copy(Creator.sheet.objets)
	Creator.last = util.TableToJSON(Creator.sheet)
	Creator.undo, Creator.redo, Creator.tab = {}, {}, "identite"
	Scene.Open()
	Scene.Clear()
	Creator.actor = Scene.AddActor(Creator.sheet, 0, PREVIEW_SLOT)
	Scene.focus = Creator.actor
	Scene.shift = CAMERA_SHIFT

	local frame = vgui.Create("EditablePanel")
	frame:SetSize(ScrW(), ScrH())
	frame:MakePopup()
	Creator.frame, Scene.owner = frame, frame
	Aeris.CharacterCreator.vTrainerFrame = frame
	Creator.AddStage(frame)
	addRail(frame)
	addPanel(frame)
	addTools(frame)
	addTries(frame)
	Creator.ShowTab("identite")
end

function Aeris.CharacterCreator:OpenTrainerFrame()
	Creator.identity = {firstName = "", lastName = "", age = self.Config.Trainer.DefaultAge}
	Creator.slot, Creator.onDone = self.CreatingSlot or 1, nil
	open(Aeris.ZA.Sheet.New(math.random(2) == 1 and "f" or "m"))
end

function Creator.OpenLook(slot, sheet, onDone)
	Creator.identity = nil
	Creator.slot, Creator.onDone = slot, onDone
	open(sheet)
end

function Creator.Remove()
	if not IsValid(Creator.frame) then return end

	Creator.frame:Remove()
	Creator.frame = nil
	Scene.Close()
end

function Creator.Close()
	Creator.Remove()
	if Creator.onDone then return Creator.onDone() end

	Aeris.CharacterCreator:OpenMainFrame()
end

local function saveLook()
	net.Start("Aeris:CharacterCreator:SetLook")
	net.WriteUInt(Creator.slot, 3)
	Aeris.ZA.Sheet.Write(Aeris.ZA.Sheet.Copy(Creator.sheet))
	net.SendToServer()
	Creator.Close()
end

function Creator.Save()
	local identity = Creator.identity
	if not identity then return saveLook() end

	local config = Aeris.CharacterCreator.Config.Trainer
	local isValid, first, last = Aeris.CharacterCreator:ValidateTrainerNames(identity.firstName, identity.lastName)
	if not isValid then
		Creator.ShowTab("identite")
		Aeris.Modals:CreateModal({
			title = "Nom incomplet",
			content = string.format("Le prénom et le nom doivent faire de %d à %d caractères chacun.", config.MinNameLength,
				config.MaxNameLength),
			confirm = "OK"
		})

		return
	end

	net.Start("Aeris:CharacterCreator:SetTrainer")
	net.WriteUInt(Creator.slot, 3)
	Aeris.CharacterCreator:WriteTrainerDraft({
		firstName = first, lastName = last, age = identity.age, gender = "male",
		za = Aeris.ZA.Sheet.Copy(Creator.sheet)
	})
	net.SendToServer()
end

