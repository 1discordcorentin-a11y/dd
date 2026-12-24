-- oink.industries
-- lua source: addons/suggestions/lua/autorun/suggestions_load.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
Suggestions = Suggestions || {}

function Suggestions.Log(sMessage)
	-- Console Source: ASCII only (.cursor/DESIGN.md)
	MsgC(Color(194, 59, 59), "[Suggestions] ", Color(255, 255, 255), tostring(sMessage) .. "\n")
end

local function LoadClientFile(sFile)
	if (SERVER) then AddCSLuaFile(sFile) return end

	include(sFile)
	Suggestions.Log(string.format("Loaded file: %s (client)", sFile))
end

local function LoadSharedFile( sFile )
	AddCSLuaFile(sFile)
	include(sFile)
	Suggestions.Log(string.format("Loaded file: %s (shared)", sFile))
end

local function LoadServerFile( sFile )
	if (CLIENT) then return end

	include( sFile )
	Suggestions.Log(string.format("Loaded file: %s (server)", sFile))
end

local function LoadDirectory( wildCard )
	local wildCard = ( wildCard and ( wildCard .. "/*" ) or "*" )
	local tblFiles, tblDirectories = file.Find( wildCard, "LUA")

	for _, sFile in ipairs( tblFiles ) do
		local wildCard = string.TrimRight( wildCard, "/*" )
		if ( !string.EndsWith( sFile, ".lua" ) ) then continue end

		if ( string.StartWith( sFile, "cl_" ) ) then
			LoadClientFile( wildCard .. "/" .. sFile )
		elseif ( string.StartWith( sFile, "sv_" ) ) then
			LoadServerFile( wildCard .. "/" .. sFile )
		else
			LoadSharedFile( wildCard .. "/" .. sFile )
		end
	end

	for _, sDirectory in ipairs( tblDirectories ) do
		local wildCard = string.TrimRight( wildCard, "*" ) .. sDirectory .. "/"

		LoadDirectory( wildCard )
	end
end

Suggestions.Log("Loading Suggestions - version aa3280ce-dee7-483c-92ca-e24c589004c2")

-- Config
LoadSharedFile("suggestions/sh_config.lua")

-- SQL 
LoadServerFile("suggestions/sql/sv_mysql.lua")
LoadServerFile("suggestions/sql/sv_sqlite.lua")

-- Language
LoadSharedFile("suggestions/language/sh_languages.lua")
LoadDirectory("suggestions/language")

-- Core
LoadServerFile("suggestions/core/sv_core.lua")
LoadSharedFile("suggestions/core/sh_core.lua")
LoadClientFile("suggestions/core/cl_core.lua")

-- Networking   
LoadServerFile("suggestions/networking/sv_net.lua")
LoadClientFile("suggestions/networking/cl_net.lua")

-- VGUI
LoadDirectory("suggestions/vgui")

Suggestions.Log("Loaded Suggestions - version aa3280ce-dee7-483c-92ca-e24c589004c2")

