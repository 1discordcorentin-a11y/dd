-- oink.industries
-- lua source: addons/ld_amnesiques/lua/autorun/ld_amnesiques.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ld_amnesiques/sh_protocoles.lua")
    AddCSLuaFile("ld_amnesiques/cl_interface.lua")
    AddCSLuaFile("ld_amnesiques/cl_patient.lua")
    AddCSLuaFile("effects/ld_amnesiques_bruine/init.lua")
    AddCSLuaFile("effects/ld_amnesiques_impact/init.lua")
end

LDAmnesiques = LDAmnesiques or {}
include("ld_amnesiques/sh_protocoles.lua")
if SERVER then
    include("ld_amnesiques/sv_config.lua")
    include("ld_amnesiques/sv_administration.lua")
else
    -- ld_ui initialise son kit après cet autorun dans l’ordre alphabétique.
    local function loadInterface()
        if not _G.LDUI or not _G.LDUI.Frame then return end
        include("ld_amnesiques/cl_interface.lua")
        include("ld_amnesiques/cl_patient.lua")
        hook.Remove("Initialize", "LDAmnesiques.Interface")
    end
    hook.Add("Initialize", "LDAmnesiques.Interface", loadInterface)
    loadInterface()
end

