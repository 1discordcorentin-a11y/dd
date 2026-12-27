-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/autorun/marnal_weapon_copy.lua
-- Chaque arme créée reçoit une copie de sa définition et de toutes ses bases (weapons.Get). Cette copie est préparée ici
-- sous forme de code, une fois par classe. Les définitions sont comparées à celles de la préparation, au plus une fois par
-- seconde : si l'une a changé, la copie d'origine reprend la main et la préparation est refaite.
if SERVER then jit.off(true, true) end

local CHECK_INTERVAL = 1
local PREPARE_INTERVAL = 0.05
local TIMER = "MarnalWeaponCopy"

local getOriginal = MARNAL_WEAPON_GET or weapons.Get
MARNAL_WEAPON_GET = getOriginal

local plans, levels, shared, queue, queued = {}, {}, {}, {}, {}

-- Contenu d'une définition : { table, copie à plat, nombre de champs, table suivante, ... }
local function snapshot(root)
	local list, pending, seen = {}, {root}, {[root] = true}

	while #pending > 0 do
		local source = table.remove(pending)
		local flat, count = {}, 0

		for key, value in pairs(source) do
			flat[key], count = value, count + 1

			if istable(value) and not seen[value] then
				seen[value] = true
				pending[#pending + 1] = value
			end
		end

		local n = #list
		list[n + 1], list[n + 2], list[n + 3] = source, flat, count
	end

	return list
end

local function isUnchanged(list)
	for i = 1, #list, 3 do
		local flat, count = list[i + 1], 0

		for key, value in pairs(list[i]) do
			if flat[key] ~= value then return false end

			count = count + 1
		end

		if count ~= list[i + 2] then return false end
	end

	return true
end

local function isLevelValid(level)
	local now = CurTime()

	if level.checked and now >= level.checked and now < level.checked + CHECK_INTERVAL then return true end

	level.checked = weapons.GetStored(level.name) == level.stored and isUnchanged(level.content) and now or nil

	return level.checked ~= nil
end

local function isValid(plan)
	for _, level in ipairs(plan.chain) do
		if not isLevelValid(level) then return false end
	end

	return true
end

local function getLevel(name)
	local level = levels[name]

	if level and isLevelValid(level) then return level end

	local stored = weapons.GetStored(name)

	if not stored then return end

	level = {name = name, stored = stored, content = snapshot(stored), checked = CurTime()}
	levels[name] = level

	return level
end

-- Écrit le code qui recrée la copie, avec les mêmes tables partagées et les mêmes métatables.
-- « b » est la copie de la base, faite par son propre code ; « r » contient ce qui ne s'écrit pas (fonctions, vecteurs...).
local function compile(class, template, buildBase)
	local refs, refIndex, paths, links = {}, {}, {}, {}

	local function literal(value)
		if isstring(value) then return (string.format("%q", value):gsub("\n", "n"):gsub("\r", "\\r"):gsub("%z", "\\0")) end
		if isbool(value) then return tostring(value) end
		if isnumber(value) and value - value == 0 then return string.format("%.17g", value) end

		if not refIndex[value] then
			refs[#refs + 1] = value
			refIndex[value] = #refs
		end

		return "r[" .. refIndex[value] .. "]"
	end

	local function mapBase(source, path)
		paths[source] = path

		for key, value in pairs(source) do
			if istable(value) and not paths[value] then mapBase(value, path .. "[" .. literal(key) .. "]") end
		end
	end

	local function write(source, path)
		paths[source] = path

		local fields, listed = {}, #source

		for i = 1, listed do
			fields[i] = "nil"
		end

		for key, value in pairs(source) do
			local index = "[" .. literal(key) .. "]"
			local text

			if not istable(value) then
				text = literal(value)
			elseif not paths[value] then
				text = write(value, path .. index)
			elseif string.StartsWith(paths[value], "b") then
				text = paths[value]
			else
				links[#links + 1] = path .. index .. "=" .. paths[value]
				text = "false"
			end

			if isnumber(key) and key >= 1 and key <= listed and key % 1 == 0 then
				fields[key] = text
			else
				fields[#fields + 1] = index .. "=" .. text
			end
		end

		local meta = debug.getmetatable(source)
		local body = "{" .. table.concat(fields, ",") .. "}"

		return meta and "m(" .. body .. "," .. literal(meta) .. ")" or body
	end

	if buildBase then mapBase(template.BaseClass, "b") end

	local body = write(template, "t")
	local code = "local r,m,base=... return function() local b=base and base() local t=" .. body .. "\n"
		.. table.concat(links, "\n") .. "\nreturn t end"
	local chunk = CompileString(code, "marnal_weapon_copy/" .. class, false)

	return isfunction(chunk) and chunk(refs, setmetatable, buildBase) or nil
end

local function prepare(class)
	local plan = plans[class]

	if plan and isValid(plan) then return plan end

	plans[class] = nil

	local stored = weapons.GetStored(class)

	if not stored then return end

	local baseName = stored.Base or "weapon_base"
	local base = baseName ~= class and prepare(baseName)

	if baseName ~= class and not base then return end

	local level = getLevel(class)
	local build = compile(class, getOriginal(class), base and base.build)

	if not build then return end

	plan = {chain = {level}, build = build}

	if base then table.Add(plan.chain, base.chain) end

	plans[class] = plan

	return plan
end

-- Chez le joueur, une préparation attend qu'il soit mort ou dans un menu : elle prend quelques millisecondes.
local function prepareNext()
	if CLIENT and (not IsValid(LocalPlayer()) or LocalPlayer():Alive() and not vgui.CursorVisible()) then return end

	local class = table.remove(queue)

	if class then
		queued[class] = nil
		prepare(class)
	else
		timer.Remove(TIMER)
	end
end

local function request(class)
	if queued[class] then return end

	queued[class] = true
	queue[#queue + 1] = class

	if not timer.Exists(TIMER) then
		timer.Create(TIMER, PREPARE_INTERVAL, 0, prepareNext)
	end
end

function weapons.Get(class, result)
	local plan = not result and plans[class]

	if plan then
		if isValid(plan) then return plan.build() end

		plans[class] = nil
		request(class)
	end

	return getOriginal(class, result)
end

-- Pour ceux qui ne font que lire : une seule copie par classe, commune à tous, refaite seulement si les armes ont changé.
function MarnalReadWeapon(class)
	local copy = shared[class]

	if copy and isValid(copy) then return copy.definition end

	local chain, name = {}, class

	repeat
		local level = getLevel(name)

		if not level then return weapons.Get(class) end

		chain[#chain + 1] = level

		local base = level.stored.Base or "weapon_base"
		local isRoot = base == name
		name = base
	until isRoot

	shared[class] = {chain = chain, definition = weapons.Get(class)}

	return shared[class].definition
end

-- Appelé après chaque réglage des armes : au chargement de la carte, à l'arrivée du joueur et quand un admin change une catégorie.
hook.Add("MarnalWeaponsRefreshed", TIMER, function()
	for _, weapon in ipairs(weapons.GetList()) do
		if weapons.IsBasedOn(weapon.ClassName, "tfa_gun_base") then request(weapon.ClassName) end
	end
end)

