-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/file/find/recursive.lua
--[[
Purpose:
    Allows to find files/directories recursively with filter.

Additions:
    - `file.FindRecursive(startDirPath, gamePath, fileFilter, destFiles, destDirs)`
]]

AddCSLuaFile()

local listFilesNoFilter, listFilesFilter, listFilesFilterFn

--- [Module: "file/find/recursive"]
---@param startDirPath string
---@param gamePath string
---@param fileFilter? CLib.FileFilter
---@param destFiles? string[]|boolean # Default: `true`
---@param destDirs? string[]|boolean # Default: `false`
---@return string[]? files
---@return string[]? dirs
---@overload fun(startDirPath: string, gamePath: string, fileFilter?: CLib.FileFilter, destFiles?: string[]|boolean, destDirs: string[]|nil): string[], nil
---@overload fun(startDirPath: string, gamePath: string, fileFilter?: CLib.FileFilter, destFiles?: string[]|boolean, destDirs: string[]): string[], string[]
---@overload fun(startDirPath: string, gamePath: string, fileFilter?: CLib.FileFilter, destFiles: false, destDirs: string[]): nil, string[]
function file.FindRecursive(startDirPath, gamePath, fileFilter, destFiles, destDirs)
    if destFiles == true then
        destFiles = {}
    elseif destFiles == false then
        destFiles = nil
    else
        destFiles = destFiles or {}
    end
    ---@cast destFiles string[]?

    if destDirs == true then
        destDirs = {}
    elseif destDirs == false then
        destDirs = nil
    end
    ---@cast destDirs string[]?

    assert(destFiles or destDirs, "No output is provided")

    if startDirPath ~= "" then
        startDirPath = startDirPath .. "/"
    end

    local fileFilterType = type(fileFilter)

    if fileFilterType == "table" then
        listFilesFilter(startDirPath, gamePath, fileFilter, destFiles, destDirs)
    elseif fileFilterType == "function" then
        listFilesFilterFn(startDirPath, gamePath, fileFilter, destFiles, destDirs, true)
    else
        listFilesNoFilter(startDirPath, gamePath, destFiles, destDirs)
    end

    return destFiles, destDirs
end

------------------------------
--- Private implementation ---
------------------------------

---@param startDirPath string
---@param gamePath string
---@param destFiles string[]|false
---@param destDirs string[]|false
function listFilesNoFilter(startDirPath, gamePath, destFiles, destDirs)
    local files, dirs = file.Find(startDirPath .. "*", gamePath)

    if destFiles then
        for i = 1, #files do
            local filePath = startDirPath .. files[i]

            table.insert(destFiles, filePath)
        end
    end

    for i = 1, #dirs do
        local dirPath = startDirPath .. dirs[i]

        if destDirs then
            table.insert(destDirs, dirPath)
        end

        listFilesNoFilter(dirPath .. "/", gamePath, destFiles, destDirs)
    end
end

---@param startDirPath string
---@param gamePath string
---@param filter CLib.FileFilterList
---@param destFiles string[]|false
---@param destDirs string[]|false
function listFilesFilter(startDirPath, gamePath, filter, destFiles, destDirs)
    if filter[startDirPath] then
        return
    end

    local files, dirs = file.Find(startDirPath .. "*", gamePath)

    if destFiles then
        for i = 1, #files do
            local filePath = startDirPath .. files[i]

            if not filter[filePath] then
                table.insert(destFiles, filePath)
            end
        end
    end

    for i = 1, #dirs do
        local dirPath = startDirPath .. dirs[i]

        if not filter[dirPath] then
            if destDirs then
                table.insert(destDirs, dirPath)
            end

            listFilesFilter(dirPath .. "/", gamePath, filter, destFiles, destDirs)
        end
    end
end

---@param startDirPath string
---@param gamePath string
---@param filter CLib.FileFilterFn
---@param destFiles string[]|false
---@param destDirs string[]|false
---@param startDirFiltered boolean
function listFilesFilterFn(startDirPath, gamePath, filter, destFiles, destDirs, startDirFiltered)
    if startDirFiltered and not filter(startDirPath) then
        startDirFiltered = false
    end

    local files, dirs = file.Find(startDirPath .. "*", gamePath)

    if startDirFiltered and destFiles then
        for i = 1, #files do
            local filePath = startDirPath .. files[i]

            if filter(filePath) then
                table.insert(destFiles, filePath)
            end
        end
    end

    for i = 1, #dirs do
        local dirPath = startDirPath .. dirs[i]

        local filtered = filter(dirPath)

        if filtered and destDirs then
            table.insert(destDirs, dirPath)
        end

        local newFilteredState

        if not startDirFiltered and filtered then
            newFilteredState = true
        else
            newFilteredState = startDirFiltered
        end

        listFilesFilterFn(dirPath .. "/", gamePath, filter, destFiles, destDirs, newFilteredState)
    end
end

