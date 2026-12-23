-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_web.lua




KvnMairie = KvnMairie or {}
KvnMairie.WebMorceaux = 2

if SERVER then
	AddCSLuaFile()
	for i = 1, KvnMairie.WebMorceaux do AddCSLuaFile("kvn_mairie/cl_web_" .. i .. ".lua") end
	return
end

KvnMairie.Web = KvnMairie.Web or {}
for i = 1, KvnMairie.WebMorceaux do include("kvn_mairie/cl_web_" .. i .. ".lua") end

local pageEnCache
function KvnMairie.PageOrdinateur()
	if not pageEnCache then pageEnCache = table.concat(KvnMairie.Web, "", 1, KvnMairie.WebMorceaux) end
	return pageEnCache
end

