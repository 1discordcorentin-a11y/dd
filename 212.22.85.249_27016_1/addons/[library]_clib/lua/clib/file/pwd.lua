-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/file/pwd.lua
--[[
Purpose:
    Easily get directory where script is running from.

Additions:
    - `file.Pwd(addLevel)`
]]

AddCSLuaFile()

local ADDONS_FILE_PATTERN = "^@addons/[^/]+/lua/(.+)/[%w_]+.lua$"
local FILE_PATTERN = "^@lua/(.+)/[%w_]+.lua$"

--- [Module: "file/pwd"]
---@param addLevel? integer # Default: `0`
---@return string? # Source of file relative to "LUA" game path. `nil` if couldn't resolve
function file.Pwd(addLevel)
    addLevel = addLevel or 0

    local source = debug.getinfo(2 + addLevel, "S")

    if not source then
        return nil
    end

    local path = string.match(source.source, ADDONS_FILE_PATTERN) or string.match(source.source, FILE_PATTERN)

    return path or ""
end

