-- oink.industries
-- lua source: addons/heracles_core/lua/autorun/client/cl_init_heracles_core.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

Msg( "[Heracles Core] Loading Client Modules...\n" )

local Files, Folders = file.Find( "heracles_addons/client/*.lua", "LUA" )
for _, v in pairs( Files ) do Msg( "\t-> " .. v .. "\n" ) include( "heracles_addons/client/" .. v ) end

Msg( "[Heracles Core] Loading VGUI Modules...\n" )

local Files, Folders = file.Find( "heracles_addons/vgui/*.lua", "LUA" )
for _, v in pairs( Files ) do Msg( "\t-> " .. v .. "\n" ) include( "heracles_addons/vgui/" .. v ) end

