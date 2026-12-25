-- oink.industries
-- lua source: lua/melon_commander/shared/utility.lua
AddCSLuaFile("utility/table.lua")
AddCSLuaFile("utility/string.lua")
AddCSLuaFile("utility/color.lua")
AddCSLuaFile("utility/render.lua")
AddCSLuaFile("utility/space.lua")
AddCSLuaFile("utility/profiling.lua")
AddCSLuaFile("utility/config.lua")
AddCSLuaFile("utility/time.lua")

-- Holds any utility functions that the addon or expansions can use.
MelonCommander.Utility = {}

include("utility/table.lua")
include("utility/string.lua")
include("utility/color.lua")
include("utility/render.lua")
include("utility/space.lua")
include("utility/profiling.lua")
include("utility/config.lua")
include("utility/time.lua")
