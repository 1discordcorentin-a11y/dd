-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/ents/trigger.lua
--[[
Purpose:
    Provide the simpliest way to create trigger zones.

Provides:
    - `ent_clib_trigger` (via `ents.Create`)
]]

AddCSLuaFile()
AddCSLuaFile("_trigger/cl_trigger.lua")

---@class (partial) ent_clib_trigger : ENT
local ENT = {}

--- Shared version to determine shape.
---
---@return "box"|"sphere"
function ENT:GetShape()
    if self:GetModel() == self.SPHERE_MODEL then
        return "sphere"
    else
        return "box"
    end
end

--- Shared version to get sphere radius.
---
--- NOTE: this will _always_ return number even if shape is not sphere.
---
---@return number
function ENT:GetSphereRadius()
    return self:GetModelScale() * self.SPHERE_MODEL_RADIUS
end

----------------------------
-- Private implementation --
----------------------------

-- NOTE: we need to make it "anim" because we can resize entity collision via ENT:Activate
--
-- see: https://github.com/ValveSoftware/source-sdk-2013/blob/55ed12f8d1eb6887d348be03aee5573d44177ffb/mp/src/game/server/baseanimating.cpp#L321-L327
ENT.Type = "anim"

ENT.Spawnable = false

ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true

ENT.SPHERE_MODEL = "models/hunter/misc/sphere2x2.mdl"

-- > print(this_():GetModelRadius())...
ENT.SPHERE_MODEL_RADIUS = 47.700000762939

_G.ENT = ENT
if CLIENT then
    include("_trigger/cl_trigger.lua")
else
    include("_trigger/sv_trigger.lua")
end
_G.ENT = nil

scripted_ents.Register(ENT, "ent_clib_trigger")

