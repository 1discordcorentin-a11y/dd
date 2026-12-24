-- oink.industries
-- lua source: addons/ld_armurerie/lua/ld_armurerie/sh_dump_models.lua
-- TEMPORARY: dump ARC9 / armory weapon models for preview fix.
-- Run in console (client or server): ld_armurerie_dump_models
-- Output: data/ld_armurerie/models_dump.json (+ models_dump.txt)
-- Delete this file + its include once the models are patched in config.json.

if not LDArmory then return end

local OUT_JSON = "ld_armurerie/models_dump.json"
local OUT_TXT = "ld_armurerie/models_dump.txt"

-- Resolve the model the boutique preview would use (mirrors LDArmory.ItemModel).
-- @param class string
-- @param st table|nil weapons.GetStored
-- @return string
local function resolveModel(class, st)
	if not st then return "" end
	local wm = st.WorldModel
	if isstring(wm) and wm ~= "" and wm ~= "models/error.mdl" then
		if CLIENT then
			if file.Exists(wm, "GAME") then return wm end
		else
			return wm
		end
	end
	if st.ARC9 then
		local mdl = st.WorldModelMirror or st.ViewModel
		if isstring(mdl) and mdl ~= "" then return mdl end
	end
	if isstring(st.ViewModel) and st.ViewModel ~= "" then return st.ViewModel end
	return ""
end

-- Walk SWEP.Base to fill missing ViewModel / WorldModel (EFT variants).
-- @param st table|nil
-- @param key string
-- @return string
local function inheritedField(st, key)
	local guard = 0
	while istable(st) and guard < 8 do
		local value = st[key]
		if isstring(value) and value ~= "" then return value end
		local base = st.Base
		if not isstring(base) or base == "" then break end
		st = weapons.GetStored(base) or weapons.Get(base)
		guard = guard + 1
	end
	return ""
end

-- Collect one row for a weapon class.
-- @param class string
-- @return table
local function rowFor(class)
	local st = weapons.GetStored(class) or weapons.Get(class)
	local world = inheritedField(st, "WorldModel")
	local view = inheritedField(st, "ViewModel")
	local mirror = inheritedField(st, "WorldModelMirror")
	-- Prefer ARC9 viewmodel over CSS placeholder worldmodels.
	local resolved = ""
	if view ~= "" and (string.find(view, "darsu_eft", 1, true) or string.find(view, "/arc9/", 1, true)) then
		resolved = view
	elseif mirror ~= "" then
		resolved = mirror
	else
		resolved = resolveModel(class, st)
		if resolved == "" then resolved = view end
	end
	local exists = false
	if CLIENT and resolved ~= "" then
		exists = file.Exists(resolved, "GAME")
	end
	return {
		class = class,
		printName = (st and isstring(st.PrintName) and st.PrintName) or "",
		arc9 = st and st.ARC9 == true or false,
		mirrorVMWM = st and st.MirrorVMWM == true or false,
		base = (st and isstring(st.Base) and st.Base) or "",
		worldModel = world,
		viewModel = view,
		worldModelMirror = mirror,
		resolved = resolved,
		resolvedExists = exists,
		registered = st ~= nil,
	}
end

-- Classes listed in the live armory config (fallback: all weapons.GetList arc9_eft_*).
-- @return table string[]
local function collectClasses()
	local list, seen = {}, {}
	local function add(class)
		if not isstring(class) or class == "" or seen[class] then return end
		seen[class] = true
		list[#list + 1] = class
	end
	for _, armory in ipairs((LDArmory.Config and LDArmory.Config.armories) or {}) do
		for _, item in ipairs(armory.items or {}) do
			add(item.class)
		end
	end
	if #list == 0 then
		for _, st in ipairs(weapons.GetList() or {}) do
			local c = st.ClassName or st.Class
			if isstring(c) and string.StartWith(c, "arc9_eft_") then add(c) end
		end
	end
	table.sort(list)
	return list
end

-- Write JSON + TXT dumps under data/ld_armurerie/.
-- @param ply Player|nil
local function dumpModels(ply)
	file.CreateDir("ld_armurerie")
	local classes = collectClasses()
	local rows = {}
	for _, class in ipairs(classes) do
		rows[#rows + 1] = rowFor(class)
	end

	local payload = {
		realm = CLIENT and "client" or "server",
		time = os.date("!%Y-%m-%dT%H:%M:%SZ"),
		count = #rows,
		rows = rows,
	}
	file.Write(OUT_JSON, util.TableToJSON(payload, true))

	local lines = {
		"# LDArmory model dump (" .. payload.realm .. ") count=" .. #rows,
		"# class\tresolved\tworldModel\tviewModel\tworldModelMirror\tmirrorVMWM\texists\tprintName",
	}
	for _, r in ipairs(rows) do
		lines[#lines + 1] = table.concat({
			r.class,
			r.resolved,
			r.worldModel,
			r.viewModel,
			r.worldModelMirror,
			tostring(r.mirrorVMWM),
			tostring(r.resolvedExists),
			r.printName,
		}, "\t")
	end
	file.Write(OUT_TXT, table.concat(lines, "\n") .. "\n")

	local msg = string.format(
		"[LDArmory] dump models OK (%s) : %d armes -> data/%s + data/%s",
		payload.realm, #rows, OUT_JSON, OUT_TXT
	)
	MsgN(msg)
	if IsValid(ply) then ply:ChatPrint(msg) end
end

concommand.Add("ld_armurerie_dump_models", function(ply)
	if IsValid(ply) then
		local ok = ply:IsSuperAdmin()
		if SERVER and LDArmory.CanEdit then ok = ok or LDArmory.CanEdit(ply) end
		if CLIENT then ok = ok or LDArmory.CanEditLocal == true end
		if not ok then return end
	end
	dumpModels(ply)
end)

