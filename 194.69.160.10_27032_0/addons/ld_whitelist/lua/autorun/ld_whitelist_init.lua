-- oink.industries
-- lua source: addons/ld_whitelist/lua/autorun/ld_whitelist_init.lua
-- LD Whitelist · loader
LD_Whitelist = LD_Whitelist or {}

local root = "ld_whitelist"

local shared = {
	root .. "/shared/sh_config.lua",
}

local server = {
	root .. "/server/sv_whitelist.lua",
}

if SERVER then
	for _, f in ipairs(shared) do AddCSLuaFile(f) end
end

for _, f in ipairs(shared) do include(f) end

if SERVER then
	for _, f in ipairs(server) do include(f) end
end

