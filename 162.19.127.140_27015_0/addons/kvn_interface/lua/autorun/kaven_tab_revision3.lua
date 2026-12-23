-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/kaven_tab_revision3.lua



local VERSION = '20261124-1'
local MORCEAUX = 21
local BASE = 'kaven_tab_v3/'

if SERVER then
	AddCSLuaFile()
	for i = 1, MORCEAUX do AddCSLuaFile(BASE .. string.format('cl_web_%03d.lua', i)) end
	AddCSLuaFile(BASE .. 'cl_controller.lua')
	include(BASE .. 'sv_tab.lua')
	return
end

local function installer()
	if KAVEN and KAVEN.Tab and KAVEN.Tab.Version == VERSION then return end
	if not KAVEN or not KAVEN.Roles then return end
	KAVEN.TabWeb = {}
	for i = 1, MORCEAUX do include(BASE .. string.format('cl_web_%03d.lua', i)) end
	include(BASE .. 'cl_controller.lua')
end
hook.Add('PostGamemodeLoaded', 'KavenTab.Install', function() installer() end)
hook.Add('InitPostEntity', 'KavenTab.Install', function() installer() end)
timer.Simple(0, installer)

