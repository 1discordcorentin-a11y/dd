-- oink.industries
-- lua source: addons/argon-lib/lua/autorun/argon_lib_autorun.lua
Argon = Argon or {}
Argon.Modules = Argon.Modules or {}

local rootDir = "argon_lib"

local function LoadDirectory(dir)
    local files, _ = file.Find(dir .. "/*", "LUA")

    for _, f in ipairs(files) do
        local path = dir .. "/" .. f

        if dir:find("server") then
            if SERVER then include(path) end
        elseif dir:find("client") then
            if SERVER then AddCSLuaFile(path) end
            if CLIENT then include(path) end
        elseif dir:find("shared") then
            if SERVER then AddCSLuaFile(path) end
            include(path)
        end
    end
end

LoadDirectory(rootDir .. "/shared")
LoadDirectory(rootDir .. "/server")
LoadDirectory(rootDir .. "/client")

function Argon:RegisterModule(moduleName, moduleTable)
    if not moduleName or not moduleTable then
        error("RegisterModule: moduleName and moduleTable are required!")
        return false
    end
    
    if self.Modules[moduleName] then
        if SERVER then
            MsgC(Color(255, 165, 0), "[Argon Lib] Attention: The module '" .. moduleName .. "' is already registered.\n")
        end
        return false
    end
    
    self.Modules[moduleName] = moduleTable

    local rootDir = moduleTable.rootDir

    local configPath = rootDir .. "/config.lua"
    if file.Exists(configPath, "LUA") then
        if SERVER then AddCSLuaFile(configPath) end
        include(configPath)
    end

    LoadDirectory(rootDir .. "/shared")
    LoadDirectory(rootDir .. "/server")
    LoadDirectory(rootDir .. "/client")
    
    if SERVER then
        MsgC(Color(0, 255, 255), "[Argon Lib] Module registered: " .. moduleName .. "\n")
    end
    
    return true
end

function Argon:GetModule(moduleName)
    return self.Modules[moduleName]
end

function Argon:GetModules()
    return self.Modules
end

local rndxFile = rootDir .. "/rndx.lua"
if file.Exists(rndxFile, "LUA") then
    if SERVER then
        AddCSLuaFile(rndxFile)
    end
    if CLIENT then
        Argon.RNDX = include(rndxFile)
    else
        include(rndxFile)
    end
end

local Main = {}
Main.Version = "1.0.0"
Main.Name = "Main"
Main.rootDir = "argon_lib"

Argon:RegisterModule("Main", Main)
Argon:RegisterModuleSettings("Main", {
    {
        id = "primary_color",
        name = "Primary Color",
        type = "color",
        defaultValue = Color(0, 200, 255, 255),
    },
})

if SERVER then
    MsgC(Color(0, 255, 0), "[Argon Lib] Successfully loaded.\n")
end

