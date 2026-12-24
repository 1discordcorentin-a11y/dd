-- oink.industries
-- lua source: addons/ld_afk/lua/autorun/ld_afk_init.lua
-- LD AFK · reusable idle / AFK state for other addons
LD_AFK = LD_AFK or {}

local root = "ld_afk"

if SERVER then
	AddCSLuaFile(root .. "/shared/sh_config.lua")
	AddCSLuaFile(root .. "/shared/sh_api.lua")
	AddCSLuaFile(root .. "/client/cl_ambience.lua")
	AddCSLuaFile(root .. "/client/cl_hud.lua")

	resource.AddFile("sound/ld_afk/horror_whisper_background.mp3")
	resource.AddFile("sound/ld_afk/horror_strange_whisper.mp3")
end

include(root .. "/shared/sh_config.lua")
include(root .. "/shared/sh_api.lua")

if SERVER then
	include(root .. "/server/sv_afk.lua")
end

if CLIENT then
	include(root .. "/client/cl_ambience.lua")
	include(root .. "/client/cl_hud.lua")
end

