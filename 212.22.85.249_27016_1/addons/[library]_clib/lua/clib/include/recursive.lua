-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/include/recursive.lua
--[[
Purpose:
    Used to simply recursively include files in directory.

    For more options refer to module "include/wildcard".

Additions:
    - `CLib.IncludeRecursive(includeDirPath, opts)`
]]

AddCSLuaFile()
CLib.Require("include/default")
CLib.Require("file/pwd")

local includeRecursiveNoFilter, includeRecursiveFilter, includeRecursiveFilterFn

--- [Module: "include/recursive"]
---@param includeDirPath string
---@param opts? CLib.IncludeRecursiveOpts
function CLib.IncludeRecursive(includeDirPath, opts)
    if includeDirPath ~= "" then
        includeDirPath = includeDirPath .. "/"
    end

    local defaultIncluder = opts and opts.defaultIncluder or nil
    local dict = opts and opts.dict or nil
    local sort = opts and opts.sort or nil
    local fileFilter = opts and opts.fileFilter or nil
    local filterType = opts and type(fileFilter) or nil
    local absolute = opts and opts.absolute or nil

    if not absolute then
        local pwd = file.Pwd()

        if pwd ~= "" then
            pwd = pwd .. "/"
        end

        includeDirPath = pwd .. includeDirPath
    end

    if filterType == "table" then
        includeRecursiveFilter(includeDirPath, defaultIncluder, dict, sort, fileFilter)
    elseif filterType == "function" then
        includeRecursiveFilterFn(includeDirPath, defaultIncluder, dict, sort, fileFilter)
    else
        includeRecursiveNoFilter(includeDirPath, defaultIncluder, dict, sort)
    end
end

------------------------------
--- Private implementation ---
------------------------------

---@param sort? boolean|{ prioritizeIncluder: CLib.Includer }
---@param dict? CLib.IncludersDict
local function trySort(files, sort, dict)
    if sort ~= false then
        local prioritizeIncluder = type(sort) == "table" and sort.prioritizeIncluder or nil

        CLib.SortToPrioritizeIncluder(files, prioritizeIncluder, dict)
    end
end

---@param includeDirPath string
---@param defaultIncluder CLib.Includer
---@param dict? CLib.IncludersDict
---@param sort? boolean|{ prioritizeIncluder: CLib.Includer }
function includeRecursiveNoFilter(includeDirPath, defaultIncluder, dict, sort)
    local files, dirs = file.Find(includeDirPath .. "*", "LUA")

    trySort(files, sort, dict)

    for _, fileName in ipairs(files) do
        local filePath = includeDirPath .. fileName

        CLib.Include(filePath, defaultIncluder, dict)
    end

    for _, dir in ipairs(dirs) do
        local dirPath = includeDirPath .. dir

        includeRecursiveNoFilter(dirPath, defaultIncluder, dict, sort)
    end
end

---@param includeDirPath string
---@param defaultIncluder CLib.Includer
---@param dict? CLib.IncludersDict
---@param sort? boolean|{ prioritizeIncluder: CLib.Includer }
---@param filter CLib.FileFilterList
function includeRecursiveFilterFn(includeDirPath, defaultIncluder, dict, sort, filter)
    local files, dirs = file.Find(includeDirPath .. "*", "LUA")

    trySort(files, sort, dict)

    for _, fileName in ipairs(files) do
        local filePath = includeDirPath .. fileName

        if not filter[filePath] then
            CLib.Include(filePath, defaultIncluder, dict)
        end
    end

    for _, dir in ipairs(dirs) do
        local dirPath = includeDirPath .. dir

        if not filter[dirPath] then
            includeRecursiveFilterFn(dirPath, defaultIncluder, dict, sort, filter)
        end
    end
end

---@param includeDirPath string
---@param defaultIncluder CLib.Includer
---@param dict? CLib.IncludersDict
---@param sort? boolean|{ prioritizeIncluder: CLib.Includer }
---@param filter CLib.FileFilterFn
function includeRecursiveFilterFn(includeDirPath, defaultIncluder, dict, sort, filter)
    local files, dirs = file.Find(includeDirPath .. "*", "LUA")

    trySort(files, sort, dict)

    for _, fileName in ipairs(files) do
        local filePath = includeDirPath .. fileName

        if filter(filePath) then
            CLib.Include(filePath, defaultIncluder, dict)
        end
    end

    for _, dir in ipairs(dirs) do
        local dirPath = includeDirPath .. dir

        if filter(dirPath) then
            includeRecursiveFilterFn(dirPath, defaultIncluder, dict, sort, filter)
        end
    end
end

