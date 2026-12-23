-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/kaven_level_forge.lua

local base="kaven_level_forge/"
local parts=file.Find(base.."cl_web_*.lua","LUA")
table.sort(parts)
if SERVER then
 AddCSLuaFile()
 for _,name in ipairs(parts) do AddCSLuaFile(base..name) end
 AddCSLuaFile(base.."cl_data.lua")
 AddCSLuaFile(base.."cl_controller.lua")
else
 KAVEN=KAVEN or {}
 KAVEN.ForgeWeb={}
 for _,name in ipairs(parts) do include(base..name) end
 include(base.."cl_data.lua")
 include(base.."cl_controller.lua")
end

