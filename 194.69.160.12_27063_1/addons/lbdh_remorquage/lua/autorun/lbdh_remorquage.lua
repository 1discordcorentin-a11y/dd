-- oink.industries
-- lua source: addons/lbdh_remorquage/lua/autorun/lbdh_remorquage.lua
-- LBDH Remorquage : chargeur. Le detail est en tete de sv_remorquage.lua.

if SERVER then
	AddCSLuaFile("lbdh_remorquage/sh_attelages.lua")
	AddCSLuaFile("lbdh_remorquage/cl_remorquage.lua")
	include("lbdh_remorquage/sh_attelages.lua")
	include("lbdh_remorquage/sv_remorquage.lua")
else
	include("lbdh_remorquage/sh_attelages.lua")
	include("lbdh_remorquage/cl_remorquage.lua")
end

