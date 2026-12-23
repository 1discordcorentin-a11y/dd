-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/kaven_weapon_columns.lua

local base="kaven_weapon_columns_v5/"
local parts=file.Find(base.."cl_web_*.lua","LUA")
table.sort(parts)
if SERVER then
 AddCSLuaFile()
 for _,name in ipairs(parts) do AddCSLuaFile(base..name) end
 AddCSLuaFile(base.."cl_controller.lua")
else
 KAVEN=KAVEN or {}
 if KAVEN.Columns and KAVEN.Columns.Version=="20260923-5" then return end
 KAVEN.ColumnsWeb={}
 for _,name in ipairs(parts) do include(base..name) end
 include(base.."cl_controller.lua")
end

