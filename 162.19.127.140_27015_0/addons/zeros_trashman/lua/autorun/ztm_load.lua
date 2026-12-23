-- oink.industries
-- lua source: addons/zeros_trashman/lua/autorun/ztm_load.lua
ztm = ztm || {}
ztm.f = ztm.f || {}


local function NicePrint(txt)
	if SERVER then
		MsgC(Color(98, 141, 193), txt .. "\n")
	else
		MsgC(Color(193, 193, 98), txt .. "\n")
	end
end

local IgnoreFileTable = {}
function ztm.f.PreLoadFile(fdir,afile,info)
	IgnoreFileTable[afile] = true
	ztm.f.LoadFile(fdir,afile,info)
end

function ztm.f.LoadFile(fdir,afile,info)

	if info then
		local nfo = "// [ Initialize ]: " .. afile .. string.rep( " ", 30 - afile:len() ) .. "//"
		NicePrint(nfo)
	end

	if SERVER then
		AddCSLuaFile(fdir .. afile)
	end

	include(fdir .. afile)
end

function ztm.f.LoadAllFiles(fdir)
	local files, dirs = file.Find(fdir .. "*", "LUA")

	for _, afile in ipairs(files) do
		if string.match(afile, ".lua") and not IgnoreFileTable[afile] then
			ztm.f.LoadFile(fdir,afile,true)
		end
	end

	for _, dir in ipairs(dirs) do
		ztm.f.LoadAllFiles(fdir .. dir .. "/")
	end
end

// Initializes the Script
function ztm.f.Initialize()
	NicePrint(" ")
	NicePrint("///////////////////////////////////////////////////")
	NicePrint("////////////////// Zeros Trashman /////////////////")
	NicePrint("///////////////////////////////////////////////////")

	ztm.f.PreLoadFile("ztrashman/sh/","ztm_materials.lua",true)
	ztm.f.PreLoadFile("","ztm_config.lua",true)

	ztm.f.LoadAllFiles("ztm_languages/")


	ztm.f.LoadAllFiles("ztrashman/sh/")
	if SERVER then
		ztm.f.LoadAllFiles("ztrashman/sv/")
	end
	ztm.f.LoadAllFiles("ztrashman/cl/")

	NicePrint("///////////////////////////////////////////////////")
	NicePrint("///////////////////////////////////////////////////")
end

if SERVER then
	timer.Simple(0,function()
		ztm.f.Initialize()
	end)
else


	// This needs to be called instantly on client since client settings wont work otherwhise
	ztm.f.PreLoadFile("ztrashman/sh/","ztm_materials.lua",false)
	ztm.f.PreLoadFile("ztrashman/cl/","ztm_fonts.lua",false)
	ztm.f.PreLoadFile("ztrashman/cl/","ztm_settings_menu.lua",false)

	timer.Simple(0,function()
		ztm.f.Initialize()
	end)
end

