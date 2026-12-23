-- oink.industries
-- lua source: addons/zeros_trashman/lua/ztrashman/sh/ztm_enttable.lua
ztm = ztm or {}
ztm.f = ztm.f or {}


-- List of all the ztm Entities on the server
if ztm.EntList == nil then
	ztm.EntList = {}
end

function ztm.f.EntList_Add(ent)
	table.insert(ztm.EntList, ent)
end

