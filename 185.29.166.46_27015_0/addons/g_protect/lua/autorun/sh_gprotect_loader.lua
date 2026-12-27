-- oink.industries
-- lua source: addons/g_protect/lua/autorun/sh_gprotect_loader.lua
-- Chargeur gProtect pour Paradox MilitaryRP (ordre strict, garde slib, compatibilite Paragon CAMI).
local ROOT = "g_protect/"

local CLIENT_FILES = {
	"sh_gprotect_config.lua",
	"sh_gprotect_baseconfig.lua",
	"sh_util.lua",
	"sh_gprotect_operators.lua",
	"languages/sh_english.lua",
	"languages/sh_french.lua",
	"languages/sh_german.lua",
	"languages/sh_polish.lua",
	"languages/sh_russian.lua",
	"sh_gprotect.lua",
	"sh_cppi.lua",
	"client/cl_gprotect.lua",
	"client/cl_buddies.lua",
	"client/cl_overrides.lua",
	"client/cl_blockedmodels.lua",
}

local SHARED_EARLY = {
	"sh_gprotect_config.lua",
	"sh_gprotect_baseconfig.lua",
	"sh_util.lua",
	"sh_gprotect_operators.lua",
	"languages/sh_english.lua",
	"languages/sh_french.lua",
	"languages/sh_german.lua",
	"languages/sh_polish.lua",
	"languages/sh_russian.lua",
}

local SERVER_CORE_BEFORE_SHARED = {
	"sv_mysql_config.lua",
	"server/sv_overrides.lua",
	"server/sv_gprotect.lua",
}

local SHARED_LATE = {
	"sh_gprotect.lua",
	"sh_cppi.lua",
}

local SERVER_MODULES = {
	"server/sv_buddies.lua",
	"modules/sv_advdupe2.lua",
	"modules/sv_ghosting.lua",
	"modules/sv_anticollide.lua",
	"modules/sv_damage.lua",
	"modules/sv_gravitygunsettings.lua",
	"modules/sv_physgunsettings.lua",
	"modules/sv_toolgunsettings.lua",
	"modules/sv_canpropertysettings.lua",
	"modules/sv_usesettings.lua",
	"modules/sv_spamprotection.lua",
	"modules/sv_spawnprotection.lua",
	"modules/sv_miscs.lua",
	"server/sv_storage.lua",
}

local CLIENT_ONLY = {
	"client/cl_gprotect.lua",
	"client/cl_buddies.lua",
	"client/cl_overrides.lua",
	"client/cl_blockedmodels.lua",
}

if SERVER then
	resource.AddWorkshop("2206993805")
	resource.AddWorkshop("2064194474")

	for i = 1, #CLIENT_FILES do
		AddCSLuaFile(ROOT .. CLIENT_FILES[i])
	end
end

local loaded = false
local missingLogged = false

local function includeList(list)
	for i = 1, #list do
		include(ROOT .. list[i])
	end
end

local function loadGProtect()
	if loaded then return true end

	if not slib then
		if not missingLogged then
			missingLogged = true
			print("[gProtect] Dépendance manquante : ajoutez slib (Workshop 2206993805) à la collection serveur.")
		end

		return false
	end

	loaded = true
	gProtect = gProtect or {}

	includeList(SHARED_EARLY)

	if SERVER then
		includeList(SERVER_CORE_BEFORE_SHARED)
	end

	includeList(SHARED_LATE)

	if SERVER then
		includeList(SERVER_MODULES)
	else
		includeList(CLIENT_ONLY)
	end

	return true
end

hook.Add("PostGamemodeLoaded", "gProtect:DeferredLoad", function()
	loadGProtect()
end)

