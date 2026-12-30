-- oink.industries
-- lua source: addons/[core]_!!!_early/lua/_early/post_init.lua
AddCSLuaFile()

for _, fileName in ipairs(file.Find("_early/post_init/*.lua", "LUA")) do
	include("_early/post_init/" .. fileName)
end
