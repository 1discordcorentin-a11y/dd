-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/ents/trigger_shared.lua
--[[
Purpose:
    `ent_clib_trigger` but also can be clientside.

    Adds to client OnStart* and OnEnd* functions from serverside
    (see ../_trigger/trigger_callbacks.lua).

Provides:
    - `ent_clib_trigger_shared` (via `ents.Create`)
]]

AddCSLuaFile()
CLib.Require("ents/trigger")
CLib.Require("table/hasvalue")
CLib.Require("table/remove")

---@class (partial) ent_clib_trigger_shared : ent_clib_trigger
local ENT = {}

ENT.Base = "ent_clib_trigger"

_G.ENT = ENT
AddCSLuaFile("_trigger/trigger_callbacks.lua")
include("_trigger/trigger_callbacks.lua")

AddCSLuaFile("_trigger_shared/cl_trigger_shared.lua")

if SERVER then
    include("_trigger_shared/sv_trigger_shared.lua")
else -- CLIENT
    include("_trigger_shared/cl_trigger_shared.lua")
end
_G.ENT = nil

scripted_ents.Register(ENT, "ent_clib_trigger_shared")

