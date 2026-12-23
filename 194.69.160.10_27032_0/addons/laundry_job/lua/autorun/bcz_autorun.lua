-- oink.industries
-- lua source: addons/laundry_job/lua/autorun/bcz_autorun.lua
if SERVER then
	AddCSLuaFile("bcz_config.lua")

	include("bcz_config.lua")
elseif CLIENT then
	include("bcz_config.lua")
end
