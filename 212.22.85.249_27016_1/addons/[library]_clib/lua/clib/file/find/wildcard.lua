-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/file/find/wildcard.lua
--[[
Purpose:
    Better version of `file.Find` that allows to use wildcards at every path component.

Additions:
    - `file.FindWildcard(wildcard, gamePath, fileFilter, destFiles, destDirs)`
    - `file.FindWildcardDirs(wildcard, gamePath, fileFilter, dest)`
    - `file.FindWildcardFiles(wildcard, gamePath, fileFilter, dest)`
]]

AddCSLuaFile()
CLib.Require("file/find/recursive")
CLib.Require("file/filter")

-- declared below
local findWildcard, findRecursiveWildcard

--- [Module: "file/find/wildcard"]
---
--- Finds files and directories by wildcard
---@param wildcard string
---@param gamePath string
---@param fileFilter? CLib.FileFilter
---@param destFiles? string[]
---@param destDirs? string[]
---@return string[] files
---@return string[] dirs
function file.FindWildcard(wildcard, gamePath, fileFilter, destFiles, destDirs)
    destFiles = destFiles or {}
    destDirs = destDirs or {}

    findWildcard("", wildcard, gamePath, fileFilter, destFiles, destDirs)

    return destFiles, destDirs
end

--- [Module: "file/find/wildcard"]
---
--- Finds _only_ directories by wildcard
---@param wildcard string
---@param gamePath string
---@param fileFilter? CLib.FileFilter
---@param dest? string[]
---@return string[] dirs
function file.FindWildcardDirs(wildcard, gamePath, fileFilter, dest)
    dest = dest or {}

    findWildcard("", wildcard, gamePath, fileFilter, nil, dest)

    return dest
end

--- [Module: "file/find/wildcard"]
---
--- Finds _only_ files by wildcard
---@param wildcard string
---@param gamePath string
---@param fileFilter? CLib.FileFilter
---@param dest? string[]
---@return string[] files
function file.FindWildcardFiles(wildcard, gamePath, fileFilter, dest)
    dest = dest or {}

    findWildcard("", wildcard, gamePath, fileFilter, dest, nil)

    return dest
end

------------------------------
--- Private implementation ---
------------------------------

--- Finds recursively files by path like this: "*some*/*name*.lua"
---@param startFindPath string
---@param rightWildcard? string
---@param gamePath string
---@param fileFilter? CLib.FileFilter
---@param foundFiles? string[]
---@param foundDirs? string[]
function findRecursiveWildcard(startFindPath, rightWildcard, gamePath, fileFilter, foundFiles, foundDirs)
    -- if right wildcard is not set then we guess path looks like that:
    --
    -- "some/path/to/**"
    --
    -- which means further we need to find ANY files
    if not rightWildcard then
        return file.FindRecursive(
            startFindPath,
            gamePath,
            fileFilter,
            not foundFiles and false or foundFiles,
            foundDirs
        )
    end

    if startFindPath ~= "" then
        startFindPath = startFindPath .. "/"
    end

    findWildcard(startFindPath, rightWildcard, gamePath, fileFilter, foundFiles, foundDirs)

    local _, dirs = file.Find(startFindPath .. "*", gamePath)

    for _, dirName in ipairs(dirs) do
        local dirPath = startFindPath .. dirName

        if file.RunFilter(dirPath, fileFilter) then
            if foundDirs then
                table.insert(foundDirs, dirPath)
            end

            findRecursiveWildcard(dirPath, rightWildcard, gamePath, fileFilter, foundFiles, foundDirs)
        end
    end
end

--- Allows to find using wildcard paths: "s*me/p*th/t*/s*mt*ing.lua"
---@param startFindPath string
---@param wildcard string
---@param gamePath string
---@param fileFilter? CLib.FileFilter
---@param foundFiles? string[]
---@param foundDirs? string[]
function findWildcard(startFindPath, wildcard, gamePath, fileFilter, foundFiles, foundDirs)
    local leftPath
    local rightPath

    do
        local pathComponents = string.Split(wildcard, "/")

        for i, pathComponent in ipairs(pathComponents) do
            if string.find(pathComponent, "*", 0, true) then
                leftPath = startFindPath .. table.concat(pathComponents, "/", 1, i)

                local isLastComponent = i == #pathComponents

                if not isLastComponent then
                    rightPath = table.concat(pathComponents, "/", i + 1)
                end

                break
            end
        end
    end

    if not leftPath then
        -- nothing to find, it just directs into something

        local fullPath = startFindPath .. wildcard

        if not file.RunFilter(fullPath, fileFilter) then
            return
        end

        if file.Exists(fullPath, gamePath) then
            if file.IsDir(fullPath, gamePath) then
                if foundDirs then
                    table.insert(foundDirs, fullPath)
                end
            elseif foundFiles then
                table.insert(foundFiles, fullPath)
            end
        end

        return
    end

    if leftPath == "**" then
        findRecursiveWildcard("", rightPath, gamePath, fileFilter, foundFiles, foundDirs)
    elseif string.EndsWith(leftPath, "/**") then
        local startPath = string.sub(leftPath, 1, #leftPath - 3)

        if file.RunFilter(startPath, fileFilter) then
            findRecursiveWildcard(startPath, rightPath, gamePath, fileFilter, foundFiles, foundDirs)
        end
    else
        local files, dirs = file.Find(leftPath, gamePath)

        local prependPath = string.match(leftPath, "^(.+/).*$") or ""

        if rightPath then
            for i = 1, #dirs do
                local dirPath = prependPath .. dirs[i]

                if file.RunFilter(dirPath, fileFilter) then
                    if foundDirs then
                        table.insert(foundDirs, dirPath)
                    end

                    findWildcard(dirPath .. "/", rightPath, gamePath, fileFilter, foundFiles, foundDirs)
                end
            end
        else
            if foundFiles then
                for i = 1, #files do
                    local filePath = prependPath .. files[i]

                    if file.RunFilter(filePath, fileFilter) then
                        table.insert(foundFiles, filePath)
                    end
                end
            end

            if foundDirs then
                for i = 1, #dirs do
                    local dirPath = prependPath .. dirs[i]

                    if file.RunFilter(dirPath, fileFilter) then
                        table.insert(foundDirs, dirPath)
                    end
                end
            end
        end
    end
end

