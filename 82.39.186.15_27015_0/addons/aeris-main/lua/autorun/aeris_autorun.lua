-- oink.industries
-- lua source: addons/aeris-main/lua/autorun/aeris_autorun.lua
Aeris = Aeris or {}

local sFolder = "aeris"
local cPrimary = Color(69, 113, 208)
local cAccent = Color(190, 190, 190)
local cTitle = Color(255, 255, 255)

local function Log(sText)
	local sPrefix = "››"
	MsgC(cPrimary, "[Aeris] ", cAccent, sPrefix, " ", cTitle, sText, "\n")
end

local function LogModule(sName,sAuthor)
	MsgC(cPrimary, "● ", cAccent, "Loading module ", cPrimary, sName, cAccent, " by "..sAuthor.."\n")
end

local sTitle = "Aeris Modules"
MsgC("\n")
MsgC(cPrimary, "╔═══════════════════════════════════════════════╗\n")
MsgC(cPrimary, "║ ", cTitle, sTitle:upper() .. string.rep(" ", 46 - #sTitle), cPrimary, "║\n")
MsgC(cPrimary, "╚═══════════════════════════════════════════════╝\n")

Log("Loading Modules...")

local function loadFile(sPath,sRealm)
	if sRealm == "sv" then
		if SERVER then include(sPath) end
	elseif sRealm == "sh" then
		if SERVER then AddCSLuaFile(sPath) end
		include(sPath)
	elseif sRealm == "cl" then
		if SERVER then AddCSLuaFile(sPath)
		elseif CLIENT then include(sPath) end
	end
end

local function LoadRecursively(sDirectory,sRealm,tIgnored)
	tIgnored = tIgnored or {}
	local tFiles,tDirs = file.Find(sDirectory.."*", "LUA")
	for _, f in ipairs(tFiles) do
		if not string.EndsWith(f,".lua") then continue end
		local sPath = sDirectory .. f
		if tIgnored[sPath] then continue end
		loadFile(sPath,sRealm)
	end
	for _, d in ipairs(tDirs) do
		LoadRecursively(sDirectory..d.."/",sRealm)
	end
end

local iModulesLoaded = 0
local _, tModules = file.Find(sFolder .. "/modules/*", "LUA")
for _, v in ipairs(tModules) do
	local sBase = sFolder .. "/modules/" .. v .. "/"

	if SERVER then AddCSLuaFile(sBase.. "informations.lua") end
	local tModule = include(sBase.. "informations.lua")
	if not tModule or not istable(tModule) or table.IsEmpty(tModule) then
		MsgC(Color(255,0,0),"ERREUR : Données manquantes pour " ..v.." !\n")
		continue
	end

	LogModule(tModule.Name,tModule.Author)

	local tIgnored = {}
	for _,tFile in ipairs(tModule.FilePriority or {}) do
		-- Vérifier que tFile est une table et contient path
		if not istable(tFile) or not tFile.path then
			MsgC(Color(255, 165, 0), "[WARNING] Entrée FilePriority invalide dans " .. v .. " (path manquant)\n")
			continue
		end
		
		loadFile(sBase..tFile.path, tFile.realm or "sh")
		tIgnored[sBase..tFile.path] = true
	end

	local tShared = file.Find(sBase .. "shared/*.lua", "LUA")
	local sDirectory = sBase .. "shared/"
	LoadRecursively(sDirectory,"sh",tIgnored)

	if SERVER then
		local sDirectory = sBase .. "server/"
		LoadRecursively(sDirectory,"sv",tIgnored)
	end

	local tClient = file.Find(sBase .. "client/*.lua", "LUA")
	local sDirectory = sBase .."client/"
	LoadRecursively(sDirectory,"cl",tIgnored)

	iModulesLoaded = iModulesLoaded + 1
end

Log(iModulesLoaded.." modules loaded.")

hook.Run("Aeris:Loaded")
