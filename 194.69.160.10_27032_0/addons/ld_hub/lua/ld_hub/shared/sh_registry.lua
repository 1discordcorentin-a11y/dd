-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/shared/sh_registry.lua
-- LD Hub · panel registry
LD_Hub = LD_Hub or {}
LD_Hub._registry = LD_Hub._registry or {}
LD_Hub._order = LD_Hub._order or {}

--[[
LD_Hub.Register({
  id, label, hint?, icon?, badge?,
  section,   -- sidebar section header (string)
  order,     -- number, lower first within section
  canSee,    -- function(ply) -> bool
  build,     -- function(parent) -> panel?  (Dock into parent; NO Frame/blur)
})
]]

function LD_Hub.Register(def)
	if not istable(def) or not isstring(def.id) or def.id == "" then
		ErrorNoHalt("[ld_hub] Register: invalid id\n")
		return
	end
	if not isfunction(def.build) then
		ErrorNoHalt("[ld_hub] Register(" .. def.id .. "): missing build\n")
		return
	end

	local was = LD_Hub._registry[def.id] ~= nil
	LD_Hub._registry[def.id] = def

	if not was then
		LD_Hub._order[#LD_Hub._order + 1] = def.id
	end
end

function LD_Hub.Unregister(id)
	if not LD_Hub._registry[id] then return end
	LD_Hub._registry[id] = nil
	for i = #LD_Hub._order, 1, -1 do
		if LD_Hub._order[i] == id then
			table.remove(LD_Hub._order, i)
			break
		end
	end
end

function LD_Hub.Get(id)
	return LD_Hub._registry[id]
end

function LD_Hub.GetVisible(ply)
	ply = ply or (CLIENT and LocalPlayer()) or nil
	local list = {}
	for _, id in ipairs(LD_Hub._order) do
		local def = LD_Hub._registry[id]
		if def then
			local ok = true
			if isfunction(def.canSee) then
				ok = def.canSee(ply) and true or false
			end
			if ok then
				list[#list + 1] = def
			end
		end
	end
	table.sort(list, function(a, b)
		local oa, ob = a.order or 100, b.order or 100
		if oa ~= ob then return oa < ob end
		return (a.id or "") < (b.id or "")
	end)
	return list
end

function LD_Hub.BuildMenuItems(ply, defaultId)
	-- Removed routes (stale registry after live edits)
	LD_Hub.Unregister("settings")

	local visible = LD_Hub.GetVisible(ply)
	local items = {}
	local lastSection = nil
	for _, def in ipairs(visible) do
		local sec = def.section or "SITE"
		if sec ~= lastSection then
			items[#items + 1] = { section = string.upper(sec) }
			lastSection = sec
		end
		items[#items + 1] = {
			id = def.id,
			label = def.label or def.id,
			hint = def.hint,
			icon = def.icon or "dot",
			badge = def.badge,
			default = defaultId and def.id == defaultId or false,
		}
	end
	-- Ensure one default
	if defaultId then
		local found = false
		for _, it in ipairs(items) do
			if it.id == defaultId then found = true break end
		end
		if not found and items[1] then
			for _, it in ipairs(items) do
				if it.id then it.default = true break end
			end
		end
	else
		local set = false
		for _, it in ipairs(items) do
			if it.id and not set then
				it.default = true
				set = true
			end
		end
	end
	return items
end

