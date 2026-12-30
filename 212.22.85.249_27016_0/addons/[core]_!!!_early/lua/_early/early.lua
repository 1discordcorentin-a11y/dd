-- oink.industries
-- lua source: addons/[core]_!!!_early/lua/_early/early.lua
AddCSLuaFile()

for _, fileName in ipairs(file.Find("_early/early/*.lua", "LUA")) do
	include("_early/early/" .. fileName)
end
