-- oink.industries
-- lua source: addons/ark_tenues_preview/lua/autorun/sh_ark_tenues_preview.lua
if SERVER then
    AddCSLuaFile("ark_tenues_preview/sh_catalogue.lua")
    AddCSLuaFile("ark_tenues_preview/cl_menu.lua")
end

include("ark_tenues_preview/sh_catalogue.lua")
if CLIENT then include("ark_tenues_preview/cl_menu.lua") end

