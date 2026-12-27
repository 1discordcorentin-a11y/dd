-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/autorun/marnal_mrp_marnal_caesar.lua
if SERVER then
 AddCSLuaFile("marnal_caesar/cl_bsp_solids.lua")
 AddCSLuaFile("marnal_caesar/cl_console.lua")
 AddCSLuaFile("marnal_caesar/cl_scorpion_radar.lua")
 AddCSLuaFile("marnal_caesar/cl_himars_map.lua")
 AddCSLuaFile("marnal_caesar/cl_topography_style.lua")
 AddCSLuaFile("marnal_caesar/cl_topography_atlas.lua")
 AddCSLuaFile("marnal_caesar/sh_atlas_files.lua")
 AddCSLuaFile("marnal_caesar/cl_himars_panel.lua")
 AddCSLuaFile("marnal_caesar/cl_himars_keyboard.lua")
 AddCSLuaFile("marnal_caesar/config/sh_config.lua") AddCSLuaFile("marnal_caesar/sh_ballistics.lua") AddCSLuaFile("marnal_caesar/cl_artillery.lua")
end
include("marnal_caesar/config/sh_config.lua") include("marnal_caesar/sh_ballistics.lua")
MarnalCaesar.AtlasFiles=include("marnal_caesar/sh_atlas_files.lua")
if SERVER then include("marnal_caesar/sv_artillery.lua") else include("marnal_caesar/cl_artillery.lua") include("marnal_caesar/cl_console.lua") end

