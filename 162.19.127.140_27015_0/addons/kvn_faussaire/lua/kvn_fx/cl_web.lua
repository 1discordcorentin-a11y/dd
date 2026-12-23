-- oink.industries
-- lua source: addons/kvn_faussaire/lua/kvn_fx/cl_web.lua



KvnFx = KvnFx or {}
KvnFx.WebMorceaux = 3

if SERVER then
	AddCSLuaFile()
	for i = 1, KvnFx.WebMorceaux do AddCSLuaFile("kvn_fx/cl_web_" .. i .. ".lua") end
	return
end

KvnFx.Web = KvnFx.Web or {}
for i = 1, KvnFx.WebMorceaux do include("kvn_fx/cl_web_" .. i .. ".lua") end

local pageEnCache
function KvnFx.PageHTML()
	if not pageEnCache then pageEnCache = table.concat(KvnFx.Web, "", 1, KvnFx.WebMorceaux) end
	return pageEnCache
end

