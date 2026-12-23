-- oink.industries
-- lua source: addons/kvn_mallette/lua/autorun/kvn_mallette.lua




KvnMallette = KvnMallette or {}

AddCSLuaFile("kvn_mallette/sh_config.lua")
AddCSLuaFile("kvn_mallette/cl_mallette.lua")
AddCSLuaFile("kvn_mallette/cl_porter.lua")

include("kvn_mallette/sh_config.lua")

if SERVER then
	include("kvn_mallette/sv_mallette.lua")
else
	include("kvn_mallette/cl_mallette.lua")
	include("kvn_mallette/cl_porter.lua")
end

