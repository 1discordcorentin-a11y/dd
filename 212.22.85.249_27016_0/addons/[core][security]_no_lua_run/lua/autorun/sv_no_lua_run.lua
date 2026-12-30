-- oink.industries
-- lua source: addons/[core][security]_no_lua_run/lua/autorun/sv_no_lua_run.lua
local function removeAll()
	for _, ent in ipairs(ents.FindByClass("lua_run")) do
		ent:Remove()

		print("removed", ent, "!")
	end
end

hook.Add("OnEntityCreated", "NoLuaRun", function(ent)
	if IsValid(ent) and ent:GetClass() == "lua_run" then
		ent:Remove()

		print("removed", ent, "in runtime!")
	end
end)

hook.Add("InitPostEntity", "NoLuaRun", removeAll)
hook.Add("PostCleanupMap", "NoLuaRun", removeAll)

if GAMEMODE then
	removeAll()
end

