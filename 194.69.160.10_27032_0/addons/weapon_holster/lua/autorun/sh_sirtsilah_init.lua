-- oink.industries
-- lua source: addons/weapon_holster/lua/autorun/sh_sirtsilah_init.lua
if SERVER then
    AddCSLuaFile("sam/modules/sh_ld_holster.lua")
    AddCSLuaFile("sirtsilah/sh_holster.lua")
    AddCSLuaFile("sirtsilah/cl_arc9.lua")
    AddCSLuaFile("sirtsilah/cl_render.lua")
    AddCSLuaFile("sirtsilah/cl_editor.lua")
end

include("sirtsilah/sh_holster.lua")

if SERVER then
    include("sirtsilah/sv_arc9.lua")
    include("sirtsilah/sv_holster.lua")
else
    include("sirtsilah/cl_arc9.lua")
    include("sirtsilah/cl_render.lua")
    include("sirtsilah/cl_editor.lua")
end

