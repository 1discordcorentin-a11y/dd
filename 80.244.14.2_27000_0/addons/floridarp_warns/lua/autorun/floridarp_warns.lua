-- oink.industries
-- lua source: addons/floridarp_warns/lua/autorun/floridarp_warns.lua
if SERVER then
    AddCSLuaFile("floridarp_warns/sh_config.lua")
    AddCSLuaFile("floridarp_warns/cl_menu.lua")
    AddCSLuaFile("floridarp_warns/cl_html.lua")
end
include("floridarp_warns/sh_config.lua")
if SERVER then include("floridarp_warns/sv_warns.lua")
else include("floridarp_warns/cl_menu.lua") end

