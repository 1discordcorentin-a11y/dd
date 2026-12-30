-- oink.industries
-- lua source: addons/ark_masques_preview/lua/autorun/sh_ark_masques_preview.lua
if SERVER then
    AddCSLuaFile("ark_masques_preview/sh_catalogue.lua")
    AddCSLuaFile("ark_masques_preview/cl_menu.lua")
end

include("ark_masques_preview/sh_catalogue.lua")
if CLIENT then include("ark_masques_preview/cl_menu.lua") end

