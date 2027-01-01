-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/autorun/realistic_woodcutter_loader.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

Realistic_Woodcutter = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

include("realistic_woodcutter/languages/sh_language_en.lua")
include("realistic_woodcutter/languages/sh_language_fr.lua")
include("realistic_woodcutter/languages/sh_language_tr.lua")
include("realistic_woodcutter/languages/sh_language_cn.lua")
include("realistic_woodcutter/languages/sh_language_de.lua")
include("realistic_woodcutter/shared/sh_functions.lua")
include("realistic_woodcutter/sh_config_rwc.lua")
include("realistic_woodcutter/sh_advanced_config.lua")
include("realistic_woodcutter/sh_materials.lua")
	
if SERVER then
	AddCSLuaFile("realistic_woodcutter/sh_config_rwc.lua")
	AddCSLuaFile("realistic_woodcutter/languages/sh_language_en.lua")
AddCSLuaFile("realistic_woodcutter/languages/sh_language_fr.lua")
AddCSLuaFile("realistic_woodcutter/languages/sh_language_tr.lua")
AddCSLuaFile("realistic_woodcutter/languages/sh_language_cn.lua")
AddCSLuaFile("realistic_woodcutter/languages/sh_language_de.lua")
AddCSLuaFile("realistic_woodcutter/shared/sh_functions.lua")
	AddCSLuaFile("realistic_woodcutter/sh_advanced_config.lua")
	AddCSLuaFile("realistic_woodcutter/sh_materials.lua")
	
	AddCSLuaFile("realistic_woodcutter/client/cl_realistic_woodcutter_info.lua")
	AddCSLuaFile("realistic_woodcutter/client/cl_realistic_woodcutter_fonts.lua")
	AddCSLuaFile("realistic_woodcutter/client/cl_realistic_woodcutter_hooks.lua")
	AddCSLuaFile("realistic_woodcutter/client/cl_realistic_woodcutter_npc.lua")
	AddCSLuaFile("realistic_woodcutter/client/cl_realistic_woodcutter_npccardealer.lua")
	AddCSLuaFile("realistic_woodcutter/client/cl_realistic_woodcutter_imgui.lua")
	AddCSLuaFile("realistic_woodcutter/client/cl_realistic_woodcutter_vehicle_vgui.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0f3c38179f2bd9ad3c91bae8a2a6598f969712fe2f0db196970997bb5358a1e2

	include("realistic_woodcutter/sv_sql.lua")
	include("realistic_woodcutter/server/sv_realistic_woodcutter_storage.lua")
	include("realistic_woodcutter/server/sv_realistic_woodcutter_save.lua")
	include("realistic_woodcutter/server/sv_realistic_woodcutter_functions.lua")
	include("realistic_woodcutter/server/sv_realistic_woodcutter_hook.lua")
	include("realistic_woodcutter/server/sv_realistic_woodcutter_net.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0f3c38179f2bd9ad3c91bae8a2a6598f969712fe2f0db196970997bb5358a1e2
	
elseif CLIENT then

	include("realistic_woodcutter/client/cl_realistic_woodcutter_info.lua")
	include("realistic_woodcutter/client/cl_realistic_woodcutter_fonts.lua")
	include("realistic_woodcutter/client/cl_realistic_woodcutter_hooks.lua")
	include("realistic_woodcutter/client/cl_realistic_woodcutter_npc.lua")
	include("realistic_woodcutter/client/cl_realistic_woodcutter_npccardealer.lua")
	include("realistic_woodcutter/client/cl_realistic_woodcutter_imgui.lua")
	include("realistic_woodcutter/client/cl_realistic_woodcutter_vehicle_vgui.lua")

end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4

