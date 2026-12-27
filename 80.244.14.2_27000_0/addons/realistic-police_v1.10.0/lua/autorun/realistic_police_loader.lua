-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/autorun/realistic_police_loader.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/

Realistic_Police = Realistic_Police or {}

if SERVER then 
    -- Storage (data folder, SQLite or MySQL), loaded before the files that save data
    include("realistic_police/sv_sql.lua")
    include("realistic_police/server/sv_rpt_storage.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873

    include("realistic_police/server/sv_rpt_function.lua")
    include("realistic_police/server/sv_rpt_hook.lua")
    include("realistic_police/server/sv_rpt_net.lua")
    include("realistic_police/server/sv_rpt_tool.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a86c3d368b12bbef9b48824761d383577c444b82e8b457534978b8a7d5605b48

    AddCSLuaFile("realistic_police/client/cl_rpt_main.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_fonts.lua")

    AddCSLuaFile("realistic_police/client/cl_rpt_criminal.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_listreport.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_report.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_firefox.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_camera.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_license.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_cmd.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_fining.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_handcuff.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4

    AddCSLuaFile("realistic_police/client/cl_rpt_notify.lua")
    
    AddCSLuaFile("realistic_police/languages/sh_language_en.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_tr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_cn.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_fr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_ptbr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_ru.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_es.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_de.lua")
    AddCSLuaFile("realistic_police/sh_rpt_materials.lua")
    AddCSLuaFile("realistic_police/sh_rpt_advanced.lua")
    AddCSLuaFile("realistic_police/shared/sh_functions.lua")
    AddCSLuaFile("realistic_police/sh_rpt_config.lua")
else 
    include("realistic_police/client/cl_rpt_criminal.lua")
    include("realistic_police/client/cl_rpt_listreport.lua")
    include("realistic_police/client/cl_rpt_report.lua")
    include("realistic_police/client/cl_rpt_firefox.lua")
    include("realistic_police/client/cl_rpt_camera.lua")
    include("realistic_police/client/cl_rpt_license.lua")
    include("realistic_police/client/cl_rpt_cmd.lua")
    include("realistic_police/client/cl_rpt_fining.lua")
    include("realistic_police/client/cl_rpt_handcuff.lua")
    
    include("realistic_police/client/cl_rpt_notify.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ff2e56c03ac0379f5ba20b0eee5c3c51932f105e418d3b3b22798ac714529f5b

    include("realistic_police/client/cl_rpt_main.lua")
    include("realistic_police/client/cl_rpt_fonts.lua")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523

include("realistic_police/languages/sh_language_en.lua")
include("realistic_police/languages/sh_language_tr.lua")
include("realistic_police/languages/sh_language_cn.lua")
include("realistic_police/languages/sh_language_fr.lua")
include("realistic_police/languages/sh_language_ru.lua")
include("realistic_police/languages/sh_language_es.lua")
include("realistic_police/languages/sh_language_ptbr.lua")
include("realistic_police/languages/sh_language_de.lua")
include("realistic_police/sh_rpt_materials.lua")
include("realistic_police/sh_rpt_advanced.lua")
include("realistic_police/shared/sh_functions.lua")
include("realistic_police/sh_rpt_config.lua")

