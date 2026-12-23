-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_web.lua



KvnUrssaf = KvnUrssaf or {}
KvnUrssaf.WebMorceaux = 4

if SERVER then
	AddCSLuaFile()
	for i = 1, KvnUrssaf.WebMorceaux do AddCSLuaFile("kvn_urssaf/cl_web_" .. i .. ".lua") end
	return
end

KvnUrssaf.Web = KvnUrssaf.Web or {}
for i = 1, KvnUrssaf.WebMorceaux do include("kvn_urssaf/cl_web_" .. i .. ".lua") end

local pageEnCache
function KvnUrssaf.PageHTML()
	if not pageEnCache then pageEnCache = table.concat(KvnUrssaf.Web, "", 1, KvnUrssaf.WebMorceaux) end
	return pageEnCache
end

