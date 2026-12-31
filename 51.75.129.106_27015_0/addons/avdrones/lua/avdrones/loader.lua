-- oink.industries
-- lua source: addons/avdrones/lua/avdrones/loader.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-20 08:56

AVDrones = {}

-- Load addon config

if SERVER then AddCSLuaFile("config/avdrones.lua") end
include("config/avdrones.lua");

-- Load language

AVDrones.Lang = {} -- Contains the selected language

local function LoadLanguage(selectedLanguage)
	AVDrones.Print("Selecting Language: "..selectedLanguage)
	for k, v in pairs(AVDrones.Language["en"]) do
		AVDrones.Lang[k] = AVDrones.Language[selectedLanguage][k] or AVDrones.Language["en"][k] or k
	end
end

AVDrones.Language = {} -- Contains all languages

local files, directories = file.Find("avdrones/lang/*.lua", "LUA");
for k, v in pairs(files) do
	if SERVER then AddCSLuaFile("lang/"..v) end
	include("lang/"..v);
end

-- Load modules

local function LoadModule(moduleName)
	AVDrones.Print("Loading Module: "..moduleName)
	local files, directories = file.Find(moduleName.."/*.lua", "LUA")
	if SERVER then
		for k, v in pairs(files) do
			if v == "init.lua" then
				include(moduleName.."/"..v)
			end
			if v == "cl_init.lua" then
				AddCSLuaFile(moduleName.."/"..v)
			end
			if v == "shared.lua" then
				AddCSLuaFile(moduleName.."/"..v)
				include(moduleName.."/"..v)
			end
		end
	elseif CLIENT then
		for k, v in pairs(files) do
			if v == "cl_init.lua" then
				include(moduleName.."/"..v)
			end
			if v == "shared.lua" then
				include(moduleName.."/"..v)
			end
		end
	end
	
end

local function LoadConfig(config)
	AVDrones.Print("Loading Config: "..config)
	AddCSLuaFile(config)
	include(config);
end

local function LoadModules(modulePath, isCore)
	local files, directories = file.Find(modulePath.."*", "LUA");
	for k, v in pairs(directories) do
		if isCore then
			LoadModule(modulePath..v)
		elseif AVDrones.Config.EnabledModules[v] then
			LoadConfig("config/"..v..".lua")
			LoadModule(modulePath..v)
		end
		
	end
end

function AVDrones.Print(text, printChat)
	text = "[DRONE] "..text
	if printChat then
		PrintMessage(HUD_PRINTTALK, text)
	else
		print(text)
	end
end

LoadLanguage(AVDrones.Config.SelectedLanguage)
LoadModules("avdrones/core/", true);
LoadModules("avdrones/modules/");
