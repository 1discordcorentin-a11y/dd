-- oink.industries
-- lua source: addons/ld_armurerie/lua/ld_armurerie/client/cl_editor.lua
-- LockDown Armurerie - client: in-game configuration editor (staff)
-- Works on a local draft; ENREGISTRER sends it to the server, which sanitizes it,
-- writes data/ld_armurerie/config.json and broadcasts the new config.
if not CLIENT then return end

local NET = LDArmory.NET
local S = function(value) return LDUI.S(value) end
local C = LDUI.C
local noop = function() end

local DEPT_LABELS = {
	secu = "SECURITE", recherche = "RECHERCHE", logistique = "LOGISTIQUE", admin = "ADMINISTRATION",
	classd = "CLASSE-D", fim = "FIM", ic = "INSURRECTION", staff = "STAFF",
}

local HL2_WEAPONS = {
	{"weapon_pistol", "USP 9mm", "Pistol"}, {"weapon_357", "Revolver .357", "357"},
	{"weapon_smg1", "MP7", "SMG1"}, {"weapon_ar2", "Fusil a impulsion", "AR2"},
	{"weapon_shotgun", "Fusil a pompe", "Buckshot"}, {"weapon_crossbow", "Arbalete", "XBowBolt"},
	{"weapon_crowbar", "Pied-de-biche", ""}, {"weapon_stunstick", "Matraque electrique", ""},
	{"weapon_frag", "Grenade", "Grenade"}, {"weapon_rpg", "Lance-roquettes", "RPG_Round"},
	{"weapon_slam", "SLAM", "slam"},
}

---------------------------------------------------------------------------
-- Small UI helpers (all built on LDUI)
---------------------------------------------------------------------------

