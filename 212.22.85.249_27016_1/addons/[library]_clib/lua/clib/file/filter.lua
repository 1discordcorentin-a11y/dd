-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/file/filter.lua
--[[
Purpose:
    Lazy function that runs `CLib.FileFilter`.

    NOTE: *please* implement multiple functions if it's possible!

Additions:
    - `file.RunFilter(str, filter)`
]]

AddCSLuaFile()

--- [Module: "file/filter"]
---@param str string
---@param filter? CLib.FileFilter
---@return boolean filtered
function file.RunFilter(str, filter)
    if not filter then
        return true
    end

    local filterType = type(filter)

    if filterType == "function" then
        return filter(str)
    elseif filterType == "table" then
        return not filter[str]
    else
        error("unreachable")
    end
end

