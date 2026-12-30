-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/table/hasvalue.lua
--[[
Purpose:
    `table.HasValue` but for sequence tables.

Additions:
    - `table.HasValueInSequence(sequence, value)`
]]

AddCSLuaFile()

--- [Module: "table/hasvalue"]
---@generic T
---@param sequence T[]
---@param value T
---@return boolean
function table.HasValueInSequence(sequence, value)
    for i = 1, #sequence do
        if sequence[i] == value then
            return true
        end
    end

    return false
end