local function sectionTitle(parent, text, actions)
	local head = vgui.Create("DPanel", parent)
	head:Dock(TOP)
	head:SetTall(S(32))
	head:DockMargin(0, 0, 0, S(6))
	head.Paint = function(_, w, h)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, S(9), S(2), h - S(18))
		draw.SimpleText(text, "LD.Overline", S(10), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	for i = #(actions or {}), 1, -1 do
		local action = actions[i]
		local btn = LDUI.Button(head, action[1], "secondary", action[2])
		btn._font = "LD.Small"
		btn:Dock(RIGHT)
		btn:SetWide(action.wide or S(34))
		btn:DockMargin(S(4), S(3), 0, S(3))
	end
	return head
end

local function insetPanel(parent)
	local p = vgui.Create("DPanel", parent)
	p.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end
	return p
end

local function scrollIn(parent)
	local scroll = vgui.Create("DScrollPanel", parent)
	scroll:Dock(FILL)
	scroll:DockMargin(S(6), S(6), S(6), S(6))
	LDUI.StyleScroll(scroll)
	return scroll
end

local function fieldLabel(parent, text)
	local label = vgui.Create("DLabel", parent)
	label:Dock(TOP)
	label:SetTall(S(16))
	label:DockMargin(0, S(12), 0, S(4))
	label:SetFont("LD.Overline")
	label:SetTextColor(C.muted)
	label:SetText(text)
	return label
end

local function hint(parent, text)
	local label = vgui.Create("DLabel", parent)
	label:Dock(TOP)
	label:DockMargin(0, S(4), 0, 0)
	label:SetFont("LD.Caption")
	label:SetTextColor(C.dim)
	label:SetWrap(true)
	label:SetAutoStretchVertical(true)
	label:SetText(text)
	return label
end

-- Text input bound to a callback.
-- @return Panel wrap (wrap.Entry = DTextEntry)
local function textField(parent, title, value, onChange, numeric, placeholder)
	fieldLabel(parent, title)
	local wrap = LDUI.Input(parent, placeholder or "")
	wrap:Dock(TOP)
	wrap:SetTall(S(36))
	wrap.Entry:SetText(tostring(value or ""))
	if numeric then wrap.Entry:SetNumeric(true) end
	wrap.Entry.OnChange = function(self) onChange(self:GetValue()) end
	return wrap
end

-- Button opening a DermaMenu of options.
-- @param options table {{label, value}}
local function choiceField(parent, title, currentLabel, options, onPick)
	fieldLabel(parent, title)
	local btn
	btn = LDUI.Button(parent, currentLabel, "secondary", function()
		local menu = DermaMenu()
		for _, opt in ipairs(options) do
			menu:AddOption(opt[1], function()
				btn._label = opt[1]
				onPick(opt[2])
			end)
		end
		menu:Open()
	end)
	btn:Dock(TOP)
	btn:SetTall(S(36))
	btn._font = "LD.Body"
	return btn
end

-- Checkbox list of DarkRP jobs writing into `list` (job commands).
local function jobsField(parent, title, list, onChange)
	fieldLabel(parent, title)
	local filter = LDUI.Input(parent, "Filtrer les métiers...")
	filter:Dock(TOP)
	filter:SetTall(S(32))

	local box = insetPanel(parent)
	box:Dock(TOP)
	box:SetTall(S(210))
	box:DockMargin(0, S(6), 0, 0)
	local scroll = scrollIn(box)

	local entries, known = {}, {}
	for _, job in pairs(RPExtraTeams or {}) do
		local key = job.command or job.name
		if key then
			entries[#entries + 1] = {key = key, label = (job.name or key) .. "  (" .. key .. ")"}
			known[string.lower(key)] = true
		end
	end
	for _, key in ipairs(list) do
		if not known[string.lower(key)] then entries[#entries + 1] = {key = key, label = key .. "  (inconnu)"} end
	end
	table.sort(entries, function(a, b) return a.label < b.label end)

	local function indexOf(key)
		for i, v in ipairs(list) do if string.lower(v) == string.lower(key) then return i end end
	end

	local boxes = {}
	for _, entry in ipairs(entries) do
		local cb = LDUI.Checkbox(scroll, entry.label, indexOf(entry.key) ~= nil, function(on)
			local i = indexOf(entry.key)
			if on and not i then list[#list + 1] = entry.key elseif not on and i then table.remove(list, i) end
			onChange()
		end)
		cb:Dock(TOP)
		cb:SetTall(S(26))
		cb._search = string.lower(entry.label)
		boxes[#boxes + 1] = cb
	end
	if #entries == 0 then hint(scroll, "Aucun métier DarkRP détecté.") end

	filter.Entry.OnChange = function(self)
		local q = string.lower(self:GetValue())
		for _, cb in ipairs(boxes) do cb:SetVisible(q == "" or string.find(cb._search, q, 1, true) ~= nil) end
		scroll:InvalidateLayout()
	end
	hint(parent, "Aucune case cochée = accessible à tous les métiers.")
end

-- Unique id for a new entry.
local function newId(base, list)
	local used = {}
	for _, e in ipairs(list) do used[e.id] = true end
	base = LDArmory.Slug(base)
	if base == "" then base = "entree" end
	local id, n = base, 2
	while used[id] do id, n = base .. "_" .. n, n + 1 end
	return id
end

-- Weapon classes known by the client (SWEPs + HL2).
local function weaponCatalog()
	local out, seen = {}, {}
	for _, w in ipairs(HL2_WEAPONS) do
		out[#out + 1] = {class = w[1], name = w[2], ammo = w[3]}
		seen[w[1]] = true
	end
	for _, swep in ipairs(weapons.GetList()) do
		local class = swep.ClassName
		if class and not seen[class] and not string.find(class, "_base", 1, true) then
			local primary = istable(swep.Primary) and swep.Primary or {}
			out[#out + 1] = {class = class, name = swep.PrintName or class, ammo = isstring(primary.Ammo) and primary.Ammo ~= "none" and primary.Ammo or ""}
			seen[class] = true
		end
	end
	table.sort(out, function(a, b) return a.class < b.class end)
	return out
end

-- Modal weapon picker over `parent`.
-- @param onPick function(entry {class, name, ammo})
local function weaponPicker(parent, onPick)
	local scrim = vgui.Create("DPanel", parent)
	scrim:Dock(FILL)
	scrim:SetZPos(300)
	scrim.Paint = function(_, w, h)
		surface.SetDrawColor(C.void)
		surface.DrawRect(0, 0, w, h)
	end

	local box = vgui.Create("DPanel", scrim)
	box.PerformLayout = function(self)
		local pw, ph = scrim:GetSize()
		self:SetSize(math.min(S(560), pw - S(40)), math.min(S(520), ph - S(40)))
		self:SetPos((pw - self:GetWide()) * 0.5, (ph - self:GetTall()) * 0.5)
	end
	box:DockPadding(S(16), S(16), S(16), S(16))
	box.Paint = function(_, w, h)
		LDUI.PaintBevel(0, 0, w, h, S(10), C.card, C.borderHover)
		surface.SetDrawColor(C.red)
		surface.DrawRect(S(10), 0, w - S(10), S(2))
	end

	local head = sectionTitle(box, "CHOISIR UNE ARME", {{"X", function() scrim:Remove() end}})
	local search = LDUI.Input(box, "Rechercher une classe ou un nom...")
	search:Dock(TOP)
	search:SetTall(S(36))
	search:DockMargin(0, 0, 0, S(8))

	local list = insetPanel(box)
	list:Dock(FILL)
	local scroll = scrollIn(list)

	local catalog = weaponCatalog()
	local function fill(query)
		scroll:Clear()
		query = string.lower(query or "")
		local shown = 0
		for _, entry in ipairs(catalog) do
			if query == "" or string.find(string.lower(entry.class .. " " .. entry.name), query, 1, true) then
				local row = LDUI.ListRow(scroll, entry.name, entry.class .. (entry.ammo ~= "" and ("  //  " .. entry.ammo) or ""), function()
					scrim:Remove()
					onPick(entry)
				end)
				row:Dock(TOP)
				row:SetTall(S(44))
				shown = shown + 1
				if shown >= 200 then break end
			end
		end
	end
	search.Entry.OnChange = function(self) fill(self:GetValue()) end
	fill("")
	timer.Simple(0, function() if IsValid(search) then search.Entry:RequestFocus() end end)
	return scrim
end

---------------------------------------------------------------------------
-- Editor
---------------------------------------------------------------------------

-- Build the configuration page.
-- @param parent Panel
-- @param frame Panel LDUI.Frame
-- @param ent Entity|NULL locker used for "lier"
-- @return Panel page (page._onConfig called on config broadcast)
function LDArmory.BuildEditor(parent, frame, ent)
	local page = vgui.Create("DPanel", parent)
	page:Dock(FILL)
	page.Paint = noop

	local draft = table.Copy(LDArmory.Config)
	local dirty, pendingSave = false, false
	local sel = {a = 1, kind = "armory", c = nil, i = nil}
	local refreshLists, buildForm

	local function armory() return draft.armories[sel.a] end
	local function markDirty() dirty = true end

	---------------------------------------------------------------- action bar
	local bar = vgui.Create("DPanel", page)
	bar:Dock(BOTTOM)
	bar:SetTall(S(44))
	bar:DockMargin(0, S(10), 0, 0)
	bar.Paint = function(_, w, h)
		local text = dirty and "MODIFICATIONS NON ENREGISTREES" or ("SYNCHRONISE  //  data/ld_armurerie/config.json")
		draw.SimpleText(text, "LD.Caption", 0, h * 0.5, dirty and C.warn or C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local function barButton(label, variant, wide, fn)
		local btn = LDUI.Button(bar, label, variant, fn)
		btn._font = "LD.Small"
		btn:Dock(RIGHT)
		btn:SetWide(S(wide))
		btn:DockMargin(S(8), S(4), 0, S(4))
		return btn
	end

	barButton("ENREGISTRER", "primary", 150, function()
		local payload = util.Compress(util.TableToJSON(draft))
		if not payload or #payload > 60000 then
			LDUI.Toast("Configuration trop volumineuse.", "err")
			return
		end
		pendingSave = true
		net.Start(NET.SAVE)
		net.WriteUInt(#payload, 32)
		net.WriteData(payload, #payload)
		net.SendToServer()
	end)
	barButton("RECHARGER LE JSON", "secondary", 170, function()
		local function reload()
			pendingSave = true
			net.Start(NET.RELOAD)
			net.SendToServer()
		end
		if dirty then
			LDUI.Confirm(page, "Recharger le JSON ?", "Les modifications non enregistrées\nseront perdues.", reload, nil, "RECHARGER")
		else
			reload()
		end
	end)
	barButton("SAUVER LES POSITIONS", "secondary", 190, function()
		net.Start(NET.SAVESPAWNS)
		net.SendToServer()
	end)
	if IsValid(ent) then
		barButton("LIER CE POINT", "secondary", 160, function()
			local a = armory()
			if not a then return end
			if dirty then
				LDUI.Toast("Enregistrez d'abord la configuration.", "warn")
				return
			end
			net.Start(NET.ASSIGN)
			net.WriteEntity(ent)
			net.WriteString(a.id)
			net.SendToServer()
		end)
	end

	---------------------------------------------------------------- columns
	local colA = vgui.Create("DPanel", page)
	colA:Dock(LEFT)
	colA:SetWide(S(240))
	colA:DockMargin(0, 0, S(12), 0)
	colA.Paint = noop

	local colB = vgui.Create("DPanel", page)
	colB:Dock(LEFT)
	colB:SetWide(S(270))
	colB:DockMargin(0, 0, S(12), 0)
	colB.Paint = noop

	local formBox = insetPanel(page)
	formBox:Dock(FILL)
	local form = vgui.Create("DScrollPanel", formBox)
	form:Dock(FILL)
	form:DockMargin(S(16), S(8), S(12), S(12))
	LDUI.StyleScroll(form)

	-- Armories
	local armoryHalf = vgui.Create("DPanel", colA)
	armoryHalf:Dock(TOP)
	armoryHalf.Paint = noop
	colA.PerformLayout = function(_, _, h) armoryHalf:SetTall(math.floor(h * 0.45)) end
	sectionTitle(armoryHalf, "ARMURERIES", {
		{"+", function()
			local name = "Nouvelle armurerie"
			draft.armories[#draft.armories + 1] = {
				id = newId(name, draft.armories), name = name, dept = "secu", jobs = {}, groups = {},
				categories = {{id = "general", name = "General"}}, items = {},
			}
			sel = {a = #draft.armories, kind = "armory"}
			markDirty()
			refreshLists()
			buildForm()
		end},
		{"-", function()
			local a = armory()
			if not a then return end
			LDUI.Confirm(page, "Supprimer l'armurerie ?", a.name .. "\net tous ses objets.", function()
				table.remove(draft.armories, sel.a)
				sel = {a = math.max(1, sel.a - 1), kind = "armory"}
				markDirty()
				refreshLists()
				buildForm()
			end, nil, "SUPPRIMER")
		end},
	})
	local armoryBox = insetPanel(armoryHalf)
	armoryBox:Dock(FILL)
	local armoryList = scrollIn(armoryBox)

	-- Categories
	local catHalf = vgui.Create("DPanel", colA)
	catHalf:Dock(FILL)
	catHalf:DockMargin(0, S(10), 0, 0)
	catHalf.Paint = noop
	sectionTitle(catHalf, "CATEGORIES", {
		{"+", function()
			local a = armory()
			if not a then return end
			local name = "Nouvelle categorie"
			a.categories[#a.categories + 1] = {id = newId(name, a.categories), name = name}
			sel.kind, sel.c, sel.i = "category", #a.categories, nil
			markDirty()
			refreshLists()
			buildForm()
		end},
		{"-", function()
			local a = armory()
			if not a or not sel.c or #a.categories <= 1 then
				LDUI.Toast("Une armurerie garde au moins une catégorie.", "warn")
				return
			end
			local removed = table.remove(a.categories, sel.c)
			for _, item in ipairs(a.items) do
				if item.category == removed.id then item.category = a.categories[1].id end
			end
			sel.kind, sel.c, sel.i = "armory", nil, nil
			markDirty()
			refreshLists()
			buildForm()
		end},
	})
	local catBox = insetPanel(catHalf)
	catBox:Dock(FILL)
	local catList = scrollIn(catBox)

	-- Items
	sectionTitle(colB, "OBJETS", {
		{"+", function()
			local a = armory()
			if not a then return end
			local cat = sel.c and a.categories[sel.c] or a.categories[1]
			a.items[#a.items + 1] = {
				id = newId("objet", a.items), name = "Nouvel objet", class = "weapon_pistol", category = cat.id,
				ammoType = "Pistol", ammo = 0, cooldown = 0, price = 0, ammoPrice = 0, description = "", model = "", jobs = {}, groups = {},
			}
			sel.kind, sel.i = "item", #a.items
			markDirty()
			refreshLists()
			buildForm()
		end},
		{"DUP", function()
			local a = armory()
			local item = a and sel.kind == "item" and a.items[sel.i]
			if not item then return end
			local copy = table.Copy(item)
			copy.id = newId(item.id, a.items)
			copy.name = item.name .. " (copie)"
			a.items[#a.items + 1] = copy
			sel.i = #a.items
			markDirty()
			refreshLists()
			buildForm()
		end, wide = S(48)},
		{"-", function()
			local a = armory()
			if not a or sel.kind ~= "item" or not a.items[sel.i] then return end
			table.remove(a.items, sel.i)
			sel.kind, sel.i = sel.c and "category" or "armory", nil
			markDirty()
			refreshLists()
			buildForm()
		end},
	})
	local itemBox = insetPanel(colB)
	itemBox:Dock(FILL)
	local itemList = scrollIn(itemBox)

	---------------------------------------------------------------- lists
	local function listRow(parent, title, subtitle, selected, onClick)
		local row = LDUI.ListRow(parent, title, subtitle, onClick)
		row:Dock(TOP)
		row:SetTall(S(44))
		row:DockMargin(0, 0, 0, S(2))
		row._selected = selected
		return row
	end

	local function categoryName(a, id)
		for _, c in ipairs(a.categories) do if c.id == id then return c.name end end
		return "?"
	end

	refreshLists = function()
		armoryList:Clear()
		for index, a in ipairs(draft.armories) do
			listRow(armoryList, a.name, a.id .. "  //  " .. #a.items .. " objet(s)", index == sel.a, function()
				sel = {a = index, kind = "armory"}
				refreshLists()
				buildForm()
			end)
		end

		catList:Clear()
		itemList:Clear()
		local a = armory()
		if not a then return end
		listRow(catList, "Toutes les catégories", "réglages de l'armurerie", sel.c == nil, function()
			sel.kind, sel.c, sel.i = "armory", nil, nil
			refreshLists()
			buildForm()
		end)
		for index, c in ipairs(a.categories) do
			local count = 0
			for _, item in ipairs(a.items) do if item.category == c.id then count = count + 1 end end
			listRow(catList, c.name, count .. " objet(s)", sel.c == index, function()
				sel.kind, sel.c, sel.i = "category", index, nil
				refreshLists()
				buildForm()
			end)
		end

		local filter = sel.c and a.categories[sel.c] and a.categories[sel.c].id
		for index, item in ipairs(a.items) do
			if not filter or item.category == filter then
				local label = item.type == "armor" and "Armure" or item.class
				listRow(itemList, item.name, label .. "  //  " .. categoryName(a, item.category), sel.kind == "item" and sel.i == index, function()
					sel.kind, sel.i = "item", index
					refreshLists()
					buildForm()
				end)
			end
		end
	end

	---------------------------------------------------------------- forms
	local function onEdit()
		markDirty()
		refreshLists()
	end

	local function armoryForm(a)
		sectionTitle(form, "ARMURERIE")
		textField(form, "NOM", a.name, function(v) a.name = v onEdit() end)
		textField(form, "IDENTIFIANT (lien des points d'accès)", a.id, function(v) a.id = v onEdit() end)
		hint(form, "Minuscules, chiffres et _ uniquement. Changer l'identifiant délie les points d'accès déjà placés sur la map.")
		local options = {}
		for _, key in ipairs(LDArmory.DEPTS) do options[#options + 1] = {DEPT_LABELS[key] or key, key} end
		choiceField(form, "ACCENT / DEPARTEMENT", DEPT_LABELS[a.dept] or a.dept, options, function(v) a.dept = v markDirty() end)
		jobsField(form, "METIERS AUTORISES", a.jobs, markDirty)
		textField(form, "GROUPES AUTORISES (séparés par des virgules)", table.concat(a.groups, ", "), function(v)
			a.groups = {}
			for _, g in ipairs(string.Explode(",", v)) do
				g = string.Trim(g)
				if g ~= "" then a.groups[#a.groups + 1] = g end
			end
			markDirty()
		end, false, "ex : superadmin, admin")
		hint(form, "Accès accordé si le métier OU le groupe correspond. Les deux vides = tout le monde.")

		sectionTitle(form, "PARAMETRES GLOBAUX")
		local st = draft.settings
		textField(form, "DISTANCE D'UTILISATION (unités)", st.useDistance, function(v) st.useDistance = tonumber(v) or 120 markDirty() end, true)
		local t1 = LDUI.Toggle(form, "Restituer une arme annule sa recharge", st.returnResetsCooldown, function(on) st.returnResetsCooldown = on markDirty() end)
		t1:Dock(TOP)
		t1:SetTall(S(34))
		t1:DockMargin(0, S(10), 0, 0)
		local t2 = LDUI.Toggle(form, "Journaliser les retraits dans la console serveur", st.logToConsole, function(on) st.logToConsole = on markDirty() end)
		t2:Dock(TOP)
		t2:SetTall(S(34))
	end

	local function categoryForm(a, c)
		sectionTitle(form, "CATEGORIE")
		textField(form, "NOM", c.name, function(v) c.name = v onEdit() end)
		hint(form, "Identifiant : " .. c.id)
	end

	local function itemForm(a, item)
		sectionTitle(form, "OBJET")
		local nameField = textField(form, "NOM AFFICHE", item.name, function(v) item.name = v onEdit() end)
		hint(form, "Identifiant : " .. item.id .. " (utilisé pour les recharges)")

		local isArmor = item.type == "armor"
		choiceField(form, "TYPE D'OBJET", isArmor and "Armure" or "Arme", {{"Arme", "weapon"}, {"Armure", "armor"}}, function(v)
			if (v == "armor") == isArmor then return end
			item.type = v == "armor" and "armor" or nil
			if item.type == "armor" then
				item.class, item.ammoType, item.ammo, item.ammoPrice, item.model = "", "", 0, 0, ""
				item.armorAmount = 25
				if item.name == "Nouvel objet" then item.name = "Recharge d'armure" end
			else
				item.class, item.ammoType, item.armorAmount = "weapon_pistol", "Pistol", nil
			end
			onEdit()
			buildForm()
		end)

		local ammoField
		if not isArmor then
			fieldLabel(form, "CLASSE D'ARME")
			local row = vgui.Create("DPanel", form)
			row:Dock(TOP)
			row:SetTall(S(36))
			row.Paint = noop
			local classInput = LDUI.Input(row, "weapon_xxx")
			classInput:Dock(FILL)
			classInput.Entry:SetText(item.class)
			classInput.Entry.OnChange = function(self) item.class = string.Trim(self:GetValue()) onEdit() end
			local pick = LDUI.Button(row, "CHOISIR", "secondary", function()
				weaponPicker(page, function(entry)
					item.class = entry.class
					classInput.Entry:SetText(entry.class)
					if item.name == "Nouvel objet" then
						item.name = entry.name
						nameField.Entry:SetText(entry.name)
					end
					if entry.ammo ~= "" then
						item.ammoType = entry.ammo
						ammoField.Entry:SetText(entry.ammo)
					end
					onEdit()
				end)
			end)
			pick._font = "LD.Small"
			pick:Dock(RIGHT)
			pick:SetWide(S(110))
			pick:DockMargin(S(8), 0, 0, 0)
		end

		local options = {}
		local current = "?"
		for _, c in ipairs(a.categories) do
			options[#options + 1] = {c.name, c.id}
			if c.id == item.category then current = c.name end
		end
		choiceField(form, "CATEGORIE", current, options, function(v) item.category = v onEdit() end)

		if not isArmor then
			ammoField = textField(form, "TYPE DE MUNITIONS", item.ammoType, function(v) item.ammoType = string.Trim(v) markDirty() end, false, "vide = munitions de l'arme")
		end
		textField(form, "PRIX EN JETONS (0 = gratuit)", item.price or 0, function(v) item.price = tonumber(v) or 0 onEdit() end, true)
		if isArmor then
			textField(form, "POINTS D'ARMURE PAR ACHAT (1 à 255)", item.armorAmount, function(v) item.armorAmount = tonumber(v) or 25 markDirty() end, true)
			hint(form, "La recharge est limitée à l'armure maximale du joueur.")
		else
			textField(form, "MUNITIONS DONNÉES (achat et recharge)", item.ammo, function(v) item.ammo = tonumber(v) or 0 markDirty() end, true)
			textField(form, "PRIX RECHARGE MUNITIONS EN JETONS (0 = gratuit)", item.ammoPrice or 0, function(v) item.ammoPrice = tonumber(v) or 0 markDirty() end, true)
		end
		textField(form, "RECHARGE (secondes, 0 = aucune)", item.cooldown, function(v) item.cooldown = tonumber(v) or 0 onEdit() end, true)
		textField(form, "DESCRIPTION", item.description, function(v) item.description = v markDirty() end)
		if not isArmor then
			textField(form, "MODÈLE (facultatif)", item.model, function(v) item.model = string.Trim(v) markDirty() end, false, "models/weapons/w_xxx.mdl")
		end

		jobsField(form, "METIERS AUTORISES POUR CET OBJET", item.jobs, markDirty)
		textField(form, "GROUPES AUTORISES (séparés par des virgules)", table.concat(item.groups, ", "), function(v)
			item.groups = {}
			for _, g in ipairs(string.Explode(",", v)) do
				g = string.Trim(g)
				if g ~= "" then item.groups[#item.groups + 1] = g end
			end
			markDirty()
		end)
		hint(form, "S'ajoute aux règles de l'armurerie : le joueur doit avoir accès aux deux.")
	end

	buildForm = function()
		form:Clear()
		local a = armory()
		if not a then
			sectionTitle(form, "AUCUNE ARMURERIE")
			hint(form, "Créez une armurerie avec le bouton + de la colonne de gauche.")
			return
		end
		if sel.kind == "item" and a.items[sel.i] then
			itemForm(a, a.items[sel.i])
		elseif sel.kind == "category" and a.categories[sel.c] then
			categoryForm(a, a.categories[sel.c])
		else
			armoryForm(a)
		end
	end

	-- Called by the menu when the server broadcasts a config.
	page._onConfig = function()
		if dirty and not pendingSave then
			LDUI.Toast("La configuration a été modifiée par un autre membre du staff.", "warn")
			return
		end
		draft = table.Copy(LDArmory.Config)
		dirty, pendingSave = false, false
		if not draft.armories[sel.a] then sel = {a = 1, kind = "armory"} end
		local a = draft.armories[sel.a]
		if a and sel.c and not a.categories[sel.c] then sel.c, sel.kind = nil, "armory" end
		if a and sel.kind == "item" and not a.items[sel.i] then sel.kind, sel.i = "armory", nil end
		refreshLists()
		buildForm()
	end

	refreshLists()
	buildForm()
	return page
end

