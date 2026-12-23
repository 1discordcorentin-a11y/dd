-- oink.industries
-- lua source: addons/kvn_advmat/lua/autorun/kvn_advmat.lua
































AddCSLuaFile("kvn_advmat/cl_francais.lua")
AddCSLuaFile("kvn_advmat/cl_sync.lua")

if SERVER then
	include("kvn_advmat/sv_garde.lua")
else
	include("kvn_advmat/cl_francais.lua")
	include("kvn_advmat/cl_sync.lua")
end

