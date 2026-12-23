-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/kaven_00_polices_web.lua






local BASE = "kaven_polices_web/"
local DONNEES = file.Find(BASE .. "cl_polices_*.lua", "LUA") or {}
table.sort(DONNEES, function(a, b) return (tonumber(string.match(a, "%d+")) or 0) < (tonumber(string.match(b, "%d+")) or 0) end)
local IMAGES = BASE .. "cl_images.lua"

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile(BASE .. "cl_polices.lua")
	for _, f in ipairs(DONNEES) do AddCSLuaFile(BASE .. f) end
	if file.Exists(IMAGES, "LUA") then AddCSLuaFile(IMAGES) end
	return
end

include(BASE .. "cl_polices.lua")
for _, f in ipairs(DONNEES) do include(BASE .. f) end
if file.Exists(IMAGES, "LUA") then include(IMAGES) end

