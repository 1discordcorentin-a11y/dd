-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/include/default.lua
--[[
Purpose:
    Basic functionallity to include files. Allows to specify custom file patterns for unique purposes.

Additions:
    - `CLib.Include(filePath, defaultIncluder, dict)`
    - `CLib.DetermineIncluder(filePath, dict)`
    - `CLib.SortToPrioritizeIncluder(files, includer, dict)`
    - `CLib.Includers`
    - `CLib.ErrorInclude(filePath)`
    - `CLib.IncludeShared(filePath)`
    - `CLib.IncludeClient(filePath)`
    - `CLib.IncludeServer(filePath)`
]]

AddCSLuaFile()

---@type CLib.IncludersDict
CLib.Includers = {}

--- [Module: "include/default"]
---@param filePath string
---@param dict? CLib.IncludersDict # Default: `CLib.Includers`
---@return CLib.Includer?
function CLib.DetermineIncluder(filePath, dict)
    dict = dict or CLib.Includers

    local filename = string.GetFileFromFilename(filePath)

    for pattern, includer in pairs(dict) do
        if string.match(filename, pattern) then
            return includer
        end
    end
end

--- [Module: "include/default"]
---@param files string[]
---@param includer? CLib.Includer # Default: `CLib.IncludeShared`
---@param dict? CLib.IncludersDict # Default: `CLib.Includers`
---@return string[]
function CLib.SortToPrioritizeIncluder(files, includer, dict)
    includer = includer or CLib.IncludeShared

    table.sort(files, function(a, b)
        local aIsMatched = CLib.DetermineIncluder(a, dict) == includer
        local bIsMatched = CLib.DetermineIncluder(b, dict) == includer

        if aIsMatched and bIsMatched then
            return false
        end

        return aIsMatched
    end)

    return files
end

--- [Module: "include/default"]
---
--- Used to error if include pattern (`CUI.Includers`) is not recognized
---@param filePath string
function CLib.ErrorInclude(filePath)
    error("Failed to determine includer for " .. filePath)
end

--- [Module: "include/default"]
---@param filePath string
---@param defaultIncluder? CLib.Includer # Default: `CLib.ErrorInclude`
---@param dict? CLib.IncludersDict # Default: `CLib.Includers`
---@return ...
function CLib.Include(filePath, defaultIncluder, dict)
    defaultIncluder = defaultIncluder or CLib.ErrorInclude

    local includer = CLib.DetermineIncluder(filePath, dict) or defaultIncluder

    return includer(filePath)
end

-------------------------
--- Default includers ---
-------------------------

--- [Module: "include/default"]
---@param filePath string
---@return ...
function CLib.IncludeClient(filePath)
    AddCSLuaFile(filePath)

    if CLIENT then
        return include(filePath)
    end
end

--- [Module: "include/default"]
---@param filePath string
---@return ...
function CLib.IncludeServer(filePath)
    if SERVER then
        return include(filePath)
    end
end

--- [Module: "include/default"]
---@param filePath string
---@return ...
function CLib.IncludeShared(filePath)
    AddCSLuaFile(filePath)

    return include(filePath)
end

CLib.Includers["^cl_"] = CLib.IncludeClient
CLib.Includers["_cl%.lua$"] = CLib.IncludeClient

CLib.Includers["^sv_"] = CLib.IncludeServer
CLib.Includers["_sv%.lua$"] = CLib.IncludeServer

CLib.Includers["^sh_"] = CLib.IncludeShared
CLib.Includers["_sh%.lua$"] = CLib.IncludeShared

