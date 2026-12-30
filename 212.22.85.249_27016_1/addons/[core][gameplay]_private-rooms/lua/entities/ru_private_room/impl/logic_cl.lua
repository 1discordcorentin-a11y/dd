-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/entities/ru_private_room/impl/logic_cl.lua
---@class (partial) ru_private_room
local ENT = ENT

---@protected
---@param slot integer
---@param ply Player
---@param allowed boolean
---@diagnostic disable-next-line: unused
function ENT:CL_OnPlayerSlotAllowedChanged(slot, ply, allowed) end

---@protected
---@param slot integer
---@param ply Player
---@param joined boolean
---@diagnostic disable-next-line: unused
function ENT:CL_OnPlayerSlotJoinedChanged(slot, ply, joined) end

