-- oink.industries
-- lua source: addons/ark_cosmetiques_preview/lua/autorun/sh_ark_cosmetiques_preview.lua
if SERVER then
    AddCSLuaFile("ark_cosmetiques_preview/sh_catalogue.lua")
    AddCSLuaFile("ark_cosmetiques_preview/cl_menu.lua")
end

include("ark_cosmetiques_preview/sh_catalogue.lua")
if CLIENT then include("ark_cosmetiques_preview/cl_menu.lua") end

