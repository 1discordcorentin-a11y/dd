-- oink.industries
-- lua source: addons/lbdh_fortifications/lua/autorun/lbdh_fortifications_loader.lua
--[[ Fortifications constructibles par le genie. Voir lbdh_fortifications/sh_config.lua.
     Charge apres gred_emplacement_tool_config.lua (ordre alphabetique des autorun) :
     sh_fortif.lua s'inscrit tout de suite dans sa config. ]]

LBDH_Fortif = LBDH_Fortif or {}

AddCSLuaFile("lbdh_fortifications/sh_config.lua")
AddCSLuaFile("lbdh_fortifications/sh_fortif.lua")

include("lbdh_fortifications/sh_config.lua")
include("lbdh_fortifications/sh_fortif.lua")

if SERVER then
	include("lbdh_fortifications/sv_fortif.lua")
end

