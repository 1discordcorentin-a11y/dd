-- oink.industries
-- lua source: addons/cash_logistics_system/lua/autorun/sh_cashlogistics_loader.lua
if !UBS_GLOBAL then UBS_GLOBAL = {Cfg = {NPC = {}, Mission = {}}} end

local scriptLoad = {}
scriptLoad.ScriptFolder = "cash_logistics_system"

-- Load file

function scriptLoad.File(filePath, s)
    local side = s or "sh"

    if string.find(filePath, "server.lua") then
        side = "sv"
    elseif string.find(filePath, "shared.lua") then
        side = "sh"
    elseif string.find(filePath, "client.lua") then
        side = "cl"
    end

    if (side=="sh") then
        if SERVER then AddCSLuaFile(filePath) include(filePath) end
        if CLIENT then include(filePath) end

    elseif (side == "sv") then
        if SERVER then include(filePath) end

    elseif (side == "cl") then
        if SERVER then AddCSLuaFile(filePath) end
        if CLIENT then include(filePath) end
    end

    if string.find(filePath, "config") then
        if UBS_GLOBAL.Cfg.Lang then
            scriptLoad.File(scriptLoad.ScriptFolder.."/shared/lang/"..string.sub(string.lower(UBS_GLOBAL.Cfg.Lang), 1, 2)..".lua", "sh")
        else
            scriptLoad.File(scriptLoad.ScriptFolder.."/shared/lang/en.lua", "sh")
        end
    end
end

-- Load folder / recursives folders

function scriptLoad.Folder(folderPath)
    if string.find(folderPath, "lang") then return end

    local files, folders = file.Find(folderPath.."/*", "LUA")

    if (#files>=1) then
        local side = "sh"

        if string.find(folderPath, "server") then
            side = "sv"
        elseif string.find(folderPath, "client") then
            side = "cl"
        end

        for k, v in pairs(files) do
            scriptLoad.File(folderPath.."/"..v, side)
        end
    end

    if (#folders>=1) then
        for k, v in pairs(folders) do
            scriptLoad.Folder(folderPath.."/"..v)
        end
    end
end

hook.Add("OnGamemodeLoaded", "UBS_GMLoaded", function()
    scriptLoad.Folder(scriptLoad.ScriptFolder)
end)
