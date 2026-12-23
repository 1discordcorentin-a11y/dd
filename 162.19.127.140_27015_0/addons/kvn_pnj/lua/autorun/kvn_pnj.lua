-- oink.industries
-- lua source: addons/kvn_pnj/lua/autorun/kvn_pnj.lua




KvnPnj = KvnPnj or {}

AddCSLuaFile("kvn_pnj/sh_config.lua")
AddCSLuaFile("kvn_pnj/sh_pnj.lua")
AddCSLuaFile("kvn_pnj/cl_images.lua")
AddCSLuaFile("kvn_pnj/cl_rendu.lua")
AddCSLuaFile("kvn_pnj/cl_menus.lua")

include("kvn_pnj/sh_config.lua")
include("kvn_pnj/sh_pnj.lua")

if SERVER then
	include("kvn_pnj/sv_pnj.lua")
else
	include("kvn_pnj/cl_images.lua")
	include("kvn_pnj/cl_rendu.lua")
	include("kvn_pnj/cl_menus.lua")
end

