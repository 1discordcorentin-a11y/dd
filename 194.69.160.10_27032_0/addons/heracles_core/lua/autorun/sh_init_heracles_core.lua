-- oink.industries
-- lua source: addons/heracles_core/lua/autorun/sh_init_heracles_core.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

HeraclesCore = HeraclesCore or {}
HeraclesCore.Config = HeraclesCore.Config or {}

Msg( "[Heracles Core] Loading Shared Modules...\n" )

local Files, Folders = file.Find( "heracles_addons/shared/*.lua", "LUA" )
for _, v in pairs( Files ) do
	Msg( "\t-> " .. v .. "\n" )
	include( "heracles_addons/shared/" .. v )
	if SERVER then AddCSLuaFile( "heracles_addons/shared/" .. v ) end
end

function HeraclesCore:Initialize()
	self.Net:Initialize()
end

hook.Add( "Initialize", "HeraclesCore:Initialize", function()
	HeraclesCore:Initialize()
end)

