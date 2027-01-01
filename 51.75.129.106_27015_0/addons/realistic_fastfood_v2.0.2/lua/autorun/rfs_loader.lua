-- oink.industries
-- lua source: addons/realistic_fastfood_v2.0.2/lua/autorun/rfs_loader.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("realistic_fastfood/sh_config.lua")
include("realistic_fastfood/sh_materials.lua")
include("realistic_fastfood/sh_advanced_config.lua")
include("realistic_fastfood/shared/sh_functions.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3e94f21a7e032025b4b0210696501c634e23a14bc6a0ba6214c2019bdf909f29

local files, directories = file.Find("realistic_fastfood/languages/*", "LUA")
for k,v in ipairs(files) do
    include("realistic_fastfood/languages/"..v)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2

if SERVER then
    include("realistic_fastfood/sv_sql.lua")
    include("realistic_fastfood/server/sv_functions.lua")
    include("realistic_fastfood/server/sv_nets.lua")
    include("realistic_fastfood/server/sv_hooks.lua")
    include("realistic_fastfood/server/sv_cooking.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 64e36d126aa04e42e6cf3c581742278ae995028b286b14fe05c0765820558cf1
    
    for k,v in ipairs(files) do
        AddCSLuaFile("realistic_fastfood/languages/"..v)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2
    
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

