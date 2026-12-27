-- oink.industries
-- lua source: addons/aphone/lua/autorun/aphone_loader.lua
aphone = aphone or {}
aphone.Config = aphone.Config or {}
aphone.RegisteredApps = {}

local startTime = SysTime()

local function isDisabledAppFolder(dir, folderName)
	if dir ~= "aphone/apps/" then return false end

	if aphone.disable_hitman and folderName == "darkweb" then return true end

	return istable(aphone.DisabledApps) and aphone.DisabledApps[folderName] == true
end

local function includeDir(dir)
	local files, folders = file.Find(dir .. "*", "LUA")

	for _, fileName in ipairs(files) do
		local prefix = string.sub(fileName, 1, 3)
		local fileDir = dir .. fileName

		if aphone.disable_hitman and string.find(fileDir, "darkweb", 1, true) then
			continue
		end

		if prefix == "sh_" then
			if SERVER then AddCSLuaFile(fileDir) end

			include(fileDir)
		elseif prefix == "sv_" and SERVER then
			include(fileDir)
		elseif prefix == "cl_" then
			if SERVER then
				AddCSLuaFile(fileDir)
			else
				include(fileDir)
			end
		elseif prefix ~= "sv_" then
			print("[APhone] Can't include", fileName, "wrong prefix")
		end
	end

	for _, folderName in ipairs(folders) do
		if not isDisabledAppFolder(dir, folderName) then
			includeDir(dir .. folderName .. "/")
		end
	end
end

include("aphone/sh_config.lua")

if not aphone.RadioList then
	print("------ APhone ------")
	print("You got a issue with installation, the config file can't be loaded")
	print("To prevent any issues, APhone will stop loading")
	print("--------------------")
	return
end

if SERVER then
	AddCSLuaFile("aphone/sh_config.lua")
	AddCSLuaFile("aphone/languages/" .. aphone.Language .. ".lua")
	include("aphone/sv_config.lua")
	resource.AddWorkshop("2485178558")

	local frostedDir = "materials/akulla/aphone/frosted/"

	for _, asset in ipairs(file.Find(frostedDir .. "*", "GAME")) do
		resource.AddSingleFile(frostedDir .. asset)
	end
end

include("aphone/languages/" .. aphone.Language .. ".lua")

includeDir("aphone/_libs/")
includeDir("aphone/apps/")
hook.Run("aphone_PostLoad")

if aphone.DebugMode then
	print("[APhone] Loaded in", SysTime() - startTime)
end

