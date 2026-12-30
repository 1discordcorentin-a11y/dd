-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/table/remove.lua
--[[
Purpose:
    `table.RemoveByValue` but for sequence tables.

Additions:
    - `table.RemoveByValueInSequence(sequence, value)`
]]

AddCSLuaFile()

--- [Module: "table/remove"]
---@generic T
---@param sequence T[]
---@param value T
function table.RemoveByValueInSequence(sequence, value)
    for i = 1, #sequence do
        if sequence[i] == value then
            table.remove(sequence, i)

            break
        end
    end
end

