-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/shared/sh_registry.lua
-- LD_Docs · RegisterKind / Theme / Approver
LD_Docs = LD_Docs or {}

LD_Docs._kinds = LD_Docs._kinds or {}
LD_Docs._themes = LD_Docs._themes or {}
LD_Docs._approvers = LD_Docs._approvers or {}

local function defaultTrue()
	return true
end

--[[ RegisterTheme(id, { label, kinds = { "kind", ... } }) ]]
function LD_Docs.RegisterTheme(id, def)
	id = tostring(id or "")
	if id == "" or not istable(def) then return false end
	local kinds = {}
	if istable(def.kinds) then
		for _, k in ipairs(def.kinds) do
			kinds[tostring(k)] = true
		end
	end
	LD_Docs._themes[id] = {
		id = id,
		label = tostring(def.label or id),
		kinds = kinds,
	}
	return true
end

--[[ ListThemes(kind?) -> { {id, label}, ... } sorted by label ]]
function LD_Docs.ListThemes(kind)
	kind = kind and tostring(kind) or nil
	local out = {}
	for id, t in pairs(LD_Docs._themes) do
		if not kind or t.kinds[kind] then
			out[#out + 1] = { id = id, label = t.label }
		end
	end
	table.sort(out, function(a, b)
		return tostring(a.label) < tostring(b.label)
	end)
	return out
end

function LD_Docs.GetTheme(id)
	return LD_Docs._themes[tostring(id or "")]
end

--[[ RegisterApprover(id, { label, match = function(ply, doc) }) ]]
function LD_Docs.RegisterApprover(id, def)
	id = tostring(id or "")
	if id == "" or not istable(def) then return false end
	LD_Docs._approvers[id] = {
		id = id,
		label = tostring(def.label or id),
		match = isfunction(def.match) and def.match or function() return false end,
	}
	return true
end

function LD_Docs.GetApprover(id)
	return LD_Docs._approvers[tostring(id or "")]
end

--[[ RegisterKind(id, def)
  def: label, singleton, feed, ownerField, sync, template,
       canCreate/canEdit/canRead/canDelete(ply, doc?),
       workflow = { steps = { { id, label, anyOf = { approverId… } } } },
       maxBlocks, maxBytes, blocks (set), sanitize(doc)
]]
function LD_Docs.RegisterKind(id, def)
	id = tostring(id or "")
	if id == "" or not istable(def) then return false end

	local steps = {}
	if istable(def.workflow) and istable(def.workflow.steps) then
		for _, st in ipairs(def.workflow.steps) do
			if istable(st) and tostring(st.id or "") ~= "" then
				local anyOf = {}
				if istable(st.anyOf) then
					for _, a in ipairs(st.anyOf) do
						anyOf[#anyOf + 1] = tostring(a)
					end
				end
				steps[#steps + 1] = {
					id = tostring(st.id),
					label = tostring(st.label or st.id),
					anyOf = anyOf,
				}
			end
		end
		if #steps > 2 then
			-- Cap at 2 validations per design
			steps = { steps[1], steps[2] }
		end
	end

	local blockSet = nil
	if istable(def.blocks) then
		blockSet = {}
		for _, b in ipairs(def.blocks) do
			blockSet[tostring(b)] = true
		end
	end

	LD_Docs._kinds[id] = {
		id = id,
		label = tostring(def.label or id),
		singleton = def.singleton and true or false,
		feed = def.feed and true or false,
		ownerField = def.ownerField ~= false,
		sync = tostring(def.sync or "request"),
		template = isfunction(def.template) and def.template or nil,
		canCreate = isfunction(def.canCreate) and def.canCreate or defaultTrue,
		canEdit = isfunction(def.canEdit) and def.canEdit or defaultTrue,
		canRead = isfunction(def.canRead) and def.canRead or defaultTrue,
		canDelete = isfunction(def.canDelete) and def.canDelete or defaultTrue,
		workflow = { steps = steps },
		maxBlocks = tonumber(def.maxBlocks) or 64,
		maxBytes = tonumber(def.maxBytes) or (512 * 1024),
		blocks = blockSet,
		sanitize = isfunction(def.sanitize) and def.sanitize or nil,
	}
	return true
end

function LD_Docs.GetKind(id)
	return LD_Docs._kinds[tostring(id or "")]
end

function LD_Docs.ListKinds()
	local out = {}
	for id, k in pairs(LD_Docs._kinds) do
		out[#out + 1] = { id = id, label = k.label }
	end
	table.sort(out, function(a, b) return a.id < b.id end)
	return out
end

--[[ Builtin hub kinds (0 workflow, IsEditor gates) — called from init ]]
function LD_Docs.RegisterBuiltinKinds()
	local function editorOnly(ply)
		return LD_Docs.IsEditor(ply)
	end

	LD_Docs.RegisterKind("rules", {
		label = "Règles",
		singleton = true,
		ownerField = false,
		sync = "broadcast",
		canCreate = editorOnly,
		canEdit = editorOnly,
		canRead = defaultTrue,
		canDelete = editorOnly,
		workflow = { steps = {} },
	})

	LD_Docs.RegisterKind("news", {
		label = "Nouveautés hub",
		feed = true,
		ownerField = false,
		sync = "broadcast",
		canCreate = editorOnly,
		canEdit = editorOnly,
		canRead = defaultTrue,
		canDelete = editorOnly,
		workflow = { steps = {} },
	})

	LD_Docs.RegisterKind("tips", {
		label = "Astuces hub",
		feed = true,
		ownerField = false,
		sync = "broadcast",
		canCreate = editorOnly,
		canEdit = editorOnly,
		canRead = defaultTrue,
		canDelete = editorOnly,
		workflow = { steps = {} },
	})

	LD_Docs.RegisterKind("quotes", {
		label = "Directives",
		ownerField = false,
		sync = "broadcast",
		canCreate = editorOnly,
		canEdit = editorOnly,
		canRead = defaultTrue,
		canDelete = editorOnly,
		workflow = { steps = {} },
	})
end

