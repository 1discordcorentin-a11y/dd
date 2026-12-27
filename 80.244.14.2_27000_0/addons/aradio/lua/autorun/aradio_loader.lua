-- oink.industries
-- lua source: addons/aradio/lua/autorun/aradio_loader.lua
aradio = aradio or {
    Config = {},
    NetworkAreas = {},
    Channels = {},
}

local function include_dir(dir)
    local files, folders = file.Find(dir .. "*", "LUA")

    for k,v in ipairs(files) do
        local prefix = string.sub(v, 1, 3)
        local file_dir = dir .. v

        if aradio.disable_hitman and string.find(file_dir, "darkweb") then continue end

        if prefix == "sh_" then
            if SERVER then
                AddCSLuaFile(file_dir)
            end
            include(file_dir)
        elseif prefix == "sv_" and SERVER then
            include(file_dir)
        elseif prefix == "cl_" then
            if SERVER then
                AddCSLuaFile(file_dir)
            else
                include(file_dir)
            end
        else
            print("[aradio] Can't include " .. v .. ", wrong prefix")
            continue
        end
    end

    for k, v in ipairs(folders) do
        include_dir(dir .. v .. "/")
    end
end

include("aradio/sh_config.lua")

if !aradio.Config then
    print("[ARadio] An error occurred while loading the configuration, check for typing errors")
end

if SERVER then
    AddCSLuaFile("aradio/sh_config.lua")
    AddCSLuaFile("aradio/languages/" .. aradio.Config.Lang .. ".lua")
end

include("aradio/languages/" .. aradio.Config.Lang .. ".lua")

include_dir("aradio/code/")
hook.Run("aradio_PostLoad")

for k, v in pairs(aradio.Config.RadioGroups) do
    aradio.Channels[k] = {
        members = {},
        restrict = true,
    }
end
