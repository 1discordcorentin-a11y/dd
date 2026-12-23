-- oink.industries
-- lua source: addons/ld_homecoming/lua/autorun/ld_homecoming_init.lua
-- LD Homecoming · legacy archive migration UI · requires ld_ui
LD_Homecoming = LD_Homecoming or {}

local root = "ld_homecoming"

local shared = {
	root .. "/shared/sh_config.lua",
	root .. "/shared/sh_net.lua",
}

local server = {
	root .. "/server/sv_db.lua",
	root .. "/server/sv_log.lua",
	root .. "/server/sv_legacy.lua",
	root .. "/server/sv_apply.lua",
	root .. "/server/sv_admin.lua",
	root .. "/server/sv_trigger.lua",
}

local client = {
	root .. "/client/cl_sfx.lua",
	root .. "/client/cl_fx.lua",
	root .. "/client/cl_pages.lua",
	root .. "/client/cl_shell.lua",
	root .. "/client/cl_hub.lua",
}

if SERVER then
	for _, f in ipairs(shared) do AddCSLuaFile(f) end
	for _, f in ipairs(client) do AddCSLuaFile(f) end
end

for _, f in ipairs(shared) do include(f) end

if SERVER then
	for _, f in ipairs(server) do include(f) end
end

if CLIENT then
	local function boot()
		if not LDUI then return false end
		for _, f in ipairs(client) do include(f) end
		return true
	end

	if not boot() then
		hook.Add("InitPostEntity", "LD_Homecoming_Boot", function()
			if boot() then
				hook.Remove("InitPostEntity", "LD_Homecoming_Boot")
			else
				ErrorNoHalt("[ld_homecoming] LDUI missing - enable addon ld_ui.\n")
			end
		end)
	end
end

