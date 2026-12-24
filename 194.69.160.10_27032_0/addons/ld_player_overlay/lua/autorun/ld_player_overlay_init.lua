-- oink.industries
-- lua source: addons/ld_player_overlay/lua/autorun/ld_player_overlay_init.lua
-- LD Player Overlay · RP name overlay + discreet talk indicator
LD_PlayerOverlay = LD_PlayerOverlay or {}

local root = "ld_player_overlay"

if SERVER then
	AddCSLuaFile(root .. "/shared/sh_config.lua")
	AddCSLuaFile(root .. "/client/cl_overlay.lua")
	AddCSLuaFile(root .. "/client/cl_talk.lua")
end

include(root .. "/shared/sh_config.lua")

if SERVER then
	include(root .. "/server/sv_talk.lua")
end

if CLIENT then
	include(root .. "/client/cl_overlay.lua")
	include(root .. "/client/cl_talk.lua")
end

