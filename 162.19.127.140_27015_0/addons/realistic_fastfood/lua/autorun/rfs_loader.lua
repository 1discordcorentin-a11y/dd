-- oink.industries
-- lua source: addons/realistic_fastfood/lua/autorun/rfs_loader.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("realistic_fastfood/sh_config.lua")
include("realistic_fastfood/sh_materials.lua")
include("realistic_fastfood/sh_advanced_config.lua")
include("realistic_fastfood/shared/sh_functions.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 89cd627618f536a322974a7bcf9f0fee5ac9084d8980a0d929293250034fcf0e

local files, directories = file.Find("realistic_fastfood/languages/*", "LUA")
for k,v in ipairs(files) do
    include("realistic_fastfood/languages/"..v)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863

if SERVER then
    include("realistic_fastfood/sv_sql.lua")
    include("realistic_fastfood/server/sv_functions.lua")
    include("realistic_fastfood/server/sv_nets.lua")
    include("realistic_fastfood/server/sv_hooks.lua")
    include("realistic_fastfood/server/sv_cooking.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8c8769988dd9a63d2e03f2b39604a03c081728b0e0b4db1e03c1a19255399d12
    
    for k,v in ipairs(files) do
        AddCSLuaFile("realistic_fastfood/languages/"..v)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863
    
    AddCSLuaFile("realistic_fastfood/sh_config.lua")
    AddCSLuaFile("realistic_fastfood/sh_materials.lua")
    AddCSLuaFile("realistic_fastfood/sh_advanced_config.lua")
    AddCSLuaFile("realistic_fastfood/shared/sh_functions.lua")
    
    AddCSLuaFile("realistic_fastfood/client/cl_fonts.lua")
    AddCSLuaFile("realistic_fastfood/client/cl_main.lua")
    AddCSLuaFile("realistic_fastfood/client/cl_notify.lua")
    AddCSLuaFile("realistic_fastfood/client/cl_terminal.lua")
    AddCSLuaFile("realistic_fastfood/client/cl_cooking.lua")
    AddCSLuaFile("realistic_fastfood/client/cl_halo.lua")
    AddCSLuaFile("realistic_fastfood/client/cl_screen.lua")
else
    include("realistic_fastfood/client/cl_fonts.lua")
    include("realistic_fastfood/client/cl_main.lua")
    include("realistic_fastfood/client/cl_notify.lua")
    include("realistic_fastfood/client/cl_terminal.lua")
    include("realistic_fastfood/client/cl_cooking.lua")
    include("realistic_fastfood/client/cl_halo.lua")
    include("realistic_fastfood/client/cl_screen.lua")
end

