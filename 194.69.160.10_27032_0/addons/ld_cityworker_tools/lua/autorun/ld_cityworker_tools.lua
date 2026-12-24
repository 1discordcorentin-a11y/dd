-- oink.industries
-- lua source: addons/ld_cityworker_tools/lua/autorun/ld_cityworker_tools.lua
local catalogPath = "ld_cityworker_tools/sh_catalog.lua"
local broomPath = "ld_cityworker_tools/sh_broom.lua"
local clientPath = "ld_cityworker_tools/cl_tasks.lua"
local spawnMenuPath = "ld_cityworker_tools/cl_spawnmenu.lua"
local toolNamesPath = "ld_cityworker_tools/sh_tool_names.lua"

if SERVER then
    AddCSLuaFile(catalogPath)
    AddCSLuaFile(broomPath)
    AddCSLuaFile(clientPath)
    AddCSLuaFile(spawnMenuPath)
    AddCSLuaFile(toolNamesPath)
end

include(catalogPath)
include(broomPath)
include(toolNamesPath)
if SERVER then
    include("ld_cityworker_tools/sv_legacy.lua")
    -- Retente l’initialisation après le chargement de la carte si nécessaire.
    function LDCityWorkerTools.EnsureTasks()
        local map = game.GetMap()
        if not map or map == "" or LDCityWorkerTools.PlacePoint then return end
        include("ld_cityworker_tools/sv_tasks.lua")
    end
    LDCityWorkerTools.EnsureTasks()
    hook.Add("InitPostEntity", "LDCityWorkerTools.Initialize", LDCityWorkerTools.EnsureTasks)
else
    include(clientPath)
    include(spawnMenuPath)
end

