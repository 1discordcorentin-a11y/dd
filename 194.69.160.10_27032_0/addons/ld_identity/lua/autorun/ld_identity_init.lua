-- oink.industries
-- lua source: addons/ld_identity/lua/autorun/ld_identity_init.lua
-- LD_Identity · spawn papers (Class-D / dept / SCP) — no LDUI dependency
LD_Identity = LD_Identity or {}

local root = "ld_identity"

local SHARED = {
	"shared/sh_config.lua",
	"shared/sh_net.lua",
}

local CLIENT_FILES = {
	"client/cl_theme.lua",
	"client/cl_sfx.lua",
	"client/cl_anim.lua",
	"client/cl_widgets.lua",
	"client/cl_sign.lua",
	"client/cl_classd.lua",
	"client/cl_dept.lua",
	"client/cl_scp.lua",
	"client/cl_main.lua",
}

local SERVER_FILES = {
	"server/sv_main.lua",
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
	for _, f in ipairs(CLIENT_FILES) do
		include(root .. "/" .. f)
	end
end

