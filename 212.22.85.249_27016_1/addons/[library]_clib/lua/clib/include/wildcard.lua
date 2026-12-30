-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/include/wildcard.lua
--[[
Purpose:
    Used to recursively include files in directory in specific order and wildcard matching.

Additions:
    - `CLib.IncludeWildcard(wildcards, opts)`
]]

AddCSLuaFile()
CLib.Require("include/recursive")
CLib.Require("file/find/wildcard")

--- [Module: "include/wildcard"]
---@param wildcards string|string[]
---@param opts? CLib.IncludeWildcardOpts
function CLib.IncludeWildcard(wildcards, opts)
    if type(wildcards) == "string" then
        wildcards = { wildcards }
    end
    ---@cast wildcards string[]

    local dict = opts and opts.dict or nil
    local sort = opts and opts.sort or nil
    local filter = opts and opts.fileFilter or nil
    local defaultIncluder = opts and opts.defaultIncluder or nil
    local absolute = opts and opts.absolute or nil

    local filterAddedFiles = #wildcards > 1

    ---@type { [string]: boolean }?
    local addedFiles = filterAddedFiles and {} or nil

    -- modify filter to also filter added files
    if filterAddedFiles then
        ---@cast addedFiles -?

        local filterType = type(filter)

        if filterType == "function" then
            local oFilter = filter

            function filter(strToCheck)
                if not addedFiles[strToCheck] then
                    return false
                end

                return oFilter(strToCheck)
            end
        elseif filterType == "table" then
            table.Merge(filter, addedFiles)

            filter = addedFiles
        else
            filter = addedFiles
        end
    end

    ---@type string[][]
    local filesByOrder = {}

    local pwd

    if not absolute then
        pwd = file.Pwd(1)

        if pwd ~= "" then
            pwd = pwd .. "/"
        end
    end

    for i, wildcard in ipairs(wildcards) do
        if pwd then
            ---@diagnostic disable-next-line: iter-variable-reassign
            wildcard = pwd .. wildcard
        end
        ---@cast wildcard string

        local found = file.FindWildcardFiles(wildcard, "LUA", filter)

        local files = {}

        filesByOrder[i] = files

        for _, path in ipairs(found) do
            table.insert(files, path)

            if addedFiles then
                addedFiles[path] = true
            end
        end

        if type(sort) == "table" then
            CLib.SortToPrioritizeIncluder(files, sort.prioritizeIncluder, dict)
        elseif sort ~= false then
            CLib.SortToPrioritizeIncluder(files, nil, dict)
        end
    end

    for _, files in ipairs(filesByOrder) do
        for _, filePath in ipairs(files) do
            CLib.Include(filePath, defaultIncluder, dict)
        end
    end
end

