-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/init.lua
--[[
Purpose:
    Heart of this library. Loaded everytime.

    28/02/26:
        Unfortunately default gmod's `require` doesn't allow us to hot-reload lua files...

Additions:
    - `CLib`
    - `CLib.Require(module, force)`
]]

AddCSLuaFile()

---@class (partial) CLib
CLib = CLib or {}

---@param module string
---@param opts? CLib.RequireOpts
function CLib.Require(module, opts)
    local pathWithoutExtension = "clib/" .. module

    if (opts and not opts.force) or package.loaded[pathWithoutExtension] then
        return
    end

    local filePath = pathWithoutExtension .. ".lua"

    ---@type CLib.PackageTable
    local pkgTbl = {
        isCLibModule = true,
        opts = opts,
    }

    package.loaded[pathWithoutExtension] = pkgTbl

    include(filePath)
end

-- I don't like this line but it will mark this module loaded.
package.loaded["clib/init"] = { isCLibModule = true } --[[@as CLib.PackageTable]]

