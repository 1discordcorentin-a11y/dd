-- oink.industries
-- lua source: addons/ld_anomalies/lua/autorun/ld_anomalies_init.lua
LDAnomalies = LDAnomalies or {}

if SERVER then
    AddCSLuaFile("ld_anomalies/sh_objects.lua")
    AddCSLuaFile("ld_anomalies/cl_effects.lua")
    AddCSLuaFile("ld_anomalies/cl_passive.lua")
    AddCSLuaFile("ld_anomalies/cl_research.lua")
end

include("ld_anomalies/sh_objects.lua")
if SERVER then
    include("ld_anomalies/sv_objects.lua")
    include("ld_anomalies/sv_passive.lua")
    include("ld_anomalies/sv_research.lua")
else
    include("ld_anomalies/cl_effects.lua")
    include("ld_anomalies/cl_passive.lua")
    include("ld_anomalies/cl_research.lua")
end

