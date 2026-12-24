-- oink.industries
-- lua source: addons/ld_spawnpoint/lua/autorun/ld_spawnpoint_init.lua
-- LD_SpawnPoint · SpawnPointManager (SPM)
LD_SpawnPoint = LD_SpawnPoint or {}

local root = "ld_spawnpoint"

local SHARED = {
	"shared/sh_config.lua",
	"shared/sh_net.lua",
}

local CLIENT_FILES = {
	"client/cl_hud.lua",
	"client/cl_menu.lua",
}

local SERVER_FILES = {
	"server/sv_store.lua",
	"server/sv_spawn.lua",
}

for _, f in ipairs(SHARED) do
	local path = root .. "/" .. f
	if SERVER then AddCSLuaFile(path) end
	include(path)
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile(root .. "/" .. f)
	end
	for _, f in ipairs(SERVER_FILES) do
		include(root .. "/" .. f)
	end
end

if CLIENT then
	hook.Remove("Think", "LD_SpawnPoint.WaitLDUI")
	for _, f in ipairs(CLIENT_FILES) do
		include(root .. "/" .. f)
	end
end

