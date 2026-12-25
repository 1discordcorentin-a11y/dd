-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base.lua
AddCSLuaFile("base/identifiers.lua")
AddCSLuaFile("base/components.lua")
AddCSLuaFile("base/locomotors.lua")
AddCSLuaFile("base/weapons.lua")
AddCSLuaFile("base/units.lua")
AddCSLuaFile("base/factions.lua")

MelonCommander.Expansions.Base = {}

include("base/identifiers.lua")
include("base/components.lua")
include("base/locomotors.lua")
include("base/weapons.lua")
include("base/units.lua")
include("base/factions.lua")

