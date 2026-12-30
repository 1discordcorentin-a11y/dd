-- oink.industries
-- lua source: addons/ark_menu_staff/lua/autorun/ark_menu_staff.lua
-- Menu staff Arkaia : chargeur. Tout le code est dans lua/ark_menu_staff/ (voir sh_chargeur.lua).
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_menu_staff/sh_chargeur.lua")
end
include("ark_menu_staff/sh_chargeur.lua")

