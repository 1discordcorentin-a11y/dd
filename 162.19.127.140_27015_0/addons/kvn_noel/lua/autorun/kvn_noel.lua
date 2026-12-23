-- oink.industries
-- lua source: addons/kvn_noel/lua/autorun/kvn_noel.lua










AddCSLuaFile("kvn_noel/sh_config.lua")
AddCSLuaFile("kvn_noel/sh_liste.lua")
AddCSLuaFile("kvn_noel/sh_deco.lua")
AddCSLuaFile("kvn_noel/cl_noel.lua")
AddCSLuaFile("kvn_noel/cl_deco.lua")
AddCSLuaFile("kvn_noel/cl_flocons.lua")

include("kvn_noel/sh_config.lua")
include("kvn_noel/sh_liste.lua")
include("kvn_noel/sh_deco.lua")

if SERVER then
	include("kvn_noel/sv_noel.lua")
else
	include("kvn_noel/cl_noel.lua")
	include("kvn_noel/cl_deco.lua")
	include("kvn_noel/cl_flocons.lua")
end



AddCSLuaFile("kvn_noel/sh_cadeaux.lua")
AddCSLuaFile("kvn_noel/sh_patinoire.lua")
AddCSLuaFile("kvn_noel/cl_cadeaux.lua")
AddCSLuaFile("kvn_noel/cl_ouverture.lua")
AddCSLuaFile("kvn_noel/cl_traineau.lua")
include("kvn_noel/sh_cadeaux.lua")
include("kvn_noel/sh_patinoire.lua")
if SERVER then
	include("kvn_noel/sv_cachettes.lua")
	include("kvn_noel/sv_cadeaux.lua")
else
	include("kvn_noel/cl_ouverture.lua")
	include("kvn_noel/cl_cadeaux.lua")
	include("kvn_noel/cl_traineau.lua")
end


AddCSLuaFile("kvn_noel/cl_staff_noel.lua")
if CLIENT then include("kvn_noel/cl_staff_noel.lua") end

